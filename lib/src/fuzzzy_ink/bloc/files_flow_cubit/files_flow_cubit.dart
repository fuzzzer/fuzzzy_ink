import 'dart:async';
import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:path/path.dart' as path;

part 'files_flow_state.dart';

/// Several files at once, or anything dropped on a person's page: every file
/// is recognised by its content ([RecognitionRepository]; nothing is spent)
/// and listed by what can be done with it. Nothing is locked or opened until
/// the person presses that group's button, and finishing one group leaves the
/// other as it was.
///
/// - Ordinary files go to the Lock flow (`FilesPage` shows it in place) and
///   come back marked by [markLocked].
/// - Locked files and messages are opened here, one after another
///   ([openAll]): chat files through the app's one receive queue, which keeps
///   the container and its sealed key; messages through
///   [PendingWorkRepository]; both land in the history of the person the core
///   named, whoever's page this was.
/// - One person's things open in the order they were locked, because the core
///   keeps only so many keys of skipped ones ([CryptoCoreLockOrder]). One that
///   cannot be opened yet holds back that person's later ones; anything else
///   that fails stops nobody. If something older is missing altogether and
///   would be lost, the person is asked before anything is spent.
/// - Files with a password are asked for one password at a time.
/// - Invites and replies are never opened from here: [pairingRoute] looks at
///   one again and hands it to the screens that ask before they connect.
///
/// A phone's picker copies go once used, when they leave the list and when
/// the flow closes; plain copies of password files are wiped when it closes.
class FilesFlowCubit extends Cubit<FilesFlowState> {
  FilesFlowCubit({
    required this.recognition,
    required this.cryptoCoreService,
    required this.userFileStore,
    required this.receiveQueue,
    required this.sendQueue,
    required this.pendingWork,
  }) : super(const FilesFlowState());

  final RecognitionRepository recognition;
  final CryptoCoreService cryptoCoreService;
  final UserFileStore userFileStore;
  final PendingWorkRepository pendingWork;

  /// The app's file queue for receiving from people (provided app-wide).
  final FileProcessingCubit<FileDecryptionOption> receiveQueue;

  /// The queue the Lock flow puts files for a person into: what is in it
  /// still needs its copy when this page closes.
  final FileProcessingCubit<FileEncryptionOption> sendQueue;

  /// Files given to this flow and not used or dropped yet.
  final Set<String> _held = {};
  final Set<String> _plainCopies = {};
  Future<void> _intake = Future<void>.value();

  /// Plain and locked copies lent to the Lock flow, which discards what it
  /// used and gives the rest back ([markLocked]).
  final Set<String> _lent = {};

  /// This flow's one entry in [receiveQueue], while a file is opening.
  int? _queuedId;
  Completer<FileProcessingData?>? _queueRun;
  FileProcessingHandler? _passwordFileHandler;
  bool _isStopping = false;

  /// Set while the run is paused between two items.
  Completer<void>? _pauseGate;

  /// Items of the run whose turn has not come.
  int _waitingCount = 0;

  /// What the person pressed Open for, by key; empty once it is all settled.
  Set<String> _wanted = const {};
  void Function()? _stopWatchingLock;
  bool _isAppLocked = false;

  /// A message is being opened: at a lock nobody knows yet how it ends.
  bool _isMessageOpening = false;

  // -------------------------------------------------------------------------
  // The list
  // -------------------------------------------------------------------------

  /// Adds picked or dropped files; only recognised here.
  Future<void> addFiles(List<String> filePaths) async {
    if (filePaths.isEmpty) return;
    _held.addAll(filePaths);
    return _intake = _intake.then((_) => _recognise(filePaths));
  }

  Future<void> _recognise(List<String> filePaths) async {
    if (isClosed) return;
    emit(state.copyWith(isReading: true, repeatedCount: 0));
    final (:files, :repeated) = await recognition.recogniseFiles(
      filePaths,
      known: {
        // One that did not work out, or was locked, may be added again.
        for (final listed in state.files)
          if (listed.isOpened || (listed.outcome == null && !listed.isUnusable))
            listed.key,
      },
    );
    if (isClosed) return;
    final newKeys = {for (final file in files) file.key};
    // Onto the list as it is now: something may have left it meanwhile.
    emit(
      state.copyWith(
        files: [
          for (final file in state.files)
            if (!newKeys.contains(file.key)) file,
          for (final file in files) ListedFile(file),
        ]..sort((a, b) => UserFileNames.compare(a.file.name, b.file.name)),
        repeatedCount: repeated.length,
      ),
    );
    await _judgeList();
    if (!isClosed) emit(state.copyWith(isReading: false));
  }

