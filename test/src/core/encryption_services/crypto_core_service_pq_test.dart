import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/lib.dart';
import 'package:path/path.dart' as path;

import '../../../helpers/crypto_core_test_init.dart';

// ---------------------------------------------------------------------------
// The post-quantum layer through CryptoCoreService (real library, two
// stores): a chat created by this build is protected from the first message
// (PQ_LAYER.md §6); its status, the type checks, the safety version rule
// and the peek of an already opened protected message. The in-band upgrade
// of a classical chat needs an invitation only an older build writes; the
// core's own tests drive it.
// ---------------------------------------------------------------------------

const _chatId = '6f1e9b2c-3d4a-4f5b-8c6d-7e8f9a0b1c2d';

T _dataOf<T>(CryptoCoreResponse<T> res) => (res as CryptoCoreSuccess<T>).data;

CryptoCoreFailureType _failureOf(CryptoCoreResponse<dynamic> res) =>
    (res as CryptoCoreFailure).type;

class _Device {
  _Device._(this.dir, this.service);

  final Directory dir;
  final CryptoCoreService service;

  static Future<_Device> open(String name) async {
    final dir = Directory.systemTemp.createTempSync('crypto_core_pq_$name');
    final service = CryptoCoreService(storeDirectoryPath: dir.path);
    _dataOf(await service.createMasterKey('test password'));
    return _Device._(dir, service);
  }

  Future<void> close() async {
    await service.close();
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  }
}

