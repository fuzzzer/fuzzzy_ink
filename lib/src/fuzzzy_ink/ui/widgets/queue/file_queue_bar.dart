import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:fuzzzy_ui_kit/fuzzzy_ui_kit.dart';
import 'package:go_router/go_router.dart';

/// What the app's queue does with the files of one page: one slim line for
/// locking and one for opening, each with how many are left and how far it is,
/// while the page stays usable. Once everything is done it says how it ended,
/// until the person looks or clears it. A tap opens the list ([FilesPage]);
/// without files there is no bar.
///
/// It never names a file.
class FileQueueBar extends StatelessWidget {
  const FileQueueBar({
    super.key,
    this.person,
    this.margin = EdgeInsets.zero,
  });

  /// Whose page this is; null for Home, which stands for everybody.
  final ChatGeneralData? person;

  /// Around the bar, only while there is one.
  final EdgeInsetsGeometry margin;

  @override
  Widget build(BuildContext context) {
    return BlocSelector<FileQueueCubit, FileQueueState, _BarContent>(
      selector: (state) => _BarContent.of(state, person?.chatId),
      builder: (context, content) => AnimatedSize(
        duration: InkMotion.isReduced(context)
            ? Duration.zero
            : context.fuzzzyMotion.standard,
        alignment: Alignment.topCenter,
        child: content.isEmpty
            ? const SizedBox(width: double.infinity)
            : Padding(padding: margin, child: _bar(context, content)),
      ),
    );
  }

  void _open(BuildContext context) => unawaited(
        context.push(
          AppRouter.files,
          extra: FilesPagePayload(
            filePaths: const [],
            person: person,
            returnsToPerson: person != null,
          ),
        ),
      );

