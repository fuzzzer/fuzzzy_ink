import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as path;

import '../../../../helpers/kept_results.dart';

class _MockCrypto extends Mock implements CryptoCoreService {}

class _MockMessages extends Mock implements MessageDataRepository {}

class _MockChats extends Mock implements ChatGeneralDataListRepository {}

class _MockStore extends Mock implements UserFileStore {}

class _MockQueue extends MockCubit<FileProcessingState>
    implements FileProcessingCubit<FileEncryptionOption> {}

const _chatId = '6f1e9b2c-3d4a-4f5b-8c6d-7e8f9a0b1c2d';
final _nino = ChatGeneralData(
  chatId: _chatId,
  chatName: 'Nino',
  setupStatus: ChatSetupStatus.connected,
  didAcceptInvitation: false,
);
const _goodPassword = 'violet-harbor-lantern-91';

MessageData _row() => MessageData(
      id: 0,
      chatId: _chatId,
      type: MessageType.text,
      encryptedMessage: '',
      decryptedMessage: '',
      sentAt: DateTime(2026),
      isSent: true,
    );

class _MockReceiveQueue extends MockCubit<FileProcessingState>
    implements FileProcessingCubit<FileDecryptionOption> {}

void main() {
  late _MockCrypto crypto;
  late _MockMessages messages;
  late _MockChats chats;
  late _MockStore store;
  late _MockQueue queue;
  late StreamController<NewMessageAdded> added;
  late Directory dir;
  late String picked;
  late PendingWorkRepository pendingWork;
  late RecognitionRepository recognition;
  late FileQueueCubit fileQueue;

  setUpAll(() => registerFallbackValue(_row()));

  setUp(() {
    crypto = _MockCrypto();
    stubKeptCore(crypto);
    messages = _MockMessages();
    chats = _MockChats();
    store = _MockStore();
    queue = _MockQueue();
    added = StreamController<NewMessageAdded>.broadcast();
    when(() => messages.newMessageUpdates).thenAnswer((_) => added.stream);
    when(() => queue.state).thenReturn(const FileProcessingState());
    when(
      () => queue.addFilesToProcess(
        chatId: any(named: 'chatId'),
        chatName: any(named: 'chatName'),
        filePaths: any(named: 'filePaths'),
        isFollowed: any(named: 'isFollowed'),
        sizeSample: any(named: 'sizeSample'),
      ),
    ).thenAnswer((call) {
      final paths = call.namedArguments[#filePaths] as List<String>;
      return [for (var i = 1; i <= paths.length; i++) i];
    });
    when(() => queue.cancelFiles(any())).thenReturn({});
    when(() => chats.getAllChats()).thenAnswer((_) async => [_nino]);
    when(
      () => crypto.peekFile(
        inputPath: any(named: 'inputPath'),
        chatIds: any(named: 'chatIds'),
      ),
    ).thenAnswer(
      (_) async => const CryptoCoreSuccess(
        CryptoCorePeek(kind: CryptoCorePeekKind.notFuzzzy),
      ),
    );
    dir = Directory.systemTemp.createTempSync('lock_flow_');
    picked = path.join(dir.path, 'beach-photo.jpg');
    File(picked).writeAsBytesSync(List.filled(2048, 7));
    when(() => store.basicsFolder()).thenAnswer((_) async => dir.path);
    when(() => store.resolve(any())).thenAnswer(
      (call) => path.join(dir.path, call.positionalArguments[0] as String),
    );
    when(() => store.discardPickedCopy(any())).thenAnswer((_) async {});
    when(() => store.isPickedCopy(any())).thenReturn(true);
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
      sendQueue: queue,
      receiveQueue: _MockReceiveQueue(),
    );
  });

  tearDown(() async {
    await fileQueue.close();
    await added.close();
    dir.deleteSync(recursive: true);
  });

  LockFlowCubit cubitFor(LockTarget target) => LockFlowCubit(
        target: target,
        cryptoCoreService: crypto,
        userFileStore: store,
        passwordStrengthService: PasswordStrengthService(),
        queue: fileQueue,
        pendingWork: pendingWork,
        recognition: recognition,
      );

  group('a message for a person', () {
    test('is locked on their session and kept in their history', () async {
      when(() => crypto.encryptTextKept(chatId: _chatId, text: 'see you at 6'))
          .thenAnswer((_) async => sentText('Fuzz/AwEC', text: 'see you at 6'));
      when(
        () => messages.addMessage(
          any(),
          notifyListeners: true,
          seal: any(named: 'seal'),
        ),
      ).thenAnswer((_) async => 42);

      final cubit = cubitFor(LockTarget.person(_nino));
      await cubit.lock(text: 'see you at 6');

      expect(cubit.state.phase, LockPhase.locked);
      expect(cubit.state.item!.lockedText, 'Fuzz/AwEC');
      expect(cubit.state.item!.historyRowId, 42);
      // The row is written from the seal the core made with the message,
      // and only then is the core's copy acknowledged.
      final captured = verifyInOrder([
        () => messages.addMessage(
              captureAny(),
              notifyListeners: true,
              seal: captureAny(named: 'seal'),
            ),
        () => crypto.acknowledge(chatId: _chatId, receipt: 'receipt-sent'),
      ]).captured.first;
      final row = captured[0] as MessageData;
      expect(row.isSent, isTrue);
      expect(row.encryptedMessage, 'AwEC');
      expect(row.decryptedMessage, 'see you at 6');
      expect(utf8.decode(captured[1] as List<int>), 'seal:see you at 6');
      await cubit.close();
    });

    test(
        'a message whose row cannot be written is still handed over, '
        'and the core keeps it', () async {
      when(() => crypto.encryptTextKept(chatId: _chatId, text: 'see you at 6'))
          .thenAnswer((_) async => sentText('Fuzz/AwEC', text: 'see you at 6'));
      when(
        () => messages.addMessage(
          any(),
          notifyListeners: true,
          seal: any(named: 'seal'),
        ),
      ).thenThrow(StateError('database is full'));

      final cubit = cubitFor(LockTarget.person(_nino));
      await cubit.lock(text: 'see you at 6');

      // The keys are spent: the blob is never thrown away.
      expect(cubit.state.phase, LockPhase.locked);
      expect(cubit.state.item!.lockedText, 'Fuzz/AwEC');
      expect(cubit.state.item!.historyRowId, isNull);
      expect(cubit.state.failure, isNull);
      // Never acknowledged: the core keeps the text for the next unlock.
      verifyNever(
        () => crypto.acknowledge(
          chatId: any(named: 'chatId'),
          receipt: any(named: 'receipt'),
        ),
      );
      await cubit.close();
    });

    test(
        'a text over 1 MiB of UTF-8 is refused in its own words and spends '
        'nothing; one at the limit goes through (security analysis round 2)',
        () async {
      final cubit = cubitFor(LockTarget.person(_nino));
      // Two bytes each: half the characters already reach the limit.
      final tooLong = 'é' * (LockFlowCubit.maxTextBytes ~/ 2 + 1);
      await cubit.lock(text: tooLong);
      expect(cubit.state.failure, LockFailure.textTooLong);
      expect(cubit.state.phase, LockPhase.what);
      verifyNever(
        () => crypto.encryptTextKept(
          chatId: any(named: 'chatId'),
          text: any(named: 'text'),
        ),
      );

      final atLimit = 'é' * (LockFlowCubit.maxTextBytes ~/ 2);
      when(() => crypto.encryptTextKept(chatId: _chatId, text: atLimit))
          .thenAnswer((_) async => sentText('Fuzz/AwEC', text: 'x'));
      when(
        () => messages.addMessage(
          any(),
          notifyListeners: true,
          seal: any(named: 'seal'),
        ),
      ).thenAnswer((_) async => 1);
      await cubit.lock(text: atLimit);
      expect(cubit.state.phase, LockPhase.locked);
      await cubit.close();
    });

    test('the core refusing a text as too long is said the same way', () async {
      when(() => crypto.encryptTextKept(chatId: _chatId, text: 'hello'))
          .thenAnswer(
        (_) async =>
            const CryptoCoreFailure(CryptoCoreFailureType.unsupportedFormat),
      );
      final cubit = cubitFor(LockTarget.person(_nino));
      await cubit.lock(text: 'hello');
      expect(cubit.state.failure, LockFailure.textTooLong);
      await cubit.close();
    });

    test(
        'a kept result the database can never store (too large, from an '
        'earlier build) gets a short placeholder row and is acknowledged, so '
        'the chat is never blocked (security analysis round 2)', () async {
      // The placeholder's words come from the app's language.
      TestWidgetsFlutterBinding.ensureInitialized();
      final huge = 'Fuzz/${'A' * (9 << 20)}';
      when(() => crypto.encryptTextKept(chatId: _chatId, text: 'big'))
          .thenAnswer((_) async => sentText(huge, text: 'big'));
      when(
        () => messages.addMessage(
          any(),
          notifyListeners: true,
          seal: any(named: 'seal'),
        ),
      ).thenAnswer((invocation) async {
        // The row with the message's own seal is the one that is too large.
        if (invocation.namedArguments[#seal] != null) {
          throw StateError('object too large');
        }
        return 77;
      });

      final cubit = cubitFor(LockTarget.person(_nino));
      await cubit.lock(text: 'big');

      expect(cubit.state.phase, LockPhase.locked);
      expect(cubit.state.item!.lockedText, huge);
      expect(cubit.state.item!.historyRowId, 77);
      final rows = verify(
        () => messages.addMessage(
          captureAny(),
          notifyListeners: true,
          seal: any(named: 'seal'),
        ),
      ).captured;
      expect(rows, hasLength(2));
      verify(() => crypto.acknowledge(chatId: _chatId, receipt: 'receipt-sent'))
          .called(1);
      final row = rows.last as MessageData;
      expect(row.encryptedMessage, isEmpty);
      expect(
        row.decryptedMessage,
        FuzzzyInkLocalizationsEn().historyTooLargeToKeep,
      );
      expect(row.isSent, isTrue);
      await cubit.close();
    });

    test(
        'a row of ordinary size that cannot be written now gets no '
        'placeholder: the result stays kept for the next unlock', () async {
      when(() => crypto.encryptTextKept(chatId: _chatId, text: 'small'))
          .thenAnswer((_) async => sentText('Fuzz/AwEC', text: 'small'));
      when(
        () => messages.addMessage(
          any(),
          notifyListeners: true,
          seal: any(named: 'seal'),
        ),
      ).thenThrow(StateError('database is busy'));

      final cubit = cubitFor(LockTarget.person(_nino));
      await cubit.lock(text: 'small');

      expect(cubit.state.item!.historyRowId, isNull);
      verify(
        () => messages.addMessage(
          any(),
          notifyListeners: true,
          seal: any(named: 'seal'),
        ),
      ).called(1);
      verifyNever(
        () => crypto.acknowledge(
          chatId: any(named: 'chatId'),
          receipt: any(named: 'receipt'),
        ),
      );
      await cubit.close();
    });

    test('an empty one asks for something first and spends nothing', () async {
      final cubit = cubitFor(LockTarget.person(_nino));
      await cubit.lock(text: '   ');
      expect(cubit.state.failure, LockFailure.writeSomethingFirst);
      expect(cubit.state.phase, LockPhase.what);
      verifyNever(
        () => crypto.encryptTextKept(
          chatId: any(named: 'chatId'),
          text: any(named: 'text'),
        ),
      );
      await cubit.close();
    });

    test('a core failure stays on What with one line', () async {
      when(
        () => crypto.encryptTextKept(
          chatId: any(named: 'chatId'),
          text: any(named: 'text'),
        ),
      ).thenAnswer(
        (_) async => const CryptoCoreFailure(CryptoCoreFailureType.internal),
      );
      final cubit = cubitFor(LockTarget.person(_nino));
      await cubit.lock(text: 'hi');
      expect(cubit.state.phase, LockPhase.what);
      expect(cubit.state.failure, LockFailure.failed);
      expect(cubit.state.isBusy, isFalse);
      await cubit.close();
    });

    test('Share finished moves Share back and Done forward', () async {
      when(
        () => crypto.encryptTextKept(
          chatId: any(named: 'chatId'),
          text: any(named: 'text'),
        ),
      ).thenAnswer((_) async => sentText('Fuzz/AwEC'));
      when(
        () => messages.addMessage(
          any(),
          notifyListeners: true,
          seal: any(named: 'seal'),
        ),
      ).thenAnswer((_) async => 1);
      final cubit = cubitFor(LockTarget.person(_nino));
      cubit.markShared();
      expect(cubit.state.isShared, isFalse, reason: 'nothing locked yet');
      await cubit.lock(text: 'hi');
      cubit.markShared();
      expect(cubit.state.isShared, isTrue);
      expect(cubit.state.sharedByCopy, isFalse);
      cubit.markShared(copied: true);
      expect(cubit.state.sharedByCopy, isTrue);
      await cubit.close();
    });
  });

  group('with a password', () {
    test('a password below Good is refused before the core', () async {
      final cubit = cubitFor(const LockTarget.password());
      await cubit.lock(text: 'hello', password: 'abc');
      expect(cubit.state.failure, LockFailure.passwordNotGood);
      verifyNever(
        () => crypto.passwordSealText(
          password: any(named: 'password'),
          text: any(named: 'text'),
        ),
      );
      await cubit.close();
    });

    test('text is sealed and kept in no history', () async {
      when(
        () => crypto.passwordSealText(password: _goodPassword, text: 'hello'),
      ).thenAnswer((_) async => const CryptoCoreSuccess('Fuzz/BQ'));
      final cubit = cubitFor(const LockTarget.password());
      await cubit.lock(text: 'hello', password: _goodPassword);
      expect(cubit.state.phase, LockPhase.locked);
      expect(cubit.state.item!.lockedText, 'Fuzz/BQ');
      expect(cubit.state.item!.historyRowId, isNull);
      verifyNever(() => messages.addMessage(any(), notifyListeners: true));
      await cubit.close();
    });

    test('a file goes to the sealed Basics folder with real progress',
        () async {
      final events = StreamController<FileProcessingProgress>();
      var paused = 0;
      var resumed = 0;
      when(
        () => crypto.encryptFileWithPassword(
          password: _goodPassword,
          inputPath: picked,
          outputPath: any(named: 'outputPath'),
        ),
      ).thenAnswer(
        (_) async => CryptoCoreSuccess(
          FileProcessingHandler(
            progressStream: events.stream,
            pause: () => paused++,
            resume: () => resumed++,
            cancel: () {},
          ),
        ),
      );

      final cubit = cubitFor(const LockTarget.password());
      await cubit.chooseFiles([picked]);
      expect(cubit.state.kind, LockKind.file);
      expect(cubit.state.files.single.size, 2048);
      await cubit.lock(password: _goodPassword);
      expect(cubit.state.phase, LockPhase.working);
      await pumpEventQueue();

      events.add(FileProcessingProgress(progress: 0.4));
      await pumpEventQueue();
      expect(cubit.state.progress, 0.4);
      cubit.pause();
      expect(cubit.state.isPaused, isTrue);
      cubit.resume();
      expect((paused, resumed), (1, 1));

      events.add(FileProcessingProgress(progress: 1, isComplete: true));
      await pumpEventQueue();
      expect(cubit.state.phase, LockPhase.locked);
      expect(
        cubit.state.item!.lockedFilePath,
        path.join(dir.path, 'beach-photo.jpg.fuzz'),
      );
      expect(cubit.state.item!.fileName, 'beach-photo.jpg');
      verify(() => store.discardPickedCopy(picked)).called(1);
      await events.close();
      await cubit.close();
    });

    test('a cancelled file says nothing was kept', () async {
      final events = StreamController<FileProcessingProgress>();
      when(
        () => crypto.encryptFileWithPassword(
          password: any(named: 'password'),
          inputPath: any(named: 'inputPath'),
          outputPath: any(named: 'outputPath'),
        ),
      ).thenAnswer(
        (_) async => CryptoCoreSuccess(
          FileProcessingHandler(
            progressStream: events.stream,
            pause: () {},
            resume: () {},
            cancel: () => events.add(
              FileProcessingProgress(progress: 0.2, isCancelled: true),
            ),
          ),
        ),
      );
      final cubit = cubitFor(const LockTarget.password());
      await cubit.chooseFiles([picked]);
      await cubit.lock(password: _goodPassword);
      await pumpEventQueue();
      cubit.cancel();
      await pumpEventQueue();
      expect(cubit.state.phase, LockPhase.what);
      expect(cubit.state.failure, LockFailure.stopped);
      // The plain picker copy goes at once (security review 2026-10-26).
      verify(() => store.discardPickedCopy(picked)).called(1);
      expect(cubit.state.files, isEmpty, reason: 'picked again on a phone');
      await events.close();
      await cubit.close();
    });

    test(
        'a picked copy goes when another file is chosen and when the flow '
        'closes unused (security review 2026-10-26)', () async {
      final other = path.join(dir.path, 'other.jpg');
      File(other).writeAsBytesSync([1]);
      final cubit = cubitFor(const LockTarget.password());
      await cubit.chooseFiles([picked]);
      await cubit.chooseFiles([other]);
      verify(() => store.discardPickedCopy(picked)).called(1);
      await cubit.close();
      verify(() => store.discardPickedCopy(other)).called(1);
    });
  });

  group('a file for a person', () {
    test('joins the file queue, follows it, and catches its history row',
        () async {
      final queueStates = StreamController<FileProcessingState>();
      whenListen(queue, queueStates.stream);
      final data = FileProcessingData(
        id: 1,
        chatId: _chatId,
        chatName: 'Nino',
        inputFilePath: picked,
        encryptionStartTime: DateTime(2026),
      );

      final cubit = cubitFor(LockTarget.person(_nino));
      await cubit.chooseFiles([picked]);
      await cubit.lock();
      expect(cubit.state.phase, LockPhase.working);
      await pumpEventQueue();
      verify(
        () => queue.addFilesToProcess(
          chatId: _chatId,
          chatName: 'Nino',
          filePaths: [picked],
          isFollowed: true,
        ),
      ).called(1);

      queueStates.add(
        FileProcessingState(currentProcessingFile: data, progress: 0.5),
      );
      await pumpEventQueue();
      expect(cubit.state.progress, 0.5);

      cubit.pause();
      verify(() => queue.pauseFiles(any(that: orderedEquals([1])))).called(1);
      cubit.resume();
      verify(() => queue.resumeFiles(any(that: orderedEquals([1])))).called(1);

      const stored = 'chats/Nino (x)/beach-photo.jpg.fuzz';
      queueStates.add(
        FileProcessingState(
          processedFiles: [
            data.copyWith(
              status: FileProcessingStatus.completed,
              outputFilePath: stored,
            ),
          ],
        ),
      );
      await pumpEventQueue();
      expect(cubit.state.phase, LockPhase.locked);
      expect(cubit.state.item!.lockedFilePath, path.join(dir.path, stored));

      added.add(
        NewMessageAdded(
          message: _row().copyWith(
            id: 7,
            type: MessageType.file,
            encryptedMessage: stored,
          ),
        ),
      );
      await pumpEventQueue();
      expect(cubit.state.item!.historyRowId, 7);
      await queueStates.close();
      await cubit.close();
    });

    test('a stopped file goes back to What', () async {
      final queueStates = StreamController<FileProcessingState>();
      whenListen(queue, queueStates.stream);
      final cubit = cubitFor(LockTarget.person(_nino));
      await cubit.chooseFiles([picked]);
      await cubit.lock();
      await pumpEventQueue();
      cubit.cancel();
      verify(() => queue.cancelFiles(any(that: orderedEquals([1])))).called(1);
      queueStates.add(
        FileProcessingState(
          processedFiles: [
            FileProcessingData(
              id: 1,
              chatId: _chatId,
              chatName: 'Nino',
              inputFilePath: picked,
              encryptionStartTime: DateTime(2026),
              status: FileProcessingStatus.canceled,
            ),
          ],
        ),
      );
      await pumpEventQueue();
      expect(cubit.state.phase, LockPhase.what);
      expect(cubit.state.failure, LockFailure.stopped);
      await queueStates.close();
      await cubit.close();
    });

    test('no file chosen asks for one', () async {
      final cubit = cubitFor(LockTarget.person(_nino))
        ..chooseKind(LockKind.file);
      await cubit.lock();
      expect(cubit.state.failure, LockFailure.chooseFileFirst);
      await cubit.close();
    });
  });
}
