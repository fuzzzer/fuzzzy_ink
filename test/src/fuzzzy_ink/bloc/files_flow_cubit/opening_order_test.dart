import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as path;

import '../../../../helpers/crypto_core_test_init.dart';
import '../../../../helpers/many_files_harness.dart' as harness;
import '../../../../helpers/published_chat.dart';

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
  late FileProcessingCubit<FileEncryptionOption> sendQueue;
  late PendingWorkRepository pendingWork;
  late RecognitionRepository recognition;
  late FileQueueCubit fileQueue;
  late FilesFlowCubit list;

  /// Nino, and the chat with her.
  late ChatGeneralData nino;
  late String ninoId;

  /// The cores of the two phones once they are paired.
  Future<void> pairProtected(String theirPath, String myPath) async {
    nino = harness.nino;
    ninoId = nino.chatId;
    theirs = CryptoCoreService(storeDirectoryPath: theirPath);
    mine = CryptoCoreService(storeDirectoryPath: myPath);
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
  }

  /// A chat the published 1.1.7 made: no quantum protection.
  Future<void> openPublished(String theirPath, String myPath) async {
    ninoId = publishedChatId;
    nino = harness.nino.copyWith(chatId: ninoId);
    theirs = await openPublishedStore('a', theirPath);
    mine = await openPublishedStore('b', myPath);
  }

  Future<void> start(
    Future<void> Function(String theirPath, String myPath) pair,
  ) async {
    dir = Directory(
      Directory.systemTemp
          .createTempSync('opening_order_')
          .resolveSymbolicLinksSync(),
    );
    String folder(String name) =>
        (Directory(path.join(dir.path, name))..createSync()).path;
    await pair(folder('theirs'), folder('mine'));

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
    when(() => messages.newMessageUpdates)
        .thenAnswer((_) => const Stream.empty());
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
    sendQueue = FileProcessingCubit(
      cryptoCoreService: mine,
      userFileStore: store,
      processingOption: const FileEncryptionOption(),
    );
    fileQueue = FileQueueCubit(
      cryptoCoreService: mine,
      userFileStore: store,
      messageDataRepository: messages,
      recognition: recognition,
      pendingWork: pendingWork,
      sendQueue: sendQueue,
      receiveQueue: queue,
    );
    list = FilesFlowCubit(
      recognition: recognition,
      queue: fileQueue,
    );
  }

  setUp(() => start(pairProtected));

  Future<void> stop() async {
    await list.close();
    await fileQueue.close();
    await queue.close();
    await sendQueue.close();
    await mine.close();
    await theirs.close();
    dir.deleteSync(recursive: true);
  }

  tearDown(stop);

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
    // It grows all the while, whenever it is looked at.
    final arriving = Timer.periodic(
      const Duration(milliseconds: 50),
      (_) => first.writeAsBytesSync([0], mode: FileMode.append, flush: true),
    );
    await list.openAll();
    arriving.cancel();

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

  test('a copy that proved damaged: the same file, sent again, opens',
      () async {
    final [file] = await lockFiles('photo', 1);
    final whole = File(file).readAsBytesSync();
    File(file).writeAsBytesSync([...whole]..last ^= 1, flush: true);
    await list.addFiles([file]);
    await list.openAll();
    final outcome = list.state.notOpened.single.outcome! as FileDidNotOpen;
    expect(outcome.problem, OpenProblem.askResend);
    expect(history, isEmpty);

    final again = File(path.join(dir.path, 'again.fuzz'))
      ..writeAsBytesSync(whole, flush: true);
    await list.addFiles([again.path]);
    await list.openAll();
    expect(list.state.opened, hasLength(1));
    expect(history, hasLength(1));
  });

  group('files added while a run goes', () {
    final run = FileRun.person(FileRunKind.opening, harness.nino);

    /// The names of what was opened, in that order.
    List<String> openedNames() => [
          for (final row in history)
            path.basename(row.encryptedMessage).replaceAll('.jpg.fuzz', ''),
        ];

    test(
        'they go before the waiting ones they are older than, and the running '
        'one is not disturbed', () async {
      final files = await lockFiles('scan', 60);
      // The newest 30 first: 30 skipped, so nothing is asked.
      await list.addFiles(files.sublist(30));
      final opening = list.openAll();
      await harness.until(() => history.isNotEmpty);
      fileQueue.pause(run);
      final before = openedNames().length;
      await list.addFiles(files.sublist(0, 30));
      expect(list.state.asksAboutOlder, isFalse);
      expect(list.state.toOpen, isEmpty, reason: 'they joined');
      expect(
        [
          for (final file in list.state.going[run]!)
            if (!file.isRunning) file.file.name,
        ].first,
        'scan 1.jpg.fuzz',
      );
      fileQueue.resume(run);
      await opening;

      expect(list.state.opened, hasLength(60));
      expect(list.state.notOpened, isEmpty);
      final names = openedNames();
      final firstOlder = names.indexOf('scan 1');
      expect(firstOlder, inInclusiveRange(before, before + 1));
      expect(
        names.sublist(firstOlder, firstOlder + 30),
        [for (var i = 1; i <= 30; i++) 'scan $i'],
      );
    });

    test(
        'they would put something older out of reach: asked first, and only '
        'they wait for the answer', () async {
      final files = await lockFiles('scan', 60);
      await list.addFiles(files.sublist(0, 5));
      final opening = list.openAll();
      await harness.until(() => fileQueue.state.runs.isNotEmpty);
      await list.addFiles([files.last]);
      expect(list.state.asksAboutOlder, isTrue);
      expect(list.state.missingOlderFrom, [nino]);
      expect(list.state.toOpen.single.file.name, 'scan 60.jpg.fuzz');
      await opening;
      expect(openedNames(), [for (var i = 1; i <= 5; i++) 'scan $i']);

      // "Not now": it stays ready; with the missing ones nothing is asked.
      list.keepForLater();
      await list.addFiles(files.sublist(5, 59));
      await expectAllOpen(55, openedBefore: 5);
    });

    test(
        'one that is out of reach already, because newer ones were opened, '
        'says so and stops nobody', () async {
      final files = await lockFiles('scan', 60);
      await list.addFiles(files.sublist(50));
      await list.openAll();
      expect(list.state.asksAboutOlder, isTrue);
      final opening = list.openAll(evenIfOlderIsMissing: true);
      await harness.until(() => history.isNotEmpty);
      await list.addFiles([files.first]);
      await opening;
      expect(list.state.opened, hasLength(10));
      final late = list.state.notOpened.single;
      expect(late.file.name, 'scan 1.jpg.fuzz');
      expect(
        (late.outcome! as FileDidNotOpen).problem,
        isIn([OpenProblem.tooOld, OpenProblem.alreadyOpened]),
        reason: 'the core only knows that its key is gone',
      );
    });
  });

  group('a waiting older file is taken off (review 1)', () {
    final run = FileRun.person(FileRunKind.opening, harness.nino);

    /// 80 files going, the second one about to be taken off.
    Future<({ListedFile victim, Future<void> ended})> takeOffSecond() async {
      await list.addFiles(await lockFiles('scan', 80));
      final ended = list.openAll();
      await harness.until(() => history.isNotEmpty);
      fileQueue.pause(run);
      await Future<void>.delayed(const Duration(milliseconds: 700));
      final victim =
          list.state.going[run]!.firstWhere((file) => !file.isRunning);
      await list.removeFile(victim.id);
      expect(list.state.question!.people, [nino]);
      expect(list.state.question!.ids, {victim.id});
      expect(list.state.going[run], contains(victim), reason: 'not yet');
      return (victim: victim, ended: ended);
    }

    test('kept: nothing newer was opened meanwhile, and the order stays',
        () async {
      final (:victim, :ended) = await takeOffSecond();
      fileQueue.resume(run);
      // The file that was running may end; the next one is the asked one.
      await Future<void>.delayed(const Duration(milliseconds: 1500));
      final before = history.length;
      expect(before, lessThan(4));
      await Future<void>.delayed(const Duration(milliseconds: 500));
      expect(history, hasLength(before), reason: 'the run waits');

      list.keepForLater();
      expect(list.state.asksAboutOlder, isFalse);
      await ended;
      expect(list.state.opened, hasLength(80));
      expect(list.state.notOpened, isEmpty);
      expect(
        path.basename(history[before].encryptedMessage),
        victim.file.name,
      );
    });

    test('taken off all the same: the others open', () async {
      final (:victim, :ended) = await takeOffSecond();
      fileQueue.resume(run);
      await list.openAll(evenIfOlderIsMissing: true);
      await ended;
      expect(list.state.opened, hasLength(79));
      expect(list.state.files, isNot(contains(victim)));
    });

    test('the page closes instead of an answer: it keeps its place', () async {
      final (victim: _, :ended) = await takeOffSecond();
      list.leave();
      await list.close();
      fileQueue.resume(run);
      await ended;
      expect(history, hasLength(80));
    });

    test('one that would still open goes without a word', () async {
      await list.addFiles(await lockFiles('scan', 20));
      final ended = list.openAll();
      await harness.until(() => history.isNotEmpty);
      final victim = list.state.going[run]!.last;
      await list.removeFile(victim.id);
      expect(list.state.asksAboutOlder, isFalse);
      await ended;
      expect(list.state.opened, hasLength(19));
      await list.addFiles([victim.file.filePath]);
      await list.openAll();
      expect(list.state.opened, hasLength(20));
    });
  });

  test(
      'what is being opened, or will be, is not missing: no false question '
      'for files and messages that join it (review 8)', () async {
    final files = await lockFiles('photo', 70);
    final note = await lockMessage('note.fuzz', 'the newest');
    OpenFlowCubit openPage() => OpenFlowCubit(
          cryptoCoreService: mine,
          chatRepository: people,
          userFileStore: store,
          queue: fileQueue,
          recognition: recognition,
          pageChatId: ninoId,
        );
    final run = FileRun.person(FileRunKind.opening, nino);
    final first = openPage();
    unawaited(first.openFiles([files.first]));
    await harness.until(() => fileQueue.state.runs.isNotEmpty);
    fileQueue.pause(run);
    first.addMeanwhile(files.sublist(1));
    await list.addFiles(files.sublist(1));
    expect(list.state.asksAboutOlder, isFalse);
    expect(fileQueue.state.runs[run]!.left, 70);

    final second = openPage();
    await second.open(OpenPastedText(File(note).readAsStringSync()));
    expect(second.state.phase, OpenPhase.files, reason: 'nothing was asked');
    expect(fileQueue.state.runs[run]!.left, 71);
    fileQueue.resume(run);
    await harness.until(() => fileQueue.state.runs.isEmpty);
    expect(history, hasLength(71));
    expect(history.last.type, MessageType.text);
    await first.close();
    await second.close();
  });

  group('time passes between the question and the opening (recheck, A)', () {
    OpenFlowCubit openPage() => OpenFlowCubit(
          cryptoCoreService: mine,
          chatRepository: people,
          userFileStore: store,
          queue: fileQueue,
          recognition: recognition,
        );

    /// 60 files of which the fifth is still arriving are opened. Meanwhile
    /// [request] waits for "Open", rightly without a warning. Then the run
    /// stops at the fifth. Answers what lets the fifth arrive.
    Future<void Function()> stopAtFifth(
      List<String> files,
      OpenFlowCubit open,
      OpenRequest request,
    ) async {
      final fifth = File(files[4]);
      final whole = fifth.readAsBytesSync();
      await list.addFiles(files);
      final arriving = Timer.periodic(
        const Duration(milliseconds: 50),
        (_) => fifth.writeAsBytesSync([0], mode: FileMode.append, flush: true),
      );
      final opening = list.openAll();
      await harness.until(() => fileQueue.state.runs.isNotEmpty);
      await open.open(request);
      expect(open.state.phase, OpenPhase.confirmMessage);
      expect(open.state.isOlderMissing, isFalse, reason: 'the run has them');
      await opening;
      arriving.cancel();
      expect(history, hasLength(4));
      return () => fifth.writeAsBytesSync(whole, flush: true);
    }

    for (final isLink in [true, false]) {
      final what = isLink ? 'a message link' : 'a file from another app';
      test('$what: asked again instead of opened, and nothing is lost',
          () async {
        final files = await lockFiles('scan', 60);
        final late = isLink
            ? await lockMessage('late.fuzz', 'late')
            : await lockFile('late.jpg');
        final open = openPage();
        final arrive = await stopAtFifth(
          files,
          open,
          isLink
              ? OpenMessageLink(
                  encryptedMessage: File(late)
                      .readAsStringSync()
                      .trim()
                      .substring(fuzzIdentificator.length),
                )
              : OpenArrivedFile(late),
        );

        await open.confirmOpen();
        await harness.until(() => open.state.isOlderMissing);
        expect(open.state.phase, OpenPhase.confirmMessage);
        expect(open.state.chat, nino);
        expect(history, hasLength(4), reason: 'no key was spent');

        // The list lies under the Open screen, which asks itself.
        expect(list.state.asksAboutOlder, isFalse);

        arrive();
        await list.openAll();
        await harness.until(() => fileQueue.state.runs.isEmpty);
        expect(history, hasLength(61));
        await open.close();
      });
    }

    test('a yes to the warning opens it, and only it', () async {
      final files = await lockFiles('scan', 60);
      final late = await lockMessage('late.fuzz', 'late');
      final open = openPage();
      await stopAtFifth(files, open, OpenArrivedFile(late));
      await open.confirmOpen();
      expect(open.state.isOlderMissing, isTrue);
      await open.confirmOpen();
      expect(open.state.phase, OpenPhase.openedText);
      expect(open.state.openedText, 'late');
      expect(history, hasLength(5));
      await open.close();
    });

    test(
        'whoever gives files to the queue without a question: the run stops '
        'before the first key, the list asks, and a yes is for these only',
        () async {
      final files = await lockFiles('scan', 60);
      final late = [
        for (final file in files.skip(58))
          ListedFile(await recognition.recogniseIncoming(file)),
      ];
      await fileQueue.open(late).ended;
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(history, isEmpty);
      expect(list.state.toOpen, hasLength(2));
      expect(list.state.question!.people, [nino]);
      expect(list.state.question!.ids, hasLength(2));
      await list.openAll(evenIfOlderIsMissing: true);
      expect(history, hasLength(2));
      expect(list.state.asksAboutOlder, isFalse);
    });
  });

  test(
    'as many paused runs as the core has threads: it still answers (review '
    '6)',
    () async {
      final runs = <FileRun>[];
      for (var i = 0; i < Platform.numberOfProcessors + 2; i++) {
        final file = File(path.join(dir.path, 'big $i.bin'))
          ..writeAsBytesSync(List.filled(8 << 20, i));
        fileQueue.lockWithPassword(
          [ListedFile(await recognition.recogniseIncoming(file.path))],
          'violet-harbor-lantern-91',
        );
        runs.add(fileQueue.state.runs.keys.last);
        await Future<void>.delayed(const Duration(milliseconds: 150));
        fileQueue.pause(runs.last);
      }
      await Future<void>.delayed(const Duration(seconds: 1));
      expect(fileQueue.state.runs.values.every((run) => run.isPaused), isTrue);
      final locked = await mine
          .encryptText(chatId: ninoId, text: 'hi')
          .timeout(const Duration(seconds: 5));
      expect(locked, isA<CryptoCoreSuccess<String>>());
      runs.forEach(fileQueue.cancel);
      await harness.until(() => fileQueue.state.runs.isEmpty);
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );

  test(
      'two batches with files of one name and different passwords: both files '
      'are there, each with its own password (review 4)', () async {
    const passwords = ['violet-harbor-lantern-91', 'other-harbor-lantern-92'];
    final given = [
      for (final (index, password) in passwords.indexed)
        fileQueue.lockWithPassword(
          [
            ListedFile(
              await recognition.recogniseIncoming(
                (File(path.join(dir.path, 'from $index', 'scan.pdf'))
                      ..createSync(recursive: true)
                      ..writeAsStringSync('$index' * 3000000))
                    .path,
              ),
            ),
          ],
          password,
        ),
    ];
    await Future.wait([for (final batch in given) batch.ended]);
    for (final (index, password) in passwords.indexed) {
      final outcome = fileQueue.state.files[index].outcome! as FileWasLocked;
      final plain = path.join(dir.path, 'plain $index');
      final job = _dataOf(
        await mine.decryptFileWithPassword(
          password: password,
          inputPath: outcome.item.lockedFilePath!,
          outputPath: plain,
        ),
      );
      expect((await job.progressStream.last).errorMessage, isNull);
      expect(File(plain).readAsStringSync(), '$index' * 3000000);
    }
    expect(await store.basicsFiles(), hasLength(2));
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
    // Nino's second one stays, unopened; with the first one gone from the
    // disk, nothing says any more that it must open first.
    expect(list.state.toOpen.single.file.filePath, b);
    expect(list.state.toOpen.single.isHeldBack, isFalse);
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
      userFileStore: store,
      queue: fileQueue,
      recognition: recognition,
    );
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
    await harness.until(() => open.state.phase == OpenPhase.openedFile);
    await open.close();

    // And the rest is all still there.
    await list.addFiles([...files.skip(1), note]);
    await expectAllOpen(60);
  });

  group('a chat of the published app, without quantum protection', () {
    /// Everything 1.1.7 sent and this phone never opened, the first items of
    /// the run Nino is still writing.
    late List<String> waiting;

    setUp(() async {
      await stop();
      await start(openPublished);
      final note = File(path.join(dir.path, 'waiting.fuzz'))
        ..writeAsStringSync(publishedText('pending_a5.txt'));
      final file = File(path.join(dir.path, 'waiting-file.fuzz'))
        ..writeAsBytesSync(publishedFile());
      waiting = [note.path, file.path];
    });

    test(
        'two batches of 40 opened together, although the later one sorts '
        'first by name', () async {
      final files = [
        ...await lockFiles('scan', 40, folder: 'monday'),
        ...await lockFiles('photo', 40, folder: 'tuesday'),
      ];
      final last = await lockMessage('a-last.fuzz', 'last');
      expect(
        _dataOf(mine.blobIsProtected(File(last).readAsStringSync())),
        isFalse,
      );
      await list.addFiles([last, ...files, ...waiting]);
      expect(list.state.toOpen.first.file.name, 'a-last.fuzz');
      await expectAllOpen(83);
      expect(
        history.map((row) => row.type),
        [
          MessageType.text,
          for (var i = 0; i < 81; i++) MessageType.file,
          MessageType.text,
        ],
      );
    });

    test('41 skipped: asked before anything is opened, and it was true',
        () async {
      final files = await lockFiles('photo', 60);
      await list.addFiles([waiting.first]);
      await list.openAll();
      // Index 1 is the file 1.1.7 left; the photos are 2 to 61.
      await list.addFiles([files[39]]);
      expect(list.state.missingOlderFrom, isEmpty, reason: '40 skipped');
      await list.removeFile(list.state.toOpen.single.key);
      await list.addFiles([files[41]]);
      await list.openAll();
      expect(list.state.asksAboutOlder, isTrue);
      expect(history, hasLength(1), reason: 'only the first message');

      await list.openAll(evenIfOlderIsMissing: true);
      await list.addFiles(files);
      await list.openAll(evenIfOlderIsMissing: true);
      // Two skipped too many: the file of 1.1.7, not here, and photo 1.
      expect(
        list.state.notOpened.map((file) => file.file.name),
        ['photo 1.jpg.fuzz'],
      );
      expect(list.state.opened, hasLength(60));
    });

    test('from the unprotected items over to the protected ones', () async {
      final older = await lockFiles('z-old', 30);
      // They write to each other, and the chat protects itself.
      for (var i = 0; i < 2; i++) {
        final blob =
            _dataOf(await mine.encryptText(chatId: ninoId, text: 'me $i'));
        _dataOf(await theirs.decryptText(chatId: ninoId, blob: blob));
        final answer =
            _dataOf(await theirs.encryptText(chatId: ninoId, text: 'she $i'));
        _dataOf(await mine.decryptText(chatId: ninoId, blob: answer));
      }
      final newer = await lockFiles('a-new', 30);
      expect((await CryptoCoreLockOrder.ofFile(older.last))!.epoch, 0);
      expect((await CryptoCoreLockOrder.ofFile(newer.first))!.epoch, 1);
      await list.addFiles([...newer, ...older, ...waiting]);
      await expectAllOpen(62);
      expect(history[2].encryptedMessage, contains('z-old 1.jpg'));
      expect(history.last.encryptedMessage, contains('a-new 30.jpg'));
    });
  });

  test(
      'the first run of whoever accepted an invite of the published app: the '
      'acceptance itself is never taken for a missing item', () async {
    await stop();
    await start((theirPath, myPath) async {
      // This phone made the invite, long ago; Nino accepts it now.
      ninoId = publishedInvitedChatId;
      nino = harness.nino.copyWith(chatId: ninoId);
      mine = await openPublishedStore('a', myPath);
      theirs = CryptoCoreService(storeDirectoryPath: theirPath);
      _dataOf(await theirs.createMasterKey('their password'));
      final acceptance = _dataOf(
        await theirs.acceptInvitation(
          chatId: ninoId,
          invitation: publishedText('invitation_unanswered.txt'),
        ),
      );
      _dataOf(
        await mine.completeHandshake(
          chatId: ninoId,
          acceptance: acceptance.content,
        ),
      );
    });
    final files = await lockFiles('photo', 70);
    final first = (await CryptoCoreLockOrder.ofFile(files.first))!;
    expect((first.isInPairingRun, first.index), (true, 1));
    await list.addFiles(files);
    await expectAllOpen(70);
  });
}
