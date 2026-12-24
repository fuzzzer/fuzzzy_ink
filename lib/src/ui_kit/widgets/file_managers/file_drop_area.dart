import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:fuzzzy_ink/lib.dart';
import 'package:fuzzzy_ui_kit/fuzzzy_ui_kit.dart';

/// Takes files dropped anywhere on [child] (a computer), and says so while
/// they are dragged over it. The system names no file before the drop, so the
/// hover text promises only what is true of any file ([line]).
///
/// A page that is covered takes nothing: the plugin tells every drop target
/// in the app, also the ones underneath.
class FileDropArea extends StatefulWidget {
  final Widget child;
  final void Function(List<String> filePaths) onDropped;

  /// A second line under "Drop files here".
  final String? line;

  const FileDropArea({
    super.key,
    required this.child,
    required this.onDropped,
    this.line,
  });

  @override
  State<FileDropArea> createState() => _FileDropAreaState();
}

class _FileDropAreaState extends State<FileDropArea> {
  bool _dragging = false;

  /// The plugin reports the drag as gone while this page is being covered,
  /// which is in the middle of a build.
  void _setDragging(bool isDragging) {
    if (!mounted || _dragging == isDragging) return;
    if (SchedulerBinding.instance.schedulerPhase ==
        SchedulerPhase.persistentCallbacks) {
      SchedulerBinding.instance
          .addPostFrameCallback((_) => _setDragging(isDragging));
      return;
    }
    setState(() => _dragging = isDragging);
  }

  void _drop(List<String> filePaths) {
    _setDragging(false);
    if (filePaths.isEmpty) {
      // Something was dropped, but not a file this app can reach.
      showInkToast(
        context,
        message: context.fuzzzyInkLocalizations.dropUnreadable,
        kind: FuzzzyToastKind.error,
        qaId: 'drop.unreadable',
      );
      return;
    }
    widget.onDropped(filePaths);
  }

  @override
  Widget build(BuildContext context) {
    final isOnTop = ModalRoute.isCurrentOf(context) ?? true;
    return DropTarget(
      enable: isOnTop,
      onDragEntered: (_) => _setDragging(true),
      onDragExited: (_) => _setDragging(false),
      onDragDone: (details) => _drop(
        [
          for (final file in details.files)
            if (file.path.isNotEmpty) file.path,
        ],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          widget.child,
          IgnorePointer(
            child: AnimatedSwitcher(
              duration: InkMotion.isReduced(context)
                  ? Duration.zero
                  : context.fuzzzyMotion.fast,
              child: _dragging
                  ? _DropState(line: widget.line)
                  : const SizedBox.expand(),
            ),
          ),
        ],
      ),
    );
  }
}

/// The page steps back behind its own ground colour; a dashed frame marks
/// where the files can go.
class _DropState extends StatelessWidget {
  const _DropState({required this.line});

  final String? line;

  @override
  Widget build(BuildContext context) {
    final colors = context.fuzzzyColors;
    final type = context.fuzzzyTextStyles;
    final space = context.fuzzzySpace;
    final line = this.line;

    return Semantics(
      identifier: 'drop.here',
      liveRegion: true,
      container: true,
      // Above the page's own Scaffold, so it brings the text's base style.
      child: Material(
        key: const Key('drop.here'),
        color: colors.ground.withValues(alpha: 0.94),
        child: Padding(
          padding: EdgeInsets.all(space.l),
          child: CustomPaint(
            painter: FuzzzyDashedRRectPainter(
              color: colors.inkMute,
              radius: context.fuzzzyRadius.l,
            ),
            child: Center(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(space.l),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.file_download_outlined,
                      size: context.fuzzzyIconSize.l * 2,
                      color: colors.ink,
                    ),
                    SizedBox(height: space.m),
                    Text(
                      context.fuzzzyInkLocalizations.dropFilesHere,
                      textAlign: TextAlign.center,
                      style: type.titleL.copyWith(color: colors.ink),
                    ),
                    if (line != null) ...[
                      SizedBox(height: space.xs),
                      Text(
                        line,
                        textAlign: TextAlign.center,
                        style: type.body.copyWith(color: colors.inkMute),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
