import 'package:flutter/foundation.dart';
import 'package:fuzzzy_ink/src/src.dart';

enum FileRunKind { locking, opening }

/// One line of files that are locked or opened one after another: everything
/// of one kind for one person, or one batch with its own password. Pause and
/// Cancel work on a whole run.
@immutable
class FileRun {
  const FileRun.person(this.kind, ChatGeneralData this.chat) : batch = null;

  /// Files with another password, or added later, are another [batch].
  const FileRun.password(this.kind, int this.batch) : chat = null;

  final FileRunKind kind;
  final ChatGeneralData? chat;
  final int? batch;

  bool get isLocking => kind == FileRunKind.locking;

  @override
  bool operator ==(Object other) =>
      other is FileRun &&
      other.kind == kind &&
      other.chat?.chatId == chat?.chatId &&
      other.batch == batch;

  @override
  int get hashCode => Object.hash(kind, chat?.chatId, batch);

  @override
  String toString() => 'FileRun(${kind.name}, batch: $batch)';
}

/// How far a run is. It counts what was given to it since it began.
@immutable
class FileRunStatus {
  const FileRunStatus({
    this.total = 0,
    this.left = 0,
    this.progress = 0,
    this.isPaused = false,
    this.isFileGoingOn = false,
  });

  final int total;

  /// Waiting files and the running one.
  final int left;

  /// 0..1 of the running file.
  final double progress;
  final bool isPaused;

  /// Paused, but the file that runs is finished first ([FileQueueCubit.pause]).
  final bool isFileGoingOn;

  /// Nothing of it moves. A run whose last file is finished first is called
  /// paused, but there is nothing left that waits.
  bool get standsStill => isPaused && !(isFileGoingOn && left <= 1);

  /// 0..1 of the whole run, one file counting as much as another.
  double get overall =>
      total == 0 ? 0 : ((total - left + progress) / total).clamp(0, 1);

  @override
  bool operator ==(Object other) =>
      other is FileRunStatus &&
      other.total == total &&
      other.left == left &&
      other.progress == progress &&
      other.isPaused == isPaused &&
      other.isFileGoingOn == isFileGoingOn;

  @override
  int get hashCode =>
      Object.hash(total, left, progress, isPaused, isFileGoingOn);
}
