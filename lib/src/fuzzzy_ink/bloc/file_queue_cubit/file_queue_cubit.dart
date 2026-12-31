import 'dart:async';
import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:path/path.dart' as path;

export 'components/components.dart';

part 'file_queue_state.dart';

/// What was given to a run: the ids of its files, and when that run is over.
typedef GivenFiles = ({List<String> ids, Future<void> ended});

/// The app's one owner of files that are being locked or opened (provided
/// app-wide). Pages give it files and show it; closing a page stops nothing.
///
/// - One [FileRun] per person and kind, and one per batch with a password.
///   Its files go one after another; different runs go side by side, and the
///   two core queues ([sendQueue], [receiveQueue]) take their files in turn.
/// - Files can join a person's run while it goes. The running file is never
///   disturbed; the waiting ones are put in order again before each turn.
/// - One person's things open in the order they were locked, because the core
///   keeps only so many keys of skipped ones ([CryptoCoreLockOrder]). One that
///   cannot be opened yet holds back that person's later ones; anything else
///   that fails stops nobody.
/// - Whether opening would put something older out of reach is asked by the
///   page before it gives the files ([RecognitionRepository.losesOlder]).
///
/// How long it keeps things: a result stays until the person closes the page
/// that shows it, dismisses it or removes the person, or until the app locks;
/// it is never written down, so a launch starts empty. Plain copies of files
/// that had a password go with their result, and the text of a message that
/// is in the history goes once no page shows the queue. A password lives in
/// its run and nowhere else.
class FileQueueCubit extends Cubit<FileQueueState> {
  FileQueueCubit({
    required this.cryptoCoreService,
    required this.userFileStore,
    required this.messageDataRepository,
    required this.recognition,
    required this.pendingWork,
    required this.sendQueue,
    required this.receiveQueue,
  }) : super(const FileQueueState()) {
    _rows = messageDataRepository.newMessageUpdates.listen(_catchRow);
  }

  final CryptoCoreService cryptoCoreService;
  final UserFileStore userFileStore;
  final MessageDataRepository messageDataRepository;
  final RecognitionRepository recognition;
  final PendingWorkRepository pendingWork;

  /// The core queues for files to and from people (provided app-wide).
  final FileProcessingCubit<FileEncryptionOption> sendQueue;
  final FileProcessingCubit<FileDecryptionOption> receiveQueue;

  late final StreamSubscription<NewMessageAdded> _rows;
  final Map<FileRun, _Runner> _runners = {};
  int _lastEntry = 0;
  int _lastBatch = 0;

  /// The sizes chat files had when they were given: one that waited its turn
  /// is not held up then.
  final Map<String, FileSizeSample> _samples = {};

  /// How many pages show the queue right now.
  int _pages = 0;

  // -------------------------------------------------------------------------
  // Giving files
  // -------------------------------------------------------------------------

  /// Whether files of this [kind] for the person [chatId] can join a run.
  bool isGoing(FileRunKind kind, String chatId) => _runners.keys
      .any((run) => run.kind == kind && run.chat?.chatId == chatId);

  /// Ordinary files, locked for [chat] one after another; they join what is
  /// being locked for that person already.
  GivenFiles lock(
    ChatGeneralData chat,
    List<ListedFile> files, {
    String? placedOn,
  }) =>
      _give(FileRun.person(FileRunKind.locking, chat), files, placedOn);

  /// Locks [files] with one [password] that was found good enough.
  GivenFiles lockWithPassword(
    List<ListedFile> files,
    String password, {
    String? placedOn,
  }) =>
      _give(
        FileRun.password(FileRunKind.locking, ++_lastBatch),
        files,
        placedOn,
        password: password,
      );

  /// Locked files and messages, each into the run of the person the core
  /// named.
  GivenFiles open(List<ListedFile> files, {String? placedOn}) {
    final bySender = <FileRun, List<ListedFile>>{};
    for (final file in files) {
      final sender = file.sender;
      if (sender == null) continue;
      bySender
          .putIfAbsent(FileRun.person(FileRunKind.opening, sender), () => [])
          .add(file);
    }
    final given = [
      for (final MapEntry(key: run, value: files) in bySender.entries)
        _give(run, files, placedOn),
    ];
    return (
      ids: [for (final part in given) ...part.ids],
      ended: Future.wait([for (final part in given) part.ended]),
    );
  }

