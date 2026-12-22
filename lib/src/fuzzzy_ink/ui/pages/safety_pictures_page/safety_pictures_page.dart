import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:fuzzzy_ui_kit/fuzzzy_ui_kit.dart';
import 'package:go_router/go_router.dart';

/// "Is it really Tamar?" with the safety pictures (PROTOCOL.md section 5.2):
/// 4 pictures out of 256 in a 2 × 2 grid that both people say aloud on a
/// call, then Same pictures or Different pictures. What it shows follows the
/// core's status:
///
/// - ready: the pictures, Same / Different. Only this state can mark the
///   person checked from here.
/// - waiting for the first message (this phone accepted the invite): a line
///   saying when the pictures appear, and the full number to compare now. If
///   the person says the inviter already sent a message (the trigger: one
///   tap on "{name} already sent a message?"), a warning says someone may be
///   holding the pictures back and the full number becomes the main button —
///   a man in the middle who lost his guess can withhold the secret instead
///   of letting "Different" show (PROTOCOL.md §5.2).
/// - old invite: no pictures at all; the full number screen in its place.
/// - mismatch: a danger state like "Someone else may have accepted", never
///   pictures; compare the full number or remove the person.
///
/// After Different pictures the main button is no longer Same: it is Remove,
/// through the existing mismatch sheet, with Compare again beside it.
/// "Very private? Compare the full number." opens the 60-digit screen, which
/// keeps its own Same / Different. If the pictures cannot be read, the number
/// shows in their place: the deeper check never depends on them. The pictures
/// are not secret, so this is not a private screen.
class SafetyPicturesPage extends StatelessWidget {
  final ChatGeneralData chatGeneralData;

  const SafetyPicturesPage({super.key, required this.chatGeneralData});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SafetyNumberCubit>(
      create: (context) => SafetyNumberCubit(
        chatId: chatGeneralData.chatId,
        cryptoCoreService: sl.get<CryptoCoreService>(),
      )..load(),
      child: ProvidedSafetyPicturesPage(chatGeneralData: chatGeneralData),
    );
  }
}

class ProvidedSafetyPicturesPage extends StatelessWidget {
  final ChatGeneralData chatGeneralData;

  const ProvidedSafetyPicturesPage({super.key, required this.chatGeneralData});

  Future<void> _samePictures(BuildContext context) async {
    final cubit = context.read<SafetyNumberCubit>();
    final listCubit = context.read<ChatGeneralDataListCubit>();
    final checked = await cubit.markSamePictures();
    if (!context.mounted) return;
    if (!checked) {
      showInkToast(
        context,
        message: context.fuzzzyInkLocalizations.safetySaveFailed,
        kind: FuzzzyToastKind.error,
      );
      return;
    }
    await listCubit.refreshVerification();
    if (!context.mounted) return;
    context.pushReplacement(AppRouter.personChecked, extra: chatGeneralData);
  }

  Future<void> _unmark(BuildContext context) async {
    final cubit = context.read<SafetyNumberCubit>();
    final listCubit = context.read<ChatGeneralDataListCubit>();
    await cubit.setVerified(verified: false);
    if (!context.mounted) return;
    if (cubit.state.status.isFailed) {
      showInkToast(
        context,
        message: context.fuzzzyInkLocalizations.safetySaveFailed,
        kind: FuzzzyToastKind.error,
      );
      return;
    }
    await listCubit.refreshVerification(
      unmarkedByPerson: chatGeneralData.chatId,
    );
    if (!context.mounted) return;
    showInkToast(
      context,
      message: context.fuzzzyInkLocalizations
          .safetyNowNotChecked(chatGeneralData.chatName),
      kind: FuzzzyToastKind.info,
    );
  }

  void _differentPictures(BuildContext context) {
    context.read<SafetyNumberCubit>().markDifferentPictures();
    _showMismatch(context);
  }

  void _showMismatch(BuildContext context) {
    showMismatchSheet(
      context,
      name: chatGeneralData.chatName,
      title: context.fuzzzyInkLocalizations.picturesDifferent,
      onRemove: () => removePerson(context, chatGeneralData),
    );
  }

