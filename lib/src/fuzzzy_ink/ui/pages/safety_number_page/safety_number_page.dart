import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:fuzzzy_ui_kit/fuzzzy_ui_kit.dart';
import 'package:go_router/go_router.dart';

/// "Is it really Tamar?" (DESIGN.md section 4.3, prototype `safety`): the
/// 12 groups of 5 digits both phones show, and the version of the
/// computation that made them (only equal versions compare). Same numbers
/// saves Checked and goes on to "It's really Tamar"; Different numbers opens
/// the red sheet with Remove; once checked, Mark as not checked. The numbers
/// are not secret, so this is not a private screen.
class SafetyNumberPage extends StatelessWidget {
  final ChatGeneralData chatGeneralData;

  const SafetyNumberPage({super.key, required this.chatGeneralData});

  @override
  Widget build(BuildContext context) {
    return BlocProvider<SafetyNumberCubit>(
      create: (context) => SafetyNumberCubit(
        chatId: chatGeneralData.chatId,
        cryptoCoreService: sl.get<CryptoCoreService>(),
      )..load(),
      child: ProvidedSafetyNumberPage(chatGeneralData: chatGeneralData),
    );
  }
}

class ProvidedSafetyNumberPage extends StatelessWidget {
  final ChatGeneralData chatGeneralData;

  /// A line above the numbers: the pictures screen says here why a chat has
  /// no pictures (paired with an older invite).
  final String? leadNotice;

  const ProvidedSafetyNumberPage({
    super.key,
    required this.chatGeneralData,
    this.leadNotice,
  });

  /// Saves the flag in the core, then refreshes every trust chip.
  Future<bool> _mark(BuildContext context, {required bool verified}) async {
    final cubit = context.read<SafetyNumberCubit>();
    final listCubit = context.read<ChatGeneralDataListCubit>();
    await cubit.setVerified(verified: verified);
    if (cubit.state.status.isFailed) {
      if (context.mounted) {
        showInkToast(
          context,
          message: context.fuzzzyInkLocalizations.safetySaveFailed,
          kind: FuzzzyToastKind.error,
        );
      }
      return false;
    }
    await listCubit.refreshVerification(
      unmarkedByPerson: verified ? null : chatGeneralData.chatId,
    );
    return true;
  }

  Future<void> _same(BuildContext context) async {
    if (!await _mark(context, verified: true) || !context.mounted) return;
    context.pushReplacement(
      AppRouter.personChecked,
      extra: chatGeneralData,
    );
  }

  /// "Different numbers": a chat checked before is unmarked first (in the
  /// core, both checks with it), then the red sheet. Closing the sheet
  /// must never leave a mismatched chat marked checked (security analysis
  /// round 1, 2026-12-21).
  Future<void> _different(BuildContext context) async {
    final name = chatGeneralData.chatName;
    if (context.read<SafetyNumberCubit>().state.isVerified) {
      if (!await _mark(context, verified: false) || !context.mounted) return;
    }
    await showMismatchSheet(
      context,
      name: name,
      onRemove: () => removePerson(context, chatGeneralData),
    );
  }

