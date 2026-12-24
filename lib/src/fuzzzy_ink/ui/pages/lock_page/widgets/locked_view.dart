import 'package:flutter/material.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:fuzzzy_ui_kit/fuzzzy_ui_kit.dart';
import 'package:path/path.dart' as path;

/// The locked file to the system's save dialog; it stays locked, and the
/// app keeps its own copy.
Future<bool> _saveLockedFile(BuildContext context, LockedItem item) async {
  try {
    return await DeviceFileInteractor.saveFile(
      item.lockedFilePath!,
      fileName: '${item.fileName ?? 'file'}.$fuzzedFileIdentificator',
      store: sl.get<UserFileStore>(),
      dialogTitle: context.fuzzzyInkLocalizations.saveFile,
      context: context,
    );
  } catch (error) {
    logger.w('LOCK: could not save the locked file: $error');
    if (context.mounted) {
      FuzzzyToast.show(
        context,
        message: context.fuzzzyInkLocalizations.couldNotSaveFile,
      );
    }
    return false;
  }
}

/// "Locked for Nino" (DESIGN.md sections 4.5–4.7): the lock snaps shut (or
/// Fuzzz squares up, "determined"), "Now send it.", the locked text or the
/// `.fuzz` card, then Share — which steps back to "Share again" once the
/// system says it was shared, when Done becomes the main button — and
/// "Copy locked text" ("Copied" in place) or "Save locked file". Not private:
/// only locked things are on it.
class LockedView extends StatelessWidget {
  const LockedView({
    super.key,
    required this.chat,
    required this.state,
    required this.onShared,
    required this.onDone,
  });

  final ChatGeneralData? chat;
  final LockFlowState state;

  /// The system share finished; `copied` when it was "Copy as text".
  final void Function({bool copied}) onShared;
  final VoidCallback onDone;

  SealedShareContent _shareContent(LockedItem item) {
    final filePath = item.lockedFilePath;
    if (filePath != null) return SealedShareContent.lockedFile(filePath);
    final text = item.lockedText!;
    if (chat == null) return SealedShareContent.passwordText(text);
    return SealedShareContent.message(
      encryptedMessage: text.substring(fuzzIdentificator.length),
    );
  }

  Future<void> _share(BuildContext context, LockedItem item) async {
    final result = await showSealedShareSheet(
      context,
      content: _shareContent(item),
      personName: chat?.chatName,
    );
    if (result != null && result.isDone) {
      onShared(copied: result.action == SealedShareAction.copied);
    }
  }

  Future<bool> _copy(LockedItem item) {
    return CopyGuard.copyQuietly(
      text: item.lockedText!,
      content:
          chat == null ? CopyContent.sealedText : CopyContent.sealedMessage,
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = context.fuzzzyInkLocalizations;
    final space = context.fuzzzySpace;
    final item = state.item!;
    final chat = this.chat;
    final isShared = state.isShared;

    return FlowScaffold(
      qaId: 'locked',
      onLeading: onDone,
      leading: FlowLeading.close,
      footer: FuzzzyButton(
        label: localizations.flowDone,
        variant:
            isShared ? FuzzzyButtonVariant.primary : FuzzzyButtonVariant.ghost,
        size: FuzzzyButtonSize.l,
        qaId: 'locked.done',
        onPressed: onDone,
      ),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const FlowHero(
              castMoment: FuzzzyCastMoment.locked,
              // The buzz is the page's, so it also comes with Fuzzz.
              glyph: LockSnapGlyph(buzz: false, qaId: 'locked.glyph'),
            ),
            FlowTitle(
              title: chat == null
                  ? localizations.lockedWithPassword
                  : localizations.lockedForName(chat.chatName),
              line: !isShared
                  ? localizations.lockedNowSendIt
                  : state.sharedByCopy
                      ? localizations.shareCopiedStaysLocked
                      : localizations.lockedSentToShareMenu,
            ),
            SizedBox(height: space.l),
            if (item.isFile)
              FileCard(
                name: '${item.fileName ?? ''}.$fuzzedFileIdentificator',
                size: item.fileSize == null
                    ? null
                    : formatFileSize(item.fileSize!),
                state: FileCardState.locked,
                qaId: 'locked.file',
              )
            else
              LockedTextPreview(
                lockedText: item.lockedText!,
                showLabel: true,
                qaId: 'locked.text',
              ),
            SizedBox(height: space.m),
            _ShareButton(
              isShared: isShared,
              onPressed: () => _share(context, item),
            ),
            SizedBox(height: space.s),
            if (item.isFile)
              InPlaceConfirmButton(
                label: localizations.lockedSaveFile,
                confirmedLabel: localizations.confirmHandedOver,
                icon: const Icon(Icons.save_alt),
                size: FuzzzyButtonSize.l,
                hold: InkMotionTiming.handedOverHold,
                qaId: 'locked.save',
                onPressed: () => _saveLockedFile(context, item),
              )
            else
              InPlaceConfirmButton(
                label: localizations.lockedCopyText,
                confirmedLabel: localizations.confirmCopied,
                icon: const Icon(Icons.copy_outlined),
                size: FuzzzyButtonSize.l,
                qaId: 'locked.copy',
                onPressed: () => _copy(item),
              ),
            if (chat == null) ...[
              SizedBox(height: space.m),
              TipLine(
                icon: Icons.key_outlined,
                text: localizations.lockSayPassword,
                qaId: 'locked.tip.password',
              ),
            ],
          ],
        ),
      ],
    );
  }
}

