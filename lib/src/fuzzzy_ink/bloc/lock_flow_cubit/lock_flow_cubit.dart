import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:path/path.dart' as path;

part 'lock_flow_state.dart';

/// Lock → What → Locking → Locked (DESIGN.md sections 4.5–4.7), on the
/// existing logic underneath:
///
/// - a message for a person: the core locks it on the chat's session and the
///   row is sealed into their history ([MessageDataRepository.addMessage]),
///   exactly as the chat did;
/// - a file for a person: it joins the app's one file queue
///   ([FileProcessingCubit] for sending), which writes the `.fuzz` into the
///   person's sealed folder and the history row; this cubit follows it for
///   the progress, Pause and Cancel;
/// - with a password (Basics): text or a file locked under a password that
///   must reach "good"; the file lands in the sealed Basics folder. Nothing
///   goes into anyone's history.
///
/// Several files are locked one after another, in the order of their names;
/// one that fails does not stop the rest, and Cancel stops the running file
/// and this flow's waiting ones only. Something chosen here that Fuzzzy Ink
/// locked itself is set apart for Open.
///
/// The original file stays where it was; on a phone the picker's copy is
/// deleted once used, when the lock fails or is stopped, when it leaves the
/// list, and when the flow closes (security review 2026-10-26).
class LockFlowCubit extends Cubit<LockFlowState> {
  LockFlowCubit({
    required this.target,
    required this.cryptoCoreService,
    required this.messageDataRepository,
    required this.userFileStore,
    required this.passwordStrengthService,
    required this.chatFileQueue,
    required this.pendingWork,
    required this.recognition,
    this.ownsFiles = true,
  }) : super(
          // Files are on their way ([start]).
          ownsFiles
              ? const LockFlowState()
              : const LockFlowState(kind: LockKind.file, isReading: true),
        );

  final LockTarget target;
  final CryptoCoreService cryptoCoreService;
  final MessageDataRepository messageDataRepository;
  final UserFileStore userFileStore;
  final PasswordStrengthService passwordStrengthService;

  /// Locks messages so that none is lost before its history row exists.
  final PendingWorkRepository pendingWork;

  /// The app's file queue for sending to people (provided app-wide).
  final FileProcessingCubit<FileEncryptionOption> chatFileQueue;

  /// Tells an ordinary file from one that is locked already.
  final RecognitionRepository recognition;

  /// False when another screen gave files ([start]) and still lists them: the
  /// ones this flow did not use are left to it. Files added here are not.
  final bool ownsFiles;

  /// Files given to this flow and not used, dropped or handed on yet: a
  /// phone's picker copies among them go when the flow closes.
  final Set<String> _held = {};

  /// The ones among them that belong to the screen that gave them.
  final Set<String> _given = {};
  Future<void> _intake = Future<void>.value();

  /// This flow's entries in [chatFileQueue] that have not ended yet.
  final Map<int, LockFileChoice> _queued = {};

  /// How this run's files ended so far.
  final Map<LockFileChoice, LockFileResult> _ended = {};
  bool _isStopping = false;
  bool _isLeft = false;

  StreamSubscription<FileProcessingState>? _queueSubscription;
  StreamSubscription<NewMessageAdded>? _rowSubscription;
  FileProcessingHandler? _passwordFileHandler;

  void chooseKind(LockKind kind) {
    if (state.phase != LockPhase.what) return;
    emit(state.copyWith(kind: kind, clearFailure: true));
  }

  /// Picked files that take the place of the ones chosen before.
  Future<void> chooseFiles(List<String> filePaths) =>
      _take(filePaths, replaces: true);

  /// Picked or dropped files that join the ones chosen before.
  Future<void> addFiles(List<String> filePaths) => _take(filePaths);

  /// The files another screen gave this flow. For a person they are locked at
  /// once; a password has to be typed first.
  Future<void> start(List<String> filePaths) async {
    _given.addAll(filePaths);
    await addFiles(filePaths);
    // Recognised there already: whatever it was, it is to be locked.
    if (!isClosed && !target.isPassword) await lock();
  }