  Widget _bar(BuildContext context, _BarContent content) {
    final l = context.fuzzzyInkLocalizations;
    final colors = context.fuzzzyColors;
    final space = context.fuzzzySpace;
    final radius = BorderRadius.circular(context.fuzzzyRadius.l);
    final words = content.isGoing
        ? [
            for (final line in content.lines)
              '${line.title(l)}, ${line.left(l)}',
          ].join('. ')
        : content.ended(l);

    return Row(
      children: [
        Expanded(
          child: Semantics(
            identifier: 'queue.bar',
            container: true,
            button: true,
            // The end is worth hearing; every file on the way is not.
            liveRegion: !content.isGoing,
            label: words,
            excludeSemantics: true,
            onTap: () => _open(context),
            child: FuzzzyTappable(
              key: const Key('queue.bar'),
              onTap: () => _open(context),
              focusRadius: context.fuzzzyRadius.l,
              builder: (context, active) => Container(
                constraints:
                    const BoxConstraints(minHeight: kFuzzzyMinTouchTarget),
                padding: EdgeInsetsDirectional.fromSTEB(
                  space.m,
                  space.s,
                  space.s,
                  space.s,
                ),
                decoration: BoxDecoration(
                  color: active ? colors.raised : colors.surface,
                  border: Border.all(color: colors.line),
                  borderRadius: radius,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: content.isGoing
                          ? Column(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                for (final (index, line)
                                    in content.lines.indexed) ...[
                                  if (index > 0) SizedBox(height: space.s),
                                  _BarLineView(line: line),
                                ],
                              ],
                            )
                          : _Ended(content: content),
                    ),
                    SizedBox(width: space.s),
                    Icon(
                      Icons.chevron_right,
                      size: context.fuzzzyIconSize.m,
                      color: colors.inkMute,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        if (!content.isGoing) ...[
          SizedBox(width: space.s),
          FuzzzyIconButton(
            qaId: 'queue.dismiss',
            icon: const Icon(Icons.close),
            semanticLabel: l.queueDismiss,
            onPressed: () =>
                context.read<FileQueueCubit>().dismissEnded(person?.chatId),
          ),
        ],
      ],
    );
  }
}

/// "Opening … 7 left" over its thin progress.
class _BarLineView extends StatelessWidget {
  const _BarLineView({required this.line});

  final _BarLine line;

  @override
  Widget build(BuildContext context) {
    final l = context.fuzzzyInkLocalizations;
    final type = context.fuzzzyTextStyles;
    final colors = context.fuzzzyColors;
    final space = context.fuzzzySpace;
    final isLocking = line.kind == FileRunKind.locking;
    return Column(
      key: Key('queue.bar.${line.kind.name}'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(
              isLocking ? Icons.lock_outline : CupertinoIcons.lock_open,
              size: context.fuzzzyIconSize.m,
              color: colors.ink,
            ),
            SizedBox(width: space.s),
            Expanded(
              // Large words go under each other instead of being cut.
              child: Wrap(
                alignment: WrapAlignment.spaceBetween,
                spacing: space.s,
                children: [
                  Text(
                    line.title(l),
                    style: type.bodyS.copyWith(
                      color: colors.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Text(
                    line.left(l),
                    style: type.bodyS.copyWith(color: colors.inkMute),
                  ),
                ],
              ),
            ),
          ],
        ),
        SizedBox(height: space.xs),
        FuzzzyProgressBar(
          value: line.progress,
          qaId: 'queue.${line.kind.name}',
        ),
      ],
    );
  }
}

class _Ended extends StatelessWidget {
  const _Ended({required this.content});

  final _BarContent content;

  @override
  Widget build(BuildContext context) {
    final colors = context.fuzzzyColors;
    final isAllDone = content.notDone == 0;
    return Row(
      key: const Key('queue.bar.ended'),
      children: [
        Icon(
          isAllDone ? Icons.check : Icons.priority_high,
          size: context.fuzzzyIconSize.m,
          color: isAllDone ? colors.ink : colors.warning,
        ),
        SizedBox(width: context.fuzzzySpace.s),
        Expanded(
          child: Text(
            content.ended(context.fuzzzyInkLocalizations),
            style: context.fuzzzyTextStyles.bodyS.copyWith(
              color: colors.ink,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

/// All runs of one kind on a page, as one line.
@immutable
class _BarLine {
  const _BarLine({
    required this.kind,
    required this.count,
    required this.progress,
    required this.isPaused,
  });

  final FileRunKind kind;
  final int count;

  /// 0..1 of everything these runs were given.
  final double progress;

  /// All of them are paused.
  final bool isPaused;

  String title(FuzzzyInkLocalizations l) =>
      kind == FileRunKind.locking ? l.workingLocking : l.workingOpening;

  String left(FuzzzyInkLocalizations l) =>
      [if (isPaused) l.workingPaused, l.queueLeft(count)].join(' · ');

  @override
  bool operator ==(Object other) =>
      other is _BarLine &&
      other.kind == kind &&
      other.count == count &&
      other.progress == progress &&
      other.isPaused == isPaused;

  @override
  int get hashCode => Object.hash(kind, count, progress, isPaused);
}

@immutable
class _BarContent {
  const _BarContent({
    required this.locking,
    required this.opening,
    required this.locked,
    required this.opened,
    required this.notDone,
  });

  factory _BarContent.of(FileQueueState state, String? chatId) {
    final files = state.on(chatId);
    final runs = {
      for (final file in files)
        if (file.isGoing) file.run!,
    };
    _BarLine? lineOf(FileRunKind kind) {
      final statuses = [
        for (final run in runs)
          if (run.kind == kind) state.runs[run]!,
      ];
      if (statuses.isEmpty) return null;
      final total = statuses.fold(0, (sum, status) => sum + status.total);
      return _BarLine(
        kind: kind,
        count: statuses.fold(0, (sum, status) => sum + status.left),
        progress: statuses.fold<double>(
              0,
              (sum, status) => sum + status.overall * status.total,
            ) /
            total,
        isPaused: statuses.every((status) => status.isPaused),
      );
    }

    int count(bool Function(ListedFile file) test) => files.where(test).length;
    return _BarContent(
      locking: lineOf(FileRunKind.locking),
      opening: lineOf(FileRunKind.opening),
      locked: count((file) => file.outcome is FileWasLocked),
      opened: count((file) => file.isOpened),
      notDone: count(
        (file) =>
            !file.isGoing && !file.isOpened && file.outcome is! FileWasLocked,
      ),
    );
  }

  final _BarLine? locking;
  final _BarLine? opening;
  final int locked;
  final int opened;

  /// It failed, or can be tried again.
  final int notDone;

  List<_BarLine> get lines => [
        if (opening case final line?) line,
        if (locking case final line?) line,
      ];

  bool get isGoing => locking != null || opening != null;

  bool get isEmpty => !isGoing && locked + opened + notDone == 0;

  String ended(FuzzzyInkLocalizations l) => [
        if (opened > 0) l.queueOpened(opened),
        if (locked > 0) l.queueLocked(locked),
        if (notDone > 0) l.queueNotDone(notDone),
      ].join(' · ');

  @override
  bool operator ==(Object other) =>
      other is _BarContent &&
      other.locking == locking &&
      other.opening == opening &&
      other.locked == locked &&
      other.opened == opened &&
      other.notDone == notDone;

  @override
  int get hashCode => Object.hash(locking, opening, locked, opened, notDone);
}
