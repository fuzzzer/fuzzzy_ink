import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:fuzzzy_ui_kit/fuzzzy_ui_kit.dart';

/// One run that goes on: for whom, how many are left, Pause and Cancel for all
/// of them, then the running file and the waiting ones in their turn.
class RunGroup extends StatelessWidget {
  const RunGroup({
    super.key,
    required this.run,
    required this.files,
    required this.person,
    required this.onRemove,
  });

  final FileRun run;
  final List<ListedFile> files;

  /// Whose page this is; null for Home.
  final ChatGeneralData? person;
  final void Function(ListedFile file) onRemove;

  String get _qaId =>
      'run.${run.kind.name}.${run.chat?.chatName ?? 'password'}';

  String _title(FuzzzyInkLocalizations l) {
    final name = run.chat?.chatName;
    if (run.isLocking) {
      return name == null
          ? l.queueLockingWithPassword
          : l.queueLockingFor(name);
    }
    return name == null ? l.queueOpeningWithPassword : l.queueOpeningFrom(name);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.fuzzzyInkLocalizations;
    return FileListGroup(
      qaId: _qaId,
      title: _title(l),
      header: _controls(context),
      rows: [
        for (final file in files)
          if (file.isRunning) _running(l, file) else _waiting(l, file),
      ],
    );
  }

  Widget _controls(BuildContext context) {
    final l = context.fuzzzyInkLocalizations;
    final space = context.fuzzzySpace;
    final queue = context.read<FileQueueCubit>();
    return BlocSelector<FileQueueCubit, FileQueueState, (bool, bool)>(
      selector: (state) {
        final status = state.runs[run] ?? const FileRunStatus();
        return (status.isPaused, status.standsStill);
      },
      builder: (context, paused) {
        final (isPaused, standsStill) = paused;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              [
                if (standsStill) l.workingPaused,
                l.queueLeft(files.length),
              ].join(' · '),
              key: Key('$_qaId.left'),
              style: context.fuzzzyTextStyles.bodyS.copyWith(
                color: context.fuzzzyColors.inkMute,
              ),
            ),
            SizedBox(height: space.s),
            Row(
              children: [
                Expanded(
                  child: FuzzzyButton(
                    label: isPaused ? l.workingGoOn : l.workingPause,
                    icon: Icon(isPaused ? Icons.play_arrow : Icons.pause),
                    variant: FuzzzyButtonVariant.secondary,
                    qaId: '$_qaId.${isPaused ? 'resume' : 'pause'}',
                    onPressed: () =>
                        isPaused ? queue.resume(run) : queue.pause(run),
                  ),
                ),
                SizedBox(width: space.m),
                Expanded(
                  child: FuzzzyButton(
                    label: l.cancel,
                    variant: FuzzzyButtonVariant.secondary,
                    qaId: '$_qaId.cancel',
                    onPressed: () => queue.cancel(run),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _running(FuzzzyInkLocalizations l, ListedFile file) => FileListRow(
        qaId: file.file.name,
        name: listedName(l, file).name,
        isFileName: listedName(l, file).isFileName,
        mark: run.isLocking ? FileRowMark.locking : FileRowMark.opening,
        below: _RunningLine(run: run),
      );

  Widget _waiting(FuzzzyInkLocalizations l, ListedFile file) {
    final size = file.file.size;
    return FileListRow(
      qaId: file.file.name,
      name: listedName(l, file).name,
      isFileName: listedName(l, file).isFileName,
      mark: run.isLocking ? FileRowMark.plain : FileRowMark.locked,
      detail: [
        l.queueWaiting,
        if (size > 0) formatFileSize(size),
      ].join(' · '),
      trailing: [
        RemoveFileButton(
          qaId: file.file.name,
          name: listedName(l, file).name,
          onPressed: () => onRemove(file),
        ),
      ],
    );
  }
}

/// Which file of how many, and how far it is. It reads the queue itself, so
/// that the rest of the list stands still while a file runs.
class _RunningLine extends StatelessWidget {
  const _RunningLine({required this.run});

  final FileRun run;

  @override
  Widget build(BuildContext context) {
    final l = context.fuzzzyInkLocalizations;
    final space = context.fuzzzySpace;
    return BlocSelector<FileQueueCubit, FileQueueState, FileRunStatus>(
      selector: (state) => state.runs[run] ?? const FileRunStatus(),
      builder: (context, status) {
        final progress = status.progress.clamp(0, 1).toDouble();
        final percent = '${(progress * 100).round()}%';
        return Padding(
          padding: EdgeInsetsDirectional.only(top: space.xs, end: space.s),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                [
                  if (status.total > 1)
                    l.workingFileOf(
                      status.total - status.left + 1,
                      status.total,
                    ),
                  // One that is finished first does not stand still.
                  if (status.isPaused && !status.isFileGoingOn) l.workingPaused,
                  if (progress > 0)
                    percent
                  else if (!status.isPaused)
                    l.workingStarting,
                ].join(' · '),
                style: context.fuzzzyTextStyles.bodyS.copyWith(
                  color: context.fuzzzyColors.inkMute,
                ),
              ),
              SizedBox(height: space.xs),
              FuzzzyProgressBar(
                value: progress > 0
                    ? progress
                    : status.isPaused
                        ? 0
                        : null,
                qaId: 'run.${run.kind.name}',
              ),
            ],
          ),
        );
      },
    );
  }
}
