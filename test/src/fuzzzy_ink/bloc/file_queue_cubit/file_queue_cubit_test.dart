import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/kept_results.dart';
import '../../../../helpers/many_files_harness.dart';

const _password = 'violet-harbor-lantern-91';

/// Says of everything that something older would be lost.
class _AlwaysLoses extends RecognitionRepository {
  _AlwaysLoses(ManyFilesHarness h)
      : super(
          cryptoCoreService: h.crypto,
          chatRepository: h.people,
          messageDataRepository: h.messages,
          userFileStore: h.store,
        );

  @override
  Future<bool> losesOlder(
    ChatGeneralData chat,
    Iterable<CryptoCoreLockOrder?> opening, {
    Iterable<CryptoCoreLockOrder?> alreadyOpening = const [],
  }) async =>
      opening.isNotEmpty;
}

/// The app's one owner of runs: pages come and go, the files go on.
void main() {
  late ManyFilesHarness h;
  late FileQueueCubit queue;

  void start({bool isPhone = false}) {
    h = ManyFilesHarness(isPhone: isPhone);
    queue = h.fileQueue;
  }

  setUp(start);
  tearDown(() async {
    UnfinishedFiles.forget();
    await h.dispose();
  });

  Future<List<ListedFile>> read(List<String> filePaths) async => [
        for (final filePath in filePaths)
          ListedFile(await h.recognition.recogniseIncoming(filePath)),
      ];

  /// Locked files from [chat], recognised.
  Future<List<ListedFile>> from(ChatGeneralData chat, List<String> names) {
    for (final name in names) {
      h.isFrom(chat, name);
    }
    return read([for (final name in names) h.own(name)]);
  }

  void messageOpens(String text, {CryptoCoreFailureType? failure}) => when(
        () => h.crypto.decryptTextKept(
          chatId: any(named: 'chatId'),
          blob: any(named: 'blob'),
        ),
      ).thenAnswer(
        (_) async => failure == null
            ? openedText(text, encryptedMessage: 'AwEC')
            : CryptoCoreFailure(failure),
      );

  /// Every password file opens with [_password], by hand when it has a job.
  void passwordFilesOpen() {
    when(
      () => h.crypto.decryptFileWithPassword(
        password: any(named: 'password'),
        inputPath: any(named: 'inputPath'),
        outputPath: any(named: 'outputPath'),
      ),
    ).thenAnswer((call) async {
      final name = (call.namedArguments[#inputPath] as String).split('/').last;
      h.started.add(name);
      File(call.namedArguments[#outputPath] as String)
          .writeAsStringSync('plain');
      final fits = call.namedArguments[#password] == _password;
      return CryptoCoreSuccess(
        h.jobs[name]?.handler ??
            FileProcessingHandler(
              progressStream: Stream.value(
                fits
                    ? FileProcessingProgress.completed()
                    : FileProcessingProgress.completedWithFailure(
                        message: CryptoCoreFailureType.wrongPassword.name,
                        currentProgress: 0,
                      ),
              ),
              pause: () {},
              resume: () {},
              cancel: () {},
            ),
      );
    });
  }

  Future<List<ListedFile>> withPassword(List<String> names) {
    for (final name in names) {
      h.peeks[name] =
          const CryptoCorePeek(kind: CryptoCorePeekKind.passwordFile);
    }
    return read([for (final name in names) h.own(name)]);
  }

  List<File> plainCopies() {
    final folder = Directory(h.store.handoffRootPath);
    if (!folder.existsSync()) return const [];
    return folder.listSync(recursive: true).whereType<File>().toList();
  }

  final openingNino = FileRun.person(FileRunKind.opening, nino);
  final openingMom = FileRun.person(FileRunKind.opening, mom);
  final lockingNino = FileRun.person(FileRunKind.locking, nino);

  group('pages come and go', () {
    test(
        'a page that closes stops nothing: every file goes on, gets its '
        'history row, and the page that opens next shows how it ended',
        () async {
      final a = h.jobs['a.fuzz'] = HandJob();
      final page = h.filesFlow(person: nino);
      h
        ..isFrom(nino, 'a.fuzz')
        ..isFrom(nino, 'b.fuzz');
      await page.addFiles([h.own('a.fuzz'), h.own('b.fuzz')]);
      unawaited(page.openAll());
      await until(() => h.started.length == 1);
      page.leave();
      await page.close();

      a.complete();
      await until(() => h.runs.isEmpty);
      expect(h.addedRows.map((row) => row.chatId), [ninoId, ninoId]);

      final again = h.filesFlow(person: nino);
      expect(again.state.opened, hasLength(2));
      expect(again.state.isFinished, isTrue);
      // The person has seen it: closing now clears it.
      again.leave();
      await again.close();
      expect(queue.state.files, isEmpty);
    });

    test(
        'it ends while the page is on its way out: the result is not taken '
        'along', () async {
      final a = h.jobs['a.fuzz'] = HandJob();
      final page = h.filesFlow(person: nino);
      h.isFrom(nino, 'a.fuzz');
      await page.addFiles([h.own('a.fuzz')]);
      unawaited(page.openAll());
      await until(() => h.started.length == 1);
      page.leave();
      a.complete();
      await until(() => h.runs.isEmpty);
      await page.close();
      expect(h.entry('a.fuzz').isOpened, isTrue);
    });

    test(
        "somebody else's file, dropped on Nino's page, joins Mom's run: both "
        'pages show the whole run', () async {
      final m1 = h.jobs['m 1.fuzz'] = HandJob();
      queue.open(await from(mom, ['m 1.fuzz', 'm 2.fuzz']), placedOn: momId);
      await until(() => h.started.length == 1);

      h
        ..isFrom(mom, 'm 3.fuzz')
        ..isFrom(nino, 'n.fuzz');
      final ninos = h.filesFlow(person: nino);
      expect(ninos.state.files, isEmpty, reason: "nothing of Nino's yet");
      await ninos.addFiles([h.own('m 3.fuzz'), h.own('n.fuzz')]);

      // Nino has no run, so hers waits for the button.
      expect(ninos.state.toOpen.single.file.name, 'n.fuzz');
      final run = ninos.state.going[openingMom]!;
      expect(
        [for (final file in run) file.file.name],
        ['m 1.fuzz', 'm 2.fuzz', 'm 3.fuzz'],
      );
      expect(run.last.sender, mom);
      expect(queue.state.runs[openingMom]!.left, 3);

      final moms = h.filesFlow(person: mom);
      expect(moms.state.going[openingMom], hasLength(3));
      m1.complete();
      await until(() => h.runs.isEmpty);
      expect(
        {for (final row in h.addedRows) row.chatId},
        {momId},
        reason: 'whoever the core names',
      );
      await ninos.close();
      await moms.close();
    });

    test(
        'files for a run that goes join it; the others wait for the button, '
        'and so does a plain file that is only named like a locked one',
        () async {
      final a = h.jobs['a.jpg'] = HandJob();
      final page = h.filesFlow(person: nino);
      await page.addFiles([h.own('a.jpg')]);
      page.lockFor(nino);
      await until(() => h.started.length == 1);

      h.isFrom(nino, 'n.fuzz');
      await page.addFiles([
        h.own('b.jpg'),
        h.own('n.fuzz'),
        h.own('notes.fuzz'),
      ]);
      expect(
        [for (final file in page.state.going[lockingNino]!) file.file.name],
        ['a.jpg', 'b.jpg'],
      );
      expect(page.state.toLock.single.file.name, 'notes.fuzz');
      expect(page.state.toOpen.single.file.name, 'n.fuzz');
      // The same file again is not taken twice.
      await page.addFiles([h.own('b.jpg')]);
      expect(page.state.repeatedCount, 1);
      a.complete();
      await until(() => h.runs.isEmpty);
      expect(h.started, ['a.jpg', 'b.jpg']);
      await page.close();
    });

    test('progress does not disturb the list: its rows read it themselves',
        () async {
      final a = h.jobs['a.fuzz'] = HandJob();
      final page = h.filesFlow(person: nino);
      h.isFrom(nino, 'a.fuzz');
      await page.addFiles([
        h.own('a.fuzz'),
        for (var i = 1; i < 60; i++) h.own('p $i.jpg'),
      ]);
      unawaited(page.openAll());
      await until(() => h.started.length == 1);
      a.progress(0.1);
      await until(() => queue.state.runs.values.single.progress == 0.1);
      final shown = <FilesFlowState>[];
      final subscription = page.stream.listen(shown.add);
      a.progress(0.5);
      await until(() => queue.state.runs.values.single.progress == 0.5);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(shown, isEmpty);
      a.complete();
      await until(() => page.state.opened.isNotEmpty);
      await subscription.cancel();
      await page.close();
    });
  });

  group('side by side', () {
    test('locking and opening for one person go at the same time', () async {
      final a = h.jobs['a.jpg'] = HandJob();
      final b = h.jobs['b.fuzz'] = HandJob();
      queue
        ..lock(nino, await read([h.own('a.jpg')]))
        ..open(await from(nino, ['b.fuzz']));
      await until(() => h.started.length == 2);
      expect(h.runs, unorderedEquals([lockingNino, openingNino]));
      b.complete();
      await until(() => h.runs.length == 1);
      a.complete();
      await until(() => h.runs.isEmpty);
    });

    test(
        "Pause holds one person's run in the middle of a file, and the other "
        "person's goes on past it; Cancel stops only its own", () async {
      final n1 = h.jobs['n 1.fuzz'] = HandJob();
      queue.open(await from(nino, ['n 1.fuzz', 'n 2.fuzz']));
      await until(() => h.started.length == 1);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final moms = queue.open(await from(mom, ['m 1.fuzz', 'm 2.fuzz']));
      queue.pause(openingNino);
      await moms.ended;

      expect(n1.calls, ['cancel'], reason: 'it stepped aside');
      expect(h.started, ['n 1.fuzz', 'm 1.fuzz', 'm 2.fuzz']);
      expect(queue.state.runs.keys, [openingNino]);
      expect(queue.state.runs[openingNino]!.isPaused, isTrue);

      // A new file for a paused run waits like the rest.
      final m3 = h.jobs['m 3.fuzz'] = HandJob();
      queue
        ..open(await from(nino, ['n 3.fuzz']))
        ..open(await from(mom, ['m 3.fuzz', 'm 4.fuzz']));
      await until(() => h.started.length == 4);
      expect(h.started.last, 'm 3.fuzz');
      queue.cancel(openingNino);
      await until(() => h.runs.length == 1);
      expect(m3.calls, isEmpty);
      m3.complete();
      await until(() => h.runs.isEmpty);
      expect(h.queued((file) => file.isOpened), [
        'm 1.fuzz',
        'm 2.fuzz',
        'm 3.fuzz',
        'm 4.fuzz',
      ]);
      expect(h.queued((file) => file.wasStopped), ['n 2.fuzz', 'n 3.fuzz']);
      // Its key was spent: kept, with its row.
      final kept = h.entry('n 1.fuzz').outcome! as FileDidNotOpen;
      expect(kept.problem, OpenProblem.keptInHistory);
      expect(h.addedRows, hasLength(5));
    });

    test(
        'one that waits is taken off, also when it stands in the core queue '
        "behind somebody else's file; the running one stays", () async {
      final n = h.jobs['n.fuzz'] = HandJob();
      queue
        ..open(await from(nino, ['n.fuzz']))
        ..open(await from(mom, ['m 1.fuzz', 'm 2.fuzz', 'm 3.fuzz']));
      await until(() => h.started.length == 1);
      await until(() => h.receiveQueue.state.toBeProcessedFiles.length == 2);

      await queue.remove(h.entry('m 1.fuzz').id);
      await queue.remove(h.entry('m 3.fuzz').id);
      await queue.remove(h.entry('n.fuzz').id);
      expect(h.queued(), ['n.fuzz', 'm 2.fuzz']);
      expect(queue.state.runs[openingMom]!.total, 1);
      n.complete();
      await until(() => h.runs.isEmpty);
      expect(h.started, ['n.fuzz', 'm 2.fuzz']);
    });

    test('a paused run whose last waiting file is taken off is over', () async {
      final a = h.jobs['a.jpg'] = HandJob();
      queue.lock(nino, await read([h.own('a.jpg'), h.own('b.jpg')]));
      await until(() => h.started.length == 1);
      queue.pause(lockingNino);
      a.complete();
      await until(() => queue.state.runs[lockingNino]!.left == 1);
      expect(queue.isGoing(FileRunKind.locking, ninoId), isTrue);
      await queue.remove(h.entry('b.jpg').id);
      await until(() => h.runs.isEmpty);
      expect(queue.isGoing(FileRunKind.locking, ninoId), isFalse);
      expect(h.started, ['a.jpg']);
    });

    test(
        "one that cannot be opened yet holds back that person's later ones, "
        'also those that join; nobody else is held', () async {
      h.refusals['n 1.fuzz'] = CryptoCoreFailureType.io;
      final m = h.jobs['m.fuzz'] = HandJob();
      queue
        ..open(await from(mom, ['m.fuzz']))
        ..open(await from(nino, ['n 1.fuzz', 'n 2.fuzz']));
      await until(() => h.started.length == 1);
      queue.open(await from(nino, ['n 3.fuzz']));
      m.complete();
      await until(() => h.runs.isEmpty);
      expect(h.entry('n 1.fuzz').tryAgain, OpenProblem.failed);
      for (final name in ['n 2.fuzz', 'n 3.fuzz']) {
        expect(h.entry(name).heldBackBy, h.entry('n 1.fuzz').key);
      }
      expect(h.entry('m.fuzz').isOpened, isTrue);
      // (The core is asked twice about a full disk.)
      expect(h.started.toSet(), {'m.fuzz', 'n 1.fuzz'});
    });
  });

  group('the app locks in the middle', () {
    test(
        'every run ends there: nothing new starts, nothing is left to show, '
        'plain copies are gone and the count is right', () async {
      passwordFilesOpen();
      final running = h.jobs['a.jpg'] = HandJob();
      final secret = h.jobs['s 2.fuzz'] = HandJob();
      final secrets = await withPassword(['s 1.fuzz', 's 2.fuzz', 's 3.fuzz']);
      final toLock = await read([h.own('a.jpg'), h.own('b.jpg')]);
      final toOpen = await from(mom, ['m.fuzz']);
      await queue.open(toOpen).ended;
      queue
        ..lock(nino, toLock)
        ..openWithPassword(secrets, _password);
      await until(() => h.started.contains('s 2.fuzz'));
      await until(() => h.started.contains('a.jpg'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(plainCopies(), isNotEmpty);

      UnfinishedFiles.appLocked();
      expect(queue.state.files, isEmpty);
      expect(queue.state.runs, isEmpty);
      expect(secret.calls, ['cancel']);
      running.complete();
      await until(
        () => h.sendQueue.state.currentProcessingFile == null,
        reason: 'the file whose key is out of the store ends',
      );
      await until(() => plainCopies().isEmpty);
      expect(h.started, isNot(contains('b.jpg')));
      expect(h.started, isNot(contains('s 3.fuzz')));
      expect(queue.state.files, isEmpty, reason: 'nothing comes back');
      // b.jpg, s 2 and s 3: m, s 1 and a.jpg were done.
      expect(UnfinishedFiles.takeAtUnlock(), 3);

      // After the unlock the queue works as before.
      await queue.lock(nino, await read([h.own('b.jpg')])).ended;
      expect(h.entry('b.jpg').outcome, isA<FileWasLocked>());
    });

    test(
        'results nobody has cleared are not counted, one that still waits '
        'for its older one is, and one the person stopped is not', () async {
      h.refusals['n 1.fuzz'] = CryptoCoreFailureType.io;
      await queue.open(await from(nino, ['n 1.fuzz', 'n 2.fuzz'])).ended;
      h.jobs['m 1.fuzz'] = HandJob();
      final moms = queue.open(await from(mom, ['m 1.fuzz', 'm 2.fuzz']));
      await until(() => h.started.length == 2);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      queue.cancel(openingMom);
      await moms.ended;
      UnfinishedFiles.appLocked();
      expect(UnfinishedFiles.takeAtUnlock(), 2);
    });

    test('a file that waits behind a paused one of another person counts once',
        () async {
      h.jobs['n.fuzz'] = HandJob();
      final m = h.jobs['m 1.fuzz'] = HandJob();
      queue
        ..open(await from(nino, ['n.fuzz']))
        ..open(await from(mom, ['m 1.fuzz', 'm 2.fuzz']));
      await until(() => h.started.length == 1);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      queue.pause(openingNino);
      await until(() => h.started.length == 2);
      await Future<void>.delayed(const Duration(milliseconds: 20));

      UnfinishedFiles.appLocked();
      h.receiveQueue.dropWaitingAtLock();
      m.complete();
      await until(() => h.openedAgain.isNotEmpty);
      expect(h.openedAgain, ['n.fuzz']);
      await until(
        () => h.receiveQueue.state.toBeProcessedFiles.isEmpty,
      );
      expect(h.addedRows, hasLength(2), reason: 'both keys were spent');
      expect(UnfinishedFiles.takeAtUnlock(), 1);
    });
  });

  test(
      'a person is removed while their files wait: the running one is '
      'stopped first, nothing of theirs is left or starts, and others go on',
      () async {
    final n = h.jobs['n 1.jpg'] = HandJob();
    final m = h.jobs['m.fuzz'] = HandJob();
    queue
      ..lock(nino, await read([h.own('n 1.jpg'), h.own('n 2.jpg')]))
      ..open(await from(mom, ['m.fuzz']));
    await until(() => h.started.length == 2);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    queue.pause(lockingNino);
    await queue.forgetChat(ninoId);
    expect(n.calls.first, 'pause');
    expect(n.calls, contains('cancel'));
    expect(h.sendQueue.state.toBeProcessedFiles, isEmpty);
    expect(h.queued(), ['m.fuzz']);
    m.complete();
    await until(() => h.runs.isEmpty);
    expect(h.started, isNot(contains('n 2.jpg')));
    expect(h.entry('m.fuzz').isOpened, isTrue);
  });

  for (final runGoes in [true, false]) {
    test(
        'a person is removed while files dropped for them are still being read '
        '(${runGoes ? 'during' : 'after'} the run): none comes back or starts, '
        'and their plain copies go (recheck, C)', () async {
      await h.dispose();
      start(isPhone: true);
      final a = h.jobs['a.jpg'] = HandJob();
      final page = h.filesFlow(person: nino);
      await page.addFiles([h.picked('a.jpg')]);
      page.lockFor(nino);
      await until(() => h.started.length == 1);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      h
        ..isFrom(nino, 'n.fuzz')
        ..isFrom(mom, 'm.fuzz');
      final copies = [
        for (var i = 0; i < 100; i++) h.picked('b $i.jpg'),
        h.picked('n.fuzz'),
      ];
      unawaited(page.addFiles([...copies, h.picked('m.fuzz')]));
      page.leave();
      await page.close();
      if (!runGoes) {
        a.complete();
        await until(() => h.runs.isEmpty);
      }
      expect(queue.state.isReading(ninoId), isTrue);
      await queue.forgetChat(ninoId);
      await until(() => !queue.state.isReading(ninoId));
      await until(() => !copies.any((copy) => File(copy).existsSync()));
      expect(h.queued(), ['m.fuzz'], reason: "Mom's stays hers");
      expect(queue.state.of(momId), hasLength(1));
      expect(h.runs, isEmpty);
      expect(h.started, ['a.jpg']);
    });
  }

  group('how long opened things stay', () {
    test(
        'a file that had a password: its plain copy stays while its result '
        'does, also when the page left, and goes when it is cleared', () async {
      passwordFilesOpen();
      final first = h.jobs['s 1.fuzz'] = HandJob();
      final page = h.filesFlow();
      final files = await withPassword(['s 1.fuzz', 's 2.fuzz']);
      await page.addFiles([for (final file in files) file.file.filePath]);
      await page.openAll();
      unawaited(page.openWithPassword(_password));
      await until(() => h.started.length == 1);
      page.leave();
      await page.close();
      first.complete();
      await until(() => h.runs.isEmpty);
      expect(plainCopies(), hasLength(2));
      expect('${queue.state}', isNot(contains(_password)));

      await queue.leavePage(null, staysWhole: false);
      expect(plainCopies(), isEmpty);
      expect(queue.state.files, isEmpty);
    });

    test(
        'a password that does not fit leaves the files ready for another, '
        'also after the page has gone', () async {
      passwordFilesOpen();
      await queue
          .openWithPassword(await withPassword(['s.fuzz']), 'other')
          .ended;
      expect(h.entry('s.fuzz').isPasswordWrong, isTrue);
      expect(plainCopies(), isEmpty);
      final page = h.filesFlow();
      expect(page.state.needingPassword, hasLength(1));
      await page.openAll();
      expect(page.state.phase, FilesPhase.password);
      await page.openWithPassword(_password);
      expect(page.state.opened, hasLength(1));
      expect(queue.state.files, hasLength(1), reason: 'the same entry');
      await page.close();
    });

    test(
        'the text of a message that is in the history goes when nobody looks '
        'at the queue any more, or was there to see it', () async {
      messageOpens('see you at 6');
      h.isText('m.fuzz', CryptoCorePeekKind.message, chatId: ninoId);
      MessageWasOpened message() =>
          h.entry('m.fuzz').outcome! as MessageWasOpened;

      final other = h.jobs['n.fuzz'] = HandJob();
      final page = h.filesFlow(person: nino);
      h.isFrom(nino, 'n.fuzz');
      await page.addFiles([h.own('m.fuzz', 'Fuzz/AwEC'), h.own('n.fuzz')]);
      unawaited(page.openAll());
      await until(() => h.started.length == 1);
      expect(message().text, 'see you at 6');
      page.leave();
      await page.close();
      expect(message().text, isNull);
      expect(message().historyRowId, isNotNull);
      other.complete();
      await until(() => h.runs.isEmpty);

      await queue.leavePage(null, staysWhole: false);
      await queue.open(await read([h.own('m.fuzz', 'Fuzz/AwEC')])).ended;
      expect(message().text, isNull);
    });

    test("a phone's plain copies of stopped files go at once", () async {
      await h.dispose();
      start(isPhone: true);
      h.jobs['a.jpg'] = HandJob();
      final copies = [h.picked('a.jpg'), h.picked('b.jpg')];
      final locking = queue.lock(nino, await read(copies));
      await until(() => h.started.length == 1);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      queue.cancel(lockingNino);
      await locking.ended;
      await until(() => !copies.any((copy) => File(copy).existsSync()));
      expect(
        [
          for (final file in queue.state.files)
            (file.outcome! as FileWasNotLocked).failure,
        ],
        [LockFailure.stopped, LockFailure.stopped],
      );
    });
  });

  group('files given while something goes on (review 2)', () {
    /// Nino's page with [running] being locked.
    Future<FilesFlowCubit> lockingPage(String running) async {
      final page = h.filesFlow(person: nino);
      await page.addFiles([h.own(running)]);
      page.lockFor(nino);
      await until(() => h.started.contains(running));
      return page;
    }

    test('30 still being read when the page closes: all are locked', () async {
      final a = h.jobs['a.jpg'] = HandJob();
      final page = await lockingPage('a.jpg');
      unawaited(
        page.addFiles([for (var i = 0; i < 30; i++) h.own('b $i.jpg')]),
      );
      expect(page.state.isReading, isTrue);
      page.leave();
      await page.close();
      a.complete();
      await until(() => h.started.length == 31);
      await until(() => h.runs.isEmpty);
      expect(
        h.queued((file) => file.outcome is FileWasLocked),
        hasLength(31),
      );
    });

    test('Cancel meanwhile: they are not locked, they wait', () async {
      h.jobs['a.jpg'] = HandJob();
      final page = await lockingPage('a.jpg');
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final adding = page.addFiles([h.own('b.jpg'), h.own('c.jpg')]);
      queue.cancel(lockingNino);
      await adding;
      await until(() => h.runs.isEmpty);
      expect(h.started, ['a.jpg']);
      expect(page.state.toLock, hasLength(3));
      await page.close();
    });

    test(
        'what needs a button is found again, also after the run is over and '
        'the list was closed, until it is removed', () async {
      final a = h.jobs['a.jpg'] = HandJob();
      final page = await lockingPage('a.jpg');
      h.isFrom(nino, 'x.fuzz');
      unawaited(page.addFiles([h.own('x.fuzz'), h.own('notes.fuzz')]));
      page.leave();
      await page.close();
      a.complete();
      await until(() => h.runs.isEmpty);
      await until(() => queue.state.of(ninoId).length == 3);
      expect(h.started, ['a.jpg'], reason: 'nothing starts by itself');

      final again = h.filesFlow(person: nino);
      expect(again.state.toOpen.single.file.name, 'x.fuzz');
      expect(again.state.toLock.single.file.name, 'notes.fuzz');
      again.leave();
      await again.close();
      expect(h.queued(), unorderedEquals(['x.fuzz', 'notes.fuzz']));
      await queue.clear(ninoId);
      expect(h.queued(), hasLength(2), reason: 'the cross is for results');

      final last = h.filesFlow(person: nino);
      await last.removeFile(h.entry('notes.fuzz').id);
      await last.openAll();
      expect(last.state.opened.single.file.name, 'x.fuzz');
      await last.close();
      expect(h.queued(), isEmpty);
    });

    test('files that could not be read at all do not stop the next ones',
        () async {
      h.isFrom(nino, 'x.fuzz');
      when(() => h.people.getChatById(ninoId)).thenThrow(StateError('busy'));
      await expectLater(queue.add([h.own('x.fuzz')]), throwsStateError);
      expect(queue.state.isReading(null), isFalse);
      await queue.add([h.own('a.jpg')]);
      expect(h.queued(), ['a.jpg']);
    });

    test('without a run they go with the page, as ever', () async {
      await h.dispose();
      start(isPhone: true);
      final copies = [h.picked('a.jpg'), h.picked('b.jpg')];
      final page = h.filesFlow(person: nino);
      final reading = page.addFiles(copies);
      page.leave();
      await page.close();
      await reading;
      expect(h.queued(), isEmpty);
      expect(copies.any((copy) => File(copy).existsSync()), isFalse);
    });

    test('the app locks: they are cleared and counted, read or not', () async {
      h.jobs['a.jpg'] = HandJob();
      final page = await lockingPage('a.jpg');
      h.isFrom(nino, 'x.fuzz');
      await page.addFiles([h.own('x.fuzz')]);
      unawaited(page.addFiles([h.own('y.jpg'), h.own('z.jpg')]));
      UnfinishedFiles.appLocked();
      expect(queue.state.files, isEmpty);
      expect(queue.state.isReading(ninoId), isFalse);
      h.jobs['a.jpg']!.complete();
      await Future<void>.delayed(const Duration(milliseconds: 100));
      expect(queue.state.files, isEmpty, reason: 'nothing comes back');
      expect(h.started, ['a.jpg']);
      expect(UnfinishedFiles.takeAtUnlock(), 3);
      await page.close();
    });
  });

  group('a file is only locked for the person it was for (review 5)', () {
    test(
        'stopped for Nino, they stay hers on Home: Lock there takes only what '
        'is for nobody yet', () async {
      h.jobs['nino 1.pdf'] = HandJob();
      final big = h.jobs['o.fuzz'] = HandJob();
      final page = h.filesFlow(person: nino);
      h.isFrom(nino, 'o.fuzz');
      await page.addFiles([
        for (var i = 1; i < 4; i++) h.own('nino $i.pdf'),
        h.own('o.fuzz'),
      ]);
      page.lockFor(nino);
      unawaited(page.openAll());
      await until(() => h.started.length == 2);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      queue.cancel(lockingNino);
      await until(() => h.runs.length == 1);
      page.leave();
      await page.close();

      final home = h.filesFlow();
      await home.addFiles([h.own('for mom.pdf')]);
      expect(home.state.toLockFor(ninoId), hasLength(3));
      expect(home.pathsToLock, hasLength(1));
      home.lockFor(mom);
      await until(() => h.runs.length == 1);
      List<String> lockedFor(ChatGeneralData chat) => h.queued(
            (file) => switch (file.outcome) {
              FileWasLocked(chat: final target) => target == chat,
              _ => false,
            },
          );
      expect(lockedFor(mom), ['for mom.pdf']);

      h.jobs.remove('nino 1.pdf');
      home.lockWaitingFor(nino);
      await until(() => h.runs.length == 1);
      expect(lockedFor(nino), ['nino 1.pdf', 'nino 2.pdf', 'nino 3.pdf']);
      expect(lockedFor(mom), ['for mom.pdf']);
      big.complete();
      await until(() => h.runs.isEmpty);
      await home.close();
    });

    test('"Try again" on Home keeps them hers', () async {
      h.refusals['a.pdf'] = CryptoCoreFailureType.io;
      final locking = queue.lock(nino, await read([h.own('a.pdf')]));
      await locking.ended;
      final home = h.filesFlow();
      await home.prepareAgain();
      expect(home.state.toLockFor(null), isEmpty);
      expect(home.state.toLockFor(ninoId), hasLength(1));
      home.lockFor(mom);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(h.runs, isEmpty, reason: 'nothing is for nobody');
      await home.close();
    });

    test('a password on Home locks only what is for nobody yet', () async {
      final page = h.filesFlow(person: nino);
      h.jobs['a.pdf'] = HandJob();
      await page.addFiles([h.own('a.pdf')]);
      page.lockFor(nino);
      await until(() => h.started.isNotEmpty);
      await page.addFiles([h.own('hers.fuzz')]);
      page.leave();
      await page.close();
      final home = h.filesFlow();
      await home.addFiles([h.own('free.pdf')]);
      final lock = h.lockFlow(const LockTarget.password(), ownsFiles: false);
      await lock.start(home.pathsToLock);
      await lock.lock(password: _password);
      await lock.close();
      await until(() => h.runs.length == 1);
      expect(h.started, ['a.pdf', 'free.pdf']);
      expect(h.queued(), unorderedEquals(['a.pdf', 'hers.fuzz', 'free.pdf']));
      expect(h.entry('hers.fuzz').lockFor, nino);
      h.jobs['a.pdf']!.complete();
      await until(() => h.runs.isEmpty);
      await home.close();
    });
  });

  test(
      'two quick drops from two people: each question names its own person, '
      'and a yes opens only the files it is about (review 7)', () async {
    final n = h.jobs['n.fuzz'] = HandJob();
    queue
      ..open(await from(nino, ['n.fuzz']))
      ..open(await from(mom, ['m.fuzz']));
    await until(() => h.started.length == 1);
    final loses = _AlwaysLoses(h);
    final asking = FileQueueCubit(
      cryptoCoreService: h.crypto,
      userFileStore: h.store,
      messageDataRepository: h.messages,
      recognition: loses,
      pendingWork: h.pendingWork,
      sendQueue: h.sendQueue,
      receiveQueue: h.receiveQueue,
    )
      ..open(
        await from(nino, ['n 1.fuzz']),
        evenIfOlderIsMissing: {ninoId},
      )
      ..open(
        await from(mom, ['m 1.fuzz']),
        evenIfOlderIsMissing: {momId},
      );
    final page = FilesFlowCubit(recognition: loses, queue: asking);
    h
      ..isFrom(nino, 'n 9.fuzz')
      ..isFrom(mom, 'm 9.fuzz');
    List<String> asked() => [
          for (final chat in page.state.question!.people) chat.chatName,
        ];
    List<String> going() => [
          for (final file in asking.state.files)
            if (file.isGoing) file.file.name,
        ];
    await Future.wait([
      page.addFiles([h.own('n 9.fuzz')]),
      page.addFiles([h.own('m 9.fuzz')]),
    ]);
    expect(asked(), ['Nino']);
    unawaited(page.openAll(evenIfOlderIsMissing: true));
    expect(going(), contains('n 9.fuzz'));
    expect(going(), isNot(contains('m 9.fuzz')));
    expect(asked(), ['Mom']);
    page.keepForLater();
    expect(page.state.asksAboutOlder, isFalse);
    expect(going(), isNot(contains('m 9.fuzz')));
    expect(page.state.toOpen.single.file.name, 'm 9.fuzz');
    n.complete();
    await until(() => asking.state.runs.isEmpty);
    await page.close();
    await asking.close();
  });

  group('what a page clears (review 10 and 11)', () {
    test(
        "Mom's results stay when Nino's page closes, although one of her files "
        "was dropped there; the cross on Nino's bar leaves them too", () async {
      h
        ..isFrom(mom, 'm 2.fuzz')
        ..isFrom(nino, 'n.fuzz');
      await queue.open(await from(mom, ['m 1.fuzz']), placedOn: momId).ended;
      final page = h.filesFlow(person: nino);
      await page.addFiles([h.own('m 2.fuzz'), h.own('n.fuzz')]);
      await page.openAll();
      expect(page.state.opened, hasLength(3), reason: 'her run is shown whole');
      expect(queue.state.of(ninoId), hasLength(1));
      await queue.clear(ninoId);
      expect(h.queued(), ['m 1.fuzz', 'm 2.fuzz']);
      page.leave();
      await page.close();
      expect(h.queued(), ['m 1.fuzz', 'm 2.fuzz']);
      expect(queue.state.on(ninoId), isEmpty, reason: 'seen here');
      expect(queue.state.of(momId), hasLength(2));
    });

    test('the cross never throws away an opened password file', () async {
      passwordFilesOpen();
      await queue
          .openWithPassword(await withPassword(['s.fuzz']), _password)
          .ended;
      await queue.open(await from(nino, ['n.fuzz'])).ended;
      await queue.clear(null);
      expect(h.queued(), ['s.fuzz']);
      expect(plainCopies(), hasLength(1));
      final home = h.filesFlow();
      expect(home.state.opened, hasLength(1));
      home.leave();
      await home.close();
      expect(plainCopies(), isEmpty, reason: 'seen, as ever');
    });
  });

  group('paused files hold neither threads nor plain copies (review 6)', () {
    test(
        'a file being opened steps aside: its proof is gone while it is '
        'paused, and it is opened again from what was kept', () async {
      final n = h.jobs['n.fuzz'] = HandJob();
      final opening = queue.open(await from(nino, ['n.fuzz']));
      await until(() => h.started.isNotEmpty);
      await until(() => n.calls.isEmpty && plainCopies().isNotEmpty);
      n.progress(0.5);
      await until(() => queue.state.runs[openingNino]!.progress == 0.5);
      queue.pause(openingNino);
      await until(() => plainCopies().isEmpty);
      expect(n.calls, ['cancel']);
      expect(h.entry('n.fuzz').isGoing, isTrue);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(h.openedAgain, isEmpty);

      queue.resume(openingNino);
      await opening.ended;
      expect(h.openedAgain, ['n.fuzz']);
      expect(h.started, ['n.fuzz'], reason: 'its key was spent once');
      expect(h.entry('n.fuzz').isOpened, isTrue);
      expect(h.addedRows, hasLength(1));
      expect(plainCopies(), isEmpty);
    });

    test('paused and gone on at once, it does not get lost', () async {
      h.jobs['n.fuzz'] = HandJob();
      final opening = queue.open(await from(nino, ['n.fuzz']));
      await until(() => plainCopies().isNotEmpty);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      queue
        ..pause(openingNino)
        ..resume(openingNino);
      await opening.ended;
      expect(h.entry('n.fuzz').isOpened, isTrue);
    });

    test('paused, then cancelled: it is kept in the history', () async {
      h.jobs['n.fuzz'] = HandJob();
      final opening = queue.open(await from(nino, ['n.fuzz', 'n 2.fuzz']));
      await until(() => plainCopies().isNotEmpty);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      queue.pause(openingNino);
      await until(() => plainCopies().isEmpty);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      queue.cancel(openingNino);
      await opening.ended;
      final kept = h.entry('n.fuzz').outcome! as FileDidNotOpen;
      expect(kept.problem, OpenProblem.keptInHistory);
      expect(h.addedRows, hasLength(1));
      expect(h.receiveQueue.state.toBeProcessedFiles, isEmpty);
    });

    test('a password file being opened steps aside too, and starts over',
        () async {
      passwordFilesOpen();
      final s = h.jobs['s.fuzz'] = HandJob();
      final opening = queue.openWithPassword(
        await withPassword(['s.fuzz']),
        _password,
      );
      await until(() => plainCopies().isNotEmpty);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      final run = h.runs.single;
      queue.pause(run);
      await until(() => plainCopies().isEmpty);
      expect(s.calls, ['cancel']);
      h.jobs.remove('s.fuzz');
      queue.resume(run);
      await opening.ended;
      expect(h.started, ['s.fuzz', 's.fuzz']);
      expect(h.entry('s.fuzz').isOpened, isTrue);
    });

    test(
        'files being locked stand still only as many as may; the next one '
        'paused is finished first, and nothing more starts', () async {
      await h.dispose();
      h = ManyFilesHarness(heldAtOnce: 1);
      queue = h.fileQueue;
      final n = h.jobs['n 1.jpg'] = HandJob();
      final m = h.jobs['m 1.jpg'] = HandJob();
      queue.lock(nino, await read([h.own('n 1.jpg'), h.own('n 2.jpg')]));
      await until(() => h.started.length == 1);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      queue
        ..pause(lockingNino)
        ..lock(mom, await read([h.own('m 1.jpg'), h.own('m 2.jpg')]));
      final lockingMom = FileRun.person(FileRunKind.locking, mom);
      await until(() => h.started.length == 2);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      queue.pause(lockingMom);
      expect(n.calls, ['pause']);
      expect(m.calls, isEmpty);
      expect(queue.state.runs[lockingMom]!.isPaused, isTrue);
      expect(queue.state.runs[lockingMom]!.isFileGoingOn, isTrue);
      m.complete();
      await until(() => h.entry('m 1.jpg').outcome is FileWasLocked);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(h.started, ['n 1.jpg', 'm 1.jpg']);
      h.resumeAll();
      n.complete();
      await until(() => h.runs.isEmpty);
      expect(h.started, hasLength(4));
    });

    test(
        'the screen of one file that is finished first does not say Paused '
        '(recheck, B)', () async {
      await h.dispose();
      h = ManyFilesHarness(heldAtOnce: 1);
      queue = h.fileQueue;
      h.jobs['n.jpg'] = HandJob();
      final m = h.jobs['m.jpg'] = HandJob();
      queue.lock(nino, await read([h.own('n.jpg')]));
      await until(() => h.started.length == 1);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      queue.pause(lockingNino);
      final flow = h.lockFlow(LockTarget.person(mom));
      await flow.addFiles([h.own('m.jpg')]);
      await flow.lock();
      await until(() => h.started.length == 2);
      m.progress(0.2);
      await until(() => flow.state.progress == 0.2);
      flow.pause();
      expect(flow.state.isPaused, isFalse);
      expect(flow.state.isGoingOn, isTrue);
      m.progress(0.6);
      await until(() => flow.state.progress == 0.6);
      expect(flow.state.isPaused, isFalse);
      m.complete();
      await until(() => flow.state.phase == LockPhase.locked);
      await flow.close();
      queue.cancel(lockingNino);
      await until(() => h.runs.isEmpty);
    });

    test('password batches take turns: one job at a time', () async {
      final a = h.jobs['a.pdf'] = HandJob();
      queue
        ..lockWithPassword(await read([h.own('a.pdf')]), _password)
        ..lockWithPassword(await read([h.own('b.pdf')]), _password);
      await until(() => h.started.isNotEmpty);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      expect(h.started, ['a.pdf']);
      // A paused one lets the next go on.
      queue.pause(h.runs.first);
      await until(() => h.started.length == 2);
      expect(a.calls, ['pause']);
      h.resumeAll();
      a.complete();
      await until(() => h.runs.isEmpty);
    });
  });

  test(
      'a password file that is ready just after the app locked: nobody will '
      'look at it, so its plain copy goes', () async {
    // It finished before it heard that it should stop.
    final opened = Completer<void>();
    late String plain;
    when(
      () => h.crypto.decryptFileWithPassword(
        password: any(named: 'password'),
        inputPath: any(named: 'inputPath'),
        outputPath: any(named: 'outputPath'),
      ),
    ).thenAnswer((call) async {
      plain = call.namedArguments[#outputPath] as String;
      h.started.add('s.fuzz');
      return CryptoCoreSuccess(
        FileProcessingHandler(
          progressStream: Stream.fromFuture(
            opened.future.then((_) => FileProcessingProgress.completed()),
          ),
          pause: () {},
          resume: () {},
          cancel: () {},
        ),
      );
    });
    final opening = queue.openWithPassword(
      await withPassword(['s.fuzz']),
      _password,
    );
    await until(() => h.started.isNotEmpty);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    UnfinishedFiles.appLocked();
    // The rename to its name comes after the lock has wiped the folder.
    File(plain)
      ..createSync(recursive: true)
      ..writeAsStringSync('plain');
    opened.complete();
    await opening.ended;
    expect(File(plain).existsSync(), isFalse);
    expect(queue.state.files, isEmpty);
    expect(UnfinishedFiles.takeAtUnlock(), 1);
  });

  test(
      'a file sent to Nino and one received from her never take one name in '
      'her folder (review 4)', () async {
    // The sent one is still being prepared: nothing of it is on the disk.
    final prepared = Completer<void>();
    final outputs = <String>[];
    when(
      () => h.crypto.encryptFileForChat(
        chatId: any(named: 'chatId'),
        inputPath: any(named: 'inputPath'),
        outputPath: any(named: 'outputPath'),
      ),
    ).thenAnswer((call) async {
      final output = call.namedArguments[#outputPath] as String;
      outputs.add(output);
      await prepared.future;
      File(output).writeAsStringSync('sent');
      return CryptoCoreSuccess(
        FileProcessingHandler(
          progressStream: Stream.value(FileProcessingProgress.completed()),
          pause: () {},
          resume: () {},
          cancel: () {},
        ),
      );
    });
    final sending = queue.lock(nino, await read([h.own('scan.pdf')]));
    await until(() => outputs.isNotEmpty);
    await queue.open(await from(nino, ['scan.pdf.fuzz'])).ended;
    prepared.complete();
    await sending.ended;
    final sent = h.entry('scan.pdf').outcome! as FileWasLocked;
    final got = h.entry('scan.pdf.fuzz').outcome! as FileWasOpened;
    final kept = h.store.resolve(got.opened.keptRow!.encryptedMessage);
    expect(sent.item.lockedFilePath, isNot(kept));
    expect(File(sent.item.lockedFilePath!).readAsStringSync(), 'sent');
    expect(File(kept).readAsStringSync(), 'content');
  });
}
