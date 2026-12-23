import 'dart:async';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:mocktail/mocktail.dart';

class MockChatAuthRepository extends Mock implements ChatAuthRepository {}

class MockFuzzyAuthStore extends Mock implements FuzzyAuthStore {}

class MockBiometricAuthRepository extends Mock
    implements BiometricAuthRepository {}

class MockVaultRepository extends Mock implements VaultRepository {}

class MockVaultCryptoRepository extends Mock implements VaultCryptoRepository {}

/// The master password's settings. A changed password must reach the
/// vault's "good" bar (security review 2026-10-22, item 6); the password
/// cannot be switched off; a new recovery key replaces the old one.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const weak = 'a';
  const fair = 'abcdefgh';
  const good = 'blue kettle orbit 4271';
  final recoveryWrap = Uint8List.fromList([1, 2, 3]);
  final recoveryLock = Uint8List.fromList([4, 5, 6]);
  final pending = PendingRecoveryKey(
    recoveryKey: 'AAAA-BBBB',
    recoveryWrap: recoveryWrap,
    recoveryLock: recoveryLock,
  );

  // What the core makes for the biometric shortcut: a random secret and
  // the store key's wrap under it. Never the password.
  final quickUnlock = CryptoCoreQuickUnlock(
    secret: 'ABCD-EFGH-JKLM-NPQR-STUV-WXYZ-2345-6789',
    wrap: Uint8List.fromList([7, 8, 9]),
  );

  late MockChatAuthRepository chatAuthRepository;
  late MockFuzzyAuthStore store;
  late MockBiometricAuthRepository biometricRepository;

  setUpAll(() {
    registerFallbackValue(BiometricScope.chat);
    registerFallbackValue(quickUnlock);
    registerFallbackValue(Uint8List(0));
    registerFallbackValue(pending);
  });

  setUp(() {
    chatAuthRepository = MockChatAuthRepository();
    store = MockFuzzyAuthStore();
    biometricRepository = MockBiometricAuthRepository();
    when(() => chatAuthRepository.unlock(any()))
        .thenAnswer((_) async => const CryptoCoreSuccess(null));
    when(
      () => chatAuthRepository.changePassword(
        oldPassword: any(named: 'oldPassword'),
        newPassword: any(named: 'newPassword'),
      ),
    ).thenAnswer((_) async => const CryptoCoreSuccess(null));
    when(() => chatAuthRepository.createQuickUnlock())
        .thenAnswer((_) async => CryptoCoreSuccess(quickUnlock));
    when(() => store.setBiometricEnabled(enabled: any(named: 'enabled')))
        .thenAnswer((_) async {});
    when(() => biometricRepository.disable(any())).thenAnswer((_) async {});
  });

  FuzzyUserAuthPreferencesCubit buildCubit() => FuzzyUserAuthPreferencesCubit(
        chatAuthRepository: chatAuthRepository,
        fuzzyAuthStore: store,
        biometricAuthRepository: biometricRepository,
        passwordStrengthService: PasswordStrengthService(),
      );

  test('every password is taken except an empty one (owner, 2026-12-23)', () {
    final cubit = buildCubit();
    expect(cubit.isAccepted(''), isFalse);
    expect(cubit.isAccepted(weak), isTrue);
    expect(cubit.isAccepted(fair), isTrue);
    expect(cubit.isAccepted('password123'), isTrue);
    expect(cubit.isAccepted(good), isTrue);
    cubit.close();
  });

  for (final password in [weak, fair, 'password123']) {
    test('changing to "$password" goes to the core like any other', () async {
      final cubit = buildCubit();
      await cubit.changePassword(oldPassword: good, newPassword: password);
      expect(cubit.state.activationStatus, StateStatus.success);
      verify(
        () => chatAuthRepository.changePassword(
          oldPassword: good,
          newPassword: password,
        ),
      ).called(1);
      await cubit.close();
    });
  }

  for (final password in ['']) {
    blocTest<FuzzyUserAuthPreferencesCubit, FuzzyUserAuthPreferencesState>(
      'changing to an empty password fails before the old one is even '
      'checked',
      build: buildCubit,
      act: (cubit) =>
          cubit.changePassword(oldPassword: 'x', newPassword: password),
      expect: () => [
        isA<FuzzyUserAuthPreferencesState>()
            .having((s) => s.activationStatus, 'status', StateStatus.failed)
            .having(
              (s) => s.activationFailure?.message,
              'message',
              FuzzzyInkLocalizationsEn().accessPasswordFirst,
            ),
      ],
      verify: (_) {
        verifyNever(
          () => chatAuthRepository.changePassword(
            oldPassword: any(named: 'oldPassword'),
            newPassword: any(named: 'newPassword'),
          ),
        );
      },
    );
  }

  test(
      'a password change drops the copy of the chats, then of the safe, both '
      'awaited before success is said', () async {
    final order = <String>[];
    final safeDropped = Completer<void>();
    when(() => biometricRepository.disable(BiometricScope.chat))
        .thenAnswer((_) async => order.add('chat copy dropped'));
    final cubit = FuzzyUserAuthPreferencesCubit(
      chatAuthRepository: chatAuthRepository,
      fuzzyAuthStore: store,
      biometricAuthRepository: biometricRepository,
      passwordStrengthService: PasswordStrengthService(),
      onPasswordChanged: () {
        order.add('safe copy asked');
        return safeDropped.future;
      },
    );

    final change = cubit.changePassword(oldPassword: weak, newPassword: good);
    await pumpEventQueue();
    expect(order, ['chat copy dropped', 'safe copy asked']);
    // Not done until the safe's copy is gone.
    expect(cubit.state.activationStatus, StateStatus.loading);

    safeDropped.complete();
    await change;
    expect(cubit.state.activationStatus, StateStatus.success);
    verify(() => store.setBiometricEnabled(enabled: false)).called(1);
    await cubit.close();
  });

  test('a wrong old password drops no copy', () async {
    var asked = false;
    when(
      () => chatAuthRepository.changePassword(
        oldPassword: any(named: 'oldPassword'),
        newPassword: any(named: 'newPassword'),
      ),
    ).thenAnswer(
      (_) async => const CryptoCoreFailure(CryptoCoreFailureType.wrongPassword),
    );
    final cubit = FuzzyUserAuthPreferencesCubit(
      chatAuthRepository: chatAuthRepository,
      fuzzyAuthStore: store,
      biometricAuthRepository: biometricRepository,
      passwordStrengthService: PasswordStrengthService(),
      onPasswordChanged: () async => asked = true,
    );
    await cubit.changePassword(oldPassword: 'nope', newPassword: good);
    expect(asked, isFalse);
    verifyNever(() => biometricRepository.disable(any()));
    await cubit.close();
  });

  test('a copy that cannot be dropped after the change is said, not passed',
      () async {
    when(() => biometricRepository.disable(BiometricScope.chat))
        .thenThrow(Exception('secure storage'));
    final cubit = buildCubit();
    await cubit.changePassword(oldPassword: weak, newPassword: good);
    expect(cubit.state.activationStatus, StateStatus.failed);
    verify(() => store.setBiometricEnabled(enabled: false)).called(1);
    await cubit.close();
  });

  blocTest<FuzzyUserAuthPreferencesCubit, FuzzyUserAuthPreferencesState>(
    'turning biometrics on keeps a new random secret and its wrap, made '
    'from the open store: the password is checked and never stored',
    setUp: () {
      when(() => biometricRepository.enable(any(), any()))
          .thenAnswer((_) async => BiometricEnableResult.enabled);
    },
    build: buildCubit,
    act: (cubit) => cubit.enableBiometric(good),
    skip: 1,
    expect: () => [
      isA<FuzzyUserAuthPreferencesState>()
          .having((s) => s.activationStatus, 'status', StateStatus.success),
    ],
    verify: (_) {
      verifyInOrder([
        () => chatAuthRepository.unlock(good),
        () => chatAuthRepository.createQuickUnlock(),
        () => biometricRepository.enable(BiometricScope.chat, quickUnlock),
        () => store.setBiometricEnabled(enabled: true),
      ]);
      expect(quickUnlock.secret, isNot(good));
    },
  );

  blocTest<FuzzyUserAuthPreferencesCubit, FuzzyUserAuthPreferencesState>(
    'no copy from the core: biometrics stay off and nothing is stored',
    setUp: () {
      when(() => chatAuthRepository.createQuickUnlock()).thenAnswer(
        (_) async => const CryptoCoreFailure(CryptoCoreFailureType.storeLocked),
      );
    },
    build: buildCubit,
    act: (cubit) => cubit.enableBiometric(good),
    skip: 1,
    expect: () => [
      isA<FuzzyUserAuthPreferencesState>()
          .having((s) => s.activationStatus, 'status', StateStatus.failed),
    ],
    verify: (_) {
      verifyNever(() => biometricRepository.enable(any(), any()));
      verifyNever(
        () => store.setBiometricEnabled(enabled: any(named: 'enabled')),
      );
    },
  );

  blocTest<FuzzyUserAuthPreferencesCubit, FuzzyUserAuthPreferencesState>(
    'changing from a weak old password to a good one re-wraps the master key '
    'and drops the quick-unlock copy of the chats',
    build: buildCubit,
    act: (cubit) => cubit.changePassword(oldPassword: weak, newPassword: good),
    expect: () => [
      isA<FuzzyUserAuthPreferencesState>()
          .having((s) => s.activationStatus, 'status', StateStatus.loading),
      isA<FuzzyUserAuthPreferencesState>()
          .having((s) => s.activationStatus, 'status', StateStatus.success),
    ],
    verify: (_) {
      verify(
        () => chatAuthRepository.changePassword(
          oldPassword: weak,
          newPassword: good,
        ),
      ).called(1);
      verify(() => biometricRepository.disable(BiometricScope.chat)).called(1);
      verify(() => store.setBiometricEnabled(enabled: false)).called(1);
    },
  );

  blocTest<FuzzyUserAuthPreferencesCubit, FuzzyUserAuthPreferencesState>(
    'a wrong current password says so and changes nothing',
    setUp: () {
      when(
        () => chatAuthRepository.changePassword(
          oldPassword: any(named: 'oldPassword'),
          newPassword: any(named: 'newPassword'),
        ),
      ).thenAnswer(
        (_) async =>
            const CryptoCoreFailure(CryptoCoreFailureType.wrongPassword),
      );
    },
    build: buildCubit,
    act: (cubit) =>
        cubit.changePassword(oldPassword: 'nope', newPassword: good),
    skip: 1,
    expect: () => [
      isA<FuzzyUserAuthPreferencesState>().having(
        (s) => s.activationFailure?.message,
        'message',
        FuzzzyInkLocalizationsEn().chatAuthIncorrectPassword,
      ),
    ],
    verify: (_) => verifyNever(() => biometricRepository.disable(any())),
  );

  group('recovery key', () {
    blocTest<FuzzyUserAuthPreferencesCubit, FuzzyUserAuthPreferencesState>(
      'a new key is shown, and kept only once it is confirmed saved',
      setUp: () {
        when(() => chatAuthRepository.newRecoveryKey(good)).thenAnswer(
          (_) async => CryptoCoreSuccess(pending),
        );
        when(() => chatAuthRepository.saveRecovery(any()))
            .thenAnswer((_) async => const CryptoCoreSuccess(null));
      },
      build: buildCubit,
      act: (cubit) async {
        await cubit.newRecoveryKey(good);
        await cubit.confirmRecoveryKeySaved();
      },
      expect: () => [
        isA<FuzzyUserAuthPreferencesState>()
            .having((s) => s.activationStatus, 'status', StateStatus.loading),
        isA<FuzzyUserAuthPreferencesState>()
            .having((s) => s.pendingRecoveryKey, 'key', 'AAAA-BBBB')
            // Unchanged: the old key still works until this one is saved.
            .having((s) => s.hasRecoveryKey, 'hasRecoveryKey', isNull),
        isA<FuzzyUserAuthPreferencesState>()
            .having((s) => s.activationStatus, 'status', StateStatus.loading),
        isA<FuzzyUserAuthPreferencesState>()
            .having((s) => s.pendingRecoveryKey, 'key', isNull)
            .having((s) => s.hasRecoveryKey, 'hasRecoveryKey', isTrue),
      ],
      verify: (_) {
        verify(() => chatAuthRepository.saveRecovery(pending)).called(1);
        // The old key is replaced by the save, never dropped before it
        // (security analysis round 1).
        verifyNever(() => chatAuthRepository.dropRecovery());
      },
    );

    blocTest<FuzzyUserAuthPreferencesCubit, FuzzyUserAuthPreferencesState>(
      'a new key shown but neither saved nor skipped (the page closed) '
      'leaves the old key working (security analysis round 1)',
      setUp: () {
        when(() => chatAuthRepository.newRecoveryKey(good)).thenAnswer(
          (_) async => CryptoCoreSuccess(pending),
        );
      },
      build: buildCubit,
      act: (cubit) => cubit.newRecoveryKey(good),
      verify: (_) {
        verifyNever(() => chatAuthRepository.dropRecovery());
        verifyNever(() => chatAuthRepository.saveRecovery(any()));
      },
    );

    blocTest<FuzzyUserAuthPreferencesCubit, FuzzyUserAuthPreferencesState>(
      'skipping keeps no recovery key: the old one ends only now',
      setUp: () {
        when(() => chatAuthRepository.newRecoveryKey(good)).thenAnswer(
          (_) async => CryptoCoreSuccess(pending),
        );
        when(() => chatAuthRepository.dropRecovery())
            .thenAnswer((_) async => const CryptoCoreSuccess(null));
      },
      build: buildCubit,
      act: (cubit) async {
        await cubit.newRecoveryKey(good);
        await cubit.skipRecoveryKey();
      },
      skip: 2,
      expect: () => [
        isA<FuzzyUserAuthPreferencesState>()
            .having((s) => s.pendingRecoveryKey, 'key', isNull)
            .having((s) => s.hasRecoveryKey, 'hasRecoveryKey', isFalse),
      ],
      verify: (_) {
        verifyNever(() => chatAuthRepository.saveRecovery(any()));
        verify(() => chatAuthRepository.dropRecovery()).called(1);
      },
    );

    blocTest<FuzzyUserAuthPreferencesCubit, FuzzyUserAuthPreferencesState>(
      'a wrong master password makes no new key',
      setUp: () {
        when(() => chatAuthRepository.newRecoveryKey(any())).thenAnswer(
          (_) async =>
              const CryptoCoreFailure(CryptoCoreFailureType.wrongPassword),
        );
      },
      build: buildCubit,
      act: (cubit) => cubit.newRecoveryKey('nope'),
      skip: 1,
      expect: () => [
        isA<FuzzyUserAuthPreferencesState>()
            .having((s) => s.activationStatus, 'status', StateStatus.failed)
            .having((s) => s.pendingRecoveryKey, 'key', isNull),
      ],
    );
  });

  group('recovery key and a vault with its own password', () {
    late MockVaultRepository vaultRepository;
    late MockVaultCryptoRepository vaultCrypto;
    final metadata = VaultMetadata(
      vaultId: 'v',
      verificationToken: 'AA==',
      createdAt: DateTime(2026),
      lastUnlockedAt: DateTime(2026),
    );
    final copy = Uint8List.fromList([0x11]);

    setUpAll(() => registerFallbackValue(metadata));

    setUp(() {
      vaultRepository = MockVaultRepository();
      vaultCrypto = MockVaultCryptoRepository();
      when(() => vaultRepository.cryptoRepository).thenReturn(vaultCrypto);
      when(() => vaultRepository.getMetadata())
          .thenAnswer((_) async => VaultSuccess(metadata));
      when(() => vaultCrypto.usesOwnPassword(any()))
          .thenReturn(const VaultSuccess(true));
      // The repository runs the vault's seal with the new key's lock.
      when(
        () => chatAuthRepository.newRecoveryKey(
          any(),
          sealVault: any(named: 'sealVault'),
        ),
      ).thenAnswer((invocation) async {
        final sealVault = invocation.namedArguments[#sealVault]
            as Future<CryptoCoreResponse<Uint8List>> Function(Uint8List)?;
        if (sealVault == null) return CryptoCoreSuccess(pending);
        final sealRes = await sealVault(recoveryLock);
        if (sealRes is CryptoCoreFailure<Uint8List>) {
          return CryptoCoreFailure(sealRes.type);
        }
        return CryptoCoreSuccess(
          PendingRecoveryKey(
            recoveryKey: pending.recoveryKey,
            recoveryWrap: recoveryWrap,
            recoveryLock: recoveryLock,
            vaultRecovery: (sealRes as CryptoCoreSuccess<Uint8List>).data,
          ),
        );
      });
    });

    FuzzyUserAuthPreferencesCubit buildWithVault() =>
        FuzzyUserAuthPreferencesCubit(
          chatAuthRepository: chatAuthRepository,
          fuzzyAuthStore: store,
          biometricAuthRepository: biometricRepository,
          passwordStrengthService: PasswordStrengthService(),
          vaultRepository: vaultRepository,
        );

    blocTest<FuzzyUserAuthPreferencesCubit, FuzzyUserAuthPreferencesState>(
      'without the vault password no new key is made',
      build: buildWithVault,
      act: (cubit) => cubit.newRecoveryKey(good),
      skip: 1,
      expect: () => [
        isA<FuzzyUserAuthPreferencesState>()
            .having((s) => s.activationStatus, 'status', StateStatus.failed)
            .having((s) => s.pendingRecoveryKey, 'key', isNull),
      ],
      verify: (_) => verifyNever(
        () => chatAuthRepository.newRecoveryKey(
          any(),
          sealVault: any(named: 'sealVault'),
        ),
      ),
    );

    blocTest<FuzzyUserAuthPreferencesCubit, FuzzyUserAuthPreferencesState>(
      'with the vault password the vault is sealed to the new key',
      setUp: () {
        when(
          () => vaultCrypto.sealForRecovery(
            vaultPassword: 'vault-pw',
            metadata: metadata,
            recoveryLock: recoveryLock,
          ),
        ).thenAnswer((_) async => CryptoCoreSuccess(copy));
      },
      build: buildWithVault,
      act: (cubit) => cubit.newRecoveryKey(good, vaultPassword: 'vault-pw'),
      skip: 1,
      expect: () => [
        isA<FuzzyUserAuthPreferencesState>()
            .having((s) => s.activationStatus, 'status', StateStatus.success)
            .having(
              (s) => s.pendingRecovery?.vaultRecovery,
              'vault copy',
              copy,
            ),
      ],
    );

    blocTest<FuzzyUserAuthPreferencesCubit, FuzzyUserAuthPreferencesState>(
      'a wrong vault password is reported as the vault password',
      setUp: () {
        when(
          () => vaultCrypto.sealForRecovery(
            vaultPassword: any(named: 'vaultPassword'),
            metadata: any(named: 'metadata'),
            recoveryLock: any(named: 'recoveryLock'),
          ),
        ).thenAnswer(
          (_) async =>
              const CryptoCoreFailure(CryptoCoreFailureType.wrongPassword),
        );
      },
      build: buildWithVault,
      act: (cubit) => cubit.newRecoveryKey(good, vaultPassword: 'nope'),
      skip: 1,
      expect: () => [
        isA<FuzzyUserAuthPreferencesState>()
            .having((s) => s.activationStatus, 'status', StateStatus.failed)
            .having(
              (s) => s.activationFailure?.message,
              'message',
              FuzzzyInkLocalizationsEn().vaultIncorrectPassword,
            ),
      ],
    );

    blocTest<FuzzyUserAuthPreferencesCubit, FuzzyUserAuthPreferencesState>(
      'a vault under the master key needs no vault password',
      setUp: () {
        when(() => vaultCrypto.usesOwnPassword(any()))
            .thenReturn(const VaultSuccess(false));
      },
      build: buildWithVault,
      act: (cubit) => cubit.newRecoveryKey(good),
      skip: 1,
      expect: () => [
        isA<FuzzyUserAuthPreferencesState>()
            .having((s) => s.activationStatus, 'status', StateStatus.success)
            .having((s) => s.pendingRecovery?.vaultRecovery, 'copy', isNull),
      ],
    );
  });

  for (final (result, message) in [
    (
      BiometricEnableResult.notStrongEnough,
      FuzzzyInkLocalizationsEn().biometricNotStrongEnough,
    ),
    (
      BiometricEnableResult.cancelled,
      FuzzzyInkLocalizationsEn().biometricNotTurnedOn,
    ),
    (
      BiometricEnableResult.failed,
      FuzzzyInkLocalizationsEn().biometricNotTurnedOn,
    ),
  ]) {
    blocTest<FuzzyUserAuthPreferencesCubit, FuzzyUserAuthPreferencesState>(
      'turning biometrics on that ends "${result.name}" shows a plain message '
      'and leaves them off',
      setUp: () {
        when(() => biometricRepository.enable(BiometricScope.chat, quickUnlock))
            .thenAnswer((_) async => result);
      },
      build: buildCubit,
      act: (cubit) => cubit.enableBiometric(good),
      skip: 1,
      expect: () => [
        isA<FuzzyUserAuthPreferencesState>()
            .having((s) => s.activationStatus, 'status', StateStatus.failed)
            .having((s) => s.activationFailure?.message, 'message', message),
      ],
      verify: (_) {
        verifyNever(
          () => store.setBiometricEnabled(enabled: any(named: 'enabled')),
        );
      },
    );
  }

  group('wrong master passwords count everywhere (security review 2026-10-26)',
      () {
    late AppLockThrottleRepository count;
    final wall = DateTime(2026, 10, 26, 12);

    setUp(() {
      FlutterSecureStorage.setMockInitialValues({});
      count = AppLockThrottleRepository(
        localDataSource: AppLockThrottleLocalDataSource(),
        now: () => wall,
      );
    });

    FuzzyUserAuthPreferencesCubit counted() => FuzzyUserAuthPreferencesCubit(
          chatAuthRepository: chatAuthRepository,
          fuzzyAuthStore: store,
          biometricAuthRepository: biometricRepository,
          passwordStrengthService: PasswordStrengthService(),
          appLockThrottleRepository: count,
          now: () => wall,
        );

    test(
        'a wrong current password on Change counts, and after five the form '
        'waits without trying', () async {
      when(
        () => chatAuthRepository.changePassword(
          oldPassword: 'nope',
          newPassword: good,
        ),
      ).thenAnswer(
        (_) async =>
            const CryptoCoreFailure(CryptoCoreFailureType.wrongPassword),
      );
      final cubit = counted();
      for (var i = 0; i < AppLockThrottleData.freeAttempts; i++) {
        await cubit.changePassword(oldPassword: 'nope', newPassword: good);
      }
      expect((await count.read()).failedAttempts, 5);
      await cubit.changePassword(oldPassword: 'nope', newPassword: good);
      verify(
        () => chatAuthRepository.changePassword(
          oldPassword: 'nope',
          newPassword: good,
        ),
      ).called(5);
      expect(cubit.state.activationStatus, StateStatus.failed);
      await cubit.close();
    });

    test('turning on fingerprint counts a wrong password; a right one clears',
        () async {
      when(() => chatAuthRepository.unlock('nope')).thenAnswer(
        (_) async =>
            const CryptoCoreFailure(CryptoCoreFailureType.wrongPassword),
      );
      when(() => biometricRepository.enable(any(), any()))
          .thenAnswer((_) async => BiometricEnableResult.enabled);
      final cubit = counted();
      await cubit.enableBiometric('nope');
      expect((await count.read()).failedAttempts, 1);
      await cubit.enableBiometric('right');
      expect((await count.read()).failedAttempts, 0);
      await cubit.close();
    });
  });
}
