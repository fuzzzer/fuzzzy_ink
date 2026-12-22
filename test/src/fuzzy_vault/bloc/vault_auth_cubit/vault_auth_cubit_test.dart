import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/lib.dart';
import 'package:mocktail/mocktail.dart';

// ---------------------------------------------------------------------------
// Mocks
// ---------------------------------------------------------------------------

class MockVaultCryptoRepository extends Mock implements VaultCryptoRepository {}

class MockVaultRepository extends Mock implements VaultRepository {}

class MockBiometricAuthRepository extends Mock
    implements BiometricAuthRepository {}

class MockVaultKey extends Mock implements VaultKey {}

class MockAppLockThrottleRepository extends Mock
    implements AppLockThrottleRepository {}

// ---------------------------------------------------------------------------
// Helpers
// ---------------------------------------------------------------------------

final _metadata = VaultMetadata(
  vaultId: 'vault-1',
  verificationToken: 'd3JhcHBlZA==',
  createdAt: DateTime(2026),
  lastUnlockedAt: DateTime(2026),
);

/// What the core makes for the safe's biometric shortcut: a random secret
/// and the vault key's wrap under it. Never a password.
final _quickUnlock = CryptoCoreQuickUnlock(
  secret: 'ABCD-EFGH-JKLM-NPQR-STUV-WXYZ-2345-6789',
  wrap: Uint8List.fromList([7, 8, 9]),
);

/// The same, as the device gives it back after its biometric check.
final _quickUnlockRead = BiometricSecret(
  secret: _quickUnlock.secret,
  wrap: _quickUnlock.wrap,
);

