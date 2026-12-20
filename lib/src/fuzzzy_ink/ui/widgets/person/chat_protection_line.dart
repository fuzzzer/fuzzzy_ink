import 'package:flutter/material.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:fuzzzy_ui_kit/fuzzzy_ui_kit.dart';

/// One calm line under a person's trust chip saying where the chat stands
/// with quantum protection (`PQ_LAYER.md` §16): created protected,
/// protected, "your messages are protected, theirs not yet", turning on, or
/// "not quantum-protected yet" (a partner on an older Fuzzzy Ink: nothing
/// is blocked, the chat upgrades itself later). "Quantum-protected" is said
/// only for [PqChatState.protected].
class ChatProtectionLine extends StatelessWidget {
  const ChatProtectionLine({
    super.key,
    required this.status,
    required this.name,
    this.qaId = 'person.protection',
  });

  final PqStatus status;
  final String name;
  final String qaId;

  /// The sentence for [status]: a bold lead, then the rest (may be null).
  static (String lead, String? rest) wordsOf(
    FuzzzyInkLocalizations localizations,
    PqStatus status,
    String name,
  ) {
    return switch (status.state) {
      PqChatState.protected => status.fromStart
          ? (localizations.protectionFromStart, null)
          : (
              localizations.protectionOnLead,
              localizations.protectionOnRest,
            ),
      PqChatState.sendingProtected => (
          localizations.protectionSendingLead,
          localizations.protectionSendingRest(name),
        ),
      PqChatState.upgrading => (
          localizations.protectionUpgradingLead,
          localizations.protectionUpgradingRest(name),
        ),
      PqChatState.partnerNotReady => (
          localizations.protectionNotYetLead,
          localizations.protectionNotYetRest(name),
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.fuzzzyColors;
    final style = context.fuzzzyTextStyles.bodyS.copyWith(
      color: colors.inkMute,
    );
    final (lead, rest) = wordsOf(context.fuzzzyInkLocalizations, status, name);
    final (IconData icon, Color tint) = switch (status.state) {
      PqChatState.protected => (Icons.verified_user_outlined, colors.success),
      PqChatState.sendingProtected || PqChatState.upgrading => (
          Icons.shield_outlined,
          colors.inkMute
        ),
      PqChatState.partnerNotReady => (Icons.shield_outlined, colors.warning),
    };

    return Semantics(
      identifier: qaId,
      container: true,
      label: [lead, if (rest != null) rest].join(' '),
      excludeSemantics: true,
      child: Row(
        key: Key(qaId),
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: context.fuzzzyIconSize.m, color: tint),
          SizedBox(width: context.fuzzzySpace.s),
          Expanded(
            child: Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: lead,
                    style: style.copyWith(
                      color: colors.ink,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (rest != null) TextSpan(text: ' $rest'),
                ],
              ),
              style: style,
            ),
          ),
        ],
      ),
    );
  }
}

/// The one-time offer on a chat that upgraded itself (`PQ_LAYER.md` §11.5):
/// "Quantum protection is on. Compare the new number to confirm it." A tap
/// opens the number; the close button hides it. Shown once, never again.
class QuantumCheckOffer extends StatelessWidget {
  const QuantumCheckOffer({
    super.key,
    required this.onCompare,
    required this.onDismiss,
  });

  final VoidCallback onCompare;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final localizations = context.fuzzzyInkLocalizations;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: InkNotice(
            kind: InkNoticeKind.ok,
            lead: localizations.quantumCheckOfferLead,
            text: localizations.quantumCheckOfferAction,
            onTap: onCompare,
            qaId: 'person.quantumCheck',
          ),
        ),
        FuzzzyIconButton(
          qaId: 'person.quantumCheck.dismiss',
          icon: const Icon(Icons.close),
          semanticLabel: localizations.quantumCheckOfferDismiss,
          onPressed: onDismiss,
        ),
      ],
    );
  }
}
