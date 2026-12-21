import 'dart:convert';
import 'dart:typed_data';

/// What the core keeps of a spent key until the app has saved it
/// (`PROTOCOL.md` §10.3a): every result below carries the [receipt] the app
/// acknowledges once its own record is written
/// (`CryptoCoreService.acknowledge`).

/// A message opened with `CryptoCoreService.decryptTextKept`.
class CryptoCoreOpenedText {
  const CryptoCoreOpenedText({
    required this.text,
    required this.encryptedMessage,
    required this.seal,
    required this.receipt,
  });

  final String text;

  /// The history row's blob text: the message without `Fuzz/` and without
  /// whitespace, as the core formed it.
  final String encryptedMessage;

  /// The row's history seal of [text], made in the same core write that
  /// spent the message's key.
  final Uint8List seal;
  final String receipt;
}

/// A message locked with `CryptoCoreService.encryptTextKept`.
class CryptoCoreSentText {
  const CryptoCoreSentText({
    required this.blob,
    required this.encryptedMessage,
    required this.seal,
    required this.receipt,
  });

  /// The `Fuzz/` message to hand over.
  final String blob;

  /// The history row's blob text: [blob] without `Fuzz/`.
  final String encryptedMessage;

  /// The row's history seal of the text.
  final Uint8List seal;
  final String receipt;
}

enum CryptoCorePendingKind { receivedText, sentText, receivedFile, paired }

/// One result the core still keeps for a chat: the app never acknowledged
/// it (a kill, a database error or a lock came first).
class CryptoCorePendingItem {
  const CryptoCorePendingItem({
    required this.receipt,
    required this.kind,
    required this.row,
    required this.seal,
    this.name,
  });

  final String receipt;
  final CryptoCorePendingKind kind;

  /// A text: the history row (direction byte, then the blob text). A file:
  /// the stored path the app gave for the kept container. A pairing: the
  /// reply that completed it.
  final Uint8List row;

  /// A text: its history seal. A file: its sealed file key. Else empty.
  final Uint8List seal;

  /// A file: the name its sender sealed inside it.
  final String? name;

  bool get isText =>
      kind == CryptoCorePendingKind.receivedText ||
      kind == CryptoCorePendingKind.sentText;

  /// [row] as text (a file's stored path, a pairing's reply).
  String get rowText => utf8.decode(row, allowMalformed: true);

  /// A text row's blob text (the row without its direction byte).
  String get encryptedMessage =>
      row.isEmpty ? '' : utf8.decode(row.sublist(1), allowMalformed: true);
}

/// A chat the core holds a state file for.
class CryptoCoreStoredChat {
  const CryptoCoreStoredChat({
    required this.chatId,
    required this.isConnected,
    required this.pending,
  });

  final String chatId;

  /// The handshake is complete in the core; false while only the invite
  /// exists.
  final bool isConnected;

  /// How many results wait for the app's acknowledgement.
  final int pending;
}

/// A quick-unlock copy (`PROTOCOL.md` §10.2a): the random [secret] kept
/// behind the device's fingerprint or face check, and the key [wrap] it
/// opens, kept with the app's other key wraps. Never a password.
class CryptoCoreQuickUnlock {
  const CryptoCoreQuickUnlock({required this.secret, required this.wrap});

  final String secret;
  final Uint8List wrap;
}
