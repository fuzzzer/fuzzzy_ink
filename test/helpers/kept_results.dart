import 'dart:convert';
import 'dart:typed_data';

import 'package:fuzzzy_ink/src/src.dart';
import 'package:mocktail/mocktail.dart';

/// What the core answers for a message it opened and kept
/// (`CryptoCoreService.decryptTextKept`).
CryptoCoreSuccess<CryptoCoreOpenedText> openedText(
  String text, {
  required String encryptedMessage,
  String receipt = 'receipt-opened',
}) {
  return CryptoCoreSuccess(
    CryptoCoreOpenedText(
      text: text,
      encryptedMessage: encryptedMessage,
      seal: Uint8List.fromList(utf8.encode('seal:$text')),
      receipt: receipt,
    ),
  );
}

/// What the core answers for a message it locked and kept
/// (`CryptoCoreService.encryptTextKept`).
CryptoCoreSuccess<CryptoCoreSentText> sentText(
  String blob, {
  String text = '',
  String receipt = 'receipt-sent',
}) {
  return CryptoCoreSuccess(
    CryptoCoreSentText(
      blob: blob,
      encryptedMessage: blob.substring(fuzzIdentificator.length),
      seal: Uint8List.fromList(utf8.encode('seal:$text')),
      receipt: receipt,
    ),
  );
}

/// A text item the core still keeps (`CryptoCoreService.pendingItems`).
CryptoCorePendingItem pendingText({
  required bool isSent,
  required String encryptedMessage,
  String receipt = 'receipt-kept',
  String seal = 'seal',
}) {
  return CryptoCorePendingItem(
    receipt: receipt,
    kind: isSent
        ? CryptoCorePendingKind.sentText
        : CryptoCorePendingKind.receivedText,
    row: Uint8List.fromList(
      [if (isSent) 1 else 0, ...utf8.encode(encryptedMessage)],
    ),
    seal: Uint8List.fromList(utf8.encode(seal)),
  );
}

/// Stubs what every flow through [PendingWorkRepository] needs from a
/// mocked core: acknowledging succeeds, and nothing is kept from before.
void stubKeptCore(CryptoCoreService crypto) {
  registerFallbackValue(Uint8List(0));
  registerFallbackValue(
    MessageData(
      id: 0,
      chatId: '',
      type: MessageType.text,
      encryptedMessage: '',
      decryptedMessage: '',
      sentAt: DateTime(2026),
      isSent: false,
    ),
  );
  when(
    () => crypto.acknowledge(
      chatId: any(named: 'chatId'),
      receipt: any(named: 'receipt'),
    ),
  ).thenAnswer((_) async => const CryptoCoreSuccess<void>(null));
  when(() => crypto.syncKeptFile(any()))
      .thenAnswer((_) async => const CryptoCoreSuccess<void>(null));
  when(crypto.storedChats).thenAnswer(
    (_) async => const CryptoCoreSuccess(<CryptoCoreStoredChat>[]),
  );
}