  /// What the files on the list mean for each other: two different replies to
  /// one invite, and older things missing before what would open.
  Future<void> _judgeList() async {
    if (isClosed) return;
    final rivals = await _rivalReplies();
    final missing = await _missingOlder(_lockedByPerson().values);
    if (isClosed) return;
    emit(
      state.copyWith(
        files: [
          for (final file in state.files)
            _withoutGoneBlocker(file)
                .copyWith(isRivalReply: rivals.contains(file.recognition)),
        ],
        missingOlderFrom: missing,
      ),
    );
  }

  /// The older one it waited for has left the list, is done with, or cannot
  /// be used any more (gone, a folder now, not readable).
  ListedFile _withoutGoneBlocker(ListedFile file) {
    if (!file.isHeldBack) return file;
    final isStillThere =
        state.toOpen.any((other) => other.key == file.heldBackBy);
    return isStillThere ? file : ListedFile(file.file);
  }

  Future<List<RecognisedReply>> _rivalReplies() => recognition.rivalReplies([
        for (final file in state.files)
          if (file.recognition case final RecognisedReply reply
              when file.outcome == null)
            reply,
      ]);

  /// Takes one file off the list; the person's own file stays where it is.
  Future<void> removeFile(String key) async {
    if (state.phase != FilesPhase.list || state.isReading) return;
    final removed = state.files.firstWhereOrNull((file) => file.key == key);
    if (removed == null) return;
    emit(
      state.copyWith(
        files: [
          for (final file in state.files)
            if (file.key != key) file,
        ],
      ),
    );
    await _discard(removed.file.filePath);
    await _judgeList();
  }

  /// The ordinary files go to the Lock flow, which looks after them until
  /// [markLocked]: closing this page must not take them from a running lock.
  List<String> lendToLock() {
    final filePaths = [for (final file in state.toLock) file.file.filePath];
    _held.removeAll(filePaths);
    _lent.addAll(filePaths);
    return filePaths;
  }

  /// The Lock flow is done: [lockedPaths] were locked, for [chat] or with a
  /// password. The other ordinary files are looked at again; a phone's copy
  /// that Lock dropped (it failed, or was stopped) leaves the list.
  Future<void> markLocked(
    Set<String> lockedPaths, {
    ChatGeneralData? chat,
  }) async {
    _held.addAll(_lent.difference(lockedPaths));
    _lent.clear();
    final files = <ListedFile>[];
    for (final listed in state.files) {
      final filePath = listed.file.filePath;
      if (lockedPaths.contains(filePath)) {
        _held.remove(filePath);
        files.add(listed.copyWith(outcome: FileWasLocked(chat: chat)));
        continue;
      }
      if (!listed.canLock) {
        files.add(listed);
        continue;
      }
      final again = await recognition.recogniseIncoming(filePath);
      if (again.setback == FileSetback.missing &&
          userFileStore.isPickedCopy(filePath)) {
        continue;
      }
      files.add(ListedFile(again));
    }
    if (!isClosed) emit(state.copyWith(files: files));
  }

  /// Where the invite or reply [key] goes on, looked at once more: the invite
  /// may have been answered since it was listed, and then another reply is a
  /// warning. Null when it is nothing to go on with any more (the list says
  /// why). A reply always asks "Connect with {name}?" first: a file here was
  /// dropped or picked with others, never pasted on purpose.
  Future<OpenRoute?> pairingRoute(String key) async {
    final listed = state.files.firstWhereOrNull((file) => file.key == key);
    if (listed == null || !listed.isPairing || state.isReading) return null;
    // Asked again here: the list may have changed since it was marked.
    if ((await _rivalReplies()).contains(listed.recognition)) return null;
    final again = await recognition.recogniseIncoming(listed.file.filePath);
    if (isClosed) return null;
    _update(key, (_) => ListedFile(again));
    return switch (again.recognition) {
      RecognisedInvite(:final invitation) => OpenRouteInvite(invitation),
      RecognisedReply(:final chat, :final acceptance) =>
        OpenRouteReply(chat: chat, acceptance: acceptance, arrived: true),
      RecognisedSecondReply(:final chat) => OpenRouteSecondReply(chat),
      _ => null,
    };
  }

