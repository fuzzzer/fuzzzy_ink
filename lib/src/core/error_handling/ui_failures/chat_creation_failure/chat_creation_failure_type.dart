import 'package:fuzzzy_ink/lib.dart';

enum ChatCreationFailureType {
  existingName,
  ownInvitation,
  invalidInvitation,
  invalidAcceptance,
  invitationAlreadyUsed,
  wrongChat,

  /// Made by a newer Fuzzzy Ink.
  newerApp,

  /// An unprotected reply to a protected invite: no honest app sends one
  /// (`PQ_LAYER.md` §9.4), so it is a downgrade attempt, said as such and
  /// never mixed with damaged replies.
  downgradedReply,
  unknown;

  String toUiMessage(
    FuzzzyInkLocalizations localizations, {
    String? customUnknownMessage,
  }) {
    return switch (this) {
      ChatCreationFailureType.existingName =>
        localizations.chatWithIndicatedNameAlreadyExists,
      ChatCreationFailureType.ownInvitation =>
        localizations.cantAcceptOwnInvitation,
      ChatCreationFailureType.invalidInvitation =>
        localizations.invalidInvitation,
      ChatCreationFailureType.invalidAcceptance =>
        localizations.invalidAcceptance,
      ChatCreationFailureType.invitationAlreadyUsed =>
        localizations.invitationAlreadyUsed,
      ChatCreationFailureType.wrongChat => localizations.wrongChatBlob,
      ChatCreationFailureType.newerApp => localizations.openErrorNewerTitle,
      ChatCreationFailureType.downgradedReply => localizations.replyDowngraded,
      ChatCreationFailureType.unknown =>
        customUnknownMessage ?? localizations.failedToCreateChat,
    };
  }
}