  /// Back was pressed. From here on nothing is started, also not by files
  /// that are still being read ([start]): the screen that gave them needs a
  /// moment to look at them again before this flow closes.
  ///
  /// False when it came too late, in the moment locking began: that is
  /// stopped like with Cancel, and what was locked by then is shown.
  bool leave() {
    if (state.phase == LockPhase.what) {
      _isLeft = true;
      return true;
    }
    cancel();
    return false;
  }

  Future<void> _take(List<String> filePaths, {bool replaces = false}) async {
    if (state.phase != LockPhase.what || state.isBusy || filePaths.isEmpty) {
      return;
    }
    _held.addAll(filePaths);
    return _intake = _intake.then((_) => _recognise(filePaths, replaces));
  }

  /// Nothing is locked or spent here: names and sizes are read, and the core
  /// is asked which files are locked already.
  Future<void> _recognise(List<String> filePaths, bool replaces) async {
    if (isClosed || _isLeft || state.phase != LockPhase.what) return;
    emit(
      state.copyWith(
        kind: LockKind.file,
        isReading: true,
        unusable: const [],
        repeatedCount: 0,
        clearFailure: true,
      ),
    );
    if (replaces) {
      for (final filePath in [
        for (final file in state.files) file.filePath,
        for (final file in state.alreadyLocked) file.filePath,
      ]) {
        if (!filePaths.contains(filePath)) await _discard(filePath);
      }
      if (isClosed) return;
      emit(state.copyWith(files: const [], alreadyLocked: const []));
    }
    final (files: taken, :repeated) = await recognition.recogniseFiles(
      filePaths,
      known: {
        for (final file in state.files) await recognition.keyOf(file.filePath),
        for (final file in state.alreadyLocked) file.key,
      },
    );
    // Left: it stays at "Reading" until the list is back.
    if (isClosed || _isLeft) return;
    emit(
      state.copyWith(
        isReading: false,
        files: _byName([
          ...state.files,
          for (final file in taken)
            if (file.isOrdinary) _choiceOf(file),
        ]),
        alreadyLocked: [
          ...state.alreadyLocked,
          for (final file in taken)
            if (file.recognition != null) file,
        ],
        unusable: [
          for (final file in taken)
            if (file.setback != null) file,
        ],
        repeatedCount: repeated.length,
      ),
    );
  }

  static LockFileChoice _choiceOf(IncomingFile file) =>
      LockFileChoice(filePath: file.filePath, size: file.size);

  static List<LockFileChoice> _byName(List<LockFileChoice> files) =>
      files..sort((a, b) => UserFileNames.compare(a.name, b.name));

  /// Takes one file off the list; the person's own file stays where it is.
  Future<void> removeFile(String filePath) async {
    if (state.phase != LockPhase.what || state.isBusy) return;
    emit(
      state.copyWith(
        files: [
          for (final file in state.files)
            if (file.filePath != filePath) file,
        ],
        alreadyLocked: [
          for (final file in state.alreadyLocked)
            if (file.filePath != filePath) file,
        ],
        clearFailure: true,
      ),
    );
    await _discard(filePath);
  }

  /// The locked files go on to Open, which looks after them from here.
  List<String> handOverAlreadyLocked() {
    final filePaths = [for (final file in state.alreadyLocked) file.filePath];
    _held.removeAll(filePaths);
    emit(state.copyWith(alreadyLocked: const []));
    return filePaths;
  }

  /// The person wants them locked once more, like any other file.
  void lockAnyway() {
    emit(
      state.copyWith(
        files: _byName([
          ...state.files,
          for (final file in state.alreadyLocked) _choiceOf(file),
        ]),
        alreadyLocked: const [],
      ),
    );
  }

  Future<void> _discard(String filePath) async {
    _held.remove(filePath);
    await userFileStore.discardPickedCopy(filePath);
  }

  /// The longest text one locked message carries: 1 MiB of UTF-8, the
  /// core's own limit (`MAX_TEXT_LEN`). Longer goes as a file.
  static const maxTextBytes = 1 << 20;