  void _update(String key, ListedFile Function(ListedFile file) change) {
    if (isClosed) return;
    emit(
      state.copyWith(
        files: [
          for (final file in state.files)
            if (file.key == key) change(file) else file,
        ],
      ),
    );
  }

  void _end(String key, FileOutcome outcome) =>
      _update(key, (file) => ListedFile(file.file, outcome: outcome));

  Future<void> _discard(String filePath) async {
    _held.remove(filePath);
    await userFileStore.discardPickedCopy(filePath);
  }

  // -------------------------------------------------------------------------
  // Opening
  // -------------------------------------------------------------------------

  /// Every person's locked files and messages, in the order they were locked.
  Map<String, List<ListedFile>> _lockedByPerson() {
    final byPerson = <String, List<ListedFile>>{};
    for (final listed in state.toOpen) {
      final sender = listed.sender;
      if (sender == null) continue;
      byPerson.putIfAbsent(sender.chatId, () => []).add(listed);
    }
    return byPerson.map(
      (chatId, items) => MapEntry(chatId, ListedFile.inLockOrder(items)),
    );
  }

  Future<List<ChatGeneralData>> _missingOlder(
    Iterable<List<ListedFile>> items,
  ) async {
    return [
      for (final ofPerson in items)
        if (await recognition.losesOlder(
          ofPerson.first.sender!,
          ofPerson.map((listed) => listed.order),
        ))
          ofPerson.first.sender!,
    ];
  }

  /// Opens every file and message on the list, then asks for the password of
  /// those that need one.
  ///
  /// When that would put something older out of reach which is not here,
  /// nothing is opened and [FilesFlowState.asksAboutOlder] is set, unless the
  /// person already said to go on ([evenIfOlderIsMissing]).
  Future<void> openAll({bool evenIfOlderIsMissing = false}) async {
    if (state.phase != FilesPhase.list || state.isReading) return;
    if (!evenIfOlderIsMissing) {
      final missing = await _missingOlder(_lockedByPerson().values);
      // Pressed twice, or the list changed: the next press looks again.
      if (isClosed || state.phase != FilesPhase.list || state.isReading) return;
      if (missing.isNotEmpty) {
        emit(state.copyWith(missingOlderFrom: missing, asksAboutOlder: true));
        return;
      }
    }
    final byPerson = _lockedByPerson();
    _wanted = {for (final listed in state.toOpen) listed.key};
    _stopWatchingLock?.call();
    _stopWatchingLock = UnfinishedFiles.onAppLocked(_stopAtLock);
    _startRun(byPerson.values.fold(0, (sum, items) => sum + items.length));
    // A file that waits its turn is measured now, so it is not held up then.
    final samples = {
      for (final items in byPerson.values)
        for (final listed in items)
          if (listed.recognition is RecognisedChatFile)
            listed.key: FileSizeSample.of(listed.file.filePath),
    };
    for (final items in byPerson.values) {
      String? blocker;
      for (final listed in items) {
        await _pauseGate?.future;
        if (isClosed) return;
        _waitingCount--;
        if (_isStopping || blocker != null) {
          final heldBackBy = _isStopping ? null : blocker;
          _update(
            listed.key,
            (file) => ListedFile(
              file.file,
              wasStopped: heldBackBy == null,
              heldBackBy: heldBackBy,
            ),
          );
          continue;
        }
        emit(
          state.copyWith(
            position: state.total - _waitingCount,
            progress: 0,
            workingName: listed.file.name,
          ),
        );
        final isDone = switch (listed.recognition) {
          final RecognisedMessage message =>
            await _openMessage(listed, message),
          final RecognisedChatFile file =>
            await _openChatFile(listed, file, samples[listed.key]!),
          _ => true,
        };
        if (isClosed) return;
        if (!isDone && !_isStopping) blocker = listed.key;
      }
    }
    emit(
      state.copyWith(
        phase: state.needingPassword.isEmpty || _isStopping
            ? FilesPhase.list
            : FilesPhase.password,
      ),
    );
    if (state.phase == FilesPhase.list) _settle();
    await _judgeList();
  }

