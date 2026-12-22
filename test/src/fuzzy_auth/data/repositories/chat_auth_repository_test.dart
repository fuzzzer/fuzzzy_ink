import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:mocktail/mocktail.dart';

class MockMasterKeyLocalDataSource extends Mock
    implements MasterKeyLocalDataSource {}

class MockCryptoCoreService extends Mock implements CryptoCoreService {}

/// The keychain outlives a deleted app on iPhone and Mac: key blobs whose
/// store is gone are leftovers of an earlier install, so the device reads as
/// not set up and the first run starts (seen live on a reinstall, 2026-10-26).
void main() {
  late MockMasterKeyLocalDataSource localDataSource;

  final blobs = MasterKeyBlobs(
    passwordWrap: Uint8List.fromList([1]),
    storeWrap: Uint8List.fromList([2]),
  );

  setUp(() {
    localDataSource = MockMasterKeyLocalDataSource();
    when(() => localDataSource.hasAnyWrap()).thenAnswer((_) async => false);
  });

  ChatAuthRepository repository({
    Future<bool> Function()? storeExists,
    Future<bool> Function()? storeHasData,
  }) =>
      ChatAuthRepository(
        localDataSource: localDataSource,
        cryptoCoreService: MockCryptoCoreService(),
        storeExists: storeExists,
        storeHasData: storeHasData,
      );

  MasterKeyStatus? statusOf(CryptoCoreResponse<MasterKeyStatus> res) =>
      res is CryptoCoreSuccess<MasterKeyStatus> ? res.data : null;

  test('no blobs: not set up', () async {
    when(() => localDataSource.read()).thenAnswer((_) async => null);
    final res = await repository(storeExists: () async => true).status();
    expect(statusOf(res), MasterKeyStatus.notSetUp);
  });

  test('blobs and their store: ready', () async {
    when(() => localDataSource.read()).thenAnswer((_) async => blobs);
    final res = await repository(storeExists: () async => true).status();
    expect(statusOf(res), MasterKeyStatus.ready);
  });

  test('blobs without their store (a reinstall): not set up', () async {
    when(() => localDataSource.read()).thenAnswer((_) async => blobs);
    final res = await repository(storeExists: () async => false).status();
    expect(statusOf(res), MasterKeyStatus.notSetUp);
  });

  test('a store that cannot be checked counts as there', () async {
    when(() => localDataSource.read()).thenAnswer((_) async => blobs);
    final res = await repository(
      storeExists: () async => throw Exception('no access'),
    ).status();
    expect(statusOf(res), MasterKeyStatus.ready);
  });

  test('no check given (tests): blobs are ready', () async {
    when(() => localDataSource.read()).thenAnswer((_) async => blobs);
    expect(statusOf(await repository().status()), MasterKeyStatus.ready);
  });

  group('blobs gone beside chats or a vault (security analysis round 1)', () {
    test('keys missing, never a first run', () async {
      when(() => localDataSource.read()).thenAnswer((_) async => null);
      when(() => localDataSource.hasLegacyKey()).thenAnswer((_) async => false);
      final res = await repository(storeHasData: () async => true).status();
      expect(statusOf(res), MasterKeyStatus.keysMissing);
    });

    test('data that cannot be checked counts as there', () async {
      when(() => localDataSource.read()).thenAnswer((_) async => null);
      when(() => localDataSource.hasLegacyKey()).thenAnswer((_) async => false);
      final res = await repository(
        storeHasData: () async => throw Exception('no access'),
      ).status();
      expect(statusOf(res), MasterKeyStatus.keysMissing);
    });

    test("an earlier build's own key explains the leftovers: first run",
        () async {
      when(() => localDataSource.read()).thenAnswer((_) async => null);
      when(() => localDataSource.hasLegacyKey()).thenAnswer((_) async => true);
      final res = await repository(storeHasData: () async => true).status();
      expect(statusOf(res), MasterKeyStatus.notSetUp);
    });

    test('nothing here: a true first run', () async {
      when(() => localDataSource.read()).thenAnswer((_) async => null);
      final res = await repository(storeHasData: () async => false).status();
      expect(statusOf(res), MasterKeyStatus.notSetUp);
      verifyNever(() => localDataSource.hasLegacyKey());
    });

    test('a storage read error is io, never "no data"', () async {
      when(() => localDataSource.read())
          .thenThrow(PlatformException(code: 'Exception'));
      final res = await repository(storeHasData: () async => true).status();
      expect(res, isA<CryptoCoreFailure<MasterKeyStatus>>());
      expect(
        (res as CryptoCoreFailure<MasterKeyStatus>).type,
        CryptoCoreFailureType.io,
      );
    });
  });

  // Security analysis round 2 (2026-12-22): on Android, Linux and Windows
  // the "old" storage is the current one, so a device that lost one wrap
  // was read as an earlier test version and the first run erased it.
  group('a set of wraps that lost a part, beside chats or a vault', () {
    tearDown(() => debugDefaultTargetPlatformOverride = null);

    test('is keys missing even where an earlier build left a key', () async {
      when(() => localDataSource.read()).thenAnswer((_) async => null);
      when(() => localDataSource.hasAnyWrap()).thenAnswer((_) async => true);
      when(() => localDataSource.hasLegacyKey()).thenAnswer((_) async => true);
      final res = await repository(storeHasData: () async => true).status();
      expect(statusOf(res), MasterKeyStatus.keysMissing);
    });

    test('with no data on disk it is a half-written first run: not set up',
        () async {
      when(() => localDataSource.read()).thenAnswer((_) async => null);
      when(() => localDataSource.hasAnyWrap()).thenAnswer((_) async => true);
      final res = await repository(storeHasData: () async => false).status();
      expect(statusOf(res), MasterKeyStatus.notSetUp);
    });

    test('a wrap check that fails is io, never a first run', () async {
      when(() => localDataSource.read()).thenAnswer((_) async => null);
      when(() => localDataSource.hasAnyWrap())
          .thenThrow(PlatformException(code: 'Exception'));
      final res = await repository(storeHasData: () async => true).status();
      expect(res, isA<CryptoCoreFailure<MasterKeyStatus>>());
    });

    const password = MasterKeyLocalDataSource.passwordWrapKey;
    const store = MasterKeyLocalDataSource.storeWrapKey;
    const recovery = MasterKeyLocalDataSource.recoveryWrapKey;
    const lock = MasterKeyLocalDataSource.recoveryLockKey;

    for (final platform in [
      TargetPlatform.android,
      TargetPlatform.linux,
      TargetPlatform.windows,
    ]) {
      for (final (lost, left) in [
        ('the password wrap', [store, recovery, lock]),
        ('the store wrap', [password, recovery, lock]),
        ('both, the recovery wrap left', [recovery]),
      ]) {
        test(
            '${platform.name}, the real storage code, lost $lost: keys '
            'missing, no earlier build seen', () async {
          debugDefaultTargetPlatformOverride = platform;
          FlutterSecureStorage.setMockInitialValues({
            for (final key in left) key: 'AQ==',
          });
          final real = MasterKeyLocalDataSource();
          expect(await real.read(), isNull);
          expect(await real.hasLegacyKey(), isFalse);
          final res = await ChatAuthRepository(
            localDataSource: real,
            cryptoCoreService: MockCryptoCoreService(),
            storeHasData: () async => true,
          ).status();
          expect(statusOf(res), MasterKeyStatus.keysMissing);
        });
      }
    }

    test(
        'the recovery key still works when only the password wrap is lost: '
        'the store wrap and the recovery wrap are enough', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      FlutterSecureStorage.setMockInitialValues({
        store: 'Ag==',
        recovery: 'Aw==',
      });
      final core = MockCryptoCoreService();
      final newWrap = Uint8List.fromList([9]);
      when(
        () => core.recoverMasterPassword(
          recoveryWrap: Uint8List.fromList([3]),
          storeWrap: Uint8List.fromList([2]),
          recoveryKey: 'the key',
          newPassword: 'a new password',
        ),
      ).thenAnswer((_) async => CryptoCoreSuccess(newWrap));
      final real = MasterKeyLocalDataSource();
      final repo = ChatAuthRepository(
        localDataSource: real,
        cryptoCoreService: core,
        storeHasData: () async => true,
      );
      expect(statusOf(await repo.status()), MasterKeyStatus.keysMissing);
      final has = await repo.hasRecoveryKey();
      expect(has is CryptoCoreSuccess<bool> && has.data, isTrue);

      final res = await repo.recover(
        recoveryKey: 'the key',
        newPassword: 'a new password',
      );

      expect(res, isA<CryptoCoreSuccess<void>>());
      expect((await real.read())!.passwordWrap, newWrap);
      expect(statusOf(await repo.status()), MasterKeyStatus.ready);
    });

    test('without the store wrap or the recovery wrap no recovery is offered',
        () async {
      FlutterSecureStorage.setMockInitialValues({
        password: 'AQ==',
        lock: 'BA==',
      });
      final repo = ChatAuthRepository(
        localDataSource: MasterKeyLocalDataSource(),
        cryptoCoreService: MockCryptoCoreService(),
      );
      final has = await repo.hasRecoveryKey();
      expect(has is CryptoCoreSuccess<bool> && has.data, isFalse);
      final res = await repo.recover(recoveryKey: 'k', newPassword: 'p');
      expect(
        (res as CryptoCoreFailure<void>).type,
        CryptoCoreFailureType.wrongPassword,
      );
    });
  });
}
