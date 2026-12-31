part of 'lock_flow_cubit.dart';

/// Who a Lock is for: one connected person, or anyone with a password.
class LockTarget {
  const LockTarget.person(ChatGeneralData this.chat);

  const LockTarget.password() : chat = null;

  final ChatGeneralData? chat;

  bool get isPassword => chat == null;
}

enum LockKind { message, file }

/// What, then Locking (one file), then Locked. Several files go on in the
/// app's queue, which has a screen of its own ([queued]).
enum LockPhase {
  what,
  working,
  locked,
  queued;

  bool get isWorking => this == working;
}

/// Why Lock did not go on; each has one short line on the screen.
enum LockFailure {
  writeSomethingFirst,
  chooseFileFirst,
  passwordNotGood,

  /// The text is over what one locked message can carry.
  textTooLong,

  /// A file was stopped: the core removed its partial output.
  stopped,

  /// The file is not there any more.
  missing,
  failed,
}

/// A file picked or dropped for locking.
class LockFileChoice {
  const LockFileChoice({
    required this.filePath,
    required this.size,
    String? key,
  }) : key = key ?? filePath;

  final String filePath;
  final int size;

  /// [IncomingFile.key].
  final String key;

  String get name => path.basename(filePath);
}

/// The locked result: the locked text (`Fuzz/…`) of a message, or the
/// locked `.fuzz` file the app keeps. [historyRowId] is the new row in the
/// person's history (none for a password lock).
class LockedItem {
  const LockedItem({
    this.lockedText,
    this.lockedFilePath,
    this.fileName,
    this.fileSize,
    this.historyRowId,
  });

  final String? lockedText;
  final String? lockedFilePath;
  final String? fileName;
  final int? fileSize;
  final int? historyRowId;

  bool get isFile => lockedFilePath != null;

  LockedItem withHistoryRow(int id) => LockedItem(
        lockedText: lockedText,
        lockedFilePath: lockedFilePath,
        fileName: fileName,
        fileSize: fileSize,
        historyRowId: id,
      );
}

class LockFlowState {
  const LockFlowState({
    this.phase = LockPhase.what,
    this.kind = LockKind.message,
    this.files = const [],
    this.alreadyLocked = const [],
    this.unusable = const [],
    this.repeatedCount = 0,
    this.isReading = false,
    this.isBusy = false,
    this.progress = 0,
    this.isPaused = false,
    this.isGoingOn = false,
    this.failure,
    this.item,
    this.addedMeanwhile = const [],
    this.isShared = false,
    this.sharedByCopy = false,
  });

  final LockPhase phase;
  final LockKind kind;

  /// The files to lock, in the order of their names.
  final List<LockFileChoice> files;

  /// Chosen here, but Fuzzzy Ink's own: they are for Open, unless the person
  /// locks them anyway.
  final List<IncomingFile> alreadyLocked;

  /// Folders and files that cannot be read, from the last choice or drop.
  final List<IncomingFile> unusable;

  /// How many of the last choice or drop were in the list already.
  final int repeatedCount;

  /// New files are still being recognised.
  final bool isReading;
  final bool isBusy;

  /// 0..1 while a file is locking.
  final double progress;
  final bool isPaused;

  /// Paused in vain: too many files stand still already, so this one is
  /// finished first ([FileQueueCubit.pause]).
  final bool isGoingOn;
  final LockFailure? failure;

  /// What was locked.
  final LockedItem? item;

  /// Dropped while one file was locking: the queue's screen takes them in
  /// ([LockPhase.queued]).
  final List<String> addedMeanwhile;

  bool get isBatch => files.length > 1;

  /// The system share reported it finished.
  final bool isShared;

  /// The last share was "Copy as text".
  final bool sharedByCopy;

  LockFlowState copyWith({
    LockPhase? phase,
    LockKind? kind,
    List<LockFileChoice>? files,
    List<IncomingFile>? alreadyLocked,
    List<IncomingFile>? unusable,
    int? repeatedCount,
    bool? isReading,
    bool? isBusy,
    double? progress,
    bool? isPaused,
    bool? isGoingOn,
    LockFailure? failure,
    bool clearFailure = false,
    LockedItem? item,
    List<String>? addedMeanwhile,
    bool? isShared,
    bool? sharedByCopy,
  }) {
    return LockFlowState(
      phase: phase ?? this.phase,
      kind: kind ?? this.kind,
      files: files ?? this.files,
      alreadyLocked: alreadyLocked ?? this.alreadyLocked,
      unusable: unusable ?? this.unusable,
      repeatedCount: repeatedCount ?? this.repeatedCount,
      isReading: isReading ?? this.isReading,
      isBusy: isBusy ?? this.isBusy,
      progress: progress ?? this.progress,
      isPaused: isPaused ?? this.isPaused,
      isGoingOn: isGoingOn ?? this.isGoingOn,
      failure: clearFailure ? null : failure ?? this.failure,
      item: item ?? this.item,
      addedMeanwhile: addedMeanwhile ?? this.addedMeanwhile,
      isShared: isShared ?? this.isShared,
      sharedByCopy: sharedByCopy ?? this.sharedByCopy,
    );
  }

  @override
  String toString() => 'LockFlowState($phase, $kind, files: ${files.length}, '
      'busy: $isBusy, progress: $progress, '
      'paused: $isPaused, failure: $failure, shared: $isShared)';
}
