import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:fuzzzy_ui_kit/fuzzzy_ui_kit.dart';

/// An opened message (private): "From Nino", where it went ("Just now ·
/// kept in Nino's history", or not kept for a password text), the text
/// large and not selectable, the "No copy" tag with Why?, and Done. A
/// person's history shows the same screen with its own [whenLine]
/// ("Opened Today · 09:20").
class OpenedTextView extends StatelessWidget {
  const OpenedTextView({
    super.key,
    required this.state,
    required this.onDone,
    this.whenLine,
  });

  final OpenFlowState state;
  final VoidCallback onDone;

  /// Replaces the "where it went" line.
  final String? whenLine;

  @override
  Widget build(BuildContext context) {
    final localizations = context.fuzzzyInkLocalizations;
    final colors = context.fuzzzyColors;
    final type = context.fuzzzyTextStyles;
    final space = context.fuzzzySpace;
    final chat = state.chat;

    return FlowScaffold(
      qaId: 'opened.text',
      title: chat == null
          ? localizations.openedWithPassword
          : localizations.openedFromName(chat.chatName),
      onLeading: onDone,
      footer: FuzzzyButton(
        label: localizations.flowDone,
        size: FuzzzyButtonSize.l,
        qaId: 'opened.done',
        onPressed: onDone,
      ),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              whenLine ??
                  (chat == null
                      ? localizations.openedNotKept
                      : localizations.openedKeptInHistory(chat.chatName)),
              style: type.bodyS.copyWith(color: colors.inkMute),
            ),
            SizedBox(height: space.m),
            Container(
              padding: EdgeInsets.all(space.m),
              decoration: BoxDecoration(
                color: colors.surface,
                border: Border.all(color: colors.line),
                borderRadius: BorderRadius.circular(context.fuzzzyRadius.m),
              ),
              // Plain Text: never selectable, so nothing can be copied out.
              child: Text(
                state.openedText ?? '',
                key: const Key('opened.text.body'),
                style: type.titleS.copyWith(color: colors.ink),
              ),
            ),
            SizedBox(height: space.s),
            Row(
              children: [
                KeyTag(
                  label: localizations.tagNoCopy,
                  icon: Icons.content_copy_outlined,
                  qaId: 'opened.nocopy',
                ),
                const Spacer(),
                const WhyLink(
                  topic: InkInfoTopic.noCopying,
                  qaId: 'opened.why.copy',
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

/// An opened file (private): "From Nino", the file card, Open (the viewer
/// inside the app, for pictures and text only) and Save (the system's save
/// dialog; "Handed over" once the system says it saved), and the tip that
/// Fuzzzy Ink keeps only the locked copy. Every plain copy made here is
/// wiped right after use, and again when Open closes. A person's history
/// shows the same screen for a kept file, with its own [whenLine] and the
/// [fileSize].
class OpenedFileView extends StatelessWidget {
  const OpenedFileView({
    super.key,
    required this.state,
    required this.onDone,
    this.whenLine,
    this.fileSize,
  });

  final OpenFlowState state;
  final VoidCallback onDone;

  /// Replaces the "where it went" line.
  final String? whenLine;

  /// "3.1 MB" on the file card, when known.
  final String? fileSize;

  @override
  Widget build(BuildContext context) {
    final localizations = context.fuzzzyInkLocalizations;
    final colors = context.fuzzzyColors;
    final type = context.fuzzzyTextStyles;
    final space = context.fuzzzySpace;
    final chat = state.chat;
    final file = state.openedFile!;
    final canShow = OpenedFileActions.canShow(file);

    return FlowScaffold(
      qaId: 'opened.file',
      title: chat == null
          ? localizations.openedWithPassword
          : localizations.openedFromName(chat.chatName),
      onLeading: onDone,
      footer: FuzzzyButton(
        label: localizations.flowDone,
        variant: FuzzzyButtonVariant.ghost,
        size: FuzzzyButtonSize.l,
        qaId: 'opened.done',
        onPressed: onDone,
      ),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              whenLine ??
                  (chat == null
                      ? localizations.openedNotKept
                      : localizations.openedKeptInHistory(chat.chatName)),
              style: type.bodyS.copyWith(color: colors.inkMute),
            ),
            SizedBox(height: space.m),
            FileCard(
              name: UserFileNames.forDisplay(file.name),
              size: fileSize,
              qaId: 'opened.file.card',
            ),
            SizedBox(height: space.m),
            if (!canShow) ...[
              Text(
                localizations.fileNoPreview,
                key: const Key('opened.file.noPreview'),
                style: type.bodyS.copyWith(color: colors.inkMute),
              ),
              SizedBox(height: space.m),
            ],
            Row(
              children: [
                if (canShow) ...[
                  Expanded(
                    child: FuzzzyButton(
                      label: localizations.open,
                      icon: const Icon(Icons.visibility_outlined),
                      size: FuzzzyButtonSize.l,
                      qaId: 'opened.file.open',
                      onPressed: () => OpenedFileActions.open(context, file),
                    ),
                  ),
                  SizedBox(width: space.m),
                ],
                Expanded(
                  child: InPlaceConfirmButton(
                    label: localizations.saveFile,
                    confirmedLabel: localizations.confirmHandedOver,
                    icon: const Icon(Icons.save_alt),
                    variant: canShow
                        ? FuzzzyButtonVariant.secondary
                        : FuzzzyButtonVariant.primary,
                    size: FuzzzyButtonSize.l,
                    hold: InkMotionTiming.handedOverHold,
                    qaId: 'opened.file.save',
                    onPressed: () => OpenedFileActions.save(context, file),
                  ),
                ),
              ],
            ),
            SizedBox(height: space.m),
            TipLine(
              icon: Icons.lock_outline,
              text: localizations.openedSaveTip,
              trailing: const WhyLink(
                topic: InkInfoTopic.files,
                qaId: 'opened.why.files',
              ),
              qaId: 'opened.tip.files',
            ),
          ],
        ),
      ],
    );
  }
}

/// Open and Save of an opened file, wherever it is listed. Every plain copy
/// made here is wiped right after use.
abstract final class OpenedFileActions {
  /// A plain copy to use now, and whether this view must wipe it after.
  static Future<(String, bool)?> _plainCopy(
    BuildContext context,
    OpenedFile file,
  ) async {
    final plain = file.plainPath;
    if (plain != null) return (plain, false);
    final copy = await unfuzzChatFile(context, file.keptRow!);
    return copy == null ? null : (copy, true);
  }

