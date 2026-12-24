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
///   named, whoever's page this was. One that fails does not stop the rest.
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
    required this.pendingWork,
  }) : super(const FilesFlowState());

  final RecognitionRepository recognition;
  final CryptoCoreService cryptoCoreService;
  final UserFileStore userFileStore;
  final PendingWorkRepository pendingWork;

  /// The app's file queue for receiving from people (provided app-wide).
  final FileProcessingCubit<FileDecryptionOption> receiveQueue;

  /// Files given to this flow and not used or dropped yet.
  final Set<String> _held = {};
  final Set<String> _plainCopies = {};
  Future<void> _intake = Future<void>.value();

  /// This flow's entries in [receiveQueue] that have not ended yet, by the
  /// key of their file.
  final Map<int, String> _queued = {};
  StreamSubscription<FileProcessingState>? _queueSubscription;
  Completer<void>? _queueRun;
  FileProcessingHandler? _passwordFileHandler;
  bool _isStopping = false;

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
    final listed = await _markRivals([
      for (final file in state.files)
        if (!newKeys.contains(file.key)) file,
      for (final file in files) ListedFile(file),
    ]);
    if (isClosed) return;
    listed.sort((a, b) => UserFileNames.compare(a.file.name, b.file.name));
    emit(
      state.copyWith(
        files: listed,
        isReading: false,
        repeatedCount: repeated.length,
      ),
    );
  }

  Future<List<ListedFile>> _markRivals(List<ListedFile> files) async {
    final rivals = await recognition.rivalReplies([
      for (final file in files)
        if (file.recognition case final RecognisedReply reply
            when file.outcome == null)
          reply,
    ]);
    return [
      for (final file in files)
        file.copyWith(isRivalReply: rivals.contains(file.recognition)),
    ];
  }

  /// Takes one file off the list; the person's own file stays where it is.
  Future<void> removeFile(String key) async {
    if (state.phase != FilesPhase.list || state.isReading) return;
    final removed = state.files.firstWhereOrNull((file) => file.key == key);
    if (removed == null) return;
    final left = await _markRivals([
      for (final file in state.files)
        if (file.key != key) file,
    ]);
    await _discard(removed.file.filePath);
    if (!isClosed) emit(state.copyWith(files: left));
  }

  /// The Lock flow is done: [lockedPaths] were locked, for [chat] or with a
  /// password. The other ordinary files are looked at again; a phone's copy
  /// that Lock dropped (it failed, or was stopped) leaves the list.
  Future<void> markLocked(
    Set<String> lockedPaths, {
    ChatGeneralData? chat,
  }) async {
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
    if (listed == null || !listed.isPairing || listed.isRivalReply) return null;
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

  /// Opens every file and message on the list, then asks for the password of
  /// those that need one.
  ///
  /// Files first, in the order of their names, then messages: a chat keeps
  /// the keys of only so many skipped messages ([UserFileNames.compare]).
  Future<void> openAll() async {
    if (state.phase != FilesPhase.list || state.isReading) return;
    final chatFiles = <(ListedFile, RecognisedChatFile)>[];
    final messages = <(ListedFile, RecognisedMessage)>[];
    for (final listed in state.toOpen) {
      switch (listed.recognition) {
        case final RecognisedChatFile file:
          chatFiles.add((listed, file));
        case final RecognisedMessage message:
          messages.add((listed, message));
        default:
          break;
      }
    }
    _startRun(chatFiles.length + messages.length);
    if (chatFiles.isNotEmpty) await _openChatFiles(chatFiles);
    for (final (listed, message) in messages) {
      if (isClosed) return;
      if (_isStopping) {
        _update(listed.key, (file) => file.copyWith(wasStopped: true));
        continue;
      }
      await _openMessage(listed, message);
    }
    if (isClosed) return;
    emit(
      state.copyWith(
        phase: state.needingPassword.isEmpty || _isStopping
            ? FilesPhase.list
            : FilesPhase.password,
      ),
    );
  }

  void _startRun(int total) {
    _isStopping = false;
    emit(
      state.copyWith(
        phase: total == 0 ? state.phase : FilesPhase.opening,
        position: 1,
        total: total,
        progress: 0,
        isPaused: false,
        isPasswordWrong: false,
        didPasswordFitSome: false,
      ),
    );
  }

  /// The files join the app's receive queue, which opens them one after
  /// another; this follows its own entries until the last one ended.
  Future<void> _openChatFiles(
    List<(ListedFile, RecognisedChatFile)> files,
  ) async {
    final run = _queueRun = Completer<void>();
    final order = [for (final (listed, _) in files) listed.key];
    final chatOf = {
      for (final (listed, file) in files) listed.key: file.chat,
    };

    _queueSubscription = receiveQueue.stream.listen((queue) {
      if (isClosed) return;
      for (final done in queue.processedFiles) {
        final key = _queued.remove(done.id);
        if (key == null) continue;
        // The queue has discarded a picker's copy itself.
        _held.remove(done.inputFilePath);
        _endQueued(key, done, chatOf[key]!);
      }
      if (_queued.isEmpty) return _endQueueRun();
      final key = _queued[queue.currentProcessingFile?.id];
      if (key == null) return;
      emit(
        state.copyWith(
          position: order.indexOf(key) + 1,
          progress: queue.progress,
          workingName: path.basename(
            queue.currentProcessingFile!.inputFilePath,
          ),
        ),
      );
    });

    for (final (listed, file) in files) {
      final ids = receiveQueue.addFilesToProcess(
        chatId: file.chat.chatId,
        chatName: file.chat.chatName,
        filePaths: [file.filePath],
        isFollowed: true,
      );
      _queued[ids.single] = listed.key;
    }
    await run.future;
  }

  void _endQueued(String key, FileProcessingData done, ChatGeneralData chat) {
    final opened = OpenFlowCubit.openedFileOf(done);
    if (opened != null) {
      return _end(
        key,
        FileWasOpened(opened, chat: chat, historyRowId: done.historyRowId),
      );
    }
    if (done.failure?.type == FileProcessingFailureType.stoppedBeforeStart) {
      return _stopped(key);
    }
    _end(key, FileDidNotOpen(OpenFlowCubit.problemOfFile(done), chat: chat));
  }

  /// Its turn never came. A computer's own file can be opened again; a
  /// phone's picker copy went with the queue entry.
  void _stopped(String key) {
    final listed = state.files.firstWhereOrNull((file) => file.key == key);
    if (listed == null) return;
    if (userFileStore.isPickedCopy(listed.file.filePath)) {
      return _end(key, const FileDidNotOpen(OpenProblem.stopped));
    }
    _held.add(listed.file.filePath);
    _update(key, (file) => file.copyWith(wasStopped: true));
  }

  void _endQueueRun() {
    unawaited(_queueSubscription?.cancel());
    _queueSubscription = null;
    final run = _queueRun;
    _queueRun = null;
    run?.complete();
  }

  Future<void> _openMessage(
    ListedFile listed,
    RecognisedMessage message,
  ) async {
    final chat = message.chat;
    emit(
      state.copyWith(
        position: state.total - _messagesLeft() + 1,
        progress: 0,
        workingName: listed.file.name,
      ),
    );
    final opened = await pendingWork.openText(
      chatId: chat.chatId,
      blob: message.text,
    );
    final failure = opened.failure;
    // Used or refused, the file has nothing more to give.
    await _discard(listed.file.filePath);
    _end(
      listed.key,
      failure != null
          ? FileDidNotOpen(
              OpenFlowCubit.problemOfMessage(failure, message.text),
              chat: chat,
            )
          : MessageWasOpened(
              opened.text!,
              chat: chat,
              historyRowId: opened.historyRowId,
            ),
    );
  }

  int _messagesLeft() => state.files
      .where((file) => file.canOpen && file.recognition is RecognisedMessage)
      .length;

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
      if (isClosed) return;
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
  }

  void pause() {
    if (!state.phase.isOpening || state.isPaused) return;
    emit(state.copyWith(isPaused: true));
    _passwordFileHandler?.pause();
    receiveQueue.pauseFiles(_queued.keys);
  }

  void resume() {
    if (!state.phase.isOpening || !state.isPaused) return;
    emit(state.copyWith(isPaused: false));
    _passwordFileHandler?.resume();
    receiveQueue.resumeFiles(_queued.keys);
  }

  /// Stops the file that is opening (once its key is spent it is kept, and
  /// opens from the history) and the ones of this list still waiting, for
  /// which nothing was spent.
  void cancel() {
    if (!state.phase.isOpening) return;
    _isStopping = true;
    _passwordFileHandler?.cancel();
    if (_queued.isEmpty) return;
    for (final id in receiveQueue.cancelFiles(_queued.keys)) {
      final key = _queued.remove(id);
      if (key != null) _stopped(key);
    }
    if (_queued.isEmpty) _endQueueRun();
  }

  @override
  Future<void> close() async {
    _isStopping = true;
    _passwordFileHandler?.cancel();
    await _queueSubscription?.cancel();
    if (_queued.isNotEmpty) {
      // The queue finishes them and deletes their copies.
      final queuedKeys = _queued.values.toSet();
      for (final file in state.files) {
        if (queuedKeys.contains(file.key)) _held.remove(file.file.filePath);
      }
      receiveQueue.unfollowFiles(_queued.keys);
    }
    final closed = super.close();
    _endQueueRun();
    for (final copy in _plainCopies.toList()) {
      await userFileStore.wipe(copy);
    }
    for (final filePath in _held.toList()) {
      await _discard(filePath);
    }
    return closed;
  }
}