  /// Tries [password] on [files]; the ones it does not fit are marked
  /// ([ListedFile.isPasswordWrong]) and can be tried with another.
  GivenFiles openWithPassword(
    List<ListedFile> files,
    String password, {
    String? placedOn,
  }) =>
      _give(
        FileRun.password(FileRunKind.opening, ++_lastBatch),
        files,
        placedOn,
        password: password,
      );

  GivenFiles _give(
    FileRun run,
    List<ListedFile> files,
    String? placedOn, {
    String? password,
  }) {
    if (files.isEmpty) return (ids: const [], ended: Future<void>.value());
    UnfinishedFiles.onAppLocked(_appLocked);
    final given = <String, ListedFile>{};
    for (final file in files) {
      final item = ListedFile(
        file.file,
        // One that is here already keeps its number.
        entry: file.entry ?? ++_lastEntry,
        run: run,
        placedOn: file.entry == null ? placedOn : file.placedOn,
        turn: FileTurn.waiting,
      );
      given[item.id] = item;
      if (item.recognition is RecognisedChatFile && !run.isLocking) {
        _samples[item.id] = FileSizeSample.of(item.file.filePath);
      }
    }
    final known = {for (final file in state.files) file.id};
    final going = _runners[run];
    final runner = _runners[run] = going ?? _Runner(run, password: password);
    runner.ids.addAll(given.keys);
    _show([
      for (final file in state.files) given[file.id] ?? file,
      for (final MapEntry(key: id, value: file) in given.entries)
        if (!known.contains(id)) file,
    ]);
    if (going == null) unawaited(_drive(runner));
    return (ids: given.keys.toList(), ended: runner.ended.future);
  }

  // -------------------------------------------------------------------------
  // A run
  // -------------------------------------------------------------------------

  Future<void> _drive(_Runner runner) async {
    while (true) {
      await runner.gate?.future;
      final next = runner.isDetached ? null : _next(runner);
      if (next == null) break;
      runner
        ..currentId = next.id
        ..isStopping = false
        ..progress = 0;
      await _process(runner, next);
      runner
        ..currentId = null
        ..progress = 0;
    }
    runner.password = null;
    if (!runner.isDetached) {
      _runners.remove(runner.run);
      _show(_withoutGoneBlockers(state.files));
    }
    runner.ended.complete();
  }

  ListedFile? _next(_Runner runner) {
    final waiting = [
      for (final file in state.files)
        if (file.run == runner.run && file.turn == FileTurn.waiting) file,
    ];
    if (runner.run.isLocking || runner.run.chat == null) {
      return waiting.firstOrNull;
    }
    for (final file in ListedFile.inLockOrder([
      ...runner.blockers.values,
      ...waiting,
    ])) {
      if (!runner.blockers.containsKey(file.id)) return file;
      // It is this one's turn, and it cannot be opened yet: everything of
      // this person that comes after it is left alone.
      final heldBack = {for (final file in waiting) file.id};
      _change(heldBack, (other) => other.moved(heldBackBy: file.key));
      return null;
    }
    return null;
  }

  Future<void> _process(_Runner runner, ListedFile file) {
    final chat = runner.run.chat;
    final password = runner.password;
    if (runner.run.isLocking) {
      return chat != null
          ? _lockFor(runner, chat, file)
          : _lockWithPassword(runner, file, password!);
    }
    if (password != null) return _openWithPassword(runner, file, password);
    return switch (file.recognition) {
      final RecognisedMessage message => _openMessage(runner, file, message),
      final RecognisedChatFile chatFile => _openChatFile(
          runner,
          file,
          chatFile,
        ),
      _ => Future.value(),
    };
  }

