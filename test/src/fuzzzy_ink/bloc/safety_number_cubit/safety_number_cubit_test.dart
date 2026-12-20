import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/lib.dart';
import 'package:mocktail/mocktail.dart';

// ---------------------------------------------------------------------------
// Mocks
// ---------------------------------------------------------------------------

class MockCryptoCoreService extends Mock implements CryptoCoreService {}

const _chatId = '6f1e9b2c-3d4a-4f5b-8c6d-7e8f9a0b1c2d';
const _safetyNumber = SafetyNumber(
  version: 1,
  digits:
      '12345 67890 11111 22222 33333 44444 55555 66666 77777 88888 99999 00000',
);
const _classical = PqStatus(
  state: PqChatState.partnerNotReady,
  fromStart: false,
  refusesClassical: false,
  epoch: 0,
  checked: false,
);
final _safetyPictures = SafetyPictures(
  version: 2,
  status: SafetyPicturesStatus.ready,
  indices: Uint8List.fromList([234, 131, 133, 2]),
);

void main() {
  late MockCryptoCoreService mockService;

  setUp(() {
    mockService = MockCryptoCoreService();
    when(() => mockService.safetyNumber(_chatId))
        .thenAnswer((_) async => const CryptoCoreSuccess(_safetyNumber));
    when(() => mockService.safetyPictures(_chatId))
        .thenAnswer((_) async => CryptoCoreSuccess(_safetyPictures));
    when(() => mockService.isVerified(_chatId))
        .thenAnswer((_) async => const CryptoCoreSuccess(false));
    when(() => mockService.pqStatus(_chatId))
        .thenAnswer((_) async => const CryptoCoreSuccess(_classical));
    when(
      () => mockService.markVerified(
        chatId: any(named: 'chatId'),
        verified: any(named: 'verified'),
        version: any(named: 'version'),
      ),
    ).thenAnswer((_) async => const CryptoCoreSuccess(null));
  });

  SafetyNumberCubit build() => SafetyNumberCubit(
        chatId: _chatId,
        cryptoCoreService: mockService,
      );

  Matcher loaded({required bool isVerified}) => isA<SafetyNumberState>()
      .having((s) => s.status, 'status', StateStatus.success)
      .having((s) => s.safetyNumber, 'safetyNumber', _safetyNumber)
      .having((s) => s.safetyPictures, 'safetyPictures', _safetyPictures)
      .having((s) => s.isVerified, 'isVerified', isVerified);

  final failed = isA<SafetyNumberState>()
      .having((s) => s.status, 'status', StateStatus.failed)
      .having((s) => s.failure, 'failure', isNotNull);

  // -----------------------------------------------------------------------
  // load
  // -----------------------------------------------------------------------
  group('load', () {
    blocTest<SafetyNumberCubit, SafetyNumberState>(
      'reads the number, the pictures and the flag from the core',
      setUp: () {
        when(() => mockService.isVerified(_chatId))
            .thenAnswer((_) async => const CryptoCoreSuccess(true));
      },
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<SafetyNumberState>()
            .having((s) => s.status, 'status', StateStatus.loading),
        loaded(isVerified: true),
      ],
      verify: (_) {
        verifyInOrder([
          () => mockService.safetyNumber(_chatId),
          () => mockService.isVerified(_chatId),
          () => mockService.safetyPictures(_chatId),
        ]);
      },
    );

    blocTest<SafetyNumberCubit, SafetyNumberState>(
      'a chat without a peer yet fails without asking for the flag',
      setUp: () {
        when(() => mockService.safetyNumber(_chatId)).thenAnswer(
          (_) async =>
              const CryptoCoreFailure(CryptoCoreFailureType.unknownChat),
        );
      },
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<SafetyNumberState>()
            .having((s) => s.status, 'status', StateStatus.loading),
        failed,
      ],
      verify: (_) {
        verifyNever(() => mockService.isVerified(any()));
      },
    );

    blocTest<SafetyNumberCubit, SafetyNumberState>(
      'a failed pictures read still shows the number',
      setUp: () {
        when(() => mockService.safetyPictures(_chatId)).thenAnswer(
          (_) async => const CryptoCoreFailure(CryptoCoreFailureType.internal),
        );
      },
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<SafetyNumberState>()
            .having((s) => s.status, 'status', StateStatus.loading),
        isA<SafetyNumberState>()
            .having((s) => s.status, 'status', StateStatus.success)
            .having((s) => s.safetyNumber, 'safetyNumber', _safetyNumber)
            .having((s) => s.safetyPictures, 'safetyPictures', isNull)
            .having((s) => s.picturesFailed, 'picturesFailed', isTrue),
      ],
    );

    blocTest<SafetyNumberCubit, SafetyNumberState>(
      'a locked store on the flag read fails',
      setUp: () {
        when(() => mockService.isVerified(_chatId)).thenAnswer(
          (_) async =>
              const CryptoCoreFailure(CryptoCoreFailureType.storeLocked),
        );
      },
      build: build,
      act: (cubit) => cubit.load(),
      expect: () => [
        isA<SafetyNumberState>()
            .having((s) => s.status, 'status', StateStatus.loading),
        failed,
      ],
    );
  });

  // -----------------------------------------------------------------------
  // Same pictures: only when ready
  // -----------------------------------------------------------------------
  group('markSamePictures', () {
    setUp(() {
      when(() => mockService.markVerifiedByPictures(_chatId))
          .thenAnswer((_) async => const CryptoCoreSuccess(null));
    });

    test('ready: marks checked through the pictures path', () async {
      final cubit = build();
      await cubit.load();
      expect(await cubit.markSamePictures(), isTrue);
      expect(cubit.state.isVerified, isTrue);
      verify(() => mockService.markVerifiedByPictures(_chatId)).called(1);
      verifyNever(
        () => mockService.markVerified(
          chatId: any(named: 'chatId'),
          verified: any(named: 'verified'),
          version: any(named: 'version'),
        ),
      );
    });

    for (final status in [
      SafetyPicturesStatus.waitingForFirstMessage,
      SafetyPicturesStatus.oldInvite,
      SafetyPicturesStatus.commitMismatch,
    ]) {
      test('$status can never mark checked', () async {
        when(() => mockService.safetyPictures(_chatId)).thenAnswer(
          (_) async => CryptoCoreSuccess(
            SafetyPictures(
              version: 2,
              status: status,
              indices: Uint8List(0),
            ),
          ),
        );
        final cubit = build();
        await cubit.load();
        expect(await cubit.markSamePictures(), isFalse);
        expect(cubit.state.isVerified, isFalse);
        verifyNever(() => mockService.markVerifiedByPictures(any()));
      });
    }

    test('pictures that failed to load can never mark checked', () async {
      when(() => mockService.safetyPictures(_chatId)).thenAnswer(
        (_) async => const CryptoCoreFailure(CryptoCoreFailureType.internal),
      );
      final cubit = build();
      await cubit.load();
      expect(await cubit.markSamePictures(), isFalse);
      verifyNever(() => mockService.markVerifiedByPictures(any()));
    });

    test('after Different pictures, never Same until Compare again', () async {
      final cubit = build();
      await cubit.load();
      cubit.markDifferentPictures();
      expect(await cubit.markSamePictures(), isFalse);
      verifyNever(() => mockService.markVerifiedByPictures(any()));
      cubit.compareAgain();
      expect(await cubit.markSamePictures(), isTrue);
    });

    test('a refusal from the core leaves it unchecked', () async {
      when(() => mockService.markVerifiedByPictures(_chatId)).thenAnswer(
        (_) async => const CryptoCoreFailure(CryptoCoreFailureType.internal),
      );
      final cubit = build();
      await cubit.load();
      expect(await cubit.markSamePictures(), isFalse);
      expect(cubit.state.isVerified, isFalse);
    });

    test('"already sent a message?" is remembered for the warning', () {
      final cubit = build()..markMessageSent();
      expect(cubit.state.saidMessageSent, isTrue);
    });
  });

  // -----------------------------------------------------------------------
  // toggleVerified
  // -----------------------------------------------------------------------
  group('toggleVerified', () {
    blocTest<SafetyNumberCubit, SafetyNumberState>(
      'marks through the core, then unmarks',
      build: build,
      act: (cubit) async {
        await cubit.load();
        await cubit.toggleVerified();
        await cubit.toggleVerified();
      },
      skip: 2,
      expect: () => [
        loaded(isVerified: true),
        loaded(isVerified: false),
      ],
      verify: (_) {
        verifyInOrder([
          () => mockService.markVerified(
                chatId: _chatId,
                verified: true,
                version: 1,
              ),
          () => mockService.markVerified(
                chatId: _chatId,
                verified: false,
                version: 1,
              ),
        ]);
      },
    );

    blocTest<SafetyNumberCubit, SafetyNumberState>(
      'a core failure leaves the flag as it was',
      setUp: () {
        when(
          () => mockService.markVerified(
            chatId: any(named: 'chatId'),
            verified: any(named: 'verified'),
            version: any(named: 'version'),
          ),
        ).thenAnswer(
          (_) async => const CryptoCoreFailure(CryptoCoreFailureType.io),
        );
      },
      build: build,
      act: (cubit) async {
        await cubit.load();
        await cubit.toggleVerified();
      },
      skip: 2,
      expect: () => [
        failed.having((s) => s.isVerified, 'isVerified', false),
      ],
    );
  });

  // -----------------------------------------------------------------------
  // The version on the screen (PQ_LAYER.md §12.1, §11.5)
  // -----------------------------------------------------------------------
  group('post-quantum', () {
    const v3 = SafetyNumber(version: 3, digits: '1 2 3');
    const upgraded = PqStatus(
      state: PqChatState.protected,
      fromStart: false,
      refusesClassical: true,
      epoch: 1,
      checked: false,
    );

    setUp(() {
      when(() => mockService.safetyNumber(_chatId))
          .thenAnswer((_) async => const CryptoCoreSuccess(v3));
      when(() => mockService.pqStatus(_chatId))
          .thenAnswer((_) async => const CryptoCoreSuccess(upgraded));
    });

    test('load keeps the status for the words under the number', () async {
      final cubit = build();
      await cubit.load();
      expect(cubit.state.protection, upgraded);
    });

    test('a status that cannot be read still shows the number', () async {
      when(() => mockService.pqStatus(_chatId)).thenAnswer(
        (_) async => const CryptoCoreFailure(CryptoCoreFailureType.internal),
      );
      final cubit = build();
      await cubit.load();
      expect(cubit.state.status, StateStatus.success);
      expect(cubit.state.protection, isNull);
    });

    test(
        'Same numbers passes the version the screen shows, then reads the '
        'quantum check again', () async {
      final cubit = build();
      await cubit.load();
      when(() => mockService.pqStatus(_chatId)).thenAnswer(
        (_) async => const CryptoCoreSuccess(
          PqStatus(
            state: PqChatState.protected,
            fromStart: false,
            refusesClassical: true,
            epoch: 1,
            checked: true,
          ),
        ),
      );
      await cubit.setVerified(verified: true);

      verify(
        () => mockService.markVerified(
          chatId: _chatId,
          verified: true,
          version: 3,
        ),
      ).called(1);
      expect(cubit.state.isVerified, isTrue);
      expect(cubit.state.protection!.checked, isTrue);
      expect(cubit.state.needsQuantumCheck, isFalse);
    });

    test('the number the screen was built from wins over a newer one',
        () async {
      when(() => mockService.safetyNumber(_chatId)).thenAnswer(
        (_) async => const CryptoCoreSuccess(_safetyNumber),
      );
      final cubit = build();
      await cubit.load();
      // A pasted message installs the layer underneath the open screen.
      when(() => mockService.safetyNumber(_chatId))
          .thenAnswer((_) async => const CryptoCoreSuccess(v3));
      await cubit.setVerified(verified: true);

      verify(
        () => mockService.markVerified(
          chatId: _chatId,
          verified: true,
          version: 1,
        ),
      ).called(1);
    });

    test('checked before the upgrade: the new number is still to compare',
        () async {
      when(() => mockService.isVerified(_chatId))
          .thenAnswer((_) async => const CryptoCoreSuccess(true));
      final cubit = build();
      await cubit.load();
      expect(cubit.state.needsQuantumCheck, isTrue);
    });

    test('a chat created protected never needs the re-check', () async {
      when(() => mockService.isVerified(_chatId))
          .thenAnswer((_) async => const CryptoCoreSuccess(true));
      when(() => mockService.pqStatus(_chatId)).thenAnswer(
        (_) async => const CryptoCoreSuccess(
          PqStatus(
            state: PqChatState.protected,
            fromStart: true,
            refusesClassical: true,
            epoch: 1,
            checked: false,
          ),
        ),
      );
      final cubit = build();
      await cubit.load();
      expect(cubit.state.needsQuantumCheck, isFalse);
    });

    test('Same pictures reads the quantum check again', () async {
      when(() => mockService.markVerifiedByPictures(_chatId))
          .thenAnswer((_) async => const CryptoCoreSuccess(null));
      final cubit = build();
      await cubit.load();
      await cubit.markSamePictures();
      verify(() => mockService.pqStatus(_chatId)).called(2);
    });
  });
}