  /// The person has seen how everything they asked for ended.
  void _settle() {
    _wanted = const {};
    _stopWatchingLock?.call();
    _stopWatchingLock = null;
  }

  /// The app locks: nothing more is started, and what was asked for and is
  /// not done is counted here, before the page is gone. A file in the queue
  /// is counted by the queue, and a message on its way when it comes back.
  void _stopAtLock() => _stopBecauseLocked(
        countedElsewhere:
            (_queuedId == null ? 0 : 1) + (_isMessageOpening ? 1 : 0),
      );

  void _stopBecauseLocked({required int countedElsewhere}) {
    if (_isAppLocked) return;
    _isAppLocked = true;
    final notDone = state.files
        .where((file) => file.outcome == null && _wanted.contains(file.key))
        .length;
    UnfinishedFiles.add(notDone - countedElsewhere);
    _isStopping = true;
    _passwordFileHandler?.cancel();
    _openPauseGate();
  }

  /// "Not now": nothing was opened.
  void keepForLater() => emit(state.copyWith(asksAboutOlder: false));

  void _startRun(int total) {
    _isStopping = false;
    _waitingCount = total;
    emit(
      state.copyWith(
        phase: total == 0 ? state.phase : FilesPhase.opening,
        position: 1,
        total: total,
        progress: 0,
        isPaused: false,
        isPasswordWrong: false,
        didPasswordFitSome: false,
        asksAboutOlder: false,
      ),
    );
  }

  /// One file through the app's receive queue, followed until it ended.
  /// False when it can be tried again: its key is not spent.
  Future<bool> _openChatFile(
    ListedFile listed,
    RecognisedChatFile file,
    FileSizeSample sizeSample,
  ) async {
    final run = _queueRun = Completer<FileProcessingData?>();
    final subscription = receiveQueue.stream.listen((queue) {
      if (isClosed || run.isCompleted) return;
      final done =
          queue.processedFiles.firstWhereOrNull((done) => done.id == _queuedId);
      if (done != null) return run.complete(done);
      if (queue.currentProcessingFile?.id == _queuedId) {
        emit(state.copyWith(progress: queue.progress));
      }
    });
    _queuedId = receiveQueue
        .addFilesToProcess(
          chatId: file.chat.chatId,
          chatName: file.chat.chatName,
          filePaths: [file.filePath],
          isFollowed: true,
          sizeSample: sizeSample,
        )
        .single;
    final done = await run.future;
    unawaited(subscription.cancel());
    if (isClosed) return false;
    _queuedId = null;
    _queueRun = null;

    final failure = done?.failure?.type;
    if (done == null ||
        failure == FileProcessingFailureType.stoppedBeforeStart) {
      _update(
        listed.key,
        (item) => ListedFile(item.file, wasStopped: true),
      );
      return false;
    }
    if (failure == FileProcessingFailureType.appLocked) {
      // Faster than the word that the app locks: the store is closed
      // already. The queue has counted this one.
      _stopBecauseLocked(countedElsewhere: 1);
    } else if (_isAppLocked && failure != null && done.keptFileKey == null) {
      UnfinishedFiles.add(1);
    }
    if (done.keptFileKey == null && (failure?.canTryAgain ?? false)) {
      await _keepReady(listed, OpenFlowCubit.problemOfFile(done));
      return false;
    }
    // The queue has discarded a picker's copy itself.
    _held.remove(file.filePath);
    final opened = OpenFlowCubit.openedFileOf(done);
    _end(
      listed.key,
      opened != null
          ? FileWasOpened(
              opened,
              chat: file.chat,
              historyRowId: done.historyRowId,
            )
          : FileDidNotOpen(
              OpenFlowCubit.problemOfFile(done),
              chat: file.chat,
            ),
    );
    return true;
  }