/// Share, which steps back to "Share again" once it went out.
class _ShareButton extends StatelessWidget {
  const _ShareButton({required this.isShared, required this.onPressed});

  final bool isShared;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final localizations = context.fuzzzyInkLocalizations;
    return AnimatedSwitcher(
      duration: InkMotion.isReduced(context)
          ? Duration.zero
          : context.fuzzzyMotion.standard,
      child: FuzzzyButton(
        key: ValueKey(isShared),
        label: isShared ? localizations.lockedShareAgain : localizations.share,
        icon: const Icon(Icons.ios_share),
        variant: isShared
            ? FuzzzyButtonVariant.secondary
            : FuzzzyButtonVariant.primary,
        size: FuzzzyButtonSize.l,
        qaId: 'locked.share',
        onPressed: onPressed,
      ),
    );
  }
}

/// How several files ended: Share for all the locked ones together, then
/// each file with its outcome, the ones that were not locked first and in
/// plain words. Not private, like [LockedView].
class LockedFilesView extends StatelessWidget {
  const LockedFilesView({
    super.key,
    required this.chat,
    required this.state,
    required this.onShared,
    required this.onDone,
  });

  final ChatGeneralData? chat;
  final LockFlowState state;
  final void Function({bool copied}) onShared;
  final VoidCallback onDone;

  /// Of more files than this, someone who opens the last one first loses the
  /// first one for good. This version of the app opens a list in the order it
  /// was locked and asks before it skips too much; an older version, and
  /// someone who opens them one by one, depend on these words.
  static const openTogetherAbove = CryptoCoreLockOrder.maxSkipped;

  Future<void> _share(BuildContext context) async {
    final result = await showSealedShareSheet(
      context,
      content: SealedShareContent.lockedFiles(
        [for (final item in state.lockedItems) item.lockedFilePath!],
      ),
      personName: chat?.chatName,
    );
    if (result != null && result.isDone) onShared();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.fuzzzyInkLocalizations;
    final space = context.fuzzzySpace;
    final chat = this.chat;
    final notLocked = [
      for (final result in state.results)
        if (result.item == null) result,
    ];
    final count = state.lockedItems.length;

    return FlowScaffold(
      qaId: 'locked',
      onLeading: onDone,
      leading: FlowLeading.close,
      footer: FuzzzyButton(
        label: l.flowDone,
        variant: state.isShared || count == 0
            ? FuzzzyButtonVariant.primary
            : FuzzzyButtonVariant.ghost,
        size: FuzzzyButtonSize.l,
        qaId: 'locked.done',
        onPressed: onDone,
      ),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (count == 0)
              const FlowHero(
                glyph: HeroGlyph(
                  icon: Icons.priority_high,
                  tone: HeroGlyphTone.warning,
                  qaId: 'locked.none',
                ),
              )
            else
              const FlowHero(
                castMoment: FuzzzyCastMoment.locked,
                glyph: LockSnapGlyph(buzz: false, qaId: 'locked.glyph'),
              ),
            FlowTitle(
              title: count == 0
                  ? l.lockedFilesNone
                  : chat == null
                      ? l.lockedFilesWithPassword(count)
                      : l.lockedFilesForName(count, chat.chatName),
              line: count == 0
                  ? null
                  : state.isShared
                      ? l.lockedSentToShareMenu
                      : count == 1
                          ? l.lockedNowSendIt
                          : l.lockedNowSendThem,
            ),
            SizedBox(height: space.l),
            if (count > 0) ...[
              _ShareButton(
                isShared: state.isShared,
                onPressed: () => _share(context),
              ),
              SizedBox(height: space.l),
            ],
            if (chat != null && count > openTogetherAbove) ...[
              InkNotice(
                kind: InkNoticeKind.warning,
                text: l.lockedOpenTogether(chat.chatName),
                qaId: 'locked.together',
              ),
              SizedBox(height: space.l),
            ],
            if (notLocked.isNotEmpty) ...[
              FileListGroup(
                qaId: 'notLocked',
                title: l.filesNotLocked,
                rows: [
                  for (final result in notLocked)
                    FileListRow(
                      qaId: result.file.name,
                      name: IncomingFile.baseNameOf(result.file.filePath),
                      mark: FileRowMark.attention,
                      detail: switch (result.failure) {
                        LockFailure.stopped => l.lockStoppedNothingKept,
                        LockFailure.missing => l.fileMissing,
                        _ => l.fileNotLocked,
                      },
                    ),
                ],
              ),
              SizedBox(height: space.l),
            ],
            if (count > 0)
              FileListGroup(
                qaId: 'locked',
                title: l.fileCardLocked,
                rows: [
                  for (final item in state.lockedItems)
                    _LockedFileRow(item: item),
                ],
              ),
            if (chat == null && count > 0) ...[
              SizedBox(height: space.m),
              TipLine(
                icon: Icons.key_outlined,
                text: l.lockSayPassword,
                qaId: 'locked.tip.password',
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _LockedFileRow extends StatelessWidget {
  const _LockedFileRow({required this.item});

  final LockedItem item;

  @override
  Widget build(BuildContext context) {
    final name = UserFileNames.forDisplay(path.basename(item.lockedFilePath!));
    return FileListRow(
      qaId: name,
      name: name,
      mark: FileRowMark.locked,
      detail: item.fileSize == null ? null : formatFileSize(item.fileSize!),
      trailing: [
        SaveFileButton(
          qaId: name,
          name: name,
          onPressed: () => _saveLockedFile(context, item),
        ),
        SizedBox(width: context.fuzzzySpace.xs),
      ],
    );
  }
}
