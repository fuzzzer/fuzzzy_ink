part of 'lock_flow_cubit.dart';

/// Who a Lock is for: one connected person, or anyone with a password.
class LockTarget {
  const LockTarget.person(ChatGeneralData this.chat);

  const LockTarget.password() : chat = null;

  final ChatGeneralData? chat;

  bool get isPassword => chat == null;
}

enum LockKind { message, file }

/// What, then Locking (files only), then Locked.
enum LockPhase {
  what,
  working,
  locked;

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
  const LockFileChoice({required this.filePath, required this.size});

  final String filePath;
  final int size;

  String get name => path.basename(filePath);
}

/// How one of several files ended: its locked [item], or the [failure].
class LockFileResult {
  const LockFileResult(this.file, {this.item, this.failure});

  final LockFileChoice file;
  final LockedItem? item;
  final LockFailure? failure;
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
    this.failure,
    this.position = 1,
    this.item,
    this.results = const [],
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
  final LockFailure? failure;

  /// Which of [files] is locking, from 1.
  final int position;

  /// The one thing that was locked; null when there were several files.
  final LockedItem? item;

  /// How each of several files ended; empty for one file or a message.
  final List<LockFileResult> results;

  bool get isBatch => files.length > 1;

  /// The file [position] stands for.
  LockFileChoice? get currentFile =>
      files.isEmpty ? null : files[(position - 1).clamp(0, files.length - 1)];

  /// Everything that was locked.
  List<LockedItem> get lockedItems => [
        if (item != null) item!,
        for (final result in results)
          if (result.item != null) result.item!,
      ];

  /// Which of [files] were locked.
  Set<String> get lockedPaths => {
        if (item != null && files.isNotEmpty) files.first.filePath,
        for (final result in results)
          if (result.item != null) result.file.filePath,
      };

  /// The newest of the new history rows.
  int? get historyRowId => lockedItems.map((item) => item.historyRowId).fold(
        null,
        (newest, id) =>
            id != null && (newest == null || id > newest) ? id : newest,
      );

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
    LockFailure? failure,
    bool clearFailure = false,
    int? position,
    LockedItem? item,
    List<LockFileResult>? results,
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
      failure: clearFailure ? null : failure ?? this.failure,
      position: position ?? this.position,
      item: item ?? this.item,
      results: results ?? this.results,
      isShared: isShared ?? this.isShared,
      sharedByCopy: sharedByCopy ?? this.sharedByCopy,
    );
  }

  @override
  String toString() => 'LockFlowState($phase, $kind, files: ${files.length}, '
      'at: $position, busy: $isBusy, progress: $progress, '
      'paused: $isPaused, failure: $failure, shared: $isShared)';
}