void main() {
  setUpAll(initCryptoCoreForTests);

  late _Device a;
  late _Device b;
  late String invitation;

  setUp(() async {
    a = await _Device.open('a');
    b = await _Device.open('b');
    invitation = _dataOf(await a.service.createInvitation(_chatId)).content;
  });

  tearDown(() async {
    await a.close();
    await b.close();
  });

  Future<void> pair() async {
    final acceptance = _dataOf(
      await b.service.acceptInvitation(chatId: _chatId, invitation: invitation),
    ).content;
    _dataOf(
      await a.service
          .completeHandshake(chatId: _chatId, acceptance: acceptance),
    );
  }

  test('a new invitation is the protected kind; old-type checks read it',
      () async {
    expect(_dataOf(a.service.invitationIsProtected(invitation)), isTrue);
    expect(_dataOf(a.service.invitationCarriesPictures(invitation)), isTrue);
    expect(
      _failureOf(a.service.invitationIsProtected('not a blob')),
      CryptoCoreFailureType.unsupportedFormat,
    );
  });

  test(
      'a pending invitation is already protected, from the start; both '
      'sides are protected from the start once paired', () async {
    final pending = _dataOf(await a.service.pqStatus(_chatId));
    expect(pending.state, PqChatState.protected);
    expect(pending.fromStart, isTrue);

    await pair();

    for (final device in [a, b]) {
      final status = _dataOf(await device.service.pqStatus(_chatId));
      expect(status.state, PqChatState.protected);
      expect(status.fromStart, isTrue);
      expect(status.refusesClassical, isTrue);
      expect(status.epoch, greaterThanOrEqualTo(1));
      expect(status.checked, isFalse);
    }
    expect(
      _failureOf(
        await a.service.pqStatus('00000000-0000-4000-8000-000000000000'),
      ),
      CryptoCoreFailureType.unknownChat,
    );
  });

  test('the first message each way is protected and opens', () async {
    await pair();

    final fromB = _dataOf(
      await b.service.encryptText(chatId: _chatId, text: 'hello A'),
    );
    expect(_dataOf(b.service.blobIsProtected(fromB)), isTrue);
    // Stored rows keep the blob without `Fuzz/`.
    expect(
      _dataOf(b.service.blobIsProtected(fromB.substring('Fuzz/'.length))),
      isTrue,
    );
    expect(
      _dataOf(await a.service.decryptText(chatId: _chatId, blob: fromB)),
      'hello A',
    );

    final fromA = _dataOf(
      await a.service.encryptText(chatId: _chatId, text: 'hello B'),
    );
    expect(_dataOf(a.service.blobIsProtected(fromA)), isTrue);
    expect(
      _dataOf(await b.service.decryptText(chatId: _chatId, blob: fromA)),
      'hello B',
    );
  });

  test(
      'an already opened protected message still names its chat on peek '
      '(the receive there says already opened)', () async {
    await pair();
    final fromB = _dataOf(
      await b.service.encryptText(chatId: _chatId, text: 'once'),
    );

    final before = _dataOf(
      await a.service.peekPasted(text: fromB, chatIds: [_chatId]),
    );
    expect(before.kind, CryptoCorePeekKind.message);
    expect(before.chatId, _chatId);

    _dataOf(await a.service.decryptText(chatId: _chatId, blob: fromB));

    final after = _dataOf(
      await a.service.peekPasted(text: fromB, chatIds: [_chatId]),
    );
    expect(after.kind, CryptoCorePeekKind.message);
    expect(after.chatId, _chatId);
    expect(
      _failureOf(await a.service.decryptText(chatId: _chatId, blob: fromB)),
      CryptoCoreFailureType.replay,
    );
  });

  test(
      'the safety number is version 3 and the pictures version 4; a check '
      'counts only with the version on the screen', () async {
    await pair();
    final fromA = _dataOf(
      await a.service.encryptText(chatId: _chatId, text: 'reveal'),
    );
    _dataOf(await b.service.decryptText(chatId: _chatId, blob: fromA));

    final numberA = _dataOf(await a.service.safetyNumber(_chatId));
    final numberB = _dataOf(await b.service.safetyNumber(_chatId));
    expect(numberA.version, 3);
    expect(numberA.digits, numberB.digits);
    expect(_dataOf(await a.service.safetyPictures(_chatId)).version, 4);

    // Version 1 digits never confirm a chat created protected.
    expect(
      _failureOf(
        await a.service.markVerified(
          chatId: _chatId,
          verified: true,
          version: 1,
        ),
      ),
      CryptoCoreFailureType.internal,
    );
    expect(_dataOf(await a.service.isVerified(_chatId)), isFalse);

    _dataOf(
      await a.service.markVerified(
        chatId: _chatId,
        verified: true,
        version: numberA.version,
      ),
    );
    expect(_dataOf(await a.service.isVerified(_chatId)), isTrue);
    expect(_dataOf(await a.service.pqStatus(_chatId)).checked, isTrue);

    // "Different" / unmark clears both marks.
    _dataOf(
      await a.service.markVerified(
        chatId: _chatId,
        verified: false,
        version: numberA.version,
      ),
    );
    expect(_dataOf(await a.service.isVerified(_chatId)), isFalse);
    expect(_dataOf(await a.service.pqStatus(_chatId)).checked, isFalse);
  });

  test('same pictures on a chat created protected also confirm it', () async {
    await pair();
    final fromA = _dataOf(
      await a.service.encryptText(chatId: _chatId, text: 'reveal'),
    );
    _dataOf(await b.service.decryptText(chatId: _chatId, blob: fromA));

    _dataOf(await b.service.markVerifiedByPictures(_chatId));
    expect(_dataOf(await b.service.pqStatus(_chatId)).checked, isTrue);
  });

  test('a chat file is protected and its type reads as such', () async {
    await pair();
    final input = File(path.join(b.dir.path, 'note.txt'))
      ..writeAsStringSync('a small file');
    final output = path.join(b.dir.path, 'note.txt.fuzz');
    final handler = _dataOf(
      await b.service.encryptFileForChat(
        chatId: _chatId,
        inputPath: input.path,
        outputPath: output,
      ),
    );
    final events = await handler.progressStream.toList();
    expect(events.last.errorMessage, isNull);

    expect(_dataOf(await b.service.fileIsProtected(output)), isTrue);
    expect(
      _failureOf(await b.service.fileIsProtected(input.path)),
      isNot(CryptoCoreFailureType.internal),
    );
  });
}
