import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/lib.dart';

import '../../../helpers/crypto_core_test_init.dart';

T _dataOf<T>(CryptoCoreResponse<T> res) => (res as CryptoCoreSuccess<T>).data;

CryptoCoreFailureType _failureOf(CryptoCoreResponse<dynamic> res) =>
    (res as CryptoCoreFailure).type;

const _chatId = '6f1e9b2c-3d4a-4f5b-8c6d-7e8f9a0b1c2d';
const _password = 'quiet lantern river orbit maple 58!';

/// The biometric shortcut keeps a random secret and a key wrap, never a
/// password (security analysis round 1, 2026-12-21): the real core makes
/// the copy from an open store or an unlocked safe and opens from it.
void main() {
  setUpAll(initCryptoCoreForTests);

  late Directory storeDir;
  late CryptoCoreService service;
  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    storeDir = Directory.systemTemp.createTempSync('fuzzy_quick_unlock_');
    service = CryptoCoreService(storeDirectoryPath: storeDir.path);
  });

  tearDown(() async {
    await service.close();
    if (storeDir.existsSync()) storeDir.deleteSync(recursive: true);
  });

  test(
      'a quick-unlock copy opens the same store with no password; a stale '
      'secret, a broken wrap and the password itself open nothing', () async {
    final setup = _dataOf(await service.createMasterKey(_password));
    _dataOf(await service.createInvitation(_chatId));

    final copy = _dataOf(await service.createQuickUnlock());
    expect(copy.secret, matches(RegExp(r'^([A-Z2-7]{4}-){7}[A-Z2-7]{4}$')));
    expect(copy.secret, isNot(contains(_password)));
    expect(copy.wrap.length, 103, reason: '0x10: 6+16+9+24+48');
    expect(copy.wrap, isNot(setup.passwordWrap));

    await service.close();
    expect(
      _failureOf(await service.createQuickUnlock()),
      CryptoCoreFailureType.storeLocked,
    );

    expect(
      await service.openStoreWithQuickUnlock(
        wrap: copy.wrap,
        secret: copy.secret,
      ),
      isA<CryptoCoreSuccess<void>>(),
    );
    expect(service.isOpen, isTrue);
    // The same store key: the chat made before is there.
    expect(
      await service.currentInvitation(_chatId),
      isA<CryptoCoreSuccess<CryptoCoreInvitation>>(),
    );

    // A second copy is another secret; each opens only its own wrap.
    final second = _dataOf(await service.createQuickUnlock());
    expect(second.secret, isNot(copy.secret));
    await service.close();
    for (final secret in [second.secret, _password, '', 'AAAA']) {
      expect(
        _failureOf(
          await service.openStoreWithQuickUnlock(
            wrap: copy.wrap,
            secret: secret,
          ),
        ),
        CryptoCoreFailureType.wrongPassword,
        reason: 'secret "$secret"',
      );
    }
    final broken = Uint8List.fromList(copy.wrap)..[copy.wrap.length - 1] ^= 1;
    expect(
      _failureOf(
        await service.openStoreWithQuickUnlock(
          wrap: broken,
          secret: copy.secret,
        ),
      ),
      CryptoCoreFailureType.wrongPassword,
    );
    expect(service.isOpen, isFalse);

    // The password wrap is no quick-unlock wrap, and the secret is no
    // master password.
    expect(
      _failureOf(
        await service.openStoreWithQuickUnlock(
          wrap: setup.passwordWrap,
          secret: copy.secret,
        ),
      ),
      CryptoCoreFailureType.wrongPassword,
    );
    expect(
      _failureOf(
        await service.openStore(
          passwordWrap: setup.passwordWrap,
          storeWrap: setup.storeWrap,
          password: copy.secret,
        ),
      ),
      CryptoCoreFailureType.wrongPassword,
    );
    // And the password still opens the store.
    expect(
      await service.openStore(
        passwordWrap: setup.passwordWrap,
        storeWrap: setup.storeWrap,
        password: _password,
      ),
      isA<CryptoCoreSuccess<void>>(),
    );
  });

  test(
      "a safe's quick-unlock copy opens the safe and nothing else; a store "
      'copy opens no safe', () async {
    final setup = _dataOf(await service.createMasterKey(_password));
    final vault = _dataOf(
      await service.vaultInitWithMaster(
        passwordWrap: setup.passwordWrap,
        masterPassword: _password,
      ),
    );
    final note = Uint8List.fromList([1, 2, 3, 4]);
    final sealed = _dataOf(
      await service.vaultSeal(
        key: vault.key,
        itemId: 'item-1',
        version: 1,
        bytes: note,
      ),
    );

    final copy = _dataOf(
      await service.vaultCreateQuickUnlock(vault.key, wrapped: vault.wrapped),
    );
    expect(copy.secret, isNot(contains(_password)));
    await vault.key.close();
    expect(
      _failureOf(
        await service.vaultCreateQuickUnlock(
          vault.key,
          wrapped: vault.wrapped,
        ),
      ),
      CryptoCoreFailureType.storeLocked,
    );

    final key = _dataOf(
      await service.vaultUnlockWithQuickUnlock(
        wrap: copy.wrap,
        secret: copy.secret,
        wrapped: vault.wrapped,
      ),
    );
    expect(
      _dataOf(
        await service.vaultOpen(
          key: key,
          itemId: 'item-1',
          version: 1,
          blob: sealed,
        ),
      ),
      note,
    );
    await key.close();

    // The safe's wrapped key changed (a password switch, a recovery): the
    // copy made for the earlier one opens nothing (security analysis
    // round 2, 2026-12-22).
    final other = _dataOf(
      await service.vaultInitWithMaster(
        passwordWrap: setup.passwordWrap,
        masterPassword: _password,
      ),
    );
    expect(
      _failureOf(
        await service.vaultUnlockWithQuickUnlock(
          wrap: copy.wrap,
          secret: copy.secret,
          wrapped: other.wrapped,
        ),
      ),
      CryptoCoreFailureType.wrongPassword,
    );

    final storeCopy = _dataOf(await service.createQuickUnlock());
    expect(
      _failureOf(
        await service.vaultUnlockWithQuickUnlock(
          wrap: storeCopy.wrap,
          secret: storeCopy.secret,
          wrapped: vault.wrapped,
        ),
      ),
      CryptoCoreFailureType.wrongPassword,
    );
    await service.close();
    expect(
      _failureOf(
        await service.openStoreWithQuickUnlock(
          wrap: copy.wrap,
          secret: copy.secret,
        ),
      ),
      CryptoCoreFailureType.wrongPassword,
    );
  });
}
