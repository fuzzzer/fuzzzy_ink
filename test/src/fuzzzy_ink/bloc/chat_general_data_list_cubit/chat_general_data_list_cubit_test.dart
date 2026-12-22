import 'dart:async';
import 'dart:io';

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

  setUpAll(() {
    registerFallbackValue(BiometricScope.chat);
  });

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    stored = [_waitingPerson()];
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

  // Security analysis round 2 (2026-12-22): the core takes a quantum check
  // back when the partner's side of the protection is set up again. The
  // app said nothing; "Checked" and "Quantum-protected" stayed with no
  // note, and the one-time offer was never shown again.
  group('a check the core withdrew', () {
    const ninoId = '11111111-1111-4111-8111-111111111111';
    late bool verified;
    late PqStatus status;

    PqStatus protected({required bool checked}) => PqStatus(
          state: PqChatState.protected,
          fromStart: false,
          refusesClassical: true,
          epoch: 2,
          checked: checked,
        );

    setUp(() {
      stored = [
        StoredChatGeneralData()
          ..chatId = ninoId
          ..chatName = 'Nino'
          ..setupStatus = ChatSetupStatus.connected
          ..didAcceptInvitation = false,
      ];
      verified = true;
      status = protected(checked: true);
      when(() => cryptoCoreService.isVerified(ninoId))
          .thenAnswer((_) async => CryptoCoreSuccess(verified));
      when(() => cryptoCoreService.pqStatus(ninoId))
          .thenAnswer((_) async => CryptoCoreSuccess(status));
    });

    test(
        'is said until the numbers are compared again, and the compare is '
        'offered again', () async {
      await cubit.fetchChats();
      expect(cubit.state.quantumRecheckIds, isEmpty);
      // The offer was shown once, long ago.
      await cubit.quantumCheckOffered(ninoId);

      // The partner's key changed: the core withdraws the quantum check,
      // the identity check stays. A message arrives, the chips are read.
      status = protected(checked: false);
      newMessages.add(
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
      await pumpEventQueue();

      expect(cubit.state.quantumRecheckIds, {ninoId});
      expect(cubit.state.quantumCheckOfferIds, {ninoId});
      expect(cubit.state.verifiedChatIds, {ninoId});
      expect(cubit.state.protectionOf[ninoId]?.checked, isFalse);

      // It stays said across reads (and restarts: it is kept on disk).
      await cubit.refreshVerification();
      expect(cubit.state.quantumRecheckIds, {ninoId});

      // Compared again: the note goes.
      status = protected(checked: true);
      await cubit.refreshVerification();
      expect(cubit.state.quantumRecheckIds, isEmpty);
    });

    test('the person taking the check back themselves is not reported',
        () async {
      await cubit.fetchChats();

      verified = false;
      status = protected(checked: false);
      await cubit.refreshVerification(unmarkedByPerson: ninoId);

      expect(cubit.state.quantumRecheckIds, isEmpty);
      expect(cubit.state.verifiedChatIds, isEmpty);
      await cubit.refreshVerification();
      expect(cubit.state.quantumRecheckIds, isEmpty);
    });

    test('a chat never checked on the new number has nothing withdrawn',
        () async {
      status = protected(checked: false);
      await cubit.fetchChats();
      await cubit.refreshVerification();

      expect(cubit.state.quantumRecheckIds, isEmpty);
      expect(cubit.state.quantumCheckOfferIds, {ninoId});
    });
  });
}
