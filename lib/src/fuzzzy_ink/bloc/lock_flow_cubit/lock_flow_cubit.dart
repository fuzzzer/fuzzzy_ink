import 'dart:async';
import 'dart:convert';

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
/// - files, for a person or with a password (Basics): the app's queue
///   ([FileQueueCubit]) locks them, in the order of their names, and goes on
///   when this page closes. One file is followed here to its own result
///   screen; several, or one that joins others for the same person, are left
///   to the queue's screen ([LockPhase.queued]);
/// - text with a password: locked under a password that must reach "good".
///   Nothing goes into anyone's history.
///
/// Something chosen here that Fuzzzy Ink locked itself is set apart for Open.
///
/// The original file stays where it was; on a phone the picker's copy is
/// deleted once used, when the lock fails or is stopped, when it leaves the
/// list, and when the flow closes without giving it to the queue (security
/// review 2026-10-26).
class LockFlowCubit extends Cubit<LockFlowState> {
  LockFlowCubit({
    required this.target,
    required this.cryptoCoreService,
    required this.userFileStore,
    required this.passwordStrengthService,
    required this.queue,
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
  final UserFileStore userFileStore;
  final PasswordStrengthService passwordStrengthService;

  /// Locks messages so that none is lost before its history row exists.
  final PendingWorkRepository pendingWork;

  /// Locks the files (provided app-wide).
  final FileQueueCubit queue;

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

  /// The one file followed here, by its [ListedFile.id].
  String? _followedId;
  FileRun? _run;
  StreamSubscription<FileQueueState>? _queueStates;

  void chooseKind(LockKind kind) {
    if (state.phase != LockPhase.what) return;
    emit(state.copyWith(kind: kind, clearFailure: true));
  }

  /// Picked files that take the place of the ones chosen before.
  Future<void> chooseFiles(List<String> filePaths) =>
      _take(filePaths, replaces: true);

  /// Picked or dropped files that join the ones chosen before.
  Future<void> addFiles(List<String> filePaths) => _take(filePaths);

  /// The files another screen gave this flow: they are recognised and listed,
  /// and a password has to be typed first.
  Future<void> start(List<String> filePaths) {
    _given.addAll(filePaths);
    return addFiles(filePaths);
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
    if (isClosed || state.phase != LockPhase.what) return;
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
    if (isClosed) return;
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
      LockFileChoice(filePath: file.filePath, size: file.size, key: file.key);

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
    if (state.phase != LockPhase.what || state.isBusy || state.isReading) {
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

    if (isFile) return _lockFiles(files, password);
    emit(state.copyWith(isBusy: true, clearFailure: true));
    final chat = target.chat;
    return chat == null
        ? _lockTextWithPassword(text, password)
        : _lockTextFor(chat, text);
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

  /// From here the files are the queue's, and so are their copies.
  void _lockFiles(List<LockFileChoice> files, String password) {
    final chat = target.chat;
    final joins =
        chat != null && queue.isGoing(FileRunKind.locking, chat.chatId);
    final listed = [
      for (final file in files)
        ListedFile(
          IncomingFile(filePath: file.filePath, key: file.key, size: file.size),
        ),
    ];
    final given = chat == null
        ? queue.lockWithPassword(listed, password)
        : queue.lock(chat, listed, placedOn: chat.chatId);
    _held.removeAll([for (final file in files) file.filePath]);
    if (joins || files.length > 1 || !ownsFiles) {
      return emit(state.copyWith(phase: LockPhase.queued, clearFailure: true));
    }

    final id = _followedId = given.ids.single;
    _run = queue.state.files.firstWhere((file) => file.id == id).run;
    emit(
      state.copyWith(
        phase: LockPhase.working,
        progress: 0,
        isPaused: false,
        clearFailure: true,
      ),
    );
    _queueStates = queue.stream.listen(_follow);
  }

  /// The one file: its progress, then its result, and the history row that
  /// comes with it.
  void _follow(FileQueueState queued) {
    if (isClosed) return;
    final file =
        queued.files.firstWhereOrNull((file) => file.id == _followedId);
    if (file == null) return;
    if (file.isGoing) {
      final status = queued.runs[_run]!;
      if (status.progress == state.progress &&
          status.standsStill == state.isPaused &&
          status.isFileGoingOn == state.isGoingOn) {
        return;
      }
      return emit(
        state.copyWith(
          progress: status.progress,
          isPaused: status.standsStill,
          isGoingOn: status.isFileGoingOn,
        ),
      );
    }
    switch (file.outcome) {
      case FileWasLocked(:final item):
        if (identical(item, state.item)) return;
        emit(
          state.copyWith(
            phase: LockPhase.locked,
            isPaused: false,
            progress: 1,
            item: item,
          ),
        );
      case FileWasNotLocked(:final failure):
        _backToWhat(failure);
      case _:
        _backToWhat(LockFailure.stopped);
    }
  }

  /// Nothing was locked: a picker's plain copy is gone, and on a phone the
  /// person picks the file again; a computer's own file stays chosen.
  void _backToWhat(LockFailure failure) {
    _dismissFollowed();
    emit(
      LockFlowState(
        kind: state.kind,
        files: [
          for (final file in state.files)
            if (!userFileStore.isPickedCopy(file.filePath)) file,
        ],
        alreadyLocked: state.alreadyLocked,
        failure: failure,
      ),
    );
  }

  /// This page showed how it ended, so the queue need not.
  void _dismissFollowed() {
    final id = _followedId;
    _followedId = null;
    unawaited(_queueStates?.cancel());
    if (id != null) unawaited(queue.dismiss([id]));
  }

  void pause() => _tell(queue.pause);

  void resume() => _tell(queue.resume);

  /// Stops the running file, whose partial output the core removes.
  void cancel() => _tell(queue.cancel);

  void _tell(void Function(FileRun run) order) {
    final run = _run;
    if (run == null || !state.phase.isWorking) return;
    order(run);
    _follow(queue.state);
  }

  /// The person leaves while the file is locking: the queue goes on with it and
  /// shows how it ends, also when that is before this page is gone.
  void leaveToQueue() {
    if (!state.phase.isWorking) return;
    _followedId = null;
    unawaited(_queueStates?.cancel());
  }

  /// More files came while the one was locking: the queue's screen shows them
  /// all.
  void addMeanwhile(List<String> filePaths) {
    if (!state.phase.isWorking || filePaths.isEmpty) return;
    leaveToQueue();
    emit(
      state.copyWith(phase: LockPhase.queued, addedMeanwhile: filePaths),
    );
  }

  /// After a share the system reported as finished: Share steps back to
  /// "Share again" and Done becomes the main button. [copied] when it went
  /// out as "Copy as text", so the line says so instead of "Sent to your
  /// share menu."
  void markShared({bool copied = false}) {
    if (state.phase != LockPhase.locked) return;
    emit(state.copyWith(isShared: true, sharedByCopy: copied));
  }

  void _fail(LockFailure failure) {
    if (isClosed) return;
    emit(state.copyWith(isBusy: false, failure: failure));
  }

  @override
  Future<void> close() async {
    leaveToQueue();
    _dismissFollowed();
    // Picked copies nothing will use any more.
    for (final filePath in _held.difference(_given)) {
      await _discard(filePath);
    }
    return super.close();
  }
}