  /// Locks what was written or chosen. [password] is used only when the
  /// target is [LockTarget.password].
  Future<void> lock({String text = '', String password = ''}) async {
    if (_isLeft ||
        state.phase != LockPhase.what ||
        state.isBusy ||
        state.isReading) {
      return;
    }

    final isFile = state.kind == LockKind.file;
    final files = state.files;
    if (!isFile && text.trim().isEmpty) {
      return _fail(LockFailure.writeSomethingFirst);
    }
    if (isFile && files.isEmpty) return _fail(LockFailure.chooseFileFirst);
    // Said in its own words before anything is spent; the core refuses the
    // same text as an unsupported format (security analysis round 2,
    // 2026-12-22: a kept result must always fit the history).
    if (!isFile && utf8.encode(text).length > maxTextBytes) {
      return _fail(LockFailure.textTooLong);
    }
    if (target.isPassword &&
        !passwordStrengthService.isStrongEnough(password)) {
      return _fail(LockFailure.passwordNotGood);
    }

    emit(state.copyWith(isBusy: true, clearFailure: true));
    final chat = target.chat;
    if (chat == null) {
      if (isFile) return unawaited(_lockFilesWithPassword(files, password));
      return _lockTextWithPassword(text, password);
    }
    if (isFile) return _lockFilesFor(chat, files);
    return _lockTextFor(chat, text);
  }

  /// The core locks the text and, in the same write that spends the
  /// counter and the keys, keeps it sealed for this phone's history; the
  /// sent row is written from that seal and then acknowledged
  /// ([PendingWorkRepository]). The locked message is shown even when the
  /// row could not be written now: its keys are spent, so throwing it away
  /// would only leave the partner a gap; the next unlock writes the row.
  Future<void> _lockTextFor(ChatGeneralData chat, String text) async {
    final locked = await pendingWork.lockText(chatId: chat.chatId, text: text);
    final blob = locked.blob;
    if (locked.failure == CryptoCoreFailureType.unsupportedFormat) {
      return _fail(LockFailure.textTooLong);
    }
    if (locked.failure != null || blob == null) {
      return _fail(LockFailure.failed);
    }
    if (isClosed) return;
    emit(
      state.copyWith(
        phase: LockPhase.locked,
        isBusy: false,
        item: LockedItem(lockedText: blob, historyRowId: locked.historyRowId),
      ),
    );
  }

  Future<void> _lockTextWithPassword(String text, String password) async {
    final res = await cryptoCoreService.passwordSealText(
      password: password,
      text: text,
    );
    if (isClosed) return;
    if (res is CryptoCoreFailure<String>) return _fail(LockFailure.failed);
    emit(
      state.copyWith(
        phase: LockPhase.locked,
        isBusy: false,
        item: LockedItem(lockedText: (res as CryptoCoreSuccess<String>).data),
      ),
    );
  }

  void _startRun() {
    _ended.clear();
    _isStopping = false;
    emit(state.copyWith(phase: LockPhase.working, progress: 0, position: 1));
  }

  /// The files join the app's queue, which locks them one after another, and
  /// this cubit follows its own entries: the running one's progress, then how
  /// each ended. The history rows the queue's listener writes are caught for
  /// the glow.
  void _lockFilesFor(ChatGeneralData chat, List<LockFileChoice> files) {
    _startRun();

    _rowSubscription = messageDataRepository.newMessageUpdates.listen((added) {
      final row = added.message;
      if (row.chatId != chat.chatId || !row.isSent) return;
      if (row.type != MessageType.file) return;
      _catchRow(userFileStore.resolve(row.encryptedMessage), row.id);
    });

    _queueSubscription = chatFileQueue.stream.listen((queue) {
      if (isClosed || !state.phase.isWorking) return;
      for (final done in queue.processedFiles) {
        final file = _queued.remove(done.id);
        if (file == null) continue;
        // The queue has discarded a picker's copy itself.
        _held.remove(file.filePath);
        final storedPath = done.outputFilePath;
        final isLocked =
            done.status == FileProcessingStatus.completed && storedPath != null;
        _end(
          file,
          lockedFilePath: isLocked ? userFileStore.resolve(storedPath) : null,
          wasStopped: done.status == FileProcessingStatus.canceled,
        );
      }
      if (_queued.isEmpty) return _finishRun();
      final current = _queued[queue.currentProcessingFile?.id];
      if (current == null) return;
      emit(
        state.copyWith(
          progress: queue.progress,
          position: files.indexOf(current) + 1,
        ),
      );
    });

    final ids = chatFileQueue.addFilesToProcess(
      chatId: chat.chatId,
      chatName: chat.chatName,
      filePaths: [for (final file in files) file.filePath],
      isFollowed: files.length > 1,
    );
    for (var i = 0; i < ids.length; i++) {
      _queued[ids[i]] = files[i];
    }
  }