  /// One file through a core queue, followed until it ended there. Null when
  /// it left the queue before its turn.
  Future<FileProcessingData?> _through(
    FileProcessingCubit<FileProcessingOption> queue,
    _Runner runner,
    ListedFile file,
  ) async {
    final chat = runner.run.chat!;
    final ending = runner.ending = Completer<FileProcessingData?>();
    final subscription = queue.stream.listen((state) {
      if (ending.isCompleted) return;
      final done =
          state.processedFiles.firstWhereOrNull((d) => d.id == runner.queuedId);
      if (done != null) return ending.complete(done);
      if (state.currentProcessingFile?.id == runner.queuedId) {
        _isRunning(runner, file.id, state.progress);
      }
    });
    runner
      ..queue = queue
      ..queuedId = queue
          .addFilesToProcess(
            chatId: chat.chatId,
            chatName: chat.chatName,
            filePaths: [file.file.filePath],
            // The result is shown here, whatever page is open.
            isFollowed: true,
            sizeSample: _samples.remove(file.id),
          )
          .single;
    final done = await ending.future;
    unawaited(subscription.cancel());
    runner
      ..queue = null
      ..queuedId = null
      ..ending = null;

    final failure = done?.failure?.type;
    if (runner.isDetached) {
      if (done != null && failure != null && done.keptFileKey == null) {
        // One that met the closed store is counted by the core queue.
        if (failure != FileProcessingFailureType.appLocked) {
          UnfinishedFiles.add(1);
        }
        await _discard(file);
      }
    } else if (failure == FileProcessingFailureType.appLocked) {
      // Faster than the word that the app locks: the store is closed already.
      _lockDown(countedElsewhere: 1);
    }
    return done;
  }

  /// The locked file stays in the person's sealed folder; its history row is
  /// written by the app's listener and caught by [_catchRow].
  Future<void> _lockFor(
    _Runner runner,
    ChatGeneralData chat,
    ListedFile file,
  ) async {
    final done = await _through(sendQueue, runner, file);
    if (runner.isDetached) return;
    final storedPath = done?.outputFilePath;
    if (done?.status == FileProcessingStatus.completed && storedPath != null) {
      _end(
        file.id,
        FileWasLocked(
          _lockedItem(file, userFileStore.resolve(storedPath)),
          chat: chat,
        ),
      );
    } else if (done == null || done.status == FileProcessingStatus.canceled) {
      await _stopLocking([file]);
    } else {
      _end(file.id, _notLocked(file, chat: chat));
    }
  }

  LockedItem _lockedItem(ListedFile file, String lockedFilePath) => LockedItem(
        lockedFilePath: lockedFilePath,
        fileName: path.basename(file.file.filePath),
        fileSize: file.file.size,
        historyRowId: _earlyRows.remove(lockedFilePath),
      );

  /// A computer's own file that is gone. A picker's copy proves nothing: it
  /// is deleted after every try.
  FileWasNotLocked _notLocked(ListedFile file, {ChatGeneralData? chat}) {
    final isPickedCopy = userFileStore.isPickedCopy(file.file.filePath);
    final isMissing = !isPickedCopy && !File(file.file.filePath).existsSync();
    return FileWasNotLocked(
      isMissing ? LockFailure.missing : LockFailure.failed,
      chat: chat,
      canTryAgain: !isPickedCopy && !isMissing,
    );
  }

  /// Stopped files can be locked again, except a phone's plain copies: those
  /// go at once, and the person picks the files again.
  Future<void> _stopLocking(List<ListedFile> files) async {
    final ofPhone = {
      for (final file in files)
        if (userFileStore.isPickedCopy(file.file.filePath)) file.id,
    };
    _change(
      {for (final file in files) file.id},
      (file) => ofPhone.contains(file.id)
          ? file.moved(
              outcome: FileWasNotLocked(
                LockFailure.stopped,
                chat: file.run?.chat,
              ),
            )
          : file.moved(wasStopped: true),
    );
    for (final file in files) {
      if (ofPhone.contains(file.id)) await _discard(file);
    }
  }

  Future<void> _lockWithPassword(
    _Runner runner,
    ListedFile file,
    String password,
  ) async {
    _isRunning(runner, file.id, 0);
    final String outputPath;
    try {
      outputPath = await UserFileNames.uniqueOutputPath(
        path.join(
          await userFileStore.basicsFolder(),
          '${UserFileNames.cleanPickedFileName(path.basename(file.file.filePath))}.$fuzzedFileIdentificator',
        ),
      );
    } on FileSystemException catch (error) {
      logger.w('QUEUE: no place for a locked file: ${error.osError}');
      _end(file.id, const FileWasNotLocked(LockFailure.failed));
      return _discard(file);
    }
    final res = await cryptoCoreService.encryptFileWithPassword(
      password: password,
      inputPath: file.file.filePath,
      outputPath: outputPath,
    );
    final last = switch (res) {
      CryptoCoreSuccess(:final data) => await _follow(runner, file.id, data),
      CryptoCoreFailure() => null,
    };
    if (runner.isDetached) return _discard(file);
    if (last?.isCancelled ?? false) return _stopLocking([file]);
    // A failure ends with isComplete set too: it must win.
    final isLocked =
        last != null && last.errorMessage == null && last.isComplete;
    _end(
      file.id,
      isLocked
          ? FileWasLocked(_lockedItem(file, outputPath))
          : _notLocked(file),
    );
    await _discard(file);
  }

