import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:path/path.dart' as path;

/// A chat as the published app 1.1.7 left it: paired, without quantum
/// protection. No invitation this build makes gives such a chat, so tests
/// open the stores that build wrote
/// (`documents/security/vectors/published_1_1_7`, read by the core's own
/// tests too). `a` made the invite, `b` accepted it.
const publishedChatId = '5d1c0b2a-3e4f-4a5b-9c6d-7e8f9a0b1c11';

/// `a`'s other chat: an invite of 1.1.7 nobody answered. Accepted by this
/// build it gives a chat without quantum protection from its first item.
const publishedInvitedChatId = '5d1c0b2a-3e4f-4a5b-9c6d-7e8f9a0b1c22';

const _fixture = 'documents/security/vectors/published_1_1_7';

Uint8List _hex(String name) {
  final digits =
      File('$_fixture/$name').readAsStringSync().replaceAll(RegExp(r'\s'), '');
  return Uint8List.fromList([
    for (var i = 0; i < digits.length; i += 2)
      int.parse(digits.substring(i, i + 2), radix: 16),
  ]);
}

/// A blob one side sent and the other never opened.
String publishedText(String name) =>
    File('$_fixture/$name').readAsStringSync().trim();

/// The file `a` sent and `b` never opened.
Uint8List publishedFile() => _hex('pending_file_a_to_b.hex');

/// Opens the store of [side] in the empty folder [storePath].
Future<CryptoCoreService> openPublishedStore(
  String side,
  String storePath,
) async {
  for (final (chatId, state) in [
    (publishedChatId, '$side.chat.state.hex'),
    if (side == 'a') (publishedInvitedChatId, 'a.invited.state.hex'),
  ]) {
    File(path.join(storePath, 'fuzzy_crypto_store', '$chatId.state'))
      ..createSync(recursive: true)
      ..writeAsBytesSync(_hex(state));
  }
  final service = CryptoCoreService(storeDirectoryPath: storePath);
  expect(
    await service.openStore(
      passwordWrap: _hex('$side.password_wrap.hex'),
      storeWrap: _hex('$side.store_wrap.hex'),
      password: 'fixture-password-$side',
    ),
    isA<CryptoCoreSuccess<void>>(),
  );
  return service;
}