  /// The history row of a file locked here, whether it came before or after
  /// the file was reported.
  void _catchRow(String lockedFilePath, int rowId) {
    LockedItem withRow(LockedItem item) => item.lockedFilePath == lockedFilePath
        ? item.withHistoryRow(rowId)
        : item;
    LockFileResult resultWithRow(LockFileResult result) => LockFileResult(
          result.file,
          item: result.item == null ? null : withRow(result.item!),
          failure: result.failure,
        );
    _ended.updateAll((_, result) => resultWithRow(result));
    if (isClosed || state.phase != LockPhase.locked) return;
    final item = state.item;
    emit(
      state.copyWith(
        item: item == null ? null : withRow(item),
        results: state.results.map(resultWithRow).toList(),
      ),
    );
  }

  Future<void> _lockFilesWithPassword(
    List<LockFileChoice> files,
    String password,
  ) async {
    _startRun();
    for (final file in files) {
      if (isClosed) return;
      if (_isStopping) {
        _end(file, wasStopped: true);
        continue;
      }
      emit(state.copyWith(position: files.indexOf(file) + 1, progress: 0));
      final outcome = await _lockFileWithPassword(file, password);
      if (isClosed) return;
      if (outcome.lockedFilePath != null) await _discard(file.filePath);
      _end(
        file,
        lockedFilePath: outcome.lockedFilePath,
        wasStopped: outcome.wasStopped,
      );
    }
    if (!isClosed) _finishRun();
  }

  Future<({String? lockedFilePath, bool wasStopped})> _lockFileWithPassword(
    LockFileChoice file,
    String password,
  ) async {
    const failed = (lockedFilePath: null, wasStopped: false);
    const stopped = (lockedFilePath: null, wasStopped: true);
    final String outputPath;
    try {
      outputPath = await UserFileNames.uniqueOutputPath(
        path.join(
          await userFileStore.basicsFolder(),
          '${UserFileNames.cleanPickedFileName(file.name)}.$fuzzedFileIdentificator',
        ),
      );
    } on FileSystemException catch (error) {
      logger.w('LOCK: no place for a locked file: ${error.osError}');
      return failed;
    }
    final res = await cryptoCoreService.encryptFileWithPassword(
      password: password,
      inputPath: file.filePath,
      outputPath: outputPath,
    );
    if (res is CryptoCoreFailure<FileProcessingHandler>) return failed;
    final handler = (res as CryptoCoreSuccess<FileProcessingHandler>).data;
    _passwordFileHandler = handler;
    // Pressed while this file was still being prepared.
    if (state.isPaused) handler.pause();
    if (_isStopping || isClosed) handler.cancel();
    try {
      await for (final event in handler.progressStream) {
        if (event.isCancelled) return stopped;
        // A failure ends with isComplete set too: it must win.
        if (event.errorMessage != null) return failed;
        if (event.isComplete) {
          return (lockedFilePath: outputPath, wasStopped: false);
        }
        if (!isClosed) emit(state.copyWith(progress: event.progress));
      }
    } finally {
      _passwordFileHandler = null;
    }
    return failed;
  }

  void _end(
    LockFileChoice file, {
    String? lockedFilePath,
    bool wasStopped = false,
  }) {
    _ended[file] = LockFileResult(
      file,
      item: lockedFilePath == null
          ? null
          : LockedItem(
              lockedFilePath: lockedFilePath,
              fileName: file.name,
              fileSize: file.size,
            ),
      failure: lockedFilePath != null
          ? null
          : wasStopped
              ? LockFailure.stopped
              : _isMissing(file)
                  ? LockFailure.missing
                  : LockFailure.failed,
    );
  }