  /// It stays on the list with what went wrong; when the file itself is gone
  /// or cannot be read any more, that is what the list says.
  Future<void> _keepReady(ListedFile listed, OpenProblem problem) async {
    final again = await recognition.recogniseIncoming(listed.file.filePath);
    _update(
      listed.key,
      (item) => again.setback != null
          ? ListedFile(again)
          : ListedFile(item.file, tryAgain: problem),
    );
  }

  /// False when it can be tried again: its key is not spent.
  Future<bool> _openMessage(
    ListedFile listed,
    RecognisedMessage message,
  ) async {
    final chat = message.chat;
    _isMessageOpening = true;
    final opened = await pendingWork.openText(
      chatId: chat.chatId,
      blob: message.text,
    );
    _isMessageOpening = false;
    final failure = opened.failure;
    final problem = failure == null
        ? null
        : OpenFlowCubit.problemOfMessage(failure, message.text);
    if (_isAppLocked) {
      if (problem != null) UnfinishedFiles.add(1);
    } else if (failure == CryptoCoreFailureType.storeLocked) {
      _stopBecauseLocked(countedElsewhere: 0);
    }
    if (problem == OpenProblem.failed) {
      if (!isClosed) {
        _update(
          listed.key,
          (item) => ListedFile(item.file, tryAgain: problem),
        );
      }
      return false;
    }
    // Used or refused, the file has nothing more to give.
    await _discard(listed.file.filePath);
    _end(
      listed.key,
      problem != null
          ? FileDidNotOpen(problem, chat: chat)
          : MessageWasOpened(
              opened.text!,
              chat: chat,
              historyRowId: opened.historyRowId,
            ),
    );
    return true;
  }

  /// Tries [password] on every file that still needs one. The ones it does
  /// not fit stay, and the question comes back for them.
  Future<void> openWithPassword(String password) async {
    if (state.phase != FilesPhase.password) return;
    if (password.isEmpty) {
      emit(state.copyWith(isPasswordWrong: true));
      return;
    }
    final waiting = state.needingPassword;
    _startRun(waiting.length);
    var opened = 0;
    for (final (index, listed) in waiting.indexed) {
      await _pauseGate?.future;
      if (isClosed) return;
      _waitingCount--;
      if (_isStopping) break;
      emit(
        state.copyWith(
          position: index + 1,
          progress: 0,
          workingName: listed.file.name,
        ),
      );
      final item = (listed.recognition! as RecognisedPasswordItem).item;
      final text = item.text;
      final outcome = text != null
          ? await _openPasswordText(text, password)
          : await _openPasswordFile(item.filePath!, password);
      if (isClosed) return;
      if (outcome == null) continue;
      if (outcome is! FileDidNotOpen) opened++;
      await _discard(listed.file.filePath);
      _end(listed.key, outcome);
    }
    if (isClosed) return;
    final hasLeft = state.needingPassword.isNotEmpty;
    emit(
      state.copyWith(
        phase: hasLeft && !_isStopping ? FilesPhase.password : FilesPhase.list,
        isPasswordWrong: hasLeft && opened == 0,
        didPasswordFitSome: hasLeft && opened > 0,
      ),
    );
    if (state.phase == FilesPhase.list) _settle();
  }

  /// Null when [password] does not fit.
  Future<FileOutcome?> _openPasswordText(String text, String password) async {
    final res = await cryptoCoreService.passwordOpenText(
      password: password,
      blob: text,
    );
    return switch (res) {
      CryptoCoreSuccess<String>(:final data) => MessageWasOpened(data),
      CryptoCoreFailure<String>(:final type) => switch (type) {
          CryptoCoreFailureType.wrongPassword => null,
          CryptoCoreFailureType.newerVersion =>
            const FileDidNotOpen(OpenProblem.newerApp),
          _ => const FileDidNotOpen(OpenProblem.damaged),
        },
    };
  }