  /// A password job to its last event; null when it ended without one.
  Future<FileProcessingProgress?> _follow(
    _Runner runner,
    String id,
    FileProcessingHandler handler,
  ) async {
    runner.handler = handler;
    // Pressed while this file was still being prepared.
    if (runner.isPaused) handler.pause();
    if (runner.isStopping) handler.cancel();
    try {
      await for (final event in handler.progressStream) {
        if (event.isCancelled ||
            event.errorMessage != null ||
            event.isComplete) {
          return event;
        }
        _isRunning(runner, id, event.progress);
      }
      return null;
    } finally {
      runner.handler = null;
    }
  }

  Future<void> _openChatFile(
    _Runner runner,
    ListedFile file,
    RecognisedChatFile chatFile,
  ) async {
    final done = await _through(receiveQueue, runner, file);
    if (runner.isDetached) return;
    final failure = done?.failure?.type;
    if (done == null ||
        failure == FileProcessingFailureType.stoppedBeforeStart) {
      return _change({file.id}, (file) => file.moved(wasStopped: true));
    }
    if (done.keptFileKey == null && (failure?.canTryAgain ?? false)) {
      runner.blockers[file.id] = file;
      return _keepReady(file, OpenFlowCubit.problemOfFile(done));
    }
    // The core queue has discarded a picker's copy itself.
    final opened = OpenFlowCubit.openedFileOf(done);
    _end(
      file.id,
      opened != null
          ? FileWasOpened(
              opened,
              chat: chatFile.chat,
              historyRowId: done.historyRowId,
            )
          : FileDidNotOpen(
              OpenFlowCubit.problemOfFile(done),
              chat: chatFile.chat,
            ),
    );
  }

  /// It stays on the list with what went wrong; when the file itself is gone
  /// or cannot be read any more, that is what the list says.
  Future<void> _keepReady(ListedFile file, OpenProblem problem) async {
    final again = await recognition.recogniseIncoming(file.file.filePath);
    _change(
      {file.id},
      (file) => again.setback != null
          ? file.moved(file: again)
          : file.moved(tryAgain: problem),
    );
  }

  Future<void> _openMessage(
    _Runner runner,
    ListedFile file,
    RecognisedMessage message,
  ) async {
    final chat = message.chat;
    _isRunning(runner, file.id, 0);
    runner.isMessageOpening = true;
    final opened = await pendingWork.openText(
      chatId: chat.chatId,
      blob: message.text,
    );
    runner.isMessageOpening = false;
    final failure = opened.failure;
    final problem = failure == null
        ? null
        : OpenFlowCubit.problemOfMessage(failure, message.text);
    if (runner.isDetached) {
      if (problem != null) UnfinishedFiles.add(1);
      return _discard(file);
    }
    if (failure == CryptoCoreFailureType.storeLocked) return _lockDown();
    if (problem == OpenProblem.failed) {
      runner.blockers[file.id] = file;
      return _change({file.id}, (file) => file.moved(tryAgain: problem));
    }
    final outcome = problem == null
        ? MessageWasOpened(
            opened.text,
            chat: chat,
            historyRowId: opened.historyRowId,
          )
        : FileDidNotOpen(problem, chat: chat);
    _end(file.id, _pages == 0 ? _withoutKeptText(outcome) : outcome);
    // Used or refused, the file has nothing more to give.
    await _discard(file);
  }

