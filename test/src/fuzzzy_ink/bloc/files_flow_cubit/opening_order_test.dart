import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as path;

import '../../../../helpers/crypto_core_test_init.dart';
import '../../../../helpers/many_files_harness.dart' show nino, ninoId, until;

class _People extends Mock implements ChatGeneralDataListRepository {}

class _Messages extends Mock implements MessageDataRepository {}

T _dataOf<T>(CryptoCoreResponse<T> res) => (res as CryptoCoreSuccess<T>).data;

/// What two people really do with many files, on two real cores (review
/// finding 1): Nino locks, this phone opens a list. Either nothing is lost,
/// or the app asked first and had opened nothing.
void main() {
  setUpAll(() async {
    await initCryptoCoreForTests();
    registerFallbackValue(
      MessageData(
        id: 0,
        chatId: '',
        type: MessageType.text,
        encryptedMessage: '',
        decryptedMessage: '',
        sentAt: DateTime(2026),
        isSent: false,
      ),
    );
  });

  late Directory dir;
  late CryptoCoreService theirs;
  late CryptoCoreService mine;
  late UserFileStore store;
  late _People people;
  late _Messages messages;
  late List<MessageData> history;
  late FileProcessingCubit<FileDecryptionOption> queue;
  late PendingWorkRepository pendingWork;
  late RecognitionRepository recognition;
  late FilesFlowCubit list;

  setUp(() async {
    dir = Directory(
      Directory.systemTemp
          .createTempSync('opening_order_')
          .resolveSymbolicLinksSync(),
    );
    String folder(String name) =>
        (Directory(path.join(dir.path, name))..createSync()).path;
    theirs = CryptoCoreService(storeDirectoryPath: folder('theirs'));
    mine = CryptoCoreService(storeDirectoryPath: folder('mine'));
    _dataOf(await theirs.createMasterKey('their password'));
    _dataOf(await mine.createMasterKey('my password'));
    final invitation = _dataOf(await theirs.createInvitation(ninoId));
    final acceptance = _dataOf(
      await mine.acceptInvitation(
        chatId: ninoId,
        invitation: invitation.content,
      ),
    );
    _dataOf(
      await theirs.completeHandshake(
        chatId: ninoId,
        acceptance: acceptance.content,
      ),
    );

    store = UserFileStore(
      supportDirectoryPath: folder('support'),
      temporaryDirectoryPath: folder('cache'),
      documentsDirectoryPath: folder('documents'),
    );
    people = _People();
    messages = _Messages();
    history = [];
    when(people.getAllChats).thenAnswer((_) async => [nino]);
    when(() => people.getChatById(any())).thenAnswer((_) async => nino);
    when(() => messages.chatIdOfOpenedMessage(any()))
        .thenAnswer((_) async => null);
    when(() => messages.getReceivedFilePathsForChat(any()))
        .thenAnswer((_) async => const []);
    when(
      () => messages.addMessage(
        any(),
        notifyListeners: any(named: 'notifyListeners'),
        seal: any(named: 'seal'),
      ),
    ).thenAnswer((call) async {
      history.add(call.positionalArguments.single as MessageData);
      return history.length;
    });
    when(() => messages.newestReceived(any(), limit: any(named: 'limit')))
        .thenAnswer(
      (call) async => [
        for (final row
            in history.reversed.take(call.namedArguments[#limit] as int))
          (isFile: row.type.isFile, stored: row.encryptedMessage),
      ],
    );
    pendingWork = PendingWorkRepository(
      cryptoCoreService: mine,
      messageDataRepository: messages,
      chatRepository: people,
      userFileStore: store,
    );
    recognition = RecognitionRepository(
      cryptoCoreService: mine,
      chatRepository: people,
      messageDataRepository: messages,
      userFileStore: store,
    );
    queue = FileProcessingCubit(
      cryptoCoreService: mine,
      userFileStore: store,
      processingOption: const FileDecryptionOption(),
      pendingWork: pendingWork,
    );
    list = FilesFlowCubit(
      recognition: recognition,
      cryptoCoreService: mine,
      userFileStore: store,
      receiveQueue: queue,
      sendQueue: FileProcessingCubit(
        cryptoCoreService: mine,
        userFileStore: store,
        processingOption: const FileEncryptionOption(),
      ),
      pendingWork: pendingWork,
    );
  });

  tearDown(() async {
    await list.close();
    await queue.close();
    await mine.close();
    await theirs.close();
    dir.deleteSync(recursive: true);
  });

  /// Nino locks the file [name]; answers the `.fuzz` she sends.
  Future<String> lockFile(String name, {String folder = 'sent'}) async {
    final plain = File(path.join(dir.path, folder, name))
      ..createSync(recursive: true)
      ..writeAsStringSync(name);
    final job = _dataOf(
      await theirs.encryptFileForChat(
        chatId: ninoId,
        inputPath: plain.path,
        outputPath: '${plain.path}.fuzz',
      ),
    );
    expect((await job.progressStream.last).isComplete, isTrue);
    return '${plain.path}.fuzz';
  }

  Future<List<String>> lockFiles(
    String name,
    int count, {
    String folder = 'sent',
  }) async =>
      [
        for (var i = 1; i <= count; i++)
          await lockFile('$name $i.jpg', folder: folder),
      ];

  /// Nino locks a message and sends it as a file.
  Future<String> lockMessage(String name, String text) async {
    final blob = _dataOf(await theirs.encryptText(chatId: ninoId, text: text));
    final file = File(path.join(dir.path, 'sent', name))
      ..createSync(recursive: true)
      ..writeAsStringSync(blob);
    return file.path;
  }

  /// Opens everything listed and expects all of it opened, without a word.
  Future<void> expectAllOpen(int count, {int openedBefore = 0}) async {
    expect(list.state.toOpen, hasLength(count));
    expect(list.state.missingOlderFrom, isEmpty);
    await list.openAll();
    expect(list.state.asksAboutOlder, isFalse);
    expect(list.state.notOpened, isEmpty);
    expect(list.state.opened, hasLength(count + openedBefore));
  }

  for (final count in [33, 40]) {
    test(
        'two batches of $count opened together, although the later one sorts '
        'first by name', () async {
      final files = [
        ...await lockFiles('scan', count, folder: 'monday'),
        ...await lockFiles('photo', count, folder: 'tuesday'),
      ];
      await list.addFiles(files);
      expect(list.state.toOpen.first.file.name, startsWith('photo'));
      await expectAllOpen(count * 2);
    });
  }

  test(
      'a message locked first, then 70 files, then one more message, all '
      'opened in one go', () async {
    final first = await lockMessage('a-note.fuzz', 'first');
    final files = await lockFiles('photo', 70);
    final last = await lockMessage('b-note.fuzz', 'last');
    await list.addFiles([last, ...files, first]);
    await expectAllOpen(72);
    expect(
      history.map((row) => row.type),
      [
        MessageType.text,
        for (var i = 0; i < 70; i++) MessageType.file,
        MessageType.text,
      ],
    );
  });

  test(
      'the first of 70 is still arriving: the later ones wait for it with '
      'their keys unspent, and all open once it is there', () async {
    final files = await lockFiles('photo', 70);
    final first = File(files.first);
    final whole = first.readAsBytesSync();
    await list.addFiles(files);
    final run = list.openAll();
    await until(() => queue.state.currentProcessingFile != null);
    // It grows while it is looked at.
    first.writeAsBytesSync([...whole, 0], flush: true);
    await run;

    expect(history, isEmpty);
    expect(list.state.toOpen, hasLength(70));
    final byName = {
      for (final file in list.state.toOpen) file.file.name: file,
    };
    expect(byName['photo 1.jpg.fuzz']!.tryAgain, OpenProblem.stillArriving);
    expect(
      list.state.toOpen.where((file) => file.isHeldBack),
      hasLength(69),
    );

    first.writeAsBytesSync(whole, flush: true);
    await expectAllOpen(70);
  });

  test("somebody else's things go on when one person's are held back",
      () async {
    // Mom is another chat on the same two cores.
    const momId = '0a1b2c3d-4e5f-4a6b-8c7d-9e0f1a2b3c4d';
    final mom = nino.copyWith(chatName: 'Mom', chatId: momId);
    final invitation = _dataOf(await theirs.createInvitation(momId));
    final acceptance = _dataOf(
      await mine.acceptInvitation(
        chatId: momId,
        invitation: invitation.content,
      ),
    );
    _dataOf(
      await theirs.completeHandshake(
        chatId: momId,
        acceptance: acceptance.content,
      ),
    );
    when(people.getAllChats).thenAnswer((_) async => [nino, mom]);
    when(() => people.getChatById(momId)).thenAnswer((_) async => mom);

    final [a, b] = await lockFiles('a', 2);
    final hers = File(path.join(dir.path, 'sent', 'z-mom.fuzz'))
      ..writeAsStringSync(
        _dataOf(await theirs.encryptText(chatId: momId, text: 'from Mom')),
      );
    await list.addFiles([a, b, hers.path]);
    File(a).deleteSync();
    await list.openAll();
    expect(list.state.opened.single.file.name, 'z-mom.fuzz');
    expect(list.state.unusable.single.file.setback, FileSetback.missing);
    expect(list.state.toOpen.single.isHeldBack, isTrue);
  });

  test(
      'the newest 40 of 100 first: asked before anything is opened; adding '
      'the older ones instead loses nothing', () async {
    final files = await lockFiles('photo', 100);
    await list.addFiles(files.sublist(60));
    expect(list.state.missingOlderFrom, [nino]);
    await list.openAll();
    expect(list.state.asksAboutOlder, isTrue);
    expect(list.state.phase, FilesPhase.list);
    expect(history, isEmpty);
    expect(list.state.toOpen, hasLength(40));

    list.keepForLater();
    await list.addFiles(files.sublist(0, 60));
    await expectAllOpen(100);
  });

  test(
      'going on all the same opens them, and the loss is real: the warning '
      'was exact', () async {
    final files = await lockFiles('photo', 100);
    await list.addFiles(files.sublist(60));
    await list.openAll();
    await list.openAll(evenIfOlderIsMissing: true);
    expect(list.state.opened, hasLength(40));

    await list.addFiles(files.sublist(0, 60));
    await list.openAll(evenIfOlderIsMissing: true);
    // 40 keys were kept, but only those at most 63 behind the 100th open.
    expect(
      list.state.opened.map((file) => file.file.name).toSet(),
      {for (var i = 37; i <= 100; i++) 'photo $i.jpg.fuzz'},
    );
  });

  test(
      'as many as the core can keep are skipped without a question, and '
      'open afterwards', () async {
    final files = await lockFiles('photo', 64);
    await list.addFiles(files.sublist(40));
    await expectAllOpen(24);
    await list.addFiles(files.sublist(0, 40));
    await expectAllOpen(40, openedBefore: 24);
  });

  test(
      'the history counts: what was opened before is not missing, and a gap '
      'after it is', () async {
    final files = await lockFiles('photo', 60);
    await list.addFiles(files.sublist(0, 10));
    await expectAllOpen(10);
    await list.addFiles([files[50]]);
    expect(list.state.missingOlderFrom, isEmpty, reason: '40 skipped');
    await list.removeFile(list.state.toOpen.single.key);
    await list.addFiles([files[51]]);
    expect(list.state.missingOlderFrom, [nino], reason: '41 skipped');
  });

  test(
      'one newer file or message opened alone on Open asks as well, and '
      'spends nothing before the answer', () async {
    final files = await lockFiles('photo', 60);
    final note = await lockMessage('note.fuzz', 'hi');
    final open = OpenFlowCubit(
      cryptoCoreService: mine,
      chatRepository: people,
      messageDataRepository: messages,
      userFileStore: store,
      receiveQueue: queue,
      sendQueue: FileProcessingCubit(
        cryptoCoreService: mine,
        userFileStore: store,
        processingOption: const FileEncryptionOption(),
      ),
      pendingWork: pendingWork,
      recognition: recognition,
    );
    when(() => messages.newMessageUpdates)
        .thenAnswer((_) => const Stream.empty());
    for (final request in <Future<void> Function()>[
      () => open.openFiles([files.last]),
      () => open.open(OpenPastedText(File(note).readAsStringSync())),
    ]) {
      await request();
      expect(open.state.phase, OpenPhase.confirmMessage);
      expect(open.state.isOlderMissing, isTrue);
      expect(history, isEmpty);
      await open.startOver();
    }
    await open.openFiles([files.first]);
    await until(() => open.state.phase == OpenPhase.openedFile);
    await open.close();

    // And the rest is all still there.
    await list.addFiles([...files.skip(1), note]);
    await expectAllOpen(60);
  });
}