  /// Shows it inside the app (pictures and text only, [canShow]).
  static Future<void> open(BuildContext context, OpenedFile file) async {
    final files = context.read<ChatFileCubit>();
    final copy = await _plainCopy(context, file);
    if (copy == null || !context.mounted) return;
    final (path, isOwnCopy) = copy;
    await PlainFileViewerPage.show(
      context,
      fileName: file.name,
      filePath: path,
      onSave: (viewerContext) => _saveCopy(viewerContext, path, file.name),
      onClosed: isOwnCopy ? () => files.wipe(path) : null,
    );
  }

  /// Gives a normal copy to the system's save dialog; true once saved.
  static Future<bool> save(BuildContext context, OpenedFile file) async {
    final files = context.read<ChatFileCubit>();
    final copy = await _plainCopy(context, file);
    if (copy == null || !context.mounted) return false;
    final (path, isOwnCopy) = copy;
    final saved = await _saveCopy(context, path, file.name);
    if (isOwnCopy) await files.wipe(path);
    return saved;
  }

  static Future<bool> _saveCopy(
    BuildContext context,
    String path,
    String name,
  ) async {
    try {
      return await DeviceFileInteractor.saveFile(
        path,
        fileName: name,
        store: sl.get<UserFileStore>(),
        dialogTitle: context.fuzzzyInkLocalizations.saveFile,
        context: context,
      );
    } catch (error) {
      logger.w('OPEN: could not save: $error');
      if (context.mounted) {
        FuzzzyToast.show(
          context,
          message: context.fuzzzyInkLocalizations.couldNotSaveFile,
        );
      }
      return false;
    }
  }

  static bool canShow(OpenedFile file) =>
      PlainFileKind.of(file.name) != PlainFileKind.none;
}