void main() {
  late MockVaultCryptoRepository mockCryptoRepo;
  late MockVaultRepository mockVaultRepo;
  late MockBiometricAuthRepository mockBiometricRepo;
  late MockVaultKey key;
  late MockAppLockThrottleRepository mockThrottle;
  var throttle = AppLockThrottleData.none;

  setUpAll(() {
    registerFallbackValue(_metadata);
    registerFallbackValue(BiometricScope.vault);
    registerFallbackValue(_quickUnlock);
    registerFallbackValue(Uint8List(0));
    registerFallbackValue(AppLockThrottleData.none);
  });

  setUp(() {
    mockCryptoRepo = MockVaultCryptoRepository();
    mockVaultRepo = MockVaultRepository();
    mockBiometricRepo = MockBiometricAuthRepository();
    key = MockVaultKey();
    mockThrottle = MockAppLockThrottleRepository();
    throttle = AppLockThrottleData.none;
    when(() => mockThrottle.read()).thenAnswer((_) async => throttle);
    when(() => mockThrottle.save(any())).thenAnswer((invocation) async {
      throttle = invocation.positionalArguments.first as AppLockThrottleData;
    });
    when(() => mockThrottle.clear()).thenAnswer((_) async {
      throttle = AppLockThrottleData.none;
    });

    when(() => key.close()).thenAnswer((_) async {});
    when(() => key.dispose()).thenReturn(null);
    when(() => mockVaultRepo.getMetadata())
        .thenAnswer((_) async => VaultSuccess(_metadata));
    when(() => mockVaultRepo.saveMetadata(any()))
        .thenAnswer((_) async => const VaultSuccess(null));
    when(() => mockBiometricRepo.checkOutdatedCopy(any()))
        .thenAnswer((_) async => OutdatedBiometricCopy.none);
    when(() => mockCryptoRepo.hasRecoveryKey()).thenAnswer((_) async => true);
    when(() => mockCryptoRepo.hasRecoveryCopy()).thenAnswer((_) async => true);
    when(() => mockCryptoRepo.dropRecoveryCopy())
        .thenAnswer((_) async => const VaultSuccess(null));
  });

  VaultAuthCubit buildCubit() => VaultAuthCubit(
        cryptoRepository: mockCryptoRepo,
        vaultRepository: mockVaultRepo,
        biometricAuthRepository: mockBiometricRepo,
        appLockThrottleRepository: mockThrottle,
      );

  // -----------------------------------------------------------------------
  // checkVaultStatus: an unfinished move never offers a new vault
  // -----------------------------------------------------------------------
  group('checkVaultStatus', () {
    blocTest<VaultAuthCubit, VaultAuthState>(
      'an unfinished move says so instead of offering to create a vault',
      setUp: () {
        when(() => mockVaultRepo.getMetadata()).thenAnswer(
          (_) async => const VaultFailure(VaultFailureType.vaultMoveUnfinished),
        );
      },
      build: buildCubit,
      act: (cubit) => cubit.checkVaultStatus(),
      expect: () => [
        isA<VaultAuthState>()
            .having((s) => s.status, 'status', StateStatus.loading),
        isA<VaultAuthState>()
            .having(
              (s) => s.authState,
              'authState',
              VaultAuthEnum.moveUnfinished,
            )
            .having((s) => s.biometricEnabled, 'biometricEnabled', isFalse),
      ],
      verify: (_) {
        verifyNever(() => mockBiometricRepo.isEnabled(any()));
      },
    );

    blocTest<VaultAuthCubit, VaultAuthState>(
      'no vault anywhere still offers to create one',
      setUp: () {
        when(() => mockVaultRepo.getMetadata()).thenAnswer(
          (_) async => const VaultFailure(VaultFailureType.vaultNotInitialized),
        );
      },
      build: buildCubit,
      act: (cubit) => cubit.checkVaultStatus(),
      expect: () => [
        isA<VaultAuthState>()
            .having((s) => s.status, 'status', StateStatus.loading),
        isA<VaultAuthState>()
            .having((s) => s.authState, 'authState', VaultAuthEnum.noVault),
      ],
    );
  });

  // -----------------------------------------------------------------------
  // createVault
  // -----------------------------------------------------------------------
  group('createVault', () {
    blocTest<VaultAuthCubit, VaultAuthState>(
      'initializes, saves the metadata, unlocks and carries the handle',
      setUp: () {
        when(() => mockCryptoRepo.initializeVault('pw'))
            .thenAnswer((_) async => VaultSuccess(_metadata));
        when(() => mockCryptoRepo.unlock('pw', _metadata))
            .thenAnswer((_) async => VaultSuccess(key));
      },
      build: buildCubit,
      act: (cubit) => cubit.createVault('pw'),
      expect: () => [
        isA<VaultAuthState>()
            .having((s) => s.status, 'status', StateStatus.loading),
        isA<VaultAuthState>()
            .having((s) => s.status, 'status', StateStatus.success)
            .having((s) => s.authState, 'authState', VaultAuthEnum.unlocked)
            .having((s) => s.masterKey, 'masterKey', same(key)),
      ],
      verify: (_) {
        verifyInOrder([
          () => mockCryptoRepo.initializeVault('pw'),
          () => mockVaultRepo.saveMetadata(_metadata),
          () => mockCryptoRepo.unlock('pw', _metadata),
        ]);
        verifyNever(() => key.close());
      },
    );

    blocTest<VaultAuthCubit, VaultAuthState>(
      'a weak password fails before anything is saved',
      setUp: () {
        when(() => mockCryptoRepo.initializeVault('weak')).thenAnswer(
          (_) async => const VaultFailure(VaultFailureType.weakPassword),
        );
      },
      build: buildCubit,
      act: (cubit) => cubit.createVault('weak'),
      expect: () => [
        isA<VaultAuthState>()
            .having((s) => s.status, 'status', StateStatus.loading),
        isA<VaultAuthState>()
            .having((s) => s.status, 'status', StateStatus.failed)
            .having(
              (s) => s.failureType,
              'failureType',
              VaultFailureType.weakPassword,
            )
            .having((s) => s.masterKey, 'masterKey', isNull),
      ],
      verify: (_) {
        verifyNever(() => mockVaultRepo.saveMetadata(any()));
        verifyNever(() => mockCryptoRepo.unlock(any(), any()));
      },
    );
  });

  // -----------------------------------------------------------------------
  // unlock
  // -----------------------------------------------------------------------
  group('unlock', () {
    blocTest<VaultAuthCubit, VaultAuthState>(
      'emits [unlocking, unlocked] with the handle from the repository',
      setUp: () {
        when(() => mockCryptoRepo.unlock('pw', _metadata))
            .thenAnswer((_) async => VaultSuccess(key));
      },
      build: buildCubit,
      act: (cubit) => cubit.unlock('pw'),
      expect: () => [
        isA<VaultAuthState>()
            .having((s) => s.status, 'status', StateStatus.loading)
            .having((s) => s.authState, 'authState', VaultAuthEnum.unlocking),
        isA<VaultAuthState>()
            .having((s) => s.status, 'status', StateStatus.success)
            .having((s) => s.authState, 'authState', VaultAuthEnum.unlocked)
            .having((s) => s.masterKey, 'masterKey', same(key)),
      ],
      verify: (_) {
        verify(() => mockVaultRepo.saveMetadata(any())).called(1);
      },
    );

    blocTest<VaultAuthCubit, VaultAuthState>(
      'a wrong password stays locked with incorrectMasterPassword',
      setUp: () {
        when(() => mockCryptoRepo.unlock('nope', _metadata)).thenAnswer(
          (_) async =>
              const VaultFailure(VaultFailureType.incorrectMasterPassword),
        );
      },
      build: buildCubit,
      act: (cubit) => cubit.unlock('nope'),
      expect: () => [
        isA<VaultAuthState>()
            .having((s) => s.authState, 'authState', VaultAuthEnum.unlocking),
        isA<VaultAuthState>()
            .having((s) => s.status, 'status', StateStatus.failed)
            .having((s) => s.authState, 'authState', VaultAuthEnum.locked)
            .having(
              (s) => s.failureType,
              'failureType',
              VaultFailureType.incorrectMasterPassword,
            )
            .having((s) => s.masterKey, 'masterKey', isNull),
      ],
      verify: (_) {
        verifyNever(() => mockVaultRepo.saveMetadata(any()));
      },
    );
  });

  // -----------------------------------------------------------------------
  // lock
  // -----------------------------------------------------------------------
  group('lock', () {
    blocTest<VaultAuthCubit, VaultAuthState>(
      'closes and disposes the handle, then emits locked without a key',
      setUp: () {
        when(() => mockCryptoRepo.unlock('pw', _metadata))
            .thenAnswer((_) async => VaultSuccess(key));
      },
      build: buildCubit,
      act: (cubit) async {
        await cubit.unlock('pw');
        await cubit.lock();
      },
      skip: 2,
      expect: () => [
        isA<VaultAuthState>()
            .having((s) => s.status, 'status', StateStatus.success)
            .having((s) => s.authState, 'authState', VaultAuthEnum.locked)
            .having((s) => s.masterKey, 'masterKey', isNull),
      ],
      verify: (_) {
        verifyInOrder([
          key.close,
          key.dispose,
        ]);
      },
    );

    blocTest<VaultAuthCubit, VaultAuthState>(
      'locking without a key touches no handle',
      build: buildCubit,
      seed: () => const VaultAuthState(authState: VaultAuthEnum.locked),
      act: (cubit) => cubit.lock(),
      expect: () => [
        isA<VaultAuthState>()
            .having((s) => s.authState, 'authState', VaultAuthEnum.locked)
            .having((s) => s.masterKey, 'masterKey', isNull),
      ],
      verify: (_) {
        verifyNever(() => key.close());
      },
    );
  });

  // -----------------------------------------------------------------------
  // The whole app locks the vault too; a vault that does not exist stays so
  // -----------------------------------------------------------------------
  group('lock without a vault', () {
    blocTest<VaultAuthCubit, VaultAuthState>(
      'keeps noVault, so the create page still shows after an app lock',
      build: buildCubit,
      seed: () => const VaultAuthState(authState: VaultAuthEnum.noVault),
      act: (cubit) => cubit.lock(),
      expect: () => [
        isA<VaultAuthState>()
            .having((s) => s.authState, 'authState', VaultAuthEnum.noVault),
      ],
    );
  });

  // -----------------------------------------------------------------------
  // The master password opens the vault by default; a vault under the master
  // key shares the app lock's wrong-password wait
  // -----------------------------------------------------------------------
  group('master password', () {
    test('the vault auto-lock is a constant, not a vault.meta value', () {
      expect(VaultAuthCubit.autoLockAfter, const Duration(minutes: 5));
    });

    test('a wrong master password counts toward the app lock wait', () async {
      when(() => mockCryptoRepo.unlock('nope', _metadata)).thenAnswer(
        (_) async =>
            const VaultFailure(VaultFailureType.incorrectMasterPassword),
      );
      final cubit = buildCubit();
      await cubit.unlock('nope');
      expect(throttle.failedAttempts, 1);
      await cubit.close();
    });

    test('a running wait refuses the attempt without trying it', () async {
      throttle = AppLockThrottleData(
        failedAttempts: 9,
        lockedUntil: DateTime.now().add(const Duration(minutes: 5)),
      );
      final cubit = buildCubit();
      await cubit.unlock('pw');
      expect(cubit.state.failureType, VaultFailureType.tooManyAttempts);
      verifyNever(() => mockCryptoRepo.unlock(any(), any()));
      await cubit.close();
    });

    test('the right master password clears the count', () async {
      throttle = const AppLockThrottleData(failedAttempts: 2);
      when(() => mockCryptoRepo.unlock('pw', _metadata))
          .thenAnswer((_) async => VaultSuccess(key));
      final cubit = buildCubit();
      await cubit.unlock('pw');
      expect(cubit.state.authState, VaultAuthEnum.unlocked);
      expect(throttle.failedAttempts, 0);
      await cubit.close();
    });

    test('a first open with a wrong master password counts too', () async {
      when(() => mockCryptoRepo.initializeVault('nope')).thenAnswer(
        (_) async =>
            const VaultFailure(VaultFailureType.incorrectMasterPassword),
      );
      final cubit = buildCubit();
      await cubit.createVault('nope');
      expect(throttle.failedAttempts, 1);
      expect(
        cubit.state.failureType,
        VaultFailureType.incorrectMasterPassword,
      );
      await cubit.close();
    });

    test('a running wait refuses a first open without trying it', () async {
      throttle = AppLockThrottleData(
        failedAttempts: 5,
        lockedUntil: DateTime.now().add(const Duration(seconds: 30)),
      );
      final cubit = buildCubit();
      await cubit.createVault('pw');
      expect(cubit.state.failureType, VaultFailureType.tooManyAttempts);
      verifyNever(() => mockCryptoRepo.initializeVault(any()));
      await cubit.close();
    });

    test('the wait left is read from the shared count', () async {
      final now = DateTime(2026, 10, 26, 12);
      throttle = AppLockThrottleData(
        failedAttempts: 5,
        lockedUntil: now.add(const Duration(seconds: 30)),
      );
      final cubit = VaultAuthCubit(
        cryptoRepository: mockCryptoRepo,
        vaultRepository: mockVaultRepo,
        biometricAuthRepository: mockBiometricRepo,
        appLockThrottleRepository: mockThrottle,
        now: () => now.add(const Duration(seconds: 12)),
      );
      expect(await cubit.lockoutRemaining(), const Duration(seconds: 18));
      cubit.emit(const VaultAuthState(usesOwnPassword: true));
      expect(await cubit.lockoutRemaining(), Duration.zero);
      await cubit.close();
    });

    test(
        'a vault with its own password has its own count and wait (security '
        'review 2026-10-26)', () async {
      FlutterSecureStorage.setMockInitialValues({});
      final wall = DateTime(2026, 10, 26, 12);
      final ownCount = VaultPasswordThrottleRepository(
        localDataSource: AppLockThrottleLocalDataSource(
          key: AppLockThrottleLocalDataSource.vaultPasswordKey,
        ),
        now: () => wall,
        bootClock: () => const Duration(hours: 1),
      );
      when(() => mockCryptoRepo.unlock('nope', _metadata)).thenAnswer(
        (_) async =>
            const VaultFailure(VaultFailureType.incorrectMasterPassword),
      );
      final cubit = VaultAuthCubit(
        cryptoRepository: mockCryptoRepo,
        vaultRepository: mockVaultRepo,
        biometricAuthRepository: mockBiometricRepo,
        appLockThrottleRepository: mockThrottle,
        vaultPasswordThrottleRepository: ownCount,
        now: () => wall,
      )..emit(const VaultAuthState(usesOwnPassword: true));
      for (var i = 0; i < AppLockThrottleData.freeAttempts; i++) {
        await cubit.unlock('nope');
      }
      expect(await cubit.lockoutRemaining(), const Duration(seconds: 30));
      await cubit.unlock('nope');
      expect(cubit.state.failureType, VaultFailureType.tooManyAttempts);
      verify(() => mockCryptoRepo.unlock('nope', _metadata)).called(5);
      verifyNever(() => mockThrottle.save(any()));
      await cubit.close();
    });

    test('a vault with its own password is outside the app lock count',
        () async {
      when(() => mockCryptoRepo.unlock('nope', _metadata)).thenAnswer(
        (_) async =>
            const VaultFailure(VaultFailureType.incorrectMasterPassword),
      );
      final cubit = buildCubit()
        ..emit(const VaultAuthState(usesOwnPassword: true));
      await cubit.unlock('nope');
      verifyNever(() => mockThrottle.save(any()));
      await cubit.close();
    });

    test(
        'switching to an own password moves the vault to the new key, locks '
        'the vault and hands back the new recovery key, which replaces the '
        'old one only when kept (security review 2026-10-26, security '
        'analysis round 1)', () async {
      final previous = MockVaultKey();
      final next = MockVaultKey();
      for (final k in [previous, next]) {
        when(k.close).thenAnswer((_) async {});
        when(k.dispose).thenReturn(null);
      }
      final changed = CryptoCoreVaultOwnPassword(
        previous: previous,
        key: next,
        wrapped: Uint8List.fromList([1, 2, 3]),
        recovery: CryptoCoreRecoveryKey(
          recoveryKey: 'AAAA-BBBB',
          recoveryWrap: Uint8List.fromList([4]),
          recoveryLock: Uint8List.fromList([5]),
        ),
        vaultRecovery: Uint8List.fromList([6]),
      );
      when(
        () => mockCryptoRepo.useOwnPassword(
          masterPassword: 'master',
          newPassword: 'Vault-Only-9',
          metadata: _metadata,
        ),
      ).thenAnswer((_) async => VaultSuccess(changed));
      VaultMetadata? moved;
      when(
        () => mockVaultRepo.rekey(
          previous: previous,
          key: next,
          metadata: any(named: 'metadata'),
          beforeCommit: any(named: 'beforeCommit'),
        ),
      ).thenAnswer((invocation) async {
        moved = invocation.namedArguments[#metadata] as VaultMetadata;
        final beforeCommit = invocation.namedArguments[#beforeCommit]
            as Future<VaultFailureType?> Function()?;
        expect(await beforeCommit!(), isNull);
        return const VaultSuccess(null);
      });
      when(() => mockCryptoRepo.endRecoveryKey())
          .thenAnswer((_) async => const VaultSuccess(null));
      when(() => mockBiometricRepo.disable(any())).thenAnswer((_) async {});

      final cubit = buildCubit()
        ..emit(
          VaultAuthState(authState: VaultAuthEnum.unlocked, masterKey: key),
        );
      final result = await cubit.useOwnPassword(
        masterPassword: 'master',
        newPassword: 'Vault-Only-9',
      );

      expect(result.failure, isNull);
      expect(result.recovery?.recoveryKey, 'AAAA-BBBB');
      expect(result.recovery?.vaultRecovery, [6]);
      expect(moved?.verificationToken, base64Encode([1, 2, 3]));
      expect(moved?.vaultId, _metadata.vaultId);
      expect(cubit.state.usesOwnPassword, isTrue);
      expect(cubit.state.authState, VaultAuthEnum.locked);
      expect(cubit.state.recoverable, isFalse, reason: 'until it is kept');
      verify(key.close).called(1);
      verify(previous.close).called(1);
      verify(next.close).called(1);
      verify(() => mockCryptoRepo.dropRecoveryCopy()).called(1);
      // The old recovery key stays until the new one is kept or skipped
      // (security analysis round 1): keeping replaces it.
      verifyNever(() => mockCryptoRepo.endRecoveryKey());
      verify(() => mockBiometricRepo.disable(BiometricScope.vault)).called(1);
      verifyNever(() => mockVaultRepo.saveMetadata(any()));

      final pending = result.recovery!;
      when(() => mockCryptoRepo.keepRecoveryKey(pending))
          .thenAnswer((_) async => const VaultSuccess(null));
      expect(await cubit.keepRecoveryKey(pending), isNull);
      expect(cubit.state.recoverable, isTrue);
      verifyNever(() => mockCryptoRepo.endRecoveryKey());

      // Skipping instead ends the old key too.
      expect(await cubit.skipRecoveryKey(), isNull);
      verify(() => mockCryptoRepo.endRecoveryKey()).called(1);
      await cubit.close();
    });

    group(
        'the quick-unlock copy and the own-password switch (security '
        'analysis round 2, 2026-12-22)', () {
      late MockVaultKey previous;
      late MockVaultKey next;

      setUp(() {
        previous = MockVaultKey();
        next = MockVaultKey();
        for (final k in [previous, next]) {
          when(k.close).thenAnswer((_) async {});
          when(k.dispose).thenReturn(null);
        }
        when(
          () => mockCryptoRepo.useOwnPassword(
            masterPassword: 'master',
            newPassword: 'Vault-Only-9',
            metadata: _metadata,
          ),
        ).thenAnswer(
          (_) async => VaultSuccess(
            CryptoCoreVaultOwnPassword(
              previous: previous,
              key: next,
              wrapped: Uint8List.fromList([1, 2, 3]),
              recovery: CryptoCoreRecoveryKey(
                recoveryKey: 'AAAA-BBBB',
                recoveryWrap: Uint8List.fromList([4]),
                recoveryLock: Uint8List.fromList([5]),
              ),
              vaultRecovery: Uint8List.fromList([6]),
            ),
          ),
        );
      });

      /// The move as the repository runs it: the step before the commit
      /// decides whether anything changes.
      void rekeyRunsBeforeCommit({void Function()? atCommit}) {
        when(
          () => mockVaultRepo.rekey(
            previous: previous,
            key: next,
            metadata: any(named: 'metadata'),
            beforeCommit: any(named: 'beforeCommit'),
          ),
        ).thenAnswer((invocation) async {
          final beforeCommit = invocation.namedArguments[#beforeCommit]
              as Future<VaultFailureType?> Function()?;
          final refused = await beforeCommit!();
          if (refused != null) return VaultFailure(refused);
          atCommit?.call();
          return const VaultSuccess(null);
        });
      }

      test('it is dropped before the switch commits, not after', () async {
        var droppedAtCommit = false;
        var drops = 0;
        when(() => mockBiometricRepo.disable(BiometricScope.vault))
            .thenAnswer((_) async => drops++);
        rekeyRunsBeforeCommit(atCommit: () => droppedAtCommit = drops == 1);
        final cubit = buildCubit()
          ..emit(const VaultAuthState(biometricEnabled: true));

        final result = await cubit.useOwnPassword(
          masterPassword: 'master',
          newPassword: 'Vault-Only-9',
        );

        expect(droppedAtCommit, isTrue);
        expect(drops, 1, reason: 'nothing after the commit can throw');
        expect(result.failure, isNull);
        expect(result.recovery?.recoveryKey, 'AAAA-BBBB');
        expect(cubit.state.biometricEnabled, isFalse);
        await cubit.close();
      });

      test(
          'a copy that cannot be dropped stops the switch before anything '
          'changed', () async {
        when(() => mockBiometricRepo.disable(BiometricScope.vault))
            .thenThrow(Exception('storage busy'));
        var committed = false;
        rekeyRunsBeforeCommit(atCommit: () => committed = true);
        final cubit = buildCubit()
          ..emit(const VaultAuthState(biometricEnabled: true));

        final result = await cubit.useOwnPassword(
          masterPassword: 'master',
          newPassword: 'Vault-Only-9',
        );

        expect(committed, isFalse);
        expect(result.failure, VaultFailureType.storageWriteError);
        expect(result.recovery, isNull);
        expect(cubit.state.usesOwnPassword, isFalse);
        expect(cubit.state.biometricEnabled, isTrue);
        await cubit.close();
      });

      test(
          'a switch that failed after the copy went says quick unlock is '
          'off', () async {
        when(() => mockBiometricRepo.disable(BiometricScope.vault))
            .thenAnswer((_) async {});
        when(
          () => mockVaultRepo.rekey(
            previous: previous,
            key: next,
            metadata: any(named: 'metadata'),
            beforeCommit: any(named: 'beforeCommit'),
          ),
        ).thenAnswer((invocation) async {
          final beforeCommit = invocation.namedArguments[#beforeCommit]
              as Future<VaultFailureType?> Function()?;
          expect(await beforeCommit!(), isNull);
          return const VaultFailure(VaultFailureType.storageWriteError);
        });
        final cubit = buildCubit()
          ..emit(const VaultAuthState(biometricEnabled: true));

        final result = await cubit.useOwnPassword(
          masterPassword: 'master',
          newPassword: 'Vault-Only-9',
        );

        expect(result.failure, VaultFailureType.storageWriteError);
        expect(cubit.state.biometricEnabled, isFalse);
        await cubit.close();
      });

      test(
          "quick unlock reads the safe's wrapped key fresh, right before "
          'the copy is tried, and hands it to the core', () async {
        final current = _metadata.copyWith(verificationToken: 'bmV3');
        when(() => mockVaultRepo.getMetadata())
            .thenAnswer((_) async => VaultSuccess(current));
        when(() => mockBiometricRepo.readSecret(BiometricScope.vault))
            .thenAnswer((_) async => _quickUnlockRead);
        when(
          () => mockCryptoRepo.unlockWithQuickUnlock(
            wrap: any(named: 'wrap'),
            secret: any(named: 'secret'),
            metadata: any(named: 'metadata'),
          ),
        ).thenAnswer((_) async => const VaultSuccess<VaultKey?>(null));
        when(() => mockBiometricRepo.disable(any())).thenAnswer((_) async {});
        final cubit = buildCubit()
          ..emit(const VaultAuthState().copyWith(biometricEnabled: true));

        await cubit.unlockWithBiometrics();

        verifyInOrder([
          () => mockBiometricRepo.readSecret(BiometricScope.vault),
          () => mockVaultRepo.getMetadata(),
          () => mockCryptoRepo.unlockWithQuickUnlock(
                wrap: _quickUnlock.wrap,
                secret: _quickUnlock.secret,
                metadata: current,
              ),
        ]);
        // A copy made for an earlier wrapped key opens nothing: it is
        // dropped and the safe stays locked.
        expect(cubit.state.authState, VaultAuthEnum.locked);
        expect(cubit.state.biometricEnabled, isFalse);
        expect(cubit.state.masterKey, isNull);
        await cubit.close();
      });

      test('a lock keeps a copy an older version left waiting', () async {
        final cubit = buildCubit()
          ..emit(
            const VaultAuthState(
              authState: VaultAuthEnum.locked,
              biometricEnabled: true,
              biometricLegacy: true,
            ),
          );
        await cubit.lock();
        expect(cubit.state.biometricLegacy, isTrue);
        expect(cubit.state.biometricEnabled, isTrue);
        await cubit.close();
      });
    });

    test('a failed move keeps the old vault and shows no recovery key',
        () async {
      final previous = MockVaultKey();
      final next = MockVaultKey();
      for (final k in [previous, next]) {
        when(k.close).thenAnswer((_) async {});
        when(k.dispose).thenReturn(null);
      }
      when(
        () => mockCryptoRepo.useOwnPassword(
          masterPassword: 'master',
          newPassword: 'Vault-Only-9',
          metadata: _metadata,
        ),
      ).thenAnswer(
        (_) async => VaultSuccess(
          CryptoCoreVaultOwnPassword(
            previous: previous,
            key: next,
            wrapped: Uint8List(1),
            recovery: CryptoCoreRecoveryKey(
              recoveryKey: 'K',
              recoveryWrap: Uint8List(1),
              recoveryLock: Uint8List(1),
            ),
            vaultRecovery: Uint8List(1),
          ),
        ),
      );
      when(
        () => mockVaultRepo.rekey(
          previous: previous,
          key: next,
          metadata: any(named: 'metadata'),
          beforeCommit: any(named: 'beforeCommit'),
        ),
      ).thenAnswer(
        (_) async => const VaultFailure(VaultFailureType.storageWriteError),
      );
      final cubit = buildCubit();
      final result = await cubit.useOwnPassword(
        masterPassword: 'master',
        newPassword: 'Vault-Only-9',
      );
      expect(result.failure, VaultFailureType.storageWriteError);
      expect(result.recovery, isNull);
      expect(cubit.state.usesOwnPassword, isFalse);
      verify(previous.close).called(1);
      verify(next.close).called(1);
      verifyNever(() => mockCryptoRepo.endRecoveryKey());
      await cubit.close();
    });

    test('switching back to the master password drops the recovery copy',
        () async {
      when(
        () => mockCryptoRepo.useMasterPassword(
          vaultPassword: 'Vault-Only-9',
          masterPassword: 'master',
          metadata: _metadata,
        ),
      ).thenAnswer((_) async => VaultSuccess(_metadata));
      when(() => mockBiometricRepo.disable(any())).thenAnswer((_) async {});

      final cubit = buildCubit()
        ..emit(const VaultAuthState(usesOwnPassword: true, recoverable: true));
      expect(
        await cubit.useMasterPassword(
          vaultPassword: 'Vault-Only-9',
          masterPassword: 'master',
        ),
        isNull,
      );
      expect(cubit.state.usesOwnPassword, isFalse);
      expect(cubit.state.recoverable, isFalse);
      verify(() => mockCryptoRepo.dropRecoveryCopy()).called(1);
      await cubit.close();
    });

    test('a wrong master password changes nothing', () async {
      when(
        () => mockCryptoRepo.useOwnPassword(
          masterPassword: 'nope',
          newPassword: 'Vault-Only-9',
          metadata: _metadata,
        ),
      ).thenAnswer(
        (_) async =>
            const VaultFailure(VaultFailureType.incorrectMasterPassword),
      );
      final cubit = buildCubit();
      expect(
        (await cubit.useOwnPassword(
          masterPassword: 'nope',
          newPassword: 'Vault-Only-9',
        ))
            .failure,
        VaultFailureType.incorrectMasterPassword,
      );
      verifyNever(() => mockVaultRepo.saveMetadata(any()));
      expect(cubit.state.usesOwnPassword, isFalse);
      await cubit.close();
    });

    test(
        'a master password change drops the vault biometric copy only when '
        'the master password opens the vault', () async {
      when(() => mockBiometricRepo.disable(any())).thenAnswer((_) async {});
      final masterVault = buildCubit();
      await masterVault.onMasterPasswordChanged();
      verify(() => mockBiometricRepo.disable(BiometricScope.vault)).called(1);

      final ownVault = buildCubit()
        ..emit(const VaultAuthState(usesOwnPassword: true));
      await ownVault.onMasterPasswordChanged();
      verifyNever(() => mockBiometricRepo.disable(any()));
      await masterVault.close();
      await ownVault.close();
    });
  });

  // -----------------------------------------------------------------------
  // the recovery key opens a vault with its own password
  // -----------------------------------------------------------------------
  group('recover', () {
    final renewed = VaultMetadata(
      vaultId: 'vault-1',
      verificationToken: 'bmV3',
      createdAt: DateTime(2026),
      lastUnlockedAt: DateTime(2026),
    );

    test(
        'with a new password: the vault opens, keeps its own password and '
        'its recovery copy; the biometric copy goes', () async {
      when(
        () => mockCryptoRepo.recover(
          recoveryKey: 'KEY',
          newPassword: 'Fresh-Vault-9',
          metadata: _metadata,
        ),
      ).thenAnswer(
        (_) async => VaultSuccess((key: key, metadata: renewed)),
      );
      when(() => mockBiometricRepo.disable(any())).thenAnswer((_) async {});

      final cubit = buildCubit()
        ..emit(
          const VaultAuthState(
            authState: VaultAuthEnum.locked,
            usesOwnPassword: true,
            recoverable: true,
            biometricEnabled: true,
          ),
        );
      expect(
        await cubit.recover(recoveryKey: 'KEY', newPassword: 'Fresh-Vault-9'),
        isNull,
      );
      expect(cubit.state.authState, VaultAuthEnum.unlocked);
      expect(cubit.state.masterKey, same(key));
      expect(cubit.state.usesOwnPassword, isTrue);
      expect(cubit.state.recoverable, isTrue);
      expect(cubit.state.biometricEnabled, isFalse);
      final saved = verify(() => mockVaultRepo.saveMetadata(captureAny()))
          .captured
          .single as VaultMetadata;
      expect(saved.verificationToken, 'bmV3');
      verify(() => mockBiometricRepo.disable(BiometricScope.vault)).called(1);
      verifyNever(() => mockCryptoRepo.dropRecoveryCopy());
      await cubit.close();
    });

    test('without a new password: the master password opens it from now on',
        () async {
      when(
        () => mockCryptoRepo.recover(
          recoveryKey: 'KEY',
          metadata: _metadata,
        ),
      ).thenAnswer(
        (_) async => VaultSuccess((key: key, metadata: renewed)),
      );
      when(() => mockBiometricRepo.disable(any())).thenAnswer((_) async {});

      final cubit = buildCubit()
        ..emit(
          const VaultAuthState(
            authState: VaultAuthEnum.locked,
            usesOwnPassword: true,
            recoverable: true,
          ),
        );
      expect(await cubit.recover(recoveryKey: 'KEY'), isNull);
      expect(cubit.state.authState, VaultAuthEnum.unlocked);
      expect(cubit.state.usesOwnPassword, isFalse);
      expect(cubit.state.recoverable, isFalse);
      verify(() => mockCryptoRepo.dropRecoveryCopy()).called(1);
      await cubit.close();
    });

    test('a wrong key changes nothing and stays locked', () async {
      when(
        () => mockCryptoRepo.recover(
          recoveryKey: any(named: 'recoveryKey'),
          newPassword: any(named: 'newPassword'),
          metadata: any(named: 'metadata'),
        ),
      ).thenAnswer(
        (_) async => const VaultFailure(VaultFailureType.recoveryKeyWrong),
      );
      final cubit = buildCubit()
        ..emit(
          const VaultAuthState(
            authState: VaultAuthEnum.locked,
            usesOwnPassword: true,
            recoverable: true,
          ),
        );
      expect(
        await cubit.recover(recoveryKey: 'OTHER', newPassword: 'Fresh-Vault-9'),
        VaultFailureType.recoveryKeyWrong,
      );
      expect(cubit.state.authState, VaultAuthEnum.locked);
      verifyNever(() => mockVaultRepo.saveMetadata(any()));
      await cubit.close();
    });

    test('refreshRecovery follows a new or skipped recovery key', () async {
      final cubit = buildCubit()
        ..emit(const VaultAuthState(usesOwnPassword: true));
      await cubit.refreshRecovery();
      expect(cubit.state.recoveryKeyKept, isTrue);
      expect(cubit.state.recoverable, isTrue);

      when(() => mockCryptoRepo.hasRecoveryKey())
          .thenAnswer((_) async => false);
      when(() => mockCryptoRepo.hasRecoveryCopy())
          .thenAnswer((_) async => false);
      await cubit.refreshRecovery();
      expect(cubit.state.recoveryKeyKept, isFalse);
      expect(cubit.state.recoverable, isFalse);
      await cubit.close();
    });
  });

  // -----------------------------------------------------------------------
  // enableBiometric
  // -----------------------------------------------------------------------
  group('enableBiometric', () {
    test('verifies by unlocking and drops that handle', () async {
      final verifyKey = MockVaultKey();
      when(verifyKey.close).thenAnswer((_) async {});
      when(verifyKey.dispose).thenReturn(null);
      when(() => mockCryptoRepo.unlock('pw', _metadata))
          .thenAnswer((_) async => VaultSuccess(verifyKey));
      when(() => mockCryptoRepo.createQuickUnlock(verifyKey, any()))
          .thenAnswer((_) async => VaultSuccess(_quickUnlock));
      when(() => mockBiometricRepo.enable(BiometricScope.vault, _quickUnlock))
          .thenAnswer((_) async => BiometricEnableResult.enabled);

      final cubit = buildCubit();
      expect(
        await cubit.enableBiometric('pw'),
        BiometricEnableResult.enabled,
      );
      expect(cubit.state.biometricEnabled, isTrue);
      expect(cubit.state.masterKey, isNull);
      // The copy is made from the unlocked key, the handle is dropped, and
      // what is kept is the random secret and its wrap: never 'pw'.
      verifyInOrder([
        () => mockCryptoRepo.createQuickUnlock(verifyKey, any()),
        verifyKey.close,
        verifyKey.dispose,
        () => mockBiometricRepo.enable(BiometricScope.vault, _quickUnlock),
      ]);
      expect(_quickUnlock.secret, isNot('pw'));
      await cubit.close();
    });

    test('no copy from the core: nothing is kept, the handle is dropped',
        () async {
      final verifyKey = MockVaultKey();
      when(verifyKey.close).thenAnswer((_) async {});
      when(verifyKey.dispose).thenReturn(null);
      when(() => mockCryptoRepo.unlock('pw', _metadata))
          .thenAnswer((_) async => VaultSuccess(verifyKey));
      when(() => mockCryptoRepo.createQuickUnlock(verifyKey, any())).thenAnswer(
        (_) async => const VaultFailure(VaultFailureType.unknown),
      );

      final cubit = buildCubit();
      expect(
        await cubit.enableBiometric('pw'),
        BiometricEnableResult.failed,
      );
      expect(cubit.state.biometricEnabled, isFalse);
      verify(verifyKey.close).called(1);
      verifyNever(() => mockBiometricRepo.enable(any(), any()));
      await cubit.close();
    });

    test('a wrong password enables nothing', () async {
      when(() => mockCryptoRepo.unlock('nope', _metadata)).thenAnswer(
        (_) async =>
            const VaultFailure(VaultFailureType.incorrectMasterPassword),
      );

      final cubit = buildCubit();
      expect(
        await cubit.enableBiometric('nope'),
        BiometricEnableResult.wrongPassword,
      );
      verifyNever(() => mockBiometricRepo.enable(any(), any()));
      await cubit.close();
    });
  });

  // -----------------------------------------------------------------------
  // Biometrics: a cancel keeps the setting; weak biometrics enable nothing
  // (security review 2026-10-22, item 2 follow-up)
  // -----------------------------------------------------------------------
  group('biometric outcomes', () {
    setUp(() {
      when(() => mockBiometricRepo.disable(any())).thenAnswer((_) async {});
    });

    test('a cancelled prompt keeps vault biometrics on', () async {
      when(() => mockBiometricRepo.readSecret(BiometricScope.vault))
          .thenAnswer((_) async => const BiometricNotRead());
      final cubit = buildCubit()
        ..emit(const VaultAuthState().copyWith(biometricEnabled: true));

      await cubit.unlockWithBiometrics();

      expect(cubit.state.authState, VaultAuthEnum.locked);
      expect(cubit.state.biometricEnabled, isTrue);
      expect(cubit.state.biometricInvalidated, isFalse);
      verifyNever(() => mockBiometricRepo.disable(any()));
      await cubit.close();
    });

    test('a copy that is gone turns vault biometrics off', () async {
      when(() => mockBiometricRepo.readSecret(BiometricScope.vault))
          .thenAnswer((_) async => const BiometricCopyGone());
      final cubit = buildCubit()
        ..emit(const VaultAuthState().copyWith(biometricEnabled: true));

      await cubit.unlockWithBiometrics();

      expect(cubit.state.biometricEnabled, isFalse);
      expect(cubit.state.biometricInvalidated, isTrue);
      verify(() => mockBiometricRepo.disable(BiometricScope.vault)).called(1);
      await cubit.close();
    });

    void quickUnlockAnswers(VaultResponse<VaultKey?> answer) {
      when(() => mockBiometricRepo.readSecret(BiometricScope.vault))
          .thenAnswer((_) async => _quickUnlockRead);
      when(
        () => mockCryptoRepo.unlockWithQuickUnlock(
          wrap: any(named: 'wrap'),
          secret: any(named: 'secret'),
          metadata: any(named: 'metadata'),
        ),
      ).thenAnswer((_) async => answer);
    }

    test(
        'the secret the device released opens the safe: no password is '
        'read, tried or counted', () async {
      quickUnlockAnswers(VaultSuccess<VaultKey?>(key));
      final cubit = buildCubit()
        ..emit(const VaultAuthState().copyWith(biometricEnabled: true));

      await cubit.unlockWithBiometrics();

      expect(cubit.state.authState, VaultAuthEnum.unlocked);
      expect(cubit.state.masterKey, same(key));
      expect(cubit.state.biometricEnabled, isTrue);
      verify(
        () => mockCryptoRepo.unlockWithQuickUnlock(
          wrap: _quickUnlock.wrap,
          secret: _quickUnlock.secret,
          metadata: any(named: 'metadata'),
        ),
      ).called(1);
      verifyNever(() => mockCryptoRepo.unlock(any(), any()));
      verifyNever(() => mockThrottle.save(any()));
      verify(() => mockVaultRepo.saveMetadata(any())).called(1);
      await cubit.close();
    });

    test(
        'a copy that no longer opens the safe is dropped and says so; it is '
        'no wrong password and counts nothing toward any wait', () async {
      quickUnlockAnswers(const VaultSuccess<VaultKey?>(null));
      final cubit = buildCubit()
        ..emit(const VaultAuthState().copyWith(biometricEnabled: true));

      await cubit.unlockWithBiometrics();

      expect(cubit.state.authState, VaultAuthEnum.locked);
      expect(cubit.state.masterKey, isNull);
      expect(cubit.state.biometricEnabled, isFalse);
      expect(cubit.state.biometricInvalidated, isTrue);
      expect(throttle, AppLockThrottleData.none);
      verify(() => mockBiometricRepo.disable(BiometricScope.vault)).called(1);
      verifyNever(() => mockThrottle.save(any()));
      verifyNever(() => mockCryptoRepo.unlock(any(), any()));
      await cubit.close();
    });

    test('any other failure keeps the copy and the safe locked', () async {
      quickUnlockAnswers(
        const VaultFailure<VaultKey?>(VaultFailureType.unknown),
      );
      final cubit = buildCubit()
        ..emit(const VaultAuthState().copyWith(biometricEnabled: true));

      await cubit.unlockWithBiometrics();

      expect(cubit.state.authState, VaultAuthEnum.locked);
      expect(cubit.state.biometricEnabled, isTrue);
      expect(cubit.state.biometricInvalidated, isFalse);
      verifyNever(() => mockBiometricRepo.disable(any()));
      verifyNever(() => mockThrottle.save(any()));
      await cubit.close();
    });

    test(
        'a lock while the biometric unlock runs: the new key is closed, the '
        'safe stays locked', () async {
      final gate = Completer<VaultResponse<VaultKey?>>();
      when(() => mockBiometricRepo.readSecret(BiometricScope.vault))
          .thenAnswer((_) async => _quickUnlockRead);
      when(
        () => mockCryptoRepo.unlockWithQuickUnlock(
          wrap: any(named: 'wrap'),
          secret: any(named: 'secret'),
          metadata: any(named: 'metadata'),
        ),
      ).thenAnswer((_) => gate.future);
      final cubit = buildCubit();
      final unlocking = cubit.unlockWithBiometrics();
      await pumpEventQueue();
      await cubit.lock();
      gate.complete(VaultSuccess<VaultKey?>(key));
      await unlocking;

      verify(() => key.close()).called(1);
      expect(cubit.state.masterKey, isNull);
      expect(cubit.state.authState, isNot(VaultAuthEnum.unlocked));
      await cubit.close();
    });

    test('the app locked meanwhile: the key from the biometric unlock closes',
        () async {
      var appOpen = true;
      when(() => mockBiometricRepo.readSecret(BiometricScope.vault))
          .thenAnswer((_) async => _quickUnlockRead);
      when(
        () => mockCryptoRepo.unlockWithQuickUnlock(
          wrap: any(named: 'wrap'),
          secret: any(named: 'secret'),
          metadata: any(named: 'metadata'),
        ),
      ).thenAnswer((_) async {
        appOpen = false;
        return VaultSuccess<VaultKey?>(key);
      });
      final cubit = VaultAuthCubit(
        cryptoRepository: mockCryptoRepo,
        vaultRepository: mockVaultRepo,
        biometricAuthRepository: mockBiometricRepo,
        appLockThrottleRepository: mockThrottle,
        appHasAccess: () => appOpen,
      );
      await cubit.unlockWithBiometrics();
      verify(() => key.close()).called(1);
      expect(cubit.state.masterKey, isNull);
      await cubit.close();
    });

    test('weak biometrics: the result says so and nothing is enabled',
        () async {
      final verifyKey = MockVaultKey();
      when(verifyKey.close).thenAnswer((_) async {});
      when(verifyKey.dispose).thenReturn(null);
      when(() => mockCryptoRepo.unlock('pw', _metadata))
          .thenAnswer((_) async => VaultSuccess(verifyKey));
      when(() => mockCryptoRepo.createQuickUnlock(verifyKey, any()))
          .thenAnswer((_) async => VaultSuccess(_quickUnlock));
      when(() => mockBiometricRepo.enable(BiometricScope.vault, _quickUnlock))
          .thenAnswer((_) async => BiometricEnableResult.notStrongEnough);

      final cubit = buildCubit();
      expect(
        await cubit.enableBiometric('pw'),
        BiometricEnableResult.notStrongEnough,
      );
      expect(cubit.state.biometricEnabled, isFalse);
      await cubit.close();
    });
  });

  // -----------------------------------------------------------------------
  // Security analysis round 1 (2026-12-21): a key never outlives the lock
  // -----------------------------------------------------------------------
  group('a vault key never outlives the lock', () {
    setUp(() {
      when(() => mockCryptoRepo.usesOwnPassword(any()))
          .thenReturn(const VaultSuccess(false));
      when(() => mockBiometricRepo.isEnabled(any()))
          .thenAnswer((_) async => false);
    });

    test('a lock while the unlock runs: the new key is closed, vault locked',
        () async {
      final gate = Completer<VaultResponse<VaultKey>>();
      when(() => mockCryptoRepo.unlock('pw', _metadata))
          .thenAnswer((_) => gate.future);
      final cubit = buildCubit();
      final unlocking = cubit.unlock('pw');
      await pumpEventQueue();
      await cubit.lock();
      gate.complete(VaultSuccess(key));
      await unlocking;

      verify(() => key.close()).called(1);
      expect(cubit.state.masterKey, isNull);
      expect(cubit.state.authState, isNot(VaultAuthEnum.unlocked));
      await cubit.close();
    });

    test('the app locked meanwhile: the new key is closed', () async {
      var appOpen = true;
      when(() => mockCryptoRepo.unlock('pw', _metadata)).thenAnswer((_) async {
        appOpen = false;
        return VaultSuccess(key);
      });
      final cubit = VaultAuthCubit(
        cryptoRepository: mockCryptoRepo,
        vaultRepository: mockVaultRepo,
        biometricAuthRepository: mockBiometricRepo,
        appLockThrottleRepository: mockThrottle,
        appHasAccess: () => appOpen,
      );
      await cubit.unlock('pw');
      verify(() => key.close()).called(1);
      expect(cubit.state.masterKey, isNull);
      await cubit.close();
    });

    test('checkVaultStatus closes and drops a key still held', () async {
      when(() => mockCryptoRepo.unlock('pw', _metadata))
          .thenAnswer((_) async => VaultSuccess(key));
      final cubit = buildCubit();
      await cubit.unlock('pw');
      expect(cubit.state.masterKey, same(key));

      await cubit.checkVaultStatus();
      verify(() => key.close()).called(1);
      expect(cubit.state.masterKey, isNull);
      expect(cubit.state.authState, VaultAuthEnum.locked);
      await cubit.close();
    });

    test('a second unlock closes the key it replaces', () async {
      final second = MockVaultKey();
      when(second.close).thenAnswer((_) async {});
      when(second.dispose).thenReturn(null);
      var calls = 0;
      when(() => mockCryptoRepo.unlock('pw', _metadata)).thenAnswer(
        (_) async => VaultSuccess(calls++ == 0 ? key : second),
      );
      final cubit = buildCubit();
      await cubit.unlock('pw');
      await cubit.unlock('pw');
      verify(() => key.close()).called(1);
      expect(cubit.state.masterKey, same(second));
      await cubit.close();
    });
  });

  // -----------------------------------------------------------------------
  // The update keeps the safe's biometric copy an older version made for
  // exactly one unlock (security analysis round 2, 2026-12-22).
  // -----------------------------------------------------------------------
  group('the biometric copy an older version kept', () {
    VaultAuthState legacyLocked() => const VaultAuthState(
          status: StateStatus.success,
          authState: VaultAuthEnum.locked,
          biometricEnabled: true,
          biometricLegacy: true,
        );

    setUp(() {
      when(() => mockBiometricRepo.readLegacyPassword(BiometricScope.vault))
          .thenAnswer((_) async => const BiometricLegacyPassword('old pw'));
      when(() => mockCryptoRepo.unlock('old pw', any()))
          .thenAnswer((_) async => VaultSuccess<VaultKey>(key));
      when(() => mockCryptoRepo.createQuickUnlock(key, any()))
          .thenAnswer((_) async => VaultSuccess(_quickUnlock));
      when(() => mockBiometricRepo.enable(BiometricScope.vault, any()))
          .thenAnswer((_) async => BiometricEnableResult.enabled);
      when(() => mockBiometricRepo.dropLegacyCopy(BiometricScope.vault))
          .thenAnswer((_) async => true);
    });

    blocTest<VaultAuthCubit, VaultAuthState>(
      'the status check offers it instead of deleting it, with no notice',
      setUp: () {
        when(() => mockBiometricRepo.checkOutdatedCopy(BiometricScope.vault))
            .thenAnswer((_) async => OutdatedBiometricCopy.kept);
        when(() => mockBiometricRepo.isEnabled(BiometricScope.vault))
            .thenAnswer((_) async => true);
        when(() => mockCryptoRepo.usesOwnPassword(any()))
            .thenReturn(const VaultSuccess(false));
      },
      build: buildCubit,
      act: (cubit) => cubit.checkVaultStatus(),
      skip: 1,
      expect: () => [
        isA<VaultAuthState>()
            .having((s) => s.authState, 'authState', VaultAuthEnum.locked)
            .having((s) => s.biometricEnabled, 'biometricEnabled', true)
            .having((s) => s.biometricLegacy, 'biometricLegacy', true)
            .having((s) => s.biometricReset, 'biometricReset', false),
      ],
    );

    blocTest<VaultAuthCubit, VaultAuthState>(
      'one unlock opens the safe, makes the new copy from its key and ends '
      'the old one; no count is touched',
      build: buildCubit,
      seed: legacyLocked,
      act: (cubit) => cubit.unlockWithBiometrics(),
      skip: 1,
      expect: () => [
        isA<VaultAuthState>()
            .having((s) => s.authState, 'authState', VaultAuthEnum.unlocked)
            .having((s) => s.masterKey, 'masterKey', key)
            .having((s) => s.biometricEnabled, 'biometricEnabled', true)
            .having((s) => s.biometricLegacy, 'biometricLegacy', false),
      ],
      verify: (_) {
        verifyInOrder([
          () => mockBiometricRepo.readLegacyPassword(BiometricScope.vault),
          () => mockCryptoRepo.unlock('old pw', any()),
          () => mockCryptoRepo.createQuickUnlock(key, any()),
          () => mockBiometricRepo.enable(BiometricScope.vault, _quickUnlock),
        ]);
        verifyNever(() => mockBiometricRepo.readSecret(any()));
        verifyNever(() => mockBiometricRepo.dropLegacyCopy(any()));
        verifyNever(() => mockThrottle.save(any()));
        verifyNever(() => mockThrottle.clear());
      },
    );

    blocTest<VaultAuthCubit, VaultAuthState>(
      'a new copy that was not made still opens the safe and keeps the old '
      'copy for the next unlock',
      setUp: () {
        when(() => mockBiometricRepo.enable(BiometricScope.vault, any()))
            .thenAnswer((_) async => BiometricEnableResult.cancelled);
      },
      build: buildCubit,
      seed: legacyLocked,
      act: (cubit) => cubit.unlockWithBiometrics(),
      skip: 1,
      expect: () => [
        isA<VaultAuthState>()
            .having((s) => s.authState, 'authState', VaultAuthEnum.unlocked)
            .having((s) => s.biometricEnabled, 'biometricEnabled', true)
            .having((s) => s.biometricLegacy, 'biometricLegacy', true),
      ],
      verify: (_) {
        verifyNever(() => mockBiometricRepo.dropLegacyCopy(any()));
        verifyNever(() => mockBiometricRepo.disable(any()));
      },
    );

    blocTest<VaultAuthCubit, VaultAuthState>(
      'an old copy whose password no longer opens the safe is dropped with '
      'the notice and counts as no wrong password',
      setUp: () {
        when(() => mockCryptoRepo.unlock('old pw', any())).thenAnswer(
          (_) async => const VaultFailure<VaultKey>(
            VaultFailureType.incorrectMasterPassword,
          ),
        );
      },
      build: buildCubit,
      seed: legacyLocked,
      act: (cubit) => cubit.unlockWithBiometrics(),
      skip: 1,
      expect: () => [
        isA<VaultAuthState>()
            .having((s) => s.authState, 'authState', VaultAuthEnum.locked)
            .having((s) => s.biometricEnabled, 'biometricEnabled', false)
            .having((s) => s.biometricLegacy, 'biometricLegacy', false)
            .having((s) => s.biometricReset, 'biometricReset', true),
      ],
      verify: (_) {
        verify(() => mockBiometricRepo.dropLegacyCopy(BiometricScope.vault))
            .called(1);
        verifyNever(() => mockThrottle.save(any()));
      },
    );

    blocTest<VaultAuthCubit, VaultAuthState>(
      'the typed password ends it unread and says so once',
      setUp: () {
        when(() => mockCryptoRepo.unlock('pw', any()))
            .thenAnswer((_) async => VaultSuccess<VaultKey>(key));
      },
      build: buildCubit,
      seed: legacyLocked,
      act: (cubit) => cubit.unlock('pw'),
      skip: 1,
      expect: () => [
        isA<VaultAuthState>()
            .having((s) => s.authState, 'authState', VaultAuthEnum.unlocked)
            .having((s) => s.biometricEnabled, 'biometricEnabled', false)
            .having((s) => s.biometricLegacy, 'biometricLegacy', false)
            .having((s) => s.biometricReset, 'biometricReset', true),
      ],
      verify: (_) {
        verify(() => mockBiometricRepo.dropLegacyCopy(BiometricScope.vault))
            .called(1);
        verifyNever(() => mockBiometricRepo.readLegacyPassword(any()));
      },
    );
  });
}