  Future<void> _openWithPassword(
    _Runner runner,
    ListedFile file,
    String password,
  ) async {
    _isRunning(runner, file.id, 0);
    final item = (file.recognition! as RecognisedPasswordItem).item;
    final text = item.text;
    final outcome = text != null
        ? await _openPasswordText(text, password)
        : await _openPasswordFile(runner, file.id, item.filePath!, password);
    if (runner.isDetached) {
      // Nobody will look at it.
      if (outcome != null) await _wipePlainCopy(outcome);
      return _discard(file);
    }
    if (outcome == null) {
      return _change(
        {file.id},
        (file) => runner.isStopping
            ? file.moved(wasStopped: true)
            : file.moved(isPasswordWrong: true),
      );
    }
    _end(file.id, outcome);
    await _discard(file);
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

  /// Null when [password] does not fit, or it was stopped: the file can be
  /// tried again. An opened one is a hand-off copy that lives as long as its
  /// result.
  Future<FileOutcome?> _openPasswordFile(
    _Runner runner,
    String id,
    String filePath,
    String password,
  ) async {
    final name = UserFileNames.withoutFuzz(path.basename(filePath));
    final String outputPath;
    try {
      outputPath = await userFileStore.newHandoffPath(name);
    } on FileSystemException catch (error) {
      logger.w('QUEUE: no place for an opened file: ${error.osError}');
      return const FileDidNotOpen(OpenProblem.failed);
    }
    final res = await cryptoCoreService.decryptFileWithPassword(
      password: password,
      inputPath: filePath,
      outputPath: outputPath,
    );
    final last = switch (res) {
      CryptoCoreSuccess(:final data) => await _follow(runner, id, data),
      CryptoCoreFailure() => null,
    };
    final error = last?.errorMessage;
    if (last != null && error == null && last.isComplete) {
      return FileWasOpened(OpenedFile(name: name, plainPath: outputPath));
    }
    await userFileStore.wipe(outputPath);
    if (last == null) return const FileDidNotOpen(OpenProblem.failed);
    if (last.isCancelled || error == CryptoCoreFailureType.wrongPassword.name) {
      return null;
    }
    return FileDidNotOpen(
      error == CryptoCoreFailureType.newerVersion.name
          ? OpenProblem.newerApp
          : OpenProblem.damaged,
    );
  }

  // -------------------------------------------------------------------------
  // Pause, Cancel, one that waits
  // -------------------------------------------------------------------------

  /// Holds one run; the others go on.
  void pause(FileRun run) {
    final runner = _runners[run];
    if (runner == null || runner.isPaused) return;
    // Between two files, and before a message, nothing else can hold it.
    runner.gate = Completer<void>();
    runner.handler?.pause();
    if (runner.queuedId case final id?) runner.queue!.pauseFiles([id]);
    _show();
  }

  void resume(FileRun run) {
    final runner = _runners[run];
    if (runner == null || !runner.isPaused) return;
    _goOn(runner);
    _show();
  }

  void _goOn(_Runner runner) {
    final gate = runner.gate;
    runner.gate = null;
    gate?.complete();
    runner.handler?.resume();
    if (runner.queuedId case final id?) runner.queue!.resumeFiles([id]);
  }

  /// Stops the running file (a received one whose key is spent is kept, and
  /// opens from the history) and leaves the waiting ones as they are. What is
  /// done stays done.
  void cancel(FileRun run) {
    final runner = _runners[run];
    if (runner == null) return;
    final waiting = [
      for (final file in state.files)
        if (file.run == run && file.isGoing && file.id != runner.currentId)
          file,
    ];
    if (run.isLocking) {
      unawaited(_stopLocking(waiting));
    } else {
      _change(
        {for (final file in waiting) file.id},
        (file) => file.moved(wasStopped: true),
      );
    }
    runner.isStopping = true;
    runner.handler?.cancel();
    _leaveCoreQueue(runner);
    if (runner.isPaused) _goOn(runner);
    _show();
  }

  /// The running file is told to stop; one that is still behind somebody
  /// else's leaves the core queue, unspent.
  void _leaveCoreQueue(_Runner runner) {
    final id = runner.queuedId;
    if (id == null) return;
    final hasLeft = runner.queue!.cancelFiles([id]).contains(id);
    if (hasLeft) runner.ending?.complete(null);
  }

  /// Takes a file that is not running off the list; the person's own file
  /// stays where it is.
  Future<void> remove(String id) => _drop({id});

  /// The person has seen how these ended, or does not want them any more.
  Future<void> dismiss(Iterable<String> ids) => _drop(ids.toSet());

  /// Everything the page of [chatId] shows (all for Home) that does not go on.
  Future<void> dismissEnded(String? chatId) => _drop({
        for (final file in state.on(chatId))
          if (!file.isGoing) file.id,
      });

  Future<void> _drop(Set<String> ids) async {
    final dropped = [
      for (final file in state.files)
        if (ids.contains(file.id) && !file.isRunning && !_hasStarted(file))
          file,
    ];
    if (dropped.isEmpty) return;
    final gone = {for (final file in dropped) file.id};
    gone.forEach(_samples.remove);
    for (final runner in _runners.values) {
      runner.ids.removeAll(gone);
      gone.forEach(runner.blockers.remove);
    }
    _show(
      _withoutGoneBlockers([
        for (final file in state.files)
          if (!gone.contains(file.id)) file,
      ]),
    );
    for (final runner in _runners.values) {
      if (gone.contains(runner.currentId)) _leaveCoreQueue(runner);
      // Paused with nothing left, it would never end, and nobody could see it.
      final hasLeft =
          state.files.any((file) => file.run == runner.run && file.isGoing);
      if (runner.isPaused && !hasLeft) _goOn(runner);
    }
    for (final file in dropped) {
      if (file.outcome case final outcome?) {
        await _wipePlainCopy(outcome);
      } else {
        await _discard(file);
      }
    }
  }

  /// Its turn came, but the list has not heard yet that it runs.
  bool _hasStarted(ListedFile file) {
    final runner = _runners[file.run];
    if (!file.isGoing || runner == null || runner.currentId != file.id) {
      return false;
    }
    return runner.queue == null || _isInCore(runner);
  }

  /// The core queue has begun with the run's file, also when it is paused.
  static bool _isInCore(_Runner runner) =>
      runner.queue?.state.toBeProcessedFiles.any(
        (file) =>
            file.id == runner.queuedId &&
            file.status == FileProcessingStatus.inProgress,
      ) ??
      false;

  /// The person is removed: nothing of theirs goes on, and their results go.
  /// Answers once the running file has let go of their folder.
  Future<void> forgetChat(String chatId) async {
    final theirs = [
      for (final runner in _runners.values)
        if (runner.run.chat?.chatId == chatId) runner,
    ];
    for (final runner in theirs) {
      cancel(runner.run);
    }
    await Future.wait([for (final runner in theirs) runner.ended.future]);
    await _drop({
      for (final file in state.files)
        if (file.run?.chat?.chatId == chatId) file.id,
    });
  }

  // -------------------------------------------------------------------------
  // Pages
  // -------------------------------------------------------------------------

  /// A page shows the queue from now on; [stopWatching] when it closes.
  void watch() => _pages++;

  void stopWatching() {
    if (--_pages > 0 || isClosed) return;
    _show([
      for (final file in state.files)
        if (file.outcome case final MessageWasOpened outcome
            when outcome.isKeptInHistory)
          file.moved(outcome: outcome.withoutText())
        else
          file,
    ]);
  }

  static FileOutcome _withoutKeptText(FileOutcome outcome) =>
      outcome is MessageWasOpened && outcome.isKeptInHistory
          ? outcome.withoutText()
          : outcome;

  // -------------------------------------------------------------------------
  // The app locks
  // -------------------------------------------------------------------------

  void _appLocked() => _lockDown();

  /// Nothing more is started, and nothing is left to show: names, results,
  /// plain copies and passwords go. What was asked for and is not done is
  /// counted here, each once; [countedElsewhere] and what is still on its way
  /// is counted when it comes back.
  void _lockDown({int countedElsewhere = 0}) {
    final files = state.files;
    var onTheirWay = countedElsewhere;
    final started = <String>{};
    for (final runner in _runners.values) {
      runner
        ..isDetached = true
        ..isStopping = true
        ..password = null
        ..handler?.cancel();
      if (_isInCore(runner) || runner.isMessageOpening) {
        onTheirWay++;
        started.add(runner.currentId!);
      } else {
        _leaveCoreQueue(runner);
      }
      if (runner.isPaused) _goOn(runner);
    }
    _runners.clear();
    _samples.clear();
    final notDone =
        files.where((file) => file.outcome == null && !file.wasStopped).length;
    UnfinishedFiles.add(notDone - onTheirWay);
    if (!isClosed) emit(const FileQueueState());
    for (final file in files) {
      if (file.outcome case final outcome?) unawaited(_wipePlainCopy(outcome));
      // A locked file another app handed over may wait for the unlock.
      final path = file.file.filePath;
      if (started.contains(file.id) || userFileStore.isIncoming(path)) continue;
      unawaited(_discard(file));
    }
  }

  // -------------------------------------------------------------------------

  /// The rows of files locked just now, when they came before the word that
  /// the file is done; by the path of the locked file.
  final Map<String, int> _earlyRows = {};

  /// A file's history row, for the glow on the person's page: a locked file's
  /// always comes this way, an opened one's only when it could not be written
  /// at once.
  void _catchRow(NewMessageAdded added) {
    final row = added.message;
    if (row.type != MessageType.file) return;
    final sentPath =
        row.isSent ? userFileStore.resolve(row.encryptedMessage) : null;
    for (final file in state.files) {
      final outcome = switch (file.outcome) {
        FileWasLocked(:final item, :final chat)
            when item.lockedFilePath == sentPath =>
          FileWasLocked(item.withHistoryRow(row.id), chat: chat),
        FileWasOpened(:final opened, :final chat, historyRowId: null)
            when !row.isSent &&
                opened.keptRow?.encryptedMessage == row.encryptedMessage =>
          FileWasOpened(
            OpenedFile(name: opened.name, keptRow: row),
            chat: chat,
            historyRowId: row.id,
          ),
        _ => null,
      };
      if (outcome != null) return _end(file.id, outcome);
    }
    if (sentPath != null && isGoing(FileRunKind.locking, row.chatId)) {
      _earlyRows[sentPath] = row.id;
    }
  }

  void _isRunning(_Runner runner, String id, double progress) {
    if (runner.isDetached || isClosed) return;
    final isKnown = state.files.any((file) => file.id == id && file.isRunning);
    // A small file reports far more often than anybody can see.
    if (isKnown && (progress - runner.progress).abs() < 0.01) return;
    runner.progress = progress;
    if (isKnown) return _show();
    _change({id}, (file) => file.moved(turn: FileTurn.running));
  }

  void _end(String id, FileOutcome outcome) =>
      _change({id}, (file) => file.moved(outcome: outcome));

  void _change(Set<String> ids, ListedFile Function(ListedFile file) change) {
    if (ids.isEmpty) return;
    _show([
      for (final file in state.files)
        if (ids.contains(file.id)) change(file) else file,
    ]);
  }

  /// Emits [files] (the same list as before when only a run changed) with
  /// where every run stands.
  void _show([List<ListedFile>? files]) {
    if (isClosed) return;
    final shown = files ?? state.files;
    emit(
      FileQueueState(
        files: shown,
        runs: {
          for (final runner in _runners.values)
            runner.run: FileRunStatus(
              total: runner.ids.length,
              left: shown
                  .where(
                    (file) => file.isGoing && runner.ids.contains(file.id),
                  )
                  .length,
              progress: runner.progress,
              isPaused: runner.isPaused,
            ),
        },
      ),
    );
  }

  /// The older one a file waited for has left the list, is done with, or
  /// cannot be used any more (gone, a folder now, not readable).
  static List<ListedFile> _withoutGoneBlockers(List<ListedFile> files) {
    final canStillOpen = {
      for (final file in files)
        if (file.canOpen || file.isGoing) file.key,
    };
    return [
      for (final file in files)
        if (file.isHeldBack && !canStillOpen.contains(file.heldBackBy))
          file.moved()
        else
          file,
    ];
  }

  Future<void> _discard(ListedFile file) =>
      userFileStore.discardPickedCopy(file.file.filePath);

  Future<void> _wipePlainCopy(FileOutcome outcome) async {
    if (outcome case FileWasOpened(:final opened)) {
      if (opened.plainPath case final copy?) await userFileStore.wipe(copy);
    }
  }

  @override
  Future<void> close() async {
    await _rows.cancel();
    return super.close();
  }
}

/// What the queue holds on to for one run while it goes.
class _Runner {
  _Runner(this.run, {this.password});

  final FileRun run;

  /// The run's own password, gone with it.
  String? password;

  /// Every file given to it since it began.
  final Set<String> ids = {};
  final Completer<void> ended = Completer<void>();

  /// Files of this run that could not be opened yet, as they were.
  final Map<String, ListedFile> blockers = {};

  /// The file whose turn it is, and how far it is.
  String? currentId;
  double progress = 0;
  bool isStopping = false;

  /// The app locked: what still comes back is only counted.
  bool isDetached = false;

  /// A message is being opened: at a lock nobody knows yet how it ends.
  bool isMessageOpening = false;

  /// Set while it is paused.
  Completer<void>? gate;
  bool get isPaused => gate != null;

  /// The running file's place in a core queue, or its password job.
  FileProcessingCubit<FileProcessingOption>? queue;
  int? queuedId;
  Completer<FileProcessingData?>? ending;
  FileProcessingHandler? handler;
}
