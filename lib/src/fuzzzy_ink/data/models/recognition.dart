import 'package:fuzzzy_ink/src/src.dart';

/// What something that arrived is, and where it belongs: the core's peek plus
/// what this phone knows about its people. Finding it out spends nothing.
sealed class Recognition {
  const Recognition();
}

/// A locked message from [chat], as its `Fuzz/` text.
class RecognisedMessage extends Recognition {
  const RecognisedMessage({
    required this.chat,
    required this.text,
    this.order,
  });

  final ChatGeneralData chat;
  final String text;

  /// Its place in what [chat] locked, for sorting only; null for an item
  /// without quantum protection.
  final CryptoCoreLockOrder? order;
}

/// A locked file from [chat].
class RecognisedChatFile extends Recognition {
  const RecognisedChatFile({
    required this.chat,
    required this.filePath,
    this.order,
  });

  final ChatGeneralData chat;
  final String filePath;

  /// As in [RecognisedMessage.order].
  final CryptoCoreLockOrder? order;
}

/// Something locked with a password.
class RecognisedPasswordItem extends Recognition {
  const RecognisedPasswordItem(this.item);

  final PendingPasswordItem item;
}

/// Someone else's invite.
class RecognisedInvite extends Recognition {
  const RecognisedInvite(this.invitation);

  final String invitation;
}

/// The reply to an invite this phone sent, still waiting for one.
class RecognisedReply extends Recognition {
  const RecognisedReply({required this.chat, required this.acceptance});

  final ChatGeneralData chat;
  final String acceptance;
}

/// Another valid reply to an invite that is answered already.
class RecognisedSecondReply extends Recognition {
  const RecognisedSecondReply(this.chat);

  final ChatGeneralData chat;
}

/// Nothing this phone can open, and why.
class RecognisedProblem extends Recognition {
  const RecognisedProblem(this.problem, {this.chat});

  final OpenProblem problem;
  final ChatGeneralData? chat;
}
