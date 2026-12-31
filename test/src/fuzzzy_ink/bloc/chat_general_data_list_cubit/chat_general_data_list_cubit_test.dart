import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/lib.dart';
import 'package:mocktail/mocktail.dart';
import 'package:shared_preferences/shared_preferences.dart';

class MockChatGeneralDataLocalDataSource extends Mock
    implements ChatGeneralDataLocalDataSource {}

class MockCryptoCoreService extends Mock implements CryptoCoreService {}

class MockMessageDataRepository extends Mock implements MessageDataRepository {}

class MockUserFileStore extends Mock implements UserFileStore {}

class MockAppResetLocalDataSource extends Mock
    implements AppResetLocalDataSource {}

class MockMasterKeyLocalDataSource extends Mock
    implements MasterKeyLocalDataSource {}

class MockBiometricAuthRepository extends Mock
    implements BiometricAuthRepository {}

StoredChatGeneralData _waitingPerson() => StoredChatGeneralData()
  ..chatId = '6f1e9b2c-3d4a-4f5b-8c6d-7e8f9a0b1c2d'
  ..chatName = 'Tamar'
  ..setupStatus = ChatSetupStatus.invited
  ..didAcceptInvitation = false;

/// Erase everything from the lock screen, then a new first run: Home must
/// not list the erased person until the app restarts (Georgian pass, shot
/// 27). The people list is held in memory by this cubit for the whole run.
void main() {
  late MockChatGeneralDataLocalDataSource chatStorage;
  late MockCryptoCoreService cryptoCoreService;
  late ChatGeneralDataListCubit cubit;
  late AppResetRepository appResetRepository;
  late StreamController<NewMessageAdded> newMessages;
  late List<StoredChatGeneralData> stored;
  late MockAppResetLocalDataSource resetStorage;

  /// What a deletion did, in order.
  late List<String> calls;

  setUpAll(() {
    registerFallbackValue(BiometricScope.chat);
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    stored = [_waitingPerson()];
    calls = [];
    chatStorage = MockChatGeneralDataLocalDataSource();
    when(() => chatStorage.getAllChats()).thenAnswer((_) async => stored);
    cryptoCoreService = MockCryptoCoreService();
    when(() => cryptoCoreService.close())
        .thenAnswer((_) async => const CryptoCoreSuccess(null));

    newMessages = StreamController<NewMessageAdded>.broadcast();
    final messages = MockMessageDataRepository();
    when(() => messages.newMessageUpdates)
        .thenAnswer((_) => newMessages.stream);

    cubit = ChatGeneralDataListCubit(
      chatRepository: ChatGeneralDataListRepository(
        localDataSource: chatStorage,
        pairedAcceptanceDataSource: PairedAcceptanceLocalDataSource(
          prefs: await SharedPreferences.getInstance(),
        ),
        quantumCheckOfferDataSource: QuantumCheckOfferLocalDataSource(
          prefs: await SharedPreferences.getInstance(),
        ),
      ),
      cryptoCoreService: cryptoCoreService,
      messageDataRepository: messages,
      userFileStore: MockUserFileStore(),
      stopFilesOf: (chatId) async {
        await Future<void>.delayed(Duration.zero);
        calls.add('files stopped');
      },
    );

    resetStorage = MockAppResetLocalDataSource();
    when(resetStorage.clearDatabase).thenAnswer((_) async => stored = []);
    when(resetStorage.deleteChatStates).thenAnswer((_) async {});
    when(resetStorage.deleteVault).thenAnswer((_) async {});
    when(resetStorage.deleteSealedFiles).thenAnswer((_) async {});
    when(resetStorage.wipePlainCopies).thenAnswer((_) async {});
    when(
      () => resetStorage.clearPreferences(
        keepFirstRunChoices: any(named: 'keepFirstRunChoices'),
      ),
    ).thenAnswer((_) async {});
    final masterKeys = MockMasterKeyLocalDataSource();
    when(masterKeys.deleteAll).thenAnswer((_) async {});
    final biometrics = MockBiometricAuthRepository();
    when(() => biometrics.disable(any(), everyCopy: any(named: 'everyCopy')))
        .thenAnswer((_) async {});
    appResetRepository = AppResetRepository(
      localDataSource: resetStorage,
      masterKeyLocalDataSource: masterKeys,
      biometricAuthRepository: biometrics,
      cryptoCoreService: cryptoCoreService,
    );
  });

  tearDown(() async {
    await cubit.close();
    await newMessages.close();
  });

  test('a chat is deleted only once its files have stopped', () async {
    when(() => cryptoCoreService.deleteChat(any())).thenAnswer((_) async {
      calls.add('chat deleted');
      return const CryptoCoreFailure(CryptoCoreFailureType.io);
    });
    await cubit.deleteChat(chatId: 'x');
    expect(calls, ['files stopped', 'chat deleted']);
  });

  test('after Erase everything the people list is empty at once', () async {
    await cubit.fetchChats();
    expect(cubit.state.chatList, hasLength(1));

    final eraseRes = await appResetRepository.eraseEverything();
    expect(eraseRes, isA<CryptoCoreSuccess<void>>());
    await pumpEventQueue();

    expect(cubit.state.status, StateStatus.success);
    expect(cubit.state.chatList, isEmpty);
    expect(cubit.state.verifiedChatIds, isEmpty);
    expect(cubit.state.actionStatus, StateStatus.initial);
  });

  test('an erase that fails part way still empties the list it cleared',
      () async {
    await cubit.fetchChats();
    when(resetStorage.deleteVault).thenThrow(const FileSystemException('x'));

    final eraseRes = await appResetRepository.eraseEverything();
    expect(eraseRes, isA<CryptoCoreFailure<void>>());
    await pumpEventQueue();

    expect(cubit.state.chatList, isEmpty);
  });

  // Security analysis round 3 (2026-12-22): the "withdrawn check" note of
  // round 2 could only be reached by a pictures mismatch (and by the
  // person's own unmark when its bookkeeping write was lost), and then it
  // gave a wrong, calming reason. The note and its bookkeeping are gone;
  // the mismatch is said as what it is. The states below are ones the core
  // produces.
  group('a check the core took back', () {
    const ninoId = '11111111-1111-4111-8111-111111111111';
    late bool verified;
    late PqStatus status;
    late SafetyPicturesStatus pictures;

    PqStatus protected({required bool checked, bool fromStart = true}) =>
        PqStatus(
          state: PqChatState.protected,
          fromStart: fromStart,
          refusesClassical: true,
          epoch: 1,
          checked: checked,
        );

    setUp(() {
      stored = [
        StoredChatGeneralData()
          ..chatId = ninoId
          ..chatName = 'Nino'
          ..setupStatus = ChatSetupStatus.connected
          ..didAcceptInvitation = true,
      ];
      verified = true;
      status = protected(checked: true);
      pictures = SafetyPicturesStatus.ready;
      when(() => cryptoCoreService.isVerified(ninoId))
          .thenAnswer((_) async => CryptoCoreSuccess(verified));
      when(() => cryptoCoreService.pqStatus(ninoId))
          .thenAnswer((_) async => CryptoCoreSuccess(status));
      when(() => cryptoCoreService.safetyPictures(ninoId)).thenAnswer(
        (_) async => CryptoCoreSuccess(
          SafetyPictures(
            version: 4,
            status: pictures,
            indices: Uint8List(0),
          ),
        ),
      );
    });

    void messageArrives() => newMessages.add(
          NewMessageAdded(
            message: MessageData(
              id: 1,
              chatId: ninoId,
              type: MessageType.text,
              encryptedMessage: 'Fuzz/x',
              decryptedMessage: 'hi',
              sentAt: DateTime(2026, 12, 22),
              isSent: false,
            ),
          ),
        );

    test(
        'a pictures mismatch (the core clears both checks) is reported as a '
        'mismatch, for as long as the core says so', () async {
      await cubit.fetchChats();
      expect(cubit.state.verifiedChatIds, {ninoId});
      expect(cubit.state.picturesMismatchIds, isEmpty);

      // The inviter's reveal arrives with a message and does not match.
      verified = false;
      status = protected(checked: false);
      pictures = SafetyPicturesStatus.commitMismatch;
      messageArrives();
      await pumpEventQueue();

      expect(cubit.state.picturesMismatchIds, {ninoId});
      expect(cubit.state.verifiedChatIds, isEmpty);
      expect(cubit.state.protectionOf[ninoId]?.checked, isFalse);
      // A chat created protected gets no "compare the new number" offer.
      expect(cubit.state.quantumCheckOfferIds, isEmpty);

      await cubit.refreshVerification();
      expect(cubit.state.picturesMismatchIds, {ninoId});
    });

    test(
        'the person taking the check back themselves is reported as '
        'nothing, also when the app is closed right after the core write',
        () async {
      await cubit.fetchChats();

      // Only the core write happened (the page was left, or the app was
      // killed): nothing else is kept that could turn into a note later.
      verified = false;
      status = protected(checked: false);
      await cubit.refreshVerification();

      expect(cubit.state.picturesMismatchIds, isEmpty);
      expect(cubit.state.verifiedChatIds, isEmpty);
      final prefs = await SharedPreferences.getInstance();
      expect(
        prefs.getKeys().where((key) => key.startsWith('quantum_check_')),
        isEmpty,
      );
    });

    test('an upgraded chat nobody compared yet still gets its one offer',
        () async {
      status = protected(checked: false, fromStart: false);
      await cubit.fetchChats();
      await cubit.refreshVerification();

      expect(cubit.state.picturesMismatchIds, isEmpty);
      expect(cubit.state.quantumCheckOfferIds, {ninoId});
    });

    test('a checked chat is not asked for its pictures at all', () async {
      await cubit.fetchChats();
      verifyNever(() => cryptoCoreService.safetyPictures(any()));
    });

    test('pictures that cannot be read are no mismatch', () async {
      verified = false;
      when(() => cryptoCoreService.safetyPictures(ninoId)).thenAnswer(
        (_) async => const CryptoCoreFailure(CryptoCoreFailureType.internal),
      );
      await cubit.fetchChats();
      expect(cubit.state.picturesMismatchIds, isEmpty);
    });
  });
}