  /// The 60-digit screen; it saves its own Same, so the flag is read again
  /// when it closes.
  Future<void> _fullNumber(BuildContext context) async {
    final cubit = context.read<SafetyNumberCubit>();
    await context.push(AppRouter.chatVerifyNumber, extra: chatGeneralData);
    if (!cubit.isClosed) await cubit.load();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = context.fuzzzyInkLocalizations;
    final name = chatGeneralData.chatName;

    return BlocBuilder<SafetyNumberCubit, SafetyNumberState>(
      builder: (context, state) {
        final pictures = state.safetyPictures;
        final title = localizations.isItReally(name);

        if (state.safetyNumber == null) {
          return _loadingOrFailed(context, state, title);
        }
        if (pictures == null) {
          // The number never waits on the pictures.
          return ProvidedSafetyNumberPage(
            chatGeneralData: chatGeneralData,
            leadNotice: localizations.picturesLoadFailed,
          );
        }
        return switch (pictures.status) {
          // No commitment, no pictures: the full number is the check.
          SafetyPicturesStatus.oldInvite => ProvidedSafetyNumberPage(
              chatGeneralData: chatGeneralData,
              leadNotice: localizations.picturesNone,
            ),
          SafetyPicturesStatus.commitMismatch => _mismatch(context),
          SafetyPicturesStatus.waitingForFirstMessage =>
            _waiting(context, state, title),
          SafetyPicturesStatus.ready => _ready(context, state, title),
        };
      },
    );
  }

  Widget _loadingOrFailed(
    BuildContext context,
    SafetyNumberState state,
    String title,
  ) {
    return FlowScaffold(
      qaId: 'pictures',
      title: title,
      children: [
        SizedBox(height: context.fuzzzySpace.xl),
        if (state.status.isFailed)
          InkNotice(
            kind: InkNoticeKind.danger,
            text: context.fuzzzyInkLocalizations.safetyLoadFailed,
            qaId: 'pictures.failed',
          )
        else
          const Center(child: FuzzzyProgressRing(qaId: 'pictures')),
      ],
    );
  }

