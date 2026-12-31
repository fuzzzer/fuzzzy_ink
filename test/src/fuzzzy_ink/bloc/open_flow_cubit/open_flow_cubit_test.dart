import 'dart:async';
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as path;

import '../../../../helpers/kept_results.dart';

class _MockCrypto extends Mock implements CryptoCoreService {}

class _MockChats extends Mock implements ChatGeneralDataListRepository {}

class _MockMessages extends Mock implements MessageDataRepository {}

class _MockStore extends Mock implements UserFileStore {}

class _MockQueue extends MockCubit<FileProcessingState>
    implements FileProcessingCubit<FileDecryptionOption> {}

class _MockSendQueue extends MockCubit<FileProcessingState>
    implements FileProcessingCubit<FileEncryptionOption> {}

const _ninoId = '6f1e9b2c-3d4a-4f5b-8c6d-7e8f9a0b1c2d';
const _momId = '0a1b2c3d-4e5f-4a6b-8c7d-9e0f1a2b3c4d';
const _strangerId = '11111111-2222-4333-8444-555555555555';

final _nino = ChatGeneralData(
  chatId: _ninoId,
  chatName: 'Nino',
  setupStatus: ChatSetupStatus.connected,
  didAcceptInvitation: false,
);
final _mom = ChatGeneralData(
  chatId: _momId,
  chatName: 'Mom',
  setupStatus: ChatSetupStatus.invited,
  didAcceptInvitation: false,
);

MessageData _row() => MessageData(
      id: 0,
      chatId: _ninoId,
      type: MessageType.text,
      encryptedMessage: '',
      decryptedMessage: '',
      sentAt: DateTime(2026),
      isSent: false,
    );

