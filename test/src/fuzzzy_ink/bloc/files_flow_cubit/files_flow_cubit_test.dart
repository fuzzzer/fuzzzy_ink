import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as path;

import '../../../../helpers/kept_results.dart';
import '../../../../helpers/many_files_harness.dart';

/// Mixed files at once: recognised, listed by what can be done with them, and
/// opened only on the button.
void main() {
  late ManyFilesHarness h;
  late FilesFlowCubit cubit;

  void start({bool isPhone = false}) {
    h = ManyFilesHarness(isPhone: isPhone);
    cubit = h.filesFlow();
  }

  setUp(start);
  tearDown(() async {
    await cubit.close();
    await h.dispose();
  });

  List<String> names(List<ListedFile> files) =>
      [for (final file in files) file.file.name];

  ListedFile listed(String name) =>
      cubit.state.files.singleWhere((file) => file.file.name == name);

  void messageOpens(String blob, String text) {
    when(
      () => h.crypto.decryptTextKept(chatId: any(named: 'chatId'), blob: blob),
    ).thenAnswer(
      (_) async => openedText(text, encryptedMessage: 'AwEC', receipt: blob),
    );
  }

  void replyIsValid() => when(
        () => h.crypto.checkAcceptance(
          chatId: any(named: 'chatId'),
          acceptance: any(named: 'acceptance'),
        ),
      ).thenAnswer((_) async => const CryptoCoreSuccess(null));

  group('recognising', () {
    test('a mixed drop: each file in its group, and nothing starts by itself',
        () async {
      h
        ..isFrom(nino, 'lease.pdf.fuzz')
        ..isFrom(mom, 'recipe.fuzz')
        ..isText(
          'note.fuzz',
          CryptoCorePeekKind.message,
          chatId: ninoId,
        )
        ..peeks['old.fuzz'] =
            const CryptoCorePeek(kind: CryptoCorePeekKind.newerVersion)
        ..peeks['secret.fuzz'] =
            const CryptoCorePeek(kind: CryptoCorePeekKind.passwordFile);
      final folder = Directory(path.join(h.root.path, 'Trip'))..createSync();
      await cubit.addFiles([
        h.own('b.jpg'),
        h.own('lease.pdf.fuzz'),
        h.own('a.jpg'),
        h.own('recipe.fuzz'),
        h.own('note.fuzz', 'Fuzz/AwEC'),
        h.own('old.fuzz'),
        h.own('secret.fuzz'),
        folder.path,
      ]);

      final state = cubit.state;
      expect(state.isReading, isFalse);
      expect(names(state.toLock), ['a.jpg', 'b.jpg']);
      expect(
        names(state.toOpen),
        ['lease.pdf.fuzz', 'note.fuzz', 'recipe.fuzz', 'secret.fuzz'],
      );
      expect(names(state.unusable), ['old.fuzz', 'Trip']);
      final recipe = listed('recipe.fuzz').recognition! as RecognisedChatFile;
      expect(recipe.chat, mom, reason: 'whoever the core names');

      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(h.started, isEmpty);
      verifyNever(
        () => h.crypto.decryptTextKept(
          chatId: any(named: 'chatId'),
          blob: any(named: 'blob'),
        ),
      );
      expect('$state', isNot(contains('lease')));
    });

    test('a file dropped twice is listed once and said', () async {
      await cubit.addFiles([h.own('a.jpg')]);
      await cubit.addFiles([h.own('a.jpg'), h.own('b.jpg')]);
      expect(names(cubit.state.files), ['a.jpg', 'b.jpg']);
      expect(cubit.state.repeatedCount, 1);
    });

    test('files leave the list; the person keeps them', () async {
      final photo = h.own('a.jpg');
      await cubit.addFiles([photo, h.own('b.jpg')]);
      await cubit.removeFile(listed('a.jpg').key);
      expect(names(cubit.state.files), ['b.jpg']);
      expect(File(photo).existsSync(), isTrue);
    });
  });

  group('opening', () {
    test(
        "everyone's files and messages open, each into the history of the "
        'person it came from; the files to lock stay ready', () async {
      h
        ..isFrom(nino, 'lease.pdf.fuzz')
        ..isFrom(mom, 'recipe.txt.fuzz')
        ..isText('note.fuzz', CryptoCorePeekKind.message, chatId: ninoId);
      messageOpens('Fuzz/AwEC', 'see you at 6');
      await cubit.addFiles([
        h.own('note.fuzz', 'Fuzz/AwEC'),
        h.own('lease.pdf.fuzz'),
        h.own('photo.jpg'),
        h.own('recipe.txt.fuzz'),
      ]);
      await cubit.openAll();

      expect(cubit.state.phase, FilesPhase.list);
      expect(names(cubit.state.opened), [
        'lease.pdf.fuzz',
        'note.fuzz',
        'recipe.txt.fuzz',
      ]);
      expect(names(cubit.state.toLock), ['photo.jpg']);
      expect(cubit.state.isFinished, isFalse);

      final lease = listed('lease.pdf.fuzz').outcome! as FileWasOpened;
      final recipe = listed('recipe.txt.fuzz').outcome! as FileWasOpened;
      final note = listed('note.fuzz').outcome! as MessageWasOpened;
      expect((lease.chat, recipe.chat, note.chat), (nino, mom, nino));
      expect(lease.opened.name, 'lease.pdf');
      expect(note.text, 'see you at 6');
      expect('${cubit.state}', isNot(contains('see you')));
      expect(
        {for (final row in h.addedRows) row.id: row.chatId},
        {
          lease.historyRowId: ninoId,
          recipe.historyRowId: momId,
          note.historyRowId: ninoId,
        },
      );
      // Only the locked container is kept; the plain proof is gone.
      expect(h.plainProofs, hasLength(2));
      expect(
        h.plainProofs.where((plain) => File(plain).existsSync()),
        isEmpty,
      );
    });

    test(
        'one that fails in the middle says why and does not stop the rest; '
        'a spent container is kept', () async {
      for (final name in ['a.fuzz', 'b.fuzz', 'c.fuzz', 'd.fuzz']) {
        h.isFrom(nino, name);
      }
      h.refusals['b.fuzz'] = CryptoCoreFailureType.replay;
      final c = h.jobs['c.fuzz'] = HandJob();
      await cubit.addFiles([
        for (final name in ['a.fuzz', 'b.fuzz', 'c.fuzz', 'd.fuzz'])
          h.own(name),
      ]);
      final run = cubit.openAll();
      await until(() => h.started.length == 3);
      c.progress(0.4);
      await until(
        () => h.fileQueue.state.runs.values.single.progress == 0.4,
      );
      final status = h.fileQueue.state.runs.values.single;
      expect((status.total, status.left), (4, 2));
      expect(names(cubit.state.going.values.single), ['c.fuzz', 'd.fuzz']);
      expect(cubit.state.going.values.single.first.isRunning, isTrue);
      // The disk is full: that says nothing about the file.
      c.fail(CryptoCoreFailureType.io);
      await run;

      expect(names(cubit.state.opened), ['a.fuzz', 'd.fuzz']);
      final b = listed('b.fuzz').outcome! as FileDidNotOpen;
      expect((b.problem, b.chat), (OpenProblem.alreadyOpened, nino));
      expect(
        (listed('c.fuzz').outcome! as FileDidNotOpen).problem,
        OpenProblem.keptInHistory,
      );
      expect(h.addedRows, hasLength(3), reason: 'the kept one has its row');
    });

    test(
        'Cancel: the running one is kept, the waiting ones stay ready, and '
        "someone else's entry in the queue goes on", () async {
      for (final name in ['a.fuzz', 'b.fuzz', 'theirs.fuzz']) {
        h.isFrom(nino, name);
      }
      h.isText('note.fuzz', CryptoCorePeekKind.message, chatId: ninoId);
      final a = h.jobs['a.fuzz'] = HandJob();
      await cubit.addFiles([
        h.own('a.fuzz'),
        h.own('b.fuzz'),
        h.own('note.fuzz', 'Fuzz/AwEC'),
      ]);
      final run = cubit.openAll();
      await until(() => h.started.length == 1);
      h.receiveQueue.addFilesToProcess(
        chatId: ninoId,
        chatName: 'Nino',
        filePaths: [h.own('theirs.fuzz')],
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
      // Paused, it makes room for the other entry, and cancelled it does not
      // go on first.
      h
        ..pauseAll()
        ..resumeAll()
        ..cancelAll();
      await run;
      expect(a.calls, ['cancel'], reason: 'a paused open steps aside');
      expect(
        (listed('a.fuzz').outcome! as FileDidNotOpen).problem,
        OpenProblem.keptInHistory,
      );
      for (final name in ['b.fuzz', 'note.fuzz']) {
        expect(listed(name).canOpen, isTrue, reason: name);
        expect(listed(name).wasStopped, isTrue, reason: name);
      }
      await until(() => h.started.length == 2);
      expect(h.started, ['a.fuzz', 'theirs.fuzz']);

      // And they really can.
      messageOpens('Fuzz/AwEC', 'hi');
      await until(() => h.receiveQueue.state.currentProcessingFile == null);
      await cubit.openAll();
      expect(names(cubit.state.opened), ['b.fuzz', 'note.fuzz']);
    });
  });

  group('locked with a password', () {
    late Map<String, String> passwords;

    setUp(() {
      passwords = {'a.txt.fuzz': 'one', 'b.txt.fuzz': 'two'};
      for (final name in passwords.keys) {
        h.peeks[name] =
            const CryptoCorePeek(kind: CryptoCorePeekKind.passwordFile);
      }
      h.isText('c.fuzz', CryptoCorePeekKind.passwordText);
      when(
        () => h.crypto.decryptFileWithPassword(
          password: any(named: 'password'),
          inputPath: any(named: 'inputPath'),
          outputPath: any(named: 'outputPath'),
        ),
      ).thenAnswer((call) async {
        final name = path.basename(call.namedArguments[#inputPath] as String);
        final fits = passwords[name] == call.namedArguments[#password];
        if (fits) {
          File(call.namedArguments[#outputPath] as String)
              .writeAsStringSync('plain');
        }
        return CryptoCoreSuccess(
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
      when(
        () => h.crypto.passwordOpenText(
          password: any(named: 'password'),
          blob: 'Fuzz/BQ',
        ),
      ).thenAnswer(
        (call) async => call.namedArguments[#password] == 'one'
            ? const CryptoCoreSuccess('a secret')
            : const CryptoCoreFailure(CryptoCoreFailureType.wrongPassword),
      );
    });

    test(
        'one password opens what it fits, and the question comes back for '
        'the rest; plain copies are wiped at the end', () async {
      await cubit.addFiles([
        h.own('a.txt.fuzz'),
        h.own('b.txt.fuzz'),
        h.own('c.fuzz', 'Fuzz/BQ'),
      ]);
      await cubit.openAll();
      expect(cubit.state.phase, FilesPhase.password);

      await cubit.openWithPassword('neither');
      expect(cubit.state.phase, FilesPhase.password);
      expect(cubit.state.isPasswordWrong, isTrue);
      expect(cubit.state.opened, isEmpty);

      await cubit.openWithPassword('one');
      expect(cubit.state.phase, FilesPhase.password);
      expect(cubit.state.isPasswordWrong, isFalse);
      expect(cubit.state.didPasswordFitSome, isTrue);
      expect(names(cubit.state.opened), ['a.txt.fuzz', 'c.fuzz']);

      await cubit.openWithPassword('two');
      expect(cubit.state.phase, FilesPhase.list);
      expect(cubit.state.isFinished, isTrue);
      expect(h.addedRows, isEmpty, reason: "nobody's history");

      final plain =
          (listed('a.txt.fuzz').outcome! as FileWasOpened).opened.plainPath!;
      expect(path.basename(plain), 'a.txt');
      expect(File(plain).existsSync(), isTrue);
      await cubit.close();
      expect(File(plain).existsSync(), isFalse);
      expect(
        Directory(h.store.handoffRootPath).listSync(recursive: true),
        isEmpty,
      );
    });

    test('Back leaves them ready', () async {
      await cubit.addFiles([h.own('a.txt.fuzz')]);
      await cubit.openAll();
      cubit.backToList();
      expect(cubit.state.phase, FilesPhase.list);
      expect(names(cubit.state.toOpen), ['a.txt.fuzz']);
    });
  });

  group('invites and replies are never opened with the others', () {
    test('an invite goes on alone, unopened', () async {
      h.isText(
        'invite.fuzz',
        CryptoCorePeekKind.invitation,
        chatId: strangerId,
      );
      await cubit.addFiles([h.own('invite.fuzz', 'Fuzz/AQE')]);
      expect(cubit.state.toOpen, isEmpty);
      await cubit.openAll();
      expect(names(cubit.state.pairings), ['invite.fuzz']);
      final route = await cubit.pairingRoute(listed('invite.fuzz').key);
      expect((route! as OpenRouteInvite).invitation, 'Fuzz/AQE');
    });

    test('a reply always asks "Connect with …?" first', () async {
      h.isText('reply.fuzz', CryptoCorePeekKind.acceptance, chatId: lukaId);
      await cubit.addFiles([h.own('reply.fuzz', 'Fuzz/AgE')]);
      final route = (await cubit.pairingRoute(listed('reply.fuzz').key))!
          as OpenRouteReply;
      expect(route.arrived, isTrue);
      expect(route.chat, luka);
    });

    test(
        'a second reply to an answered invite is a warning, and so is one '
        'whose invite was answered after it was listed', () async {
      replyIsValid();
      h
        ..isText('second.fuzz', CryptoCorePeekKind.acceptance, chatId: ninoId)
        ..isText('reply.fuzz', CryptoCorePeekKind.acceptance, chatId: lukaId);
      await cubit.addFiles([
        h.own('second.fuzz', 'Fuzz/AgE'),
        h.own('reply.fuzz', 'Fuzz/AgF'),
      ]);
      expect(listed('second.fuzz').recognition, isA<RecognisedSecondReply>());
      expect(listed('reply.fuzz').recognition, isA<RecognisedReply>());
      expect(
        await cubit.pairingRoute(listed('second.fuzz').key),
        isA<OpenRouteSecondReply>(),
      );

      when(() => h.people.getChatById(lukaId)).thenAnswer(
        (_) async => luka.copyWith(setupStatus: ChatSetupStatus.connected),
      );
      expect(
        await cubit.pairingRoute(listed('reply.fuzz').key),
        isA<OpenRouteSecondReply>(),
      );
    });

    test(
        'two different replies to one invite: neither connects until one is '
        'removed', () async {
      replyIsValid();
      h
        ..isText('one.fuzz', CryptoCorePeekKind.acceptance, chatId: lukaId)
        ..isText('two.fuzz', CryptoCorePeekKind.acceptance, chatId: lukaId);
      await cubit.addFiles([
        h.own('one.fuzz', 'Fuzz/AgE'),
        h.own('two.fuzz', 'Fuzz/AgF'),
      ]);
      for (final name in ['one.fuzz', 'two.fuzz']) {
        expect(listed(name).isRivalReply, isTrue);
        expect(await cubit.pairingRoute(listed(name).key), isNull);
      }
      await cubit.removeFile(listed('two.fuzz').key);
      expect(listed('one.fuzz').isRivalReply, isFalse);
      expect(
        await cubit.pairingRoute(listed('one.fuzz').key),
        isA<OpenRouteReply>(),
      );
    });
  });

  test(
      'after Lock: what was locked is done, the rest stays, and what can be '
      'opened is as it was', () async {
    h.isFrom(nino, 'x.fuzz');
    final [a, b] = [h.own('a.jpg'), h.own('b.jpg')];
    final gone = h.own('c.jpg');
    await cubit.addFiles([a, b, gone, h.own('x.fuzz')]);
    File(gone).deleteSync();
    h.refusals['b.jpg'] = CryptoCoreFailureType.io;
    h.refusals['c.jpg'] = CryptoCoreFailureType.io;
    cubit.lockFor(nino);
    await until(() => !cubit.state.isGoing);
    expect(names(cubit.state.locked), ['a.jpg']);
    FileWasNotLocked why(String name) =>
        listed(name).outcome! as FileWasNotLocked;
    expect(why('b.jpg').failure, LockFailure.failed);
    expect(why('b.jpg').canTryAgain, isTrue);
    expect(why('c.jpg').failure, LockFailure.missing);
    expect(why('c.jpg').canTryAgain, isFalse);
    expect(names(cubit.state.toOpen), ['x.fuzz']);
    // "Try again" lists it as ready once more.
    await cubit.addFiles([b]);
    expect(names(cubit.state.toLock), ['b.jpg']);
    expect(names(cubit.state.notLocked), ['c.jpg']);
    expect(File(a).existsSync(), isTrue);
  });

  group("a phone's picker copies", () {
    setUp(() async {
      await cubit.close();
      await h.dispose();
      start(isPhone: true);
    });

    test(
        'go when opened, when removed and when the page closes; a locked one '
        'that was stopped or could not be opened yet stays ready until then',
        () async {
      for (final name in ['a.fuzz', 'b.fuzz', 'c.fuzz']) {
        h.isFrom(nino, name);
      }
      h.isFrom(mom, 'm.fuzz');
      h.refusals['m.fuzz'] = CryptoCoreFailureType.io;
      h.jobs['b.fuzz'] = HandJob();
      final waiting = h.picked('m.fuzz');
      await cubit.addFiles([waiting]);
      await cubit.openAll();
      expect(listed('m.fuzz').canOpen, isTrue);
      expect(listed('m.fuzz').tryAgain, OpenProblem.failed);
      expect(File(waiting).existsSync(), isTrue);
      await cubit.removeFile(listed('m.fuzz').key);
      expect(File(waiting).existsSync(), isFalse);

      h.started.clear();
      final copies = {
        for (final name in ['a.fuzz', 'b.fuzz', 'c.fuzz', 'd.jpg', 'e.jpg'])
          name: h.picked(name),
      };
      bool isLeft(String name) => File(copies[name]!).existsSync();
      await cubit.addFiles(copies.values.toList());
      await cubit.removeFile(listed('d.jpg').key);
      expect(isLeft('d.jpg'), isFalse);

      final run = cubit.openAll();
      await until(() => h.started.length == 2);
      await Future<void>.delayed(const Duration(milliseconds: 30));
      h.cancelAll();
      await run;
      expect([isLeft('a.fuzz'), isLeft('b.fuzz')], [false, false]);
      expect(listed('c.fuzz').canOpen, isTrue);
      expect(listed('c.fuzz').wasStopped, isTrue);
      expect([isLeft('c.fuzz'), isLeft('e.jpg')], [true, true]);
      await cubit.close();
      expect([isLeft('c.fuzz'), isLeft('e.jpg')], [false, false]);
    });

    test(
        'two crosses tapped at once: both files leave and stay away (review '
        'finding 5)', () async {
      await cubit.addFiles([
        for (final name in ['a.jpg', 'b.jpg', 'c.jpg']) h.picked(name),
      ]);
      final [a, b, _] = cubit.state.files;
      await Future.wait([cubit.removeFile(a.key), cubit.removeFile(b.key)]);
      expect(names(cubit.state.files), ['c.jpg']);
    });

    test('a cross tapped as more files come in counts too', () async {
      await cubit.addFiles([h.picked('a.jpg'), h.picked('b.jpg')]);
      final a = listed('a.jpg');
      final adding = cubit.addFiles([h.picked('c.jpg')]);
      final removing = cubit.removeFile(a.key);
      await Future.wait([adding, removing]);
      expect(names(cubit.state.files), ['b.jpg', 'c.jpg']);
    });

    test(
        'given to Lock are left to the queue when the page closes meanwhile '
        '(review finding 7)', () async {
      final copies = [
        for (final name in ['a.jpg', 'b.jpg', 'c.jpg']) h.picked(name),
      ];
      Iterable<bool> left() => copies.map((copy) => File(copy).existsSync());
      final a = h.jobs['a.jpg'] = HandJob();
      await cubit.addFiles(copies);
      cubit.lockFor(nino);
      await until(() => h.started.length == 1);
      await cubit.close();
      expect(left(), everyElement(isTrue));
      a.complete();
      await until(() => h.sendQueue.state.processedFiles.length == 3);
      expect(
        h.sendQueue.state.processedFiles.map((file) => file.status),
        everyElement(FileProcessingStatus.completed),
      );
      await until(() => h.runs.isEmpty);
      expect(left(), everyElement(isFalse));
    });

    test(
        'lent to Lock, still being read there when both close: gone (recheck, '
        'C)', () async {
      final copies = [h.picked('a.jpg'), h.picked('b.jpg')];
      await cubit.addFiles(copies);
      final lock = h.lockFlow(const LockTarget.password(), ownsFiles: false);
      final starting = lock.start(cubit.pathsToLock);
      expect(lock.state.isReading, isTrue);
      await Future.wait([lock.close(), cubit.close()]);
      await starting;
      expect(
        copies.map((copy) => File(copy).existsSync()),
        everyElement(isFalse),
      );
      expect(h.started, isEmpty);
    });

    test(
        'lent to Lock and not used come back, and go with the page; one added '
        'inside Lock goes with Lock (review finding 4)', () async {
      final first = h.picked('first.jpg');
      await cubit.addFiles([first]);
      final lock = h.lockFlow(const LockTarget.password(), ownsFiles: false);
      await lock.start(cubit.pathsToLock);
      final added = h.picked('added.jpg');
      await lock.addFiles([added]);
      expect(lock.state.files, hasLength(2));
      await lock.close();
      expect(File(added).existsSync(), isFalse);
      expect(File(first).existsSync(), isTrue);
      await cubit.close();
      expect(File(first).existsSync(), isFalse);
    });

    test(
        'locked with a password leave the page for the queue, also the one '
        'added there; stopped, their plain copies go at once', () async {
      final copies = [h.picked('a.jpg'), h.picked('b.jpg')];
      h.jobs['a.jpg'] = HandJob();
      await cubit.addFiles([copies.first]);
      final lock = h.lockFlow(const LockTarget.password(), ownsFiles: false);
      await lock.start(cubit.pathsToLock);
      await lock.addFiles([copies.last]);
      await lock.lock(password: 'violet-harbor-lantern-91');
      expect(lock.state.phase, LockPhase.queued);
      await lock.close();
      await until(() => h.started.length == 1);
      expect(cubit.state.toLock, isEmpty);
      expect(names(cubit.state.going.values.single), ['a.jpg', 'b.jpg']);

      h.cancelAll();
      await until(() => !cubit.state.isGoing);
      expect(names(cubit.state.notLocked), ['a.jpg', 'b.jpg']);
      await until(() => !copies.any((copy) => File(copy).existsSync()));
    });
  });

  test('Pause holds messages and password texts too (review finding 6)',
      () async {
    final messages = ['m1.fuzz', 'm2.fuzz', 'm3.fuzz'];
    for (final name in messages) {
      h.isText(name, CryptoCorePeekKind.message, chatId: ninoId);
    }
    final gate = Completer<void>();
    var asked = 0;
    when(
      () => h.crypto.decryptTextKept(
        chatId: any(named: 'chatId'),
        blob: any(named: 'blob'),
      ),
    ).thenAnswer((_) async {
      final turn = ++asked;
      if (turn == 1) await gate.future;
      return openedText('x', encryptedMessage: 'AwEC', receipt: '$turn');
    });
    await cubit.addFiles([
      for (final name in messages) h.own(name, 'Fuzz/AwEC$name'),
    ]);
    final run = cubit.openAll();
    await until(() => asked == 1);
    h.pauseAll();
    gate.complete();
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(asked, 1, reason: 'the running one ends, no other starts');
    expect(h.fileQueue.state.runs.values.single.isPaused, isTrue);
    h.resumeAll();
    await run;
    expect(asked, 3);

    // Cancel gets a paused run out as well.
    var tried = 0;
    when(
      () => h.crypto.passwordOpenText(
        password: any(named: 'password'),
        blob: any(named: 'blob'),
      ),
    ).thenAnswer((_) async {
      if (++tried == 1) h.pauseAll();
      return const CryptoCoreSuccess('a secret');
    });
    for (final name in ['p1.fuzz', 'p2.fuzz']) {
      h.isText(name, CryptoCorePeekKind.passwordText);
    }
    await cubit.addFiles([
      for (final name in ['p1.fuzz', 'p2.fuzz']) h.own(name, 'Fuzz/BQ$name'),
    ]);
    await cubit.openAll();
    final asking = cubit.openWithPassword('one');
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(tried, 1);
    h.cancelAll();
    await asking;
    expect(tried, 1);
    expect(cubit.state.phase, FilesPhase.list);
    expect(names(cubit.state.needingPassword), ['p2.fuzz']);
  });

  group(
      'the app locks in the middle of a run: it ends there, and the number '
      'said after the unlock is right (recheck, B)', () {
    tearDown(UnfinishedFiles.forget);

    test('the running file ends before the page is gone', () async {
      final all = [for (var i = 1; i <= 20; i++) 'f $i.fuzz'];
      for (final name in all) {
        h.isFrom(name == 'f 20.fuzz' ? mom : nino, name);
      }
      final running = h.jobs['f 5.fuzz'] = HandJob();
      await cubit.addFiles([for (final name in all) h.own(name)]);
      final run = cubit.openAll();
      // Mom's one file had its turn in between.
      await until(() => h.started.contains('f 5.fuzz'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
      // The store is closed, the word goes round, the page stays a moment.
      for (final name in all.skip(5)) {
        h.refusals[name] = CryptoCoreFailureType.storeLocked;
      }
      UnfinishedFiles.appLocked();
      running.complete();
      await run;
      await Future<void>.delayed(const Duration(milliseconds: 30));
      await cubit.close();
      expect(h.started, hasLength(6), reason: 'no file meets the closed store');
      expect(UnfinishedFiles.takeAtUnlock(), 14);
    });

    test('a file faster than the word finds the store closed', () async {
      final all = [for (var i = 1; i <= 6; i++) 'f $i.fuzz'];
      for (final name in all) {
        h.isFrom(name == 'f 6.fuzz' ? mom : nino, name);
        if (name != 'f 1.fuzz') {
          h.refusals[name] = CryptoCoreFailureType.storeLocked;
        }
      }
      await cubit.addFiles([for (final name in all) h.own(name)]);
      await cubit.openAll();
      UnfinishedFiles.appLocked();
      await cubit.close();
      // One of each person was on its way already.
      expect(h.started, ['f 1.fuzz', 'f 6.fuzz', 'f 2.fuzz']);
      expect(UnfinishedFiles.takeAtUnlock(), 5);
    });

    test(
        'a file held back, a message on its way, and one with a password '
        'count as well; a file that does open does not', () async {
      h
        ..isFrom(nino, 'a1.fuzz')
        ..isFrom(nino, 'a2.fuzz')
        ..isText('m.fuzz', CryptoCorePeekKind.message, chatId: momId)
        ..peeks['p.fuzz'] =
            const CryptoCorePeek(kind: CryptoCorePeekKind.passwordFile);
      h.refusals['a1.fuzz'] = CryptoCoreFailureType.io;
      final opening = Completer<void>();
      var asked = false;
      when(
        () => h.crypto.decryptTextKept(
          chatId: any(named: 'chatId'),
          blob: any(named: 'blob'),
        ),
      ).thenAnswer((_) async {
        asked = true;
        await opening.future;
        return const CryptoCoreFailure(CryptoCoreFailureType.storeLocked);
      });
      await cubit.addFiles([
        h.own('a1.fuzz'),
        h.own('a2.fuzz'),
        h.own('m.fuzz', 'Fuzz/AwEC'),
        h.own('p.fuzz'),
        h.own('photo.jpg'),
      ]);
      final run = cubit.openAll();
      await until(() => asked);
      UnfinishedFiles.appLocked();
      opening.complete();
      await run;
      await cubit.close();
      expect(UnfinishedFiles.takeAtUnlock(), 4);
    });

    test(
        'the running file proves damaged after the lock: it counts, and the '
        'next one is not started', () async {
      h
        ..isFrom(nino, 'a.fuzz')
        ..isFrom(nino, 'b.fuzz');
      final running = h.jobs['a.fuzz'] = HandJob();
      await cubit.addFiles([h.own('a.fuzz'), h.own('b.fuzz')]);
      final run = cubit.openAll();
      await until(() => h.started.length == 1);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      UnfinishedFiles.appLocked();
      running.fail(CryptoCoreFailureType.corrupt);
      await run;
      await cubit.close();
      expect(h.started, ['a.fuzz']);
      expect(UnfinishedFiles.takeAtUnlock(), 2);
    });

    test('a message that comes back only after the page is gone counts',
        () async {
      h.isText('m.fuzz', CryptoCorePeekKind.message, chatId: momId);
      final opening = Completer<void>();
      var asked = false;
      when(
        () => h.crypto.decryptTextKept(
          chatId: any(named: 'chatId'),
          blob: any(named: 'blob'),
        ),
      ).thenAnswer((_) async {
        asked = true;
        await opening.future;
        return const CryptoCoreFailure(CryptoCoreFailureType.tooOld);
      });
      await cubit.addFiles([h.own('m.fuzz', 'Fuzz/AwEC')]);
      final run = cubit.openAll();
      await until(() => asked);
      UnfinishedFiles.appLocked();
      await cubit.close();
      opening.complete();
      await run;
      expect(UnfinishedFiles.takeAtUnlock(), 1);
    });

    test('a run that is over, and files nobody asked for, are not counted',
        () async {
      h.isFrom(nino, 'a.fuzz');
      await cubit.addFiles([h.own('a.fuzz')]);
      await cubit.openAll();
      h.isFrom(nino, 'b.fuzz');
      await cubit.addFiles([h.own('b.fuzz')]);
      UnfinishedFiles.appLocked();
      await cubit.close();
      expect(UnfinishedFiles.takeAtUnlock(), 0);
    });
  });

  test(
      '"an older one has to open first" goes when that one is removed '
      '(recheck, D)', () async {
    for (final name in ['a.fuzz', 'b.fuzz', 'c.fuzz']) {
      h.isFrom(nino, name);
    }
    h.refusals['a.fuzz'] = CryptoCoreFailureType.io;
    await cubit.addFiles([
      for (final name in ['a.fuzz', 'b.fuzz', 'c.fuzz']) h.own(name),
    ]);
    await cubit.openAll();
    expect(listed('b.fuzz').heldBackBy, listed('a.fuzz').key);
    // Removing another one changes nothing.
    await cubit.removeFile(listed('c.fuzz').key);
    expect(listed('b.fuzz').isHeldBack, isTrue);
    await cubit.removeFile(listed('a.fuzz').key);
    expect(listed('b.fuzz').isHeldBack, isFalse);
    await cubit.openAll();
    expect(names(cubit.state.opened), ['b.fuzz']);
  });

  test('it also goes when that older one has disappeared (last look, H)',
      () async {
    h
      ..isFrom(nino, 'a.fuzz')
      ..isFrom(nino, 'b.fuzz');
    h.refusals['a.fuzz'] = CryptoCoreFailureType.io;
    final a = h.own('a.fuzz');
    await cubit.addFiles([a, h.own('b.fuzz')]);
    await cubit.openAll();
    expect(listed('b.fuzz').isHeldBack, isTrue);
    File(a).deleteSync();
    await cubit.openAll();
    expect(listed('a.fuzz').file.setback, FileSetback.missing);
    expect(listed('b.fuzz').isHeldBack, isFalse);
    await cubit.openAll();
    expect(names(cubit.state.opened), ['b.fuzz']);
  });

  test(
      'closing at a lock leaves the running file to the queue, never held; the '
      'ones whose turn had not come are not started, only counted', () async {
    addTearDown(UnfinishedFiles.forget);
    h
      ..isFrom(nino, 'a.fuzz')
      ..isFrom(nino, 'b.fuzz')
      ..isFrom(mom, 'c.fuzz');
    final a = h.jobs['a.fuzz'] = HandJob();
    await cubit.addFiles([
      for (final name in ['a.fuzz', 'b.fuzz', 'c.fuzz']) h.own(name),
    ]);
    final run = cubit.openAll();
    await until(() => h.started.length == 1);
    await Future<void>.delayed(const Duration(milliseconds: 30));
    // Mom's first: a paused run makes room for the next one.
    h.runs.reversed.forEach(h.fileQueue.pause);
    UnfinishedFiles.appLocked();
    await cubit.close();
    // It had stepped aside; now it is opened to its end.
    await until(() => h.receiveQueue.state.processedFiles.isNotEmpty);
    await run;
    expect(a.calls, ['cancel']);
    expect(h.openedAgain, ['a.fuzz']);
    final done = h.receiveQueue.state.processedFiles.single;
    expect(done.status, FileProcessingStatus.completed);
    expect(h.fileQueue.state.files, isEmpty, reason: 'nothing left to show');
    expect(h.started, ['a.fuzz']);
    expect(h.addedRows, hasLength(1));
    expect(UnfinishedFiles.takeAtUnlock(), 2);
  });
}