  /// A computer's own file that is gone. A picker's copy proves nothing: it
  /// is deleted after every try.
  bool _isMissing(LockFileChoice file) =>
      !userFileStore.isPickedCopy(file.filePath) &&
      !File(file.filePath).existsSync();

  /// One file ends as it always did: locked, or back at "What" with a line.
  /// Several end in a list of how each went, unless they were all stopped.
  void _finishRun() {
    unawaited(_queueSubscription?.cancel());
    final files = state.files;
    final results = [for (final file in files) _ended[file]!];
    final wasAllStopped =
        results.every((result) => result.failure == LockFailure.stopped);
    final only = results.length == 1 ? results.single : null;
    if (wasAllStopped || only?.failure != null) {
      unawaited(_droppedFiles(files, only?.failure ?? LockFailure.stopped));
      return;
    }
    for (final result in results) {
      if (result.failure != null) unawaited(_discard(result.file.filePath));
    }
    emit(
      state.copyWith(
        phase: LockPhase.locked,
        isBusy: false,
        isPaused: false,
        progress: 1,
        item: only?.item,
        results: only == null ? results : const [],
      ),
    );
  }

  void pause() {
    if (!state.phase.isWorking || state.isPaused) return;
    emit(state.copyWith(isPaused: true));
    _passwordFileHandler?.pause();
    chatFileQueue.pauseFiles(_queued.keys);
  }

  void resume() {
    if (!state.phase.isWorking || !state.isPaused) return;
    emit(state.copyWith(isPaused: false));
    _passwordFileHandler?.resume();
    chatFileQueue.resumeFiles(_queued.keys);
  }

  /// Stops the running file, whose partial output the core removes, and the
  /// ones of this flow still waiting. What is locked already stays locked.
  void cancel() {
    if (!state.phase.isWorking) return;
    _isStopping = true;
    _passwordFileHandler?.cancel();
    if (_queued.isEmpty) return;
    for (final id in chatFileQueue.cancelFiles(_queued.keys)) {
      final file = _queued.remove(id);
      if (file == null) continue;
      _held.remove(file.filePath);
      _end(file, wasStopped: true);
    }
    if (_queued.isEmpty) _finishRun();
  }

  /// After a share the system reported as finished: Share steps back to
  /// "Share again" and Done becomes the main button. [copied] when it went
  /// out as "Copy as text", so the line says so instead of "Sent to your
  /// share menu."
  void markShared({bool copied = false}) {
    if (state.phase != LockPhase.locked) return;
    emit(state.copyWith(isShared: true, sharedByCopy: copied));
  }

  /// Nothing was locked: the picker's plain copies go at once, and on a phone
  /// the person picks the files again; a computer's own files stay chosen.
  Future<void> _droppedFiles(
    List<LockFileChoice> files,
    LockFailure failure,
  ) async {
    for (final file in files) {
      await _discard(file.filePath);
    }
    if (isClosed) return;
    emit(
      LockFlowState(
        kind: state.kind,
        files: [
          for (final file in files)
            if (!userFileStore.isPickedCopy(file.filePath)) file,
        ],
        alreadyLocked: state.alreadyLocked,
        failure: failure,
      ),
    );
  }

  void _fail(LockFailure failure) {
    if (isClosed) return;
    emit(state.copyWith(isBusy: false, failure: failure));
  }

  @override
  Future<void> close() async {
    if (state.phase.isWorking && !_isStopping && _queued.isEmpty) {
      // A password run ends here; the queues count their own files.
      UnfinishedFiles.addAtLock(state.files.length - _ended.length);
    }
    await _queueSubscription?.cancel();
    await _rowSubscription?.cancel();
    _isStopping = true;
    _passwordFileHandler?.cancel();
    if (_queued.isNotEmpty) {
      // The queue finishes them and deletes their copies.
      chatFileQueue.unfollowFiles(_queued.keys);
      for (final file in _queued.values) {
        _held.remove(file.filePath);
      }
    }
    // Picked copies nothing will use any more: never locked, or their
    // password lock is stopped here.
    for (final filePath in _held.difference(_given)) {
      await _discard(filePath);
    }
    return super.close();
  }
}