void main() {
  late _MockCrypto crypto;
  late _MockChats chats;
  late _MockMessages messages;
  late _MockStore store;
  late _MockQueue queue;
  late StreamController<NewMessageAdded> added;
  late Directory dir;
  late PendingWorkRepository pendingWork;
  late RecognitionRepository recognition;
  late FileQueueCubit fileQueue;

  setUpAll(() => registerFallbackValue(_row()));

  setUp(() {
    crypto = _MockCrypto();
    stubKeptCore(crypto);
    chats = _MockChats();
    messages = _MockMessages();
    store = _MockStore();
    queue = _MockQueue();
    added = StreamController<NewMessageAdded>.broadcast();
    dir = Directory.systemTemp.createTempSync('open_flow_');
    when(() => messages.newMessageUpdates).thenAnswer((_) => added.stream);
    when(() => messages.chatIdOfOpenedMessage(any()))
        .thenAnswer((_) async => null);
    when(() => queue.state).thenReturn(const FileProcessingState());
    when(
      () => queue.addFilesToProcess(
        chatId: any(named: 'chatId'),
        chatName: any(named: 'chatName'),
        filePaths: any(named: 'filePaths'),
        isFollowed: any(named: 'isFollowed'),
        sizeSample: any(named: 'sizeSample'),
      ),
    ).thenReturn([1]);
    when(() => queue.cancelFiles(any())).thenReturn({});
    when(() => chats.getAllChats()).thenAnswer((_) async => [_nino, _mom]);
    when(() => chats.getChatById(_ninoId)).thenAnswer((_) async => _nino);
    when(() => chats.getChatById(_momId)).thenAnswer((_) async => _mom);
    when(() => chats.getChatById(_strangerId)).thenAnswer((_) async => null);
    when(() => store.discardPickedCopy(any())).thenAnswer((_) async {});
    when(() => store.wipe(any())).thenAnswer((_) async {});
    when(() => store.newHandoffPath(any())).thenAnswer(
      (call) async =>
          path.join(dir.path, call.positionalArguments[0] as String),
    );
    when(() => store.isIncoming(any())).thenReturn(false);
    pendingWork = PendingWorkRepository(
      cryptoCoreService: crypto,
      messageDataRepository: messages,
      chatRepository: chats,
      userFileStore: store,
    );
    recognition = RecognitionRepository(
      cryptoCoreService: crypto,
      chatRepository: chats,
      messageDataRepository: messages,
      userFileStore: store,
    );
    // The real queue of the app, over stand-ins for the core's.
    fileQueue = FileQueueCubit(
      cryptoCoreService: crypto,
      userFileStore: store,
      messageDataRepository: messages,
      recognition: recognition,
      pendingWork: pendingWork,
      sendQueue: _MockSendQueue(),
      receiveQueue: queue,
    );
  });

  tearDown(() async {
    await fileQueue.close();
    await added.close();
    dir.deleteSync(recursive: true);
  });

  OpenFlowCubit build() => OpenFlowCubit(
        cryptoCoreService: crypto,
        chatRepository: chats,
        userFileStore: store,
        queue: fileQueue,
        pendingWork: pendingWork,
        recognition: recognition,
      );

  void peekAnswers(CryptoCorePeek peek) {
    when(
      () => crypto.peekPasted(
        text: any(named: 'text'),
        chatIds: any(named: 'chatIds'),
      ),
    ).thenAnswer((_) async => CryptoCoreSuccess(peek));
  }

  /// The core's answer to opening a message: a text comes back kept, with
  /// its history seal and a receipt.
  void decryptAnswers(CryptoCoreResponse<String> res) {
    when(
      () => crypto.decryptTextKept(
        chatId: any(named: 'chatId'),
        blob: any(named: 'blob'),
      ),
    ).thenAnswer(
      (_) async => switch (res) {
        CryptoCoreSuccess<String>(:final data) =>
          openedText(data, encryptedMessage: 'AwEC'),
        CryptoCoreFailure<String>(:final type) =>
          CryptoCoreFailure<CryptoCoreOpenedText>(type),
      },
    );
  }

  group('a pasted message', () {
    test('is recognised among connected people only, opened and kept',
        () async {
      peekAnswers(
        const CryptoCorePeek(kind: CryptoCorePeekKind.message, chatId: _ninoId),
      );
      decryptAnswers(const CryptoCoreSuccess('see you at 6'));
      when(
        () => messages.addMessage(
          any(),
          notifyListeners: true,
          seal: any(named: 'seal'),
        ),
      ).thenAnswer((_) async => 9);

      final cubit = build();
      await cubit.open(const OpenPastedText('  Fuzz/AwEC \n'));

      verify(
        () => crypto.peekPasted(text: 'Fuzz/AwEC', chatIds: [_ninoId]),
      ).called(1);
      verify(() => crypto.decryptTextKept(chatId: _ninoId, blob: 'Fuzz/AwEC'))
          .called(1);
      expect(cubit.state.phase, OpenPhase.openedText);
      expect(cubit.state.openedText, 'see you at 6');
      expect(cubit.state.chat, _nino);
      expect(cubit.state.historyRowId, 9);
      final row = verify(
        () => messages.addMessage(
          captureAny(),
          notifyListeners: true,
          seal: any(named: 'seal'),
        ),
      ).captured.single as MessageData;
      expect((row.isSent, row.encryptedMessage), (false, 'AwEC'));
      expect(cubit.state.toString(), isNot(contains('see you')));
      await cubit.close();
    });

    for (final (failure, problem) in [
      (CryptoCoreFailureType.replay, OpenProblem.alreadyOpened),
      (CryptoCoreFailureType.tooOld, OpenProblem.tooOld),
      (CryptoCoreFailureType.newerVersion, OpenProblem.newerApp),
      (CryptoCoreFailureType.unprotected, OpenProblem.unprotected),
      (CryptoCoreFailureType.corrupt, OpenProblem.damaged),
      (CryptoCoreFailureType.wrongChat, OpenProblem.damaged),
      (CryptoCoreFailureType.storeLocked, OpenProblem.failed),
    ]) {
      test('$failure is "$problem", with the person', () async {
        peekAnswers(
          const CryptoCorePeek(
            kind: CryptoCorePeekKind.message,
            chatId: _ninoId,
          ),
        );
        decryptAnswers(CryptoCoreFailure(failure));
        final cubit = build();
        await cubit.open(const OpenPastedText('Fuzz/AwEC'));
        expect(cubit.state.phase, OpenPhase.problem);
        expect(cubit.state.problem, problem);
        expect(cubit.state.chat, _nino);
        verifyNever(
          () => messages.addMessage(
            any(),
            notifyListeners: true,
            seal: any(named: 'seal'),
          ),
        );
        await cubit.close();
      });
    }

    test(
        'a protected one opened before: the core names no chat, this '
        "phone's history does (PQ_LAYER.md §9.6)", () async {
      peekAnswers(const CryptoCorePeek(kind: CryptoCorePeekKind.message));
      when(() => messages.chatIdOfOpenedMessage('Fuzz/BwEC'))
          .thenAnswer((_) async => _ninoId);
      final cubit = build();
      await cubit.open(const OpenPastedText('Fuzz/BwEC'));
      expect(cubit.state.problem, OpenProblem.alreadyOpened);
      expect(cubit.state.chat, _nino);
      verifyNever(
        () => crypto.decryptTextKept(
          chatId: any(named: 'chatId'),
          blob: any(named: 'blob'),
        ),
      );
      await cubit.close();
    });

    test('one from none of your people cannot be opened', () async {
      peekAnswers(const CryptoCorePeek(kind: CryptoCorePeekKind.message));
      final cubit = build();
      await cubit.open(const OpenPastedText('Fuzz/AwEC'));
      expect(cubit.state.problem, OpenProblem.damaged);
      verifyNever(
        () => crypto.decryptTextKept(
          chatId: any(named: 'chatId'),
          blob: any(named: 'blob'),
        ),
      );
      await cubit.close();
    });
  });

  group('a message link (security review 2026-10-26)', () {
    test('an already opened protected one says "Already opened"', () async {
      peekAnswers(const CryptoCorePeek(kind: CryptoCorePeekKind.message));
      when(() => messages.chatIdOfOpenedMessage('Fuzz/BwEC'))
          .thenAnswer((_) async => _ninoId);
      final cubit = build();
      await cubit.open(const OpenMessageLink(encryptedMessage: 'BwEC'));
      expect(cubit.state.problem, OpenProblem.alreadyOpened);
      expect(cubit.state.chat, _nino);
      await cubit.close();
    });

    test('for someone not on this phone is "Not from your people"', () async {
      peekAnswers(const CryptoCorePeek(kind: CryptoCorePeekKind.message));
      final cubit = build();
      await cubit.open(const OpenMessageLink(encryptedMessage: 'AwEC'));
      expect(cubit.state.problem, OpenProblem.notFromYourPeople);
      await cubit.close();
    });

    test(
        'for a person: recognised by the peek, nothing opened until Open, '
        'then opened once', () async {
      peekAnswers(
        const CryptoCorePeek(kind: CryptoCorePeekKind.message, chatId: _ninoId),
      );
      decryptAnswers(const CryptoCoreSuccess('hi'));
      when(
        () => messages.addMessage(
          any(),
          notifyListeners: true,
          seal: any(named: 'seal'),
        ),
      ).thenAnswer((_) async => 3);
      final cubit = build();
      await cubit.open(const OpenMessageLink(encryptedMessage: 'AwEC'));
      expect(cubit.state.phase, OpenPhase.confirmMessage);
      expect(cubit.state.chat, _nino);
      verify(
        () => crypto.peekPasted(text: 'Fuzz/AwEC', chatIds: [_ninoId]),
      ).called(1);
      verifyNever(
        () => crypto.decryptTextKept(
          chatId: any(named: 'chatId'),
          blob: any(named: 'blob'),
        ),
      );

      await cubit.confirmOpen();
      expect(cubit.state.phase, OpenPhase.openedText);
      verify(() => crypto.decryptTextKept(chatId: _ninoId, blob: 'Fuzz/AwEC'))
          .called(1);
      await cubit.close();
    });

    test('anything but a message under /message opens nothing', () async {
      peekAnswers(
        const CryptoCorePeek(
          kind: CryptoCorePeekKind.acceptance,
          chatId: _ninoId,
        ),
      );
      final cubit = build();
      await cubit.open(const OpenMessageLink(encryptedMessage: 'AgE'));
      expect(cubit.state.problem, OpenProblem.damaged);
      expect(cubit.state.route, isNull);
      await cubit.close();
    });

    test('pasted as text: the paste is the action, it opens at once', () async {
      peekAnswers(
        const CryptoCorePeek(kind: CryptoCorePeekKind.message, chatId: _ninoId),
      );
      decryptAnswers(const CryptoCoreSuccess('hi'));
      when(
        () => messages.addMessage(
          any(),
          notifyListeners: true,
          seal: any(named: 'seal'),
        ),
      ).thenAnswer((_) async => 3);
      final cubit = build();
      await cubit.open(
        const OpenPastedText('https://ink.fuzzzycore.com/message#AwEC'),
      );
      expect(cubit.state.phase, OpenPhase.openedText);
      verify(() => crypto.decryptTextKept(chatId: _ninoId, blob: 'Fuzz/AwEC'))
          .called(1);
      await cubit.close();
    });
  });

  group('invites and replies', () {
    test("someone else's invite goes on to accepting it", () async {
      peekAnswers(
        const CryptoCorePeek(
          kind: CryptoCorePeekKind.invitation,
          chatId: _strangerId,
        ),
      );
      final cubit = build();
      await cubit.open(const OpenPastedText('Fuzz/AQE'));
      expect(cubit.state.route, isA<OpenRouteInvite>());
      expect((cubit.state.route! as OpenRouteInvite).invitation, 'Fuzz/AQE');
      cubit.routeTaken();
      expect(cubit.state.route, isNull);
      await cubit.close();
    });

    test('an invite link is read as its blob', () async {
      peekAnswers(
        const CryptoCorePeek(
          kind: CryptoCorePeekKind.invitation,
          chatId: _strangerId,
        ),
      );
      final cubit = build();
      await cubit.open(
        const OpenPastedText('https://ink.fuzzzycore.com/invite#AQE'),
      );
      verify(
        () => crypto.peekPasted(text: 'Fuzz/AQE', chatIds: [_ninoId]),
      ).called(1);
      expect(cubit.state.route, isA<OpenRouteInvite>());
      await cubit.close();
    });

    test('my own waiting invite, and one already answered', () async {
      peekAnswers(
        const CryptoCorePeek(
          kind: CryptoCorePeekKind.invitation,
          chatId: _momId,
        ),
      );
      final cubit = build();
      await cubit.open(const OpenPastedText('Fuzz/AQE'));
      expect(cubit.state.problem, OpenProblem.ownInvite);

      peekAnswers(
        const CryptoCorePeek(
          kind: CryptoCorePeekKind.invitation,
          chatId: _ninoId,
        ),
      );
      await cubit.startOver();
      await cubit.open(const OpenPastedText('Fuzz/AQE'));
      expect(cubit.state.problem, OpenProblem.alreadyConnected);
      expect(cubit.state.chat, _nino);
      await cubit.close();
    });

    test('the reply to my invite finishes connecting', () async {
      peekAnswers(
        const CryptoCorePeek(
          kind: CryptoCorePeekKind.acceptance,
          chatId: _momId,
        ),
      );
      final cubit = build();
      await cubit.open(const OpenPastedText('Fuzz/AgE'));
      final route = cubit.state.route! as OpenRouteReply;
      expect((route.chat, route.acceptance), (_mom, 'Fuzz/AgE'));
      await cubit.close();
    });

    test(
        'a pairing with no remembered reply (made before 1.1.5, or '
        'repaired): a valid reply pasted later is "someone else may have '
        'answered", never "already connected": the core proves that it '
        'answers the invite, not who sent it (security analysis round 3)',
        () async {
      peekAnswers(
        const CryptoCorePeek(
          kind: CryptoCorePeekKind.acceptance,
          chatId: _ninoId,
        ),
      );
      when(() => chats.isPairedAcceptance(_ninoId, 'Fuzz/genuine'))
          .thenAnswer((_) async => false);
      when(
        () =>
            crypto.checkAcceptance(chatId: _ninoId, acceptance: 'Fuzz/genuine'),
      ).thenAnswer((_) async => const CryptoCoreSuccess(null));
      final cubit = build();

      await cubit.open(const OpenPastedText('Fuzz/genuine'));

      final route = cubit.state.route;
      expect(route, isA<OpenRouteSecondReply>());
      expect((route! as OpenRouteSecondReply).chat.chatId, _ninoId);
      expect(cubit.state.problem, isNull);
      await cubit.close();
    });

    test(
        'text longer than any locked message is said so, and nothing is '
        'handed to the core (security analysis round 2)', () async {
      final cubit = build();
      final long = 'Fuzz/${'A' * OpenFlowCubit.maxPastedLength}';

      await cubit.open(OpenPastedText(long));

      expect(cubit.state.problem, OpenProblem.tooLong);
      verifyNever(
        () => crypto.peekPasted(
          text: any(named: 'text'),
          chatIds: any(named: 'chatIds'),
        ),
      );
      await cubit.close();
    });

    group(
        'a genuine long message from an app without the limit (security '
        'analysis round 3)', () {
      test(
          "the limits are the core's: 1 MiB of text, 1 485 482 as pasted or "
          'as a text file', () {
        expect(LockFlowCubit.maxTextBytes, 1048576);
        expect(OpenFlowCubit.maxPastedLength, 1485482);
      });

      test(
          'a locked text saved as a file at the limit is left to the core, '
          'whatever it answers', () async {
        final file = path.join(dir.path, 'at-limit.txt');
        File(file).writeAsStringSync(
          'Fuzz/${'A' * (OpenFlowCubit.maxPastedLength - 5)}',
        );
        when(
          () => crypto.peekFile(
            inputPath: file,
            chatIds: any(named: 'chatIds'),
          ),
        ).thenAnswer(
          (_) async => const CryptoCoreSuccess(
            CryptoCorePeek(kind: CryptoCorePeekKind.notFuzzzy),
          ),
        );
        final cubit = build();

        await cubit.open(OpenChosenFile(file));

        expect(cubit.state.problem, OpenProblem.notFuzzzy);
        await cubit.close();
      });

      test(
          'a pasted message the core refuses as over its limit is "too '
          'long", not "cut off, ask them to send it again"', () async {
        peekAnswers(
          const CryptoCorePeek(
            kind: CryptoCorePeekKind.message,
            chatId: _ninoId,
          ),
        );
        decryptAnswers(
          const CryptoCoreFailure(CryptoCoreFailureType.unsupportedFormat),
        );
        final cubit = build();
        // Longer than the longest text the core locks, shorter than what
        // the app refuses on its own.
        final long = 'Fuzz/${'A' * (OpenFlowCubit.longestTextAsPasted + 8)}';
        expect(long.length, lessThan(OpenFlowCubit.maxPastedLength));

        await cubit.open(OpenPastedText(long));

        expect(cubit.state.problem, OpenProblem.tooLong);
        await cubit.close();
      });

      test('the same refusal for a message of ordinary length stays "damaged"',
          () async {
        peekAnswers(
          const CryptoCorePeek(
            kind: CryptoCorePeekKind.message,
            chatId: _ninoId,
          ),
        );
        decryptAnswers(
          const CryptoCoreFailure(CryptoCoreFailureType.unsupportedFormat),
        );
        final cubit = build();

        await cubit.open(const OpenPastedText('Fuzz/AwEC'));

        expect(cubit.state.problem, OpenProblem.damaged);
        await cubit.close();
      });

      test(
          'a locked text saved as a file that is longer than any message is '
          '"too long", not "this is not from Fuzzzy Ink"', () async {
        final file = path.join(dir.path, 'long.txt');
        File(file).writeAsStringSync(
          'Fuzz/${'A' * OpenFlowCubit.maxPastedLength}',
        );
        when(
          () => crypto.peekFile(
            inputPath: file,
            chatIds: any(named: 'chatIds'),
          ),
        ).thenAnswer(
          (_) async => const CryptoCoreSuccess(
            CryptoCorePeek(kind: CryptoCorePeekKind.notFuzzzy),
          ),
        );
        final cubit = build();

        await cubit.open(OpenChosenFile(file));

        expect(cubit.state.problem, OpenProblem.tooLong);
        await cubit.close();
      });

      test('any other large file the core does not know stays "not Fuzzzy"',
          () async {
        final file = path.join(dir.path, 'photo.jpg');
        File(file).writeAsBytesSync(
          List.filled(OpenFlowCubit.maxPastedLength + 8, 0x41),
        );
        when(
          () => crypto.peekFile(
            inputPath: file,
            chatIds: any(named: 'chatIds'),
          ),
        ).thenAnswer(
          (_) async => const CryptoCoreSuccess(
            CryptoCorePeek(kind: CryptoCorePeekKind.notFuzzzy),
          ),
        );
        final cubit = build();

        await cubit.open(OpenChosenFile(file));

        expect(cubit.state.problem, OpenProblem.notFuzzzy);
        await cubit.close();
      });
    });

    test('the same reply again, a second reply, a stranger', () async {
      peekAnswers(
        const CryptoCorePeek(
          kind: CryptoCorePeekKind.acceptance,
          chatId: _ninoId,
        ),
      );
      when(() => chats.isPairedAcceptance(_ninoId, 'Fuzz/same'))
          .thenAnswer((_) async => true);
      when(() => chats.isPairedAcceptance(_ninoId, 'Fuzz/other'))
          .thenAnswer((_) async => false);
      when(() => chats.isPairedAcceptance(_ninoId, 'Fuzz/forged'))
          .thenAnswer((_) async => false);
      when(
        () => crypto.checkAcceptance(chatId: _ninoId, acceptance: 'Fuzz/other'),
      ).thenAnswer((_) async => const CryptoCoreSuccess(null));
      when(
        () =>
            crypto.checkAcceptance(chatId: _ninoId, acceptance: 'Fuzz/forged'),
      ).thenAnswer(
        (_) async => const CryptoCoreFailure(CryptoCoreFailureType.wrongChat),
      );
      final cubit = build();
      await cubit.open(const OpenPastedText('Fuzz/same'));
      expect(cubit.state.problem, OpenProblem.alreadyConnected);
      await cubit.startOver();
      await cubit.open(const OpenPastedText('Fuzz/other'));
      expect(cubit.state.route, isA<OpenRouteSecondReply>());
      // A reply that does not answer this chat's invite raises no alarm
      // (security review 2026-10-26).
      cubit.routeTaken();
      await cubit.open(const OpenPastedText('Fuzz/forged'));
      expect(cubit.state.route, isNull);
      expect(cubit.state.problem, OpenProblem.damaged);
      await cubit.startOver();

      // An unprotected second reply to a protected invite is said as a
      // possible downgrade, never as damage (security analysis round 1).
      peekAnswers(
        const CryptoCorePeek(
          kind: CryptoCorePeekKind.acceptance,
          chatId: _ninoId,
        ),
      );
      when(() => chats.isPairedAcceptance(_ninoId, 'Fuzz/classic'))
          .thenAnswer((_) async => false);
      when(
        () =>
            crypto.checkAcceptance(chatId: _ninoId, acceptance: 'Fuzz/classic'),
      ).thenAnswer(
        (_) async => const CryptoCoreFailure(CryptoCoreFailureType.unprotected),
      );
      await cubit.open(const OpenPastedText('Fuzz/classic'));
      expect(cubit.state.problem, OpenProblem.downgradedReply);
      expect(cubit.state.chat?.chatId, _ninoId);
      await cubit.startOver();

      peekAnswers(
        const CryptoCorePeek(
          kind: CryptoCorePeekKind.acceptance,
          chatId: _strangerId,
        ),
      );
      cubit.routeTaken();
      await cubit.open(const OpenPastedText('Fuzz/AgE'));
      expect(cubit.state.problem, OpenProblem.notFromYourPeople);
      await cubit.close();
    });
  });

  group('everything else', () {
    for (final (kind, problem) in [
      (CryptoCorePeekKind.newerVersion, OpenProblem.newerApp),
      (CryptoCorePeekKind.notFuzzzy, OpenProblem.notFuzzzy),
      (CryptoCorePeekKind.damaged, OpenProblem.damaged),
    ]) {
      test('$kind is "$problem"', () async {
        peekAnswers(CryptoCorePeek(kind: kind));
        final cubit = build();
        await cubit.open(const OpenPastedText('something'));
        expect(cubit.state.problem, problem);
        await cubit.close();
      });
    }

    test('an empty paste is not Fuzzzy Ink', () async {
      final cubit = build();
      await cubit.open(const OpenPastedText('   '));
      expect(cubit.state.problem, OpenProblem.notFuzzzy);
      await cubit.close();
    });
  });

  group('password items', () {
    test('text asks for its password; a wrong one says so', () async {
      peekAnswers(const CryptoCorePeek(kind: CryptoCorePeekKind.passwordText));
      when(
        () => crypto.passwordOpenText(password: 'wrong', blob: 'Fuzz/BQ'),
      ).thenAnswer(
        (_) async =>
            const CryptoCoreFailure(CryptoCoreFailureType.wrongPassword),
      );
      when(
        () => crypto.passwordOpenText(password: 'right', blob: 'Fuzz/BQ'),
      ).thenAnswer((_) async => const CryptoCoreSuccess('hello'));

      final cubit = build();
      await cubit.open(const OpenPastedText('Fuzz/BQ'));
      expect(cubit.state.phase, OpenPhase.password);
      await cubit.openWithPassword('wrong');
      expect(cubit.state.phase, OpenPhase.password);
      expect(cubit.state.isPasswordWrong, isTrue);
      await cubit.openWithPassword('right');
      expect(cubit.state.phase, OpenPhase.openedText);
      expect(cubit.state.openedText, 'hello');
      expect(cubit.state.chat, isNull);
      verifyNever(
        () => messages.addMessage(
          any(),
          notifyListeners: true,
          seal: any(named: 'seal'),
        ),
      );
      await cubit.close();
    });

    test('a file opens into one hand-off copy, wiped when Open closes',
        () async {
      final file = path.join(dir.path, 'notes.txt.fuzz');
      File(file).writeAsStringSync('x');
      when(
        () => crypto.peekFile(
          inputPath: file,
          chatIds: any(named: 'chatIds'),
        ),
      ).thenAnswer(
        (_) async => const CryptoCoreSuccess(
          CryptoCorePeek(kind: CryptoCorePeekKind.passwordFile),
        ),
      );
      final events = StreamController<FileProcessingProgress>();
      when(
        () => crypto.decryptFileWithPassword(
          password: 'pw',
          inputPath: file,
          outputPath: path.join(dir.path, 'notes.txt'),
        ),
      ).thenAnswer(
        (_) async => CryptoCoreSuccess(
          FileProcessingHandler(
            progressStream: events.stream,
            pause: () {},
            resume: () {},
            cancel: () {},
          ),
        ),
      );

      final cubit = build();
      await cubit.open(OpenChosenFile(file));
      expect(cubit.state.phase, OpenPhase.password);
      await cubit.openWithPassword('pw');
      expect(cubit.state.phase, OpenPhase.working);
      events
        ..add(FileProcessingProgress(progress: 0.5))
        ..add(FileProcessingProgress(progress: 1, isComplete: true));
      await pumpEventQueue();
      expect(cubit.state.phase, OpenPhase.openedFile);
      expect(cubit.state.openedFile!.name, 'notes.txt');
      expect(
        cubit.state.openedFile!.plainPath,
        path.join(dir.path, 'notes.txt'),
      );
      await cubit.close();
      verify(() => store.wipe(path.join(dir.path, 'notes.txt'))).called(1);
      await events.close();
    });

    test('a wrong password on a file goes back to the question', () async {
      final file = path.join(dir.path, 'a.fuzz');
      File(file).writeAsStringSync('x');
      when(
        () => crypto.peekFile(
          inputPath: file,
          chatIds: any(named: 'chatIds'),
        ),
      ).thenAnswer(
        (_) async => const CryptoCoreSuccess(
          CryptoCorePeek(kind: CryptoCorePeekKind.passwordFile),
        ),
      );
      when(
        () => crypto.decryptFileWithPassword(
          password: any(named: 'password'),
          inputPath: any(named: 'inputPath'),
          outputPath: any(named: 'outputPath'),
        ),
      ).thenAnswer(
        (_) async => CryptoCoreSuccess(
          FileProcessingHandler(
            progressStream: Stream.value(
              FileProcessingProgress(
                progress: 0,
                isComplete: true,
                errorMessage: CryptoCoreFailureType.wrongPassword.name,
              ),
            ),
            pause: () {},
            resume: () {},
            cancel: () {},
          ),
        ),
      );
      final cubit = build();
      await cubit.open(OpenChosenFile(file));
      await cubit.openWithPassword('nope');
      await pumpEventQueue();
      expect(cubit.state.phase, OpenPhase.password);
      expect(cubit.state.isPasswordWrong, isTrue);
      await cubit.close();
    });
  });

  group('files from people', () {
    late StreamController<FileProcessingState> queueStates;
    late String file;

    setUp(() {
      queueStates = StreamController<FileProcessingState>();
      whenListen(queue, queueStates.stream);
      file = path.join(dir.path, 'lease.pdf.fuzz');
      File(file).writeAsStringSync('x');
      when(
        () => crypto.peekFile(
          inputPath: file,
          chatIds: any(named: 'chatIds'),
        ),
      ).thenAnswer(
        (_) async => const CryptoCoreSuccess(
          CryptoCorePeek(kind: CryptoCorePeekKind.chatFile, chatId: _ninoId),
        ),
      );
    });

    tearDown(() => queueStates.close());

    FileProcessingData data() => FileProcessingData(
          id: 1,
          chatId: _ninoId,
          chatName: 'Nino',
          inputFilePath: file,
          encryptionStartTime: DateTime(2026),
        );

    test('join the receive queue; the kept container opens again', () async {
      final cubit = build();
      await cubit.open(OpenChosenFile(file));
      expect(cubit.state.phase, OpenPhase.working);
      await pumpEventQueue();
      verify(
        () => queue.addFilesToProcess(
          chatId: _ninoId,
          chatName: 'Nino',
          filePaths: [file],
          isFollowed: true,
          sizeSample: any(named: 'sizeSample'),
        ),
      ).called(1);

      queueStates.add(
        FileProcessingState(currentProcessingFile: data(), progress: 0.3),
      );
      await pumpEventQueue();
      expect(cubit.state.progress, 0.3);

      const stored = 'chats/Nino (x)/lease.pdf.fuzz';
      queueStates.add(
        FileProcessingState(
          processedFiles: [
            data().copyWith(
              status: FileProcessingStatus.completed,
              outputFilePath: stored,
              keptFileKey: 'a2V5',
            ),
          ],
        ),
      );
      await pumpEventQueue();
      expect(cubit.state.phase, OpenPhase.openedFile);
      final opened = cubit.state.openedFile!;
      expect(opened.name, 'lease.pdf');
      expect(opened.keptRow!.keptFileKey, 'a2V5');
      expect(opened.plainPath, isNull, reason: 'no plain copy is kept');

      added.add(
        NewMessageAdded(
          message: _row().copyWith(
            id: 12,
            type: MessageType.file,
            encryptedMessage: stored,
          ),
        ),
      );
      await pumpEventQueue();
      expect(cubit.state.historyRowId, 12);
      expect(cubit.state.openedFile!.keptRow!.id, 12);
      await cubit.close();
    });

    test('the queue wrote the row before it reported the file', () async {
      final cubit = build();
      await cubit.open(OpenChosenFile(file));
      queueStates.add(
        FileProcessingState(
          processedFiles: [
            data().copyWith(
              status: FileProcessingStatus.completed,
              outputFilePath: 'chats/Nino (x)/lease.pdf.fuzz',
              keptFileKey: 'a2V5',
              historyRowId: 31,
            ),
          ],
        ),
      );
      await pumpEventQueue();
      expect(cubit.state.phase, OpenPhase.openedFile);
      expect(cubit.state.historyRowId, 31);
      expect(cubit.state.openedFile!.keptRow!.id, 31);
      await cubit.close();
    });

    for (final status in [
      FileProcessingStatus.failed,
      FileProcessingStatus.canceled,
    ]) {
      test(
          'a file whose key is spent but which did not open ($status) is '
          'kept: "open it from history", never "ask to resend"', () async {
        final cubit = build();
        await cubit.open(OpenChosenFile(file));
        queueStates.add(
          FileProcessingState(
            processedFiles: [
              data().copyWith(
                status: status,
                outputFilePath: 'chats/Nino (x)/lease.pdf.fuzz',
                keptFileKey: 'a2V5',
                historyRowId: 32,
                failure: FileProcessingFailure(
                  type: FileProcessingFailureType.keptInHistory,
                ),
              ),
            ],
          ),
        );
        await pumpEventQueue();
        expect(cubit.state.problem, OpenProblem.keptInHistory);
        expect(cubit.state.chat, _nino);
        await cubit.close();
      });
    }

    for (final (status, failure, problem) in [
      (
        FileProcessingStatus.failed,
        FileProcessingFailureType.alreadyUnfuzzed,
        OpenProblem.alreadyOpened,
      ),
      (
        FileProcessingStatus.failed,
        FileProcessingFailureType.stillArriving,
        OpenProblem.stillArriving,
      ),
      (
        FileProcessingStatus.failed,
        FileProcessingFailureType.tooOld,
        OpenProblem.tooOld,
      ),
      (
        FileProcessingStatus.failed,
        FileProcessingFailureType.cannotOpenAskResend,
        OpenProblem.askResend,
      ),
      (
        FileProcessingStatus.failed,
        FileProcessingFailureType.unprotected,
        OpenProblem.unprotected,
      ),
      (FileProcessingStatus.canceled, null, OpenProblem.askResend),
    ]) {
      test('$status ${failure?.name} is "$problem"', () async {
        final cubit = build();
        await cubit.open(OpenChosenFile(file));
        queueStates.add(
          FileProcessingState(
            processedFiles: [
              data().copyWith(
                status: status,
                failure: failure == null
                    ? null
                    : FileProcessingFailure(type: failure),
              ),
            ],
          ),
        );
        await pumpEventQueue();
        expect(cubit.state.problem, problem);
        expect(cubit.state.chat, _nino);
        await cubit.close();
      });
    }

    test('Cancel stops the queue', () async {
      final cubit = build();
      await cubit.open(OpenChosenFile(file));
      await pumpEventQueue();
      cubit.cancel();
      verify(() => queue.cancelFiles([1])).called(1);
      await cubit.close();
    });
  });

  test('a .fuzz file of locked text opens like a paste of it', () async {
    final file = path.join(dir.path, 'fuzzzy-ink-message.fuzz');
    File(file).writeAsStringSync('Fuzz/AwEC\n');
    when(
      () => crypto.peekFile(inputPath: file, chatIds: any(named: 'chatIds')),
    ).thenAnswer(
      (_) async => const CryptoCoreSuccess(
        CryptoCorePeek(
          kind: CryptoCorePeekKind.message,
          chatId: _ninoId,
          isTextFile: true,
        ),
      ),
    );
    decryptAnswers(const CryptoCoreSuccess('from a file'));
    when(
      () => messages.addMessage(
        any(),
        notifyListeners: true,
        seal: any(named: 'seal'),
      ),
    ).thenAnswer((_) async => 5);
    final cubit = build();
    await cubit.open(OpenChosenFile(file));
    verify(() => crypto.decryptTextKept(chatId: _ninoId, blob: 'Fuzz/AwEC'))
        .called(1);
    expect(cubit.state.openedText, 'from a file');
    verify(() => store.discardPickedCopy(file)).called(1);
    await cubit.close();
  });

  group('chosen or dropped on Open', () {
    late String file;

    setUp(() {
      file = path.join(dir.path, 'x.fuzz');
      File(file).writeAsStringSync('x');
    });

    void isA(CryptoCorePeek peek) {
      when(
        () => crypto.peekFile(inputPath: file, chatIds: any(named: 'chatIds')),
      ).thenAnswer((_) async => CryptoCoreSuccess(peek));
    }

    test('one locked file opens at once, as ever', () async {
      isA(
        const CryptoCorePeek(
          kind: CryptoCorePeekKind.chatFile,
          chatId: _ninoId,
        ),
      );
      final cubit = build();
      await cubit.openFiles([file]);
      expect(cubit.state.phase, OpenPhase.working);
      await cubit.close();
    });

    test(
        'an ordinary file, or one that is gone, goes to the list, where it '
        'can be locked or is explained', () async {
      isA(const CryptoCorePeek(kind: CryptoCorePeekKind.notFuzzzy));
      final cubit = build();
      for (final filePath in [file, path.join(dir.path, 'gone')]) {
        await cubit.openFiles([filePath]);
        expect(cubit.state.phase, OpenPhase.files);
        expect(cubit.state.filePaths, [filePath]);
      }
      await cubit.close();
    });

    test('several go to the list and none is opened', () async {
      isA(
        const CryptoCorePeek(
          kind: CryptoCorePeekKind.chatFile,
          chatId: _ninoId,
        ),
      );
      final cubit = build();
      await cubit.openFiles([file, '/other']);
      expect(cubit.state.phase, OpenPhase.files);
      verifyNever(
        () => queue.addFilesToProcess(
          chatId: any(named: 'chatId'),
          chatName: any(named: 'chatName'),
          filePaths: any(named: 'filePaths'),
          isFollowed: any(named: 'isFollowed'),
          sizeSample: any(named: 'sizeSample'),
        ),
      );
      await cubit.openFiles(const []);
      expect(cubit.state.phase, OpenPhase.files);
      await cubit.close();
    });
  });

  group('a file another app handed over (security review 2026-10-26)', () {
    void peekFileAnswers(String file, CryptoCorePeek peek) {
      when(
        () => crypto.peekFile(inputPath: file, chatIds: any(named: 'chatIds')),
      ).thenAnswer((_) async => CryptoCoreSuccess(peek));
    }

    group(
        'a protected file chosen again names no chat: the kept containers say '
        'whether it was received here (security analysis round 1)', () {
      late String picked;

      setUp(() {
        picked = path.join(dir.path, 'picked', 'lease.pdf.fuzz');
        final bytes = List<int>.generate(150 * 1024, (i) => (i * 7) % 251);
        File(picked)
          ..createSync(recursive: true)
          ..writeAsBytesSync(bytes);
        File(path.join(dir.path, 'kept', 'lease.pdf.fuzz'))
          ..createSync(recursive: true)
          ..writeAsBytesSync(bytes);
        File(path.join(dir.path, 'kept', 'other.fuzz'))
          ..createSync(recursive: true)
          ..writeAsBytesSync([...bytes]..[bytes.length - 1] ^= 1);
        when(() => store.resolve(any())).thenAnswer(
          (call) => path.join(dir.path, call.positionalArguments[0] as String),
        );
        when(() => messages.getReceivedFilePathsForChat(any()))
            .thenAnswer((_) async => const []);
        peekFileAnswers(
          picked,
          const CryptoCorePeek(kind: CryptoCorePeekKind.chatFile),
        );
      });

      test('the same bytes as a kept file: already opened, with its person',
          () async {
        when(() => messages.getReceivedFilePathsForChat(_ninoId)).thenAnswer(
          (_) async => ['kept/other.fuzz', 'kept/lease.pdf.fuzz'],
        );
        final cubit = build();
        await cubit.open(OpenChosenFile(picked));
        expect(cubit.state.problem, OpenProblem.alreadyOpened);
        expect(cubit.state.chat?.chatId, _ninoId);
        await cubit.close();
      });

      test('differs only at its end: still damaged', () async {
        when(() => messages.getReceivedFilePathsForChat(_ninoId))
            .thenAnswer((_) async => ['kept/other.fuzz']);
        final cubit = build();
        await cubit.open(OpenChosenFile(picked));
        expect(cubit.state.problem, OpenProblem.damaged);
        expect(cubit.state.chat, isNull);
        await cubit.close();
      });
    });

    test('a message waits for Open, then opens once', () async {
      final file = path.join(dir.path, 'fuzzzy-ink-message.fuzz');
      File(file).writeAsStringSync('Fuzz/AwEC\n');
      peekFileAnswers(
        file,
        const CryptoCorePeek(
          kind: CryptoCorePeekKind.message,
          chatId: _ninoId,
          isTextFile: true,
        ),
      );
      decryptAnswers(const CryptoCoreSuccess('from a file'));
      when(
        () => messages.addMessage(
          any(),
          notifyListeners: true,
          seal: any(named: 'seal'),
        ),
      ).thenAnswer((_) async => 5);
      final cubit = build();
      await cubit.open(OpenArrivedFile(file));
      expect(cubit.state.phase, OpenPhase.confirmMessage);
      expect(cubit.state.chat, _nino);
      verifyNever(
        () => crypto.decryptTextKept(
          chatId: any(named: 'chatId'),
          blob: any(named: 'blob'),
        ),
      );
      await cubit.confirmOpen();
      verify(() => crypto.decryptTextKept(chatId: _ninoId, blob: 'Fuzz/AwEC'))
          .called(1);
      expect(cubit.state.openedText, 'from a file');
      await cubit.close();
    });

    test("a person's file waits for Open before it joins the queue", () async {
      final file = path.join(dir.path, 'photo.jpg.fuzz');
      File(file).writeAsStringSync('FUZZ');
      peekFileAnswers(
        file,
        const CryptoCorePeek(
          kind: CryptoCorePeekKind.chatFile,
          chatId: _ninoId,
        ),
      );
      when(
        () => queue.addFilesToProcess(
          chatId: any(named: 'chatId'),
          chatName: any(named: 'chatName'),
          filePaths: any(named: 'filePaths'),
          isFollowed: any(named: 'isFollowed'),
          sizeSample: any(named: 'sizeSample'),
        ),
      ).thenReturn([1]);
      final cubit = build();
      await cubit.open(OpenArrivedFile(file));
      expect(cubit.state.phase, OpenPhase.confirmMessage);
      expect(cubit.state.pendingFilePath, file);
      verifyNever(
        () => queue.addFilesToProcess(
          chatId: any(named: 'chatId'),
          chatName: any(named: 'chatName'),
          filePaths: any(named: 'filePaths'),
          isFollowed: any(named: 'isFollowed'),
          sizeSample: any(named: 'sizeSample'),
        ),
      );
      await cubit.confirmOpen();
      await pumpEventQueue();
      verify(
        () => queue.addFilesToProcess(
          chatId: _ninoId,
          chatName: 'Nino',
          filePaths: [file],
          isFollowed: true,
          sizeSample: any(named: 'sizeSample'),
        ),
      ).called(1);
      await cubit.close();
    });

    test(
        "a person's file left at Open's question (Not now) spends nothing "
        'and its hand-off copy goes', () async {
      final file = path.join(dir.path, 'photo.jpg.fuzz');
      File(file).writeAsStringSync('FUZZ');
      peekFileAnswers(
        file,
        const CryptoCorePeek(
          kind: CryptoCorePeekKind.chatFile,
          chatId: _ninoId,
        ),
      );
      final cubit = build();
      await cubit.open(OpenArrivedFile(file));
      expect(cubit.state.phase, OpenPhase.confirmMessage);
      await cubit.close();
      verifyNever(
        () => queue.addFilesToProcess(
          chatId: any(named: 'chatId'),
          chatName: any(named: 'chatName'),
          filePaths: any(named: 'filePaths'),
          isFollowed: any(named: 'isFollowed'),
          sizeSample: any(named: 'sizeSample'),
        ),
      );
      verify(() => store.discardPickedCopy(file)).called(1);
    });

    test('a file opened after Open is left to the queue, not wiped on close',
        () async {
      final file = path.join(dir.path, 'photo.jpg.fuzz');
      File(file).writeAsStringSync('FUZZ');
      peekFileAnswers(
        file,
        const CryptoCorePeek(
          kind: CryptoCorePeekKind.chatFile,
          chatId: _ninoId,
        ),
      );
      when(
        () => queue.addFilesToProcess(
          chatId: any(named: 'chatId'),
          chatName: any(named: 'chatName'),
          filePaths: any(named: 'filePaths'),
          isFollowed: any(named: 'isFollowed'),
          sizeSample: any(named: 'sizeSample'),
        ),
      ).thenReturn([1]);
      final cubit = build();
      await cubit.open(OpenArrivedFile(file));
      await cubit.confirmOpen();
      await cubit.close();
      verifyNever(() => store.discardPickedCopy(file));
    });

    test(
        'a message as a file is read and waits; its copy stays until Open '
        'used or left it (a lock in between keeps it)', () async {
      final file = path.join(dir.path, 'fuzzzy-ink-message.fuzz');
      File(file).writeAsStringSync('Fuzz/AwEC\n');
      peekFileAnswers(
        file,
        const CryptoCorePeek(
          kind: CryptoCorePeekKind.message,
          chatId: _ninoId,
          isTextFile: true,
        ),
      );
      final cubit = build();
      await cubit.open(OpenArrivedFile(file));
      expect(cubit.state.phase, OpenPhase.confirmMessage);
      expect(cubit.state.pendingMessage, 'Fuzz/AwEC');
      verifyNever(() => store.discardPickedCopy(file));
      await cubit.close();
      verify(() => store.discardPickedCopy(file)).called(1);
      verifyNever(
        () => crypto.decryptTextKept(
          chatId: any(named: 'chatId'),
          blob: any(named: 'blob'),
        ),
      );
    });

    test('a reply goes on to "Connect with {name}?"', () async {
      final file = path.join(dir.path, 'fuzzzy-ink-reply.fuzz');
      File(file).writeAsStringSync('Fuzz/AgE\n');
      peekFileAnswers(
        file,
        const CryptoCorePeek(
          kind: CryptoCorePeekKind.acceptance,
          chatId: _momId,
          isTextFile: true,
        ),
      );
      final cubit = build();
      await cubit.open(OpenArrivedFile(file));
      final route = cubit.state.route! as OpenRouteReply;
      expect(route.arrived, isTrue);
      await cubit.close();
    });
  });
  group('nothing opened is lost before it is saved', () {
    test(
        'a message whose row cannot be written is still shown, and the core '
        'keeps it for the next unlock', () async {
      peekAnswers(
        const CryptoCorePeek(kind: CryptoCorePeekKind.message, chatId: _ninoId),
      );
      decryptAnswers(const CryptoCoreSuccess('see you at 6'));
      when(
        () => messages.addMessage(
          any(),
          notifyListeners: true,
          seal: any(named: 'seal'),
        ),
      ).thenThrow(StateError('database is full'));

      final cubit = build();
      await cubit.open(const OpenPastedText('Fuzz/AwEC'));

      expect(cubit.state.phase, OpenPhase.openedText);
      expect(cubit.state.openedText, 'see you at 6');
      expect(cubit.state.historyRowId, isNull);
      expect(cubit.state.problem, isNull);
      verifyNever(
        () => crypto.acknowledge(
          chatId: any(named: 'chatId'),
          receipt: any(named: 'receipt'),
        ),
      );
      await cubit.close();
    });

    test("the row is written from the core's seal, then acknowledged",
        () async {
      peekAnswers(
        const CryptoCorePeek(kind: CryptoCorePeekKind.message, chatId: _ninoId),
      );
      decryptAnswers(const CryptoCoreSuccess('see you at 6'));
      when(
        () => messages.addMessage(
          any(),
          notifyListeners: true,
          seal: any(named: 'seal'),
        ),
      ).thenAnswer((_) async => 9);

      final cubit = build();
      await cubit.open(const OpenPastedText('Fuzz/AwEC'));

      final captured = verifyInOrder([
        () => messages.addMessage(
              captureAny(),
              notifyListeners: true,
              seal: captureAny(named: 'seal'),
            ),
        () => crypto.acknowledge(chatId: _ninoId, receipt: 'receipt-opened'),
      ]).captured.first;
      expect((captured[0] as MessageData).encryptedMessage, 'AwEC');
      expect(
        String.fromCharCodes(captured[1] as List<int>),
        'seal:see you at 6',
      );
      // No second core call makes the seal: a lock in between cannot stop it.
      verifyNever(
        () => crypto.sealLocal(
          chatId: any(named: 'chatId'),
          row: any(named: 'row'),
          bytes: any(named: 'bytes'),
        ),
      );
      await cubit.close();
    });
  });

  group('a protected blob no chat can place (neutral words, never "damaged")',
      () {
    const unplacedMessage = CryptoCorePeek(
      kind: CryptoCorePeekKind.message,
      isUnplaced: true,
    );

    test('a pasted message', () async {
      peekAnswers(unplacedMessage);
      final cubit = build();
      await cubit.open(const OpenPastedText('Fuzz/AwEC'));
      expect(cubit.state.problem, OpenProblem.unplaced);
      expect(cubit.state.chat, isNull, reason: 'nothing is authenticated');
      await cubit.close();
    });

    test('a message link', () async {
      peekAnswers(unplacedMessage);
      final cubit = build();
      await cubit.open(const OpenMessageLink(encryptedMessage: 'AwEC'));
      expect(cubit.state.problem, OpenProblem.unplaced);
      await cubit.close();
    });

    test('one this phone opened before still says "already opened"', () async {
      peekAnswers(unplacedMessage);
      when(() => messages.chatIdOfOpenedMessage(any()))
          .thenAnswer((_) async => _ninoId);
      final cubit = build();
      await cubit.open(const OpenPastedText('Fuzz/AwEC'));
      expect(cubit.state.problem, OpenProblem.alreadyOpened);
      expect(cubit.state.chat, _nino);
      await cubit.close();
    });

    test('a chat file', () async {
      final file = path.join(dir.path, 'lease.pdf.fuzz');
      File(file).writeAsStringSync('x');
      when(
        () => crypto.peekFile(
          inputPath: file,
          chatIds: any(named: 'chatIds'),
        ),
      ).thenAnswer(
        (_) async => const CryptoCoreSuccess(
          CryptoCorePeek(kind: CryptoCorePeekKind.chatFile, isUnplaced: true),
        ),
      );
      when(() => messages.getReceivedFilePathsForChat(any()))
          .thenAnswer((_) async => []);
      final cubit = build();
      await cubit.open(OpenChosenFile(file));
      expect(cubit.state.problem, OpenProblem.unplaced);
      await cubit.close();
    });
  });
}