  Widget _ready(BuildContext context, SafetyNumberState state, String title) {
    final localizations = context.fuzzzyInkLocalizations;
    final space = context.fuzzzySpace;
    final name = chatGeneralData.chatName;

    final Widget footer;
    if (state.isVerified) {
      footer = FuzzzyButton(
        qaId: 'pictures.unmark',
        label: localizations.safetyMarkNotChecked,
        variant: FuzzzyButtonVariant.secondary,
        onPressed: () => _unmark(context),
      );
    } else if (state.picturesDifferent) {
      // Its own next step: Remove through the mismatch sheet, never Same.
      footer = _twoButtons(
        context,
        main: FuzzzyButton(
          qaId: 'pictures.remove',
          label: localizations.personMenuRemove(name),
          variant: FuzzzyButtonVariant.destructive,
          onPressed: () => _showMismatch(context),
        ),
        second: FuzzzyButton(
          qaId: 'pictures.compareAgain',
          label: localizations.picturesCompareAgain,
          variant: FuzzzyButtonVariant.secondary,
          onPressed: () => context.read<SafetyNumberCubit>().compareAgain(),
        ),
      );
    } else {
      footer = _twoButtons(
        context,
        main: FuzzzyButton(
          qaId: 'pictures.same',
          label: localizations.picturesSame,
          icon: const Icon(Icons.check),
          onPressed: () => _samePictures(context),
        ),
        second: FuzzzyButton(
          qaId: 'pictures.different',
          label: localizations.picturesDifferent,
          variant: FuzzzyButtonVariant.secondary,
          onPressed: () => _differentPictures(context),
        ),
      );
    }

    return FlowScaffold(
      qaId: 'pictures',
      title: title,
      footer: footer,
      children: [
        InkScreenLine(localizations.picturesCompare, center: false),
        SizedBox(height: space.l),
        SafetyPictureGrid(
          qaId: 'pictures',
          indices: state.safetyPictures!.indices.toList(),
        ),
        SizedBox(height: space.s),
        Text(
          localizations.picturesBothPhones,
          key: const ValueKey('pictures_both_phones'),
          style: context.fuzzzyTextStyles.bodyS.copyWith(
            color: context.fuzzzyColors.inkMute,
          ),
        ),
        SizedBox(height: space.xs),
        // Like the number: pictures compare only between equal versions.
        Text(
          localizations.picturesVersion(state.safetyPictures!.version),
          key: const ValueKey('pictures_version'),
          style: context.fuzzzyTextStyles.bodyS.copyWith(
            color: context.fuzzzyColors.inkMute,
          ),
        ),
        SizedBox(height: space.m),
        if (state.needsQuantumCheck)
          // An upgraded chat's pictures were made before the new keys: only
          // the full number can confirm them (PQ_LAYER.md §11.5).
          InkNotice(
            kind: InkNoticeKind.warning,
            text: localizations.picturesQuantumRecheck(name),
            onTap: () => _fullNumber(context),
            qaId: 'pictures.quantumRecheck',
          )
        else if (state.isVerified)
          InkNotice(
            kind: InkNoticeKind.ok,
            text: localizations.safetyCheckedBefore(name),
            qaId: 'pictures.checkedBefore',
          )
        else if (state.picturesDifferent)
          InkNotice(
            kind: InkNoticeKind.danger,
            lead: localizations.mismatchLead(name),
            text: localizations.mismatchRest,
            qaId: 'pictures.different',
          )
        else
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: WhyLink(
              topic: InkInfoTopic.checkPictures,
              qaId: 'pictures.why',
            ),
          ),
        SizedBox(height: space.s),
        _QuietLink(
          qaId: 'pictures.fullNumberLink',
          text: localizations.picturesFullNumberLink,
          onTap: () => _fullNumber(context),
        ),
      ],
    );
  }

  Widget _waiting(BuildContext context, SafetyNumberState state, String title) {
    final localizations = context.fuzzzyInkLocalizations;
    final space = context.fuzzzySpace;
    final name = chatGeneralData.chatName;

    return FlowScaffold(
      qaId: 'pictures',
      title: title,
      // Nothing here can mark the person checked: the full number can.
      footer: state.isVerified
          ? FuzzzyButton(
              qaId: 'pictures.unmark',
              label: localizations.safetyMarkNotChecked,
              variant: FuzzzyButtonVariant.secondary,
              onPressed: () => _unmark(context),
            )
          : FuzzzyButton(
              qaId: 'pictures.fullNumber',
              label: localizations.picturesFullNumber,
              variant: state.saidMessageSent
                  ? FuzzzyButtonVariant.primary
                  : FuzzzyButtonVariant.secondary,
              onPressed: () => _fullNumber(context),
            ),
      children: [
        InkScreenLine(localizations.picturesWaiting(name), center: false),
        SizedBox(height: space.l),
        if (state.saidMessageSent)
          InkNotice(
            kind: InkNoticeKind.danger,
            lead: localizations.picturesHeldBackLead,
            text: localizations.picturesHeldBackRest,
            qaId: 'pictures.heldBack',
          )
        else if (!state.isVerified)
          _QuietLink(
            qaId: 'pictures.messageSent',
            text: localizations.picturesWaitingSent(name),
            onTap: () => context.read<SafetyNumberCubit>().markMessageSent(),
          ),
        SizedBox(height: space.s),
        if (state.isVerified)
          InkNotice(
            kind: InkNoticeKind.ok,
            text: localizations.safetyCheckedBefore(name),
            qaId: 'pictures.checkedBefore',
          )
        else
          const Align(
            alignment: AlignmentDirectional.centerStart,
            child: WhyLink(
              topic: InkInfoTopic.checkPictures,
              qaId: 'pictures.why',
            ),
          ),
      ],
    );
  }

  Widget _mismatch(BuildContext context) {
    final localizations = context.fuzzzyInkLocalizations;
    final space = context.fuzzzySpace;
    final name = chatGeneralData.chatName;

    return FlowScaffold(
      qaId: 'pictures',
      footer: _twoButtons(
        context,
        main: FuzzzyButton(
          qaId: 'pictures.fullNumber',
          label: localizations.picturesFullNumber,
          icon: const Icon(Icons.verified_user_outlined),
          onPressed: () => _fullNumber(context),
        ),
        second: FuzzzyButton(
          qaId: 'pictures.remove',
          label: localizations.personMenuRemove(name),
          variant: FuzzzyButtonVariant.destructive,
          onPressed: () => removePerson(context, chatGeneralData),
        ),
      ),
      children: [
        const InkHeroSlot(
          qaId: 'pictures.mismatch',
          glyph: HeroGlyph(
            icon: Icons.warning_amber,
            tone: HeroGlyphTone.warning,
            qaId: 'pictures.mismatch',
          ),
        ),
        InkScreenTitle(localizations.picturesMismatchTitle),
        SizedBox(height: space.s),
        InkScreenLine(localizations.picturesMismatchLine(name)),
        SizedBox(height: space.l),
        InkNotice(
          kind: InkNoticeKind.danger,
          lead: localizations.mismatchLead(name),
          text: localizations.mismatchRest,
          qaId: 'pictures.mismatch',
        ),
      ],
    );
  }

  Widget _twoButtons(
    BuildContext context, {
    required Widget main,
    required Widget second,
  }) {
    final space = context.fuzzzySpace;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [main, SizedBox(height: space.s + space.xs / 2), second],
    );
  }
}

/// A quiet text link, at least 44 px tall: "Very private? Compare the full
/// number." and "Tamar already sent a message?".
class _QuietLink extends StatelessWidget {
  const _QuietLink({
    required this.qaId,
    required this.text,
    required this.onTap,
  });

  final String qaId;
  final String text;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.fuzzzyColors;
    return Semantics(
      button: true,
      identifier: qaId,
      child: InkWell(
        key: Key(qaId),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              text,
              style: context.fuzzzyTextStyles.bodyS.copyWith(
                color: colors.inkMute,
                decoration: TextDecoration.underline,
                decorationColor: colors.inkMute,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