  /// Null when [password] does not fit, or the run was stopped: the file can
  /// be tried again. An opened one is a hand-off copy that lives while the
  /// list is shown.
  Future<FileOutcome?> _openPasswordFile(
    String filePath,
    String password,
  ) async {
    final name = UserFileNames.withoutFuzz(path.basename(filePath));
    final String outputPath;
    try {
      outputPath = await userFileStore.newHandoffPath(name);
    } on FileSystemException catch (error) {
      logger.w('FILES: no place for an opened file: ${error.osError}');
      return const FileDidNotOpen(OpenProblem.failed);
    }
    final res = await cryptoCoreService.decryptFileWithPassword(
      password: password,
      inputPath: filePath,
      outputPath: outputPath,
    );
    if (res is CryptoCoreFailure<FileProcessingHandler>) {
      await userFileStore.wipe(outputPath);
      return const FileDidNotOpen(OpenProblem.failed);
    }
    final handler = (res as CryptoCoreSuccess<FileProcessingHandler>).data;
    _passwordFileHandler = handler;
    if (state.isPaused) handler.pause();
    if (_isStopping || isClosed) handler.cancel();
    FileOutcome? outcome = const FileDidNotOpen(OpenProblem.failed);
    try {
      await for (final event in handler.progressStream) {
        if (event.isCancelled) {
          outcome = null;
          break;
        }
        final error = event.errorMessage;
        if (error != null) {
          outcome = error == CryptoCoreFailureType.wrongPassword.name
              ? null
              : FileDidNotOpen(
                  error == CryptoCoreFailureType.newerVersion.name
                      ? OpenProblem.newerApp
                      : OpenProblem.damaged,
                );
          break;
        }
        if (event.isComplete) {
          outcome = FileWasOpened(
            OpenedFile(name: name, plainPath: outputPath),
          );
          break;
        }
        if (!isClosed) emit(state.copyWith(progress: event.progress));
      }
    } finally {
      _passwordFileHandler = null;
    }
    // Closed while the last chunk was written: nobody will look at it.
    if (outcome is FileWasOpened && !isClosed) {
      _plainCopies.add(outputPath);
    } else {
      await userFileStore.wipe(outputPath);
    }
    return outcome;
  }

  /// Back from the password question to the list.
  void backToList() {
    if (state.phase != FilesPhase.password) return;
    emit(state.copyWith(phase: FilesPhase.list));
    _settle();
  }

  void pause() {
    if (!state.phase.isOpening || state.isPaused) return;
    emit(state.copyWith(isPaused: true));
    // Between two items, and before a message, nothing else can hold it.
    _pauseGate = Completer<void>();
    _passwordFileHandler?.pause();
    if (_queuedId case final id?) receiveQueue.pauseFiles([id]);
  }

  void resume() {
    if (!state.phase.isOpening || !state.isPaused) return;
    emit(state.copyWith(isPaused: false));
    _openPauseGate();
    _passwordFileHandler?.resume();
    if (_queuedId case final id?) receiveQueue.resumeFiles([id]);
  }

  void _openPauseGate() {
    final gate = _pauseGate;
    _pauseGate = null;
    gate?.complete();
  }

  /// Stops the file that is opening (once its key is spent it is kept, and
  /// opens from the history); the ones whose turn has not come stay ready.
  void cancel() {
    if (!state.phase.isOpening) return;
    _isStopping = true;
    _passwordFileHandler?.cancel();
    if (_queuedId case final id?) {
      // Still behind somebody else's file: it left the queue.
      final hasLeft = receiveQueue.cancelFiles([id]).contains(id);
      if (hasLeft) _queueRun?.complete(null);
    }
    _openPauseGate();
  }

  @override
  Future<void> close() async {
    _settle();
    _isStopping = true;
    _passwordFileHandler?.cancel();
    if (_queuedId case final id?) {
      // The queue finishes it and deletes its copy.
      for (final file in receiveQueue.state.toBeProcessedFiles) {
        if (file.id == id) _held.remove(file.inputFilePath);
      }
      receiveQueue.unfollowFiles([id]);
    }
    final closed = super.close();
    if (!(_queueRun?.isCompleted ?? true)) _queueRun!.complete(null);
    _openPauseGate();
    for (final copy in _plainCopies.toList()) {
      await userFileStore.wipe(copy);
    }
    // Lent to a Lock flow that closes with this page: only what is in the
    // queue still needs its copy.
    final needed = {
      for (final file in sendQueue.state.toBeProcessedFiles) file.inputFilePath,
    };
    for (final filePath in {..._held, ..._lent.difference(needed)}) {
      await _discard(filePath);
    }
    return closed;
  }
}