  Future<void> _unmark(BuildContext context) async {
    if (!await _mark(context, verified: false) || !context.mounted) return;
    showInkToast(
      context,
      message: context.fuzzzyInkLocalizations
          .safetyNowNotChecked(chatGeneralData.chatName),
      kind: FuzzzyToastKind.info,
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = context.fuzzzyInkLocalizations;
    final space = context.fuzzzySpace;
    final name = chatGeneralData.chatName;

    return BlocBuilder<SafetyNumberCubit, SafetyNumberState>(
      builder: (context, state) {
        final number = state.safetyNumber;
        final title = localizations.isItReally(name);

        if (number == null) {
          return FlowScaffold(
            qaId: 'safety',
            title: title,
            children: [
              SizedBox(height: space.xl),
              if (state.status.isFailed)
                InkNotice(
                  kind: InkNoticeKind.danger,
                  text: localizations.safetyLoadFailed,
                  qaId: 'safety.failed',
                )
              else
                const Center(child: FuzzzyProgressRing(qaId: 'safety')),
            ],
          );
        }

        return FlowScaffold(
          qaId: 'safety',
          title: title,
          // While the partner's phone still shows the old number, comparing
          // gives a sure mismatch: neither Same nor Different is offered,
          // checked before or not (security analysis round 2, 2026-12-22).
          footer: state.waitsForPartnerNumber && !state.isVerified
              ? null
              : state.isVerified && !state.needsQuantumCheck
                  ? FuzzzyButton(
                      qaId: 'safety.unmark',
                      label: localizations.safetyMarkNotChecked,
                      variant: FuzzzyButtonVariant.secondary,
                      onPressed: () => _unmark(context),
                    )
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (!state.protectionUnknown) ...[
                          FuzzzyButton(
                            qaId: 'safety.same',
                            label: localizations.safetySame,
                            icon: const Icon(Icons.check),
                            onPressed: () => _same(context),
                          ),
                          SizedBox(height: space.s + space.xs / 2),
                        ],
                        FuzzzyButton(
                          qaId: 'safety.different',
                          label: localizations.safetyDifferent,
                          variant: FuzzzyButtonVariant.secondary,
                          onPressed: () => _different(context),
                        ),
                      ],
                    ),
          children: [
            if (leadNotice != null) ...[
              InkNotice(
                kind: InkNoticeKind.warning,
                text: leadNotice,
                qaId: 'safety.noPictures',
              ),
              SizedBox(height: space.m),
            ],
            InkScreenLine(localizations.safetyCompare, center: false),
            SizedBox(height: space.l),
            SafetyNumberGrid(
              qaId: 'safety',
              groups: SafetyNumberGrid.groupsOf(number.digits),
            ),
            SizedBox(height: space.s),
            // The digits compare only between equal versions of the
            // computation, so the version is always shown.
            Text(
              versionLine(localizations, number, state.protection),
              key: const ValueKey('safety_number_version'),
              textAlign: TextAlign.center,
              style: context.fuzzzyTextStyles.bodyS.copyWith(
                color: context.fuzzzyColors.inkMute,
              ),
            ),
            SizedBox(height: space.m),
            if (state.protectionUnknown)
              InkNotice(
                kind: InkNoticeKind.warning,
                text: localizations.safetyProtectionUnknown,
                qaId: 'safety.protectionUnknown',
              )
            else if (state.waitsForPartnerNumber)
              InkNotice(
                kind: InkNoticeKind.warning,
                text: localizations.safetyQuantumWaiting(name),
                qaId: 'safety.quantumWaiting',
              )
            else if (state.needsQuantumCheck)
              InkNotice(
                kind: InkNoticeKind.warning,
                text: localizations.safetyQuantumRecheck(name),
                qaId: 'safety.quantumRecheck',
              )
            else if (state.isVerified)
              InkNotice(
                kind: InkNoticeKind.ok,
                text: localizations.safetyCheckedBefore(name),
                qaId: 'safety.checkedBefore',
              )
            else
              const Align(
                alignment: AlignmentDirectional.centerStart,
                child: WhyLink(
                  topic: InkInfoTopic.checkNumbers,
                  qaId: 'safety.why',
                ),
              ),
          ],
        );
      },
    );
  }

  /// The words under the digits: the version, and what to do when the other
  /// phone shows another one (`PQ_LAYER.md` §11.1). A chat created protected
  /// treats a partner on version 1 as a warning sign, never as "wait"; so
  /// does a chat whose protection could not be read (fail closed).
  static String versionLine(
    FuzzzyInkLocalizations localizations,
    SafetyNumber number,
    PqStatus? protection,
  ) {
    return switch (number.version) {
      1 => localizations.safetyNumberV1,
      3 => protection?.fromStart ?? true
          ? localizations.safetyNumberV3FromStart
          : localizations.safetyNumberV3Upgraded,
      _ => localizations.safetyNumberVersion(number.version),
    };
  }
}
