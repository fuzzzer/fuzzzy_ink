import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:path/path.dart' as path;

import '../../../../helpers/many_files_harness.dart';

const _password = 'violet-harbor-lantern-91';

/// Locking many files in one go, on the real queue and the real file store.
void main() {
  late ManyFilesHarness h;

  setUp(() => h = ManyFilesHarness());
  tearDown(() => h.dispose());

  List<String> names(LockFlowCubit cubit) =>
      [for (final file in cubit.state.files) file.name];

  group('the list', () {
    test('files join it by name, and leave it one by one', () async {
      final cubit = h.lockFlow(LockTarget.person(nino));
      await cubit.addFiles([h.own('b.pdf'), h.own('a.pdf')]);
      await cubit.addFiles([h.own('aa.pdf')]);
      expect(cubit.state.kind, LockKind.file);
      expect(names(cubit), ['a.pdf', 'aa.pdf', 'b.pdf']);
      await cubit.removeFile(cubit.state.files.first.filePath);
      expect(names(cubit), ['aa.pdf', 'b.pdf']);
      expect(File(h.own('a.pdf')).existsSync(), isTrue);
      expect(h.started, isEmpty, reason: 'nothing locks by itself');
      await cubit.close();
    });

    test('a file twice is said, a folder and a file that is gone say why',
        () async {
      final folder = Directory(path.join(h.root.path, 'Trip'))..createSync();
      final cubit = h.lockFlow(LockTarget.person(nino));
      await cubit.addFiles([h.own('a.pdf')]);
      await cubit.addFiles([
        h.own('a.pdf'),
        folder.path,
        path.join(h.root.path, 'gone.pdf'),
      ]);
      expect(names(cubit), ['a.pdf']);
      expect(cubit.state.repeatedCount, 1);
      expect(
        cubit.state.unusable.map((file) => file.setback),
        unorderedEquals([FileSetback.folder, FileSetback.missing]),
      );
      await cubit.close();
    });

    test(
        'something locked already is set apart for Open, not locked; the '
        'person can still lock it once more', () async {
      h.isFrom(nino, 'lease.pdf.fuzz');
      final cubit = h.lockFlow(LockTarget.person(nino));
      final lease = h.own('lease.pdf.fuzz');
      await cubit.addFiles([h.own('a.pdf'), lease]);
      expect(names(cubit), ['a.pdf']);
      expect(cubit.state.alreadyLocked.single.name, 'lease.pdf.fuzz');

      cubit.lockAnyway();
      expect(names(cubit), ['a.pdf', 'lease.pdf.fuzz']);
      expect(cubit.state.alreadyLocked, isEmpty);
      await cubit.close();
    });
  });

  /// What the queue made of the file [name].
  FileOutcome? outcomeOf(String name) => h.entry(name).outcome;

  LockFailure? failureOf(String name) => switch (outcomeOf(name)) {
        FileWasNotLocked(:final failure) => failure,
        _ => null,
      };

  List<LockedItem> lockedItems() => [
        for (final file in h.fileQueue.state.files)
          if (file.outcome case FileWasLocked(:final item)) item,
      ];

  /// Several files are the queue's from the moment Lock is pressed.
  Future<void> lockAll(LockFlowCubit cubit, {String password = ''}) async {
    await cubit.lock(password: password);
    expect(cubit.state.phase, LockPhase.queued);
    expect(h.runs, hasLength(1));
  }

  group('for a person', () {
    test('all are locked in the order of their names, and the rows are caught',
        () async {
      final cubit = h.lockFlow(LockTarget.person(nino));
      final stop = h.keepSentRows();
      await cubit.addFiles([for (var i = 12; i > 0; i--) h.own('scan $i.pdf')]);
      await lockAll(cubit);
      await until(() => h.runs.isEmpty);
      expect(h.started, [for (var i = 1; i <= 12; i++) 'scan $i.pdf']);
      expect(cubit.state.item, isNull);
      expect(lockedItems(), hasLength(12));
      await until(
        () => lockedItems().every((item) => item.historyRowId != null),
        reason: 'every row',
      );
      expect(
        lockedItems().map((item) => item.historyRowId),
        [for (var i = 1; i <= 12; i++) i],
      );
      await stop();
      await cubit.close();
    });

    test(
        'progress says which file of how many; one that fails in the middle '
        'does not stop the rest', () async {
      final a = h.jobs['a.pdf'] = HandJob();
      final b = h.jobs['b.pdf'] = HandJob();
      final c = h.jobs['c.pdf'] = HandJob();
      final cubit = h.lockFlow(LockTarget.person(nino));
      await cubit.addFiles([h.own('a.pdf'), h.own('b.pdf'), h.own('c.pdf')]);
      await lockAll(cubit);
      FileRunStatus status() => h.fileQueue.state.runs.values.single;
      await until(() => h.started.length == 1);
      a.progress(0.5);
      await until(() => status().progress == 0.5);
      expect((status().total, status().left), (3, 3));
      expect(status().overall, closeTo(0.5 / 3, 0.001));
      a.complete();
      await until(() => status().left == 2);
      await until(() => h.entry('b.pdf').isRunning);
      b.fail(CryptoCoreFailureType.io);
      await until(() => status().left == 1);
      c.complete();
      await until(() => h.runs.isEmpty);
      expect(
        [
          for (final name in ['a.pdf', 'b.pdf', 'c.pdf']) failureOf(name),
        ],
        [null, LockFailure.failed, null],
      );
      expect(
        h.queued((file) => file.outcome is FileWasLocked),
        ['a.pdf', 'c.pdf'],
      );
      await cubit.close();
    });

    test('a file moved away after it was chosen says so', () async {
      final cubit = h.lockFlow(LockTarget.person(nino));
      final gone = h.own('b.pdf');
      h.refusals['b.pdf'] = CryptoCoreFailureType.io;
      await cubit.addFiles([h.own('a.pdf'), gone]);
      File(gone).deleteSync();
      await lockAll(cubit);
      await until(() => h.runs.isEmpty);
      expect(failureOf('b.pdf'), LockFailure.missing);
      await cubit.close();
    });

    test(
        "Cancel with files waiting: the running one stops, this flow's "
        "waiting ones never start, another flow's do, and what was locked "
        'stays locked', () async {
      final b = h.jobs['b.pdf'] = HandJob();
      final cubit = h.lockFlow(LockTarget.person(nino));
      await cubit.addFiles([
        for (final name in ['a.pdf', 'b.pdf', 'c.pdf', 'd.pdf']) h.own(name),
      ]);
      await lockAll(cubit);
      await until(() => h.started.length == 2);
      h.sendQueue.addFilesToProcess(
        chatId: momId,
        chatName: 'Mom',
        filePaths: [h.own('theirs.pdf')],
      );
      await Future<void>.delayed(const Duration(milliseconds: 20));
      h.cancelAll();
      await until(() => h.runs.isEmpty);
      expect(b.calls, ['cancel']);
      expect(outcomeOf('a.pdf'), isA<FileWasLocked>());
      // On a computer they can be locked again.
      for (final name in ['b.pdf', 'c.pdf', 'd.pdf']) {
        expect(h.entry(name).wasStopped, isTrue, reason: name);
        expect(h.entry(name).canLock, isTrue, reason: name);
      }
      await until(() => h.started.length == 3);
      expect(h.started, ['a.pdf', 'b.pdf', 'theirs.pdf']);
      await cubit.close();
    });

    test(
        'Cancel before anything was locked goes back with the file still '
        'chosen, on a computer', () async {
      h.jobs['a.pdf'] = HandJob();
      final cubit = h.lockFlow(LockTarget.person(nino));
      await cubit.addFiles([h.own('a.pdf')]);
      await cubit.lock();
      expect(cubit.state.phase, LockPhase.working);
      await until(() => h.started.length == 1);
      cubit.cancel();
      await until(() => cubit.state.phase == LockPhase.what);
      expect(cubit.state.failure, LockFailure.stopped);
      expect(names(cubit), ['a.pdf']);
      expect(h.fileQueue.state.files, isEmpty, reason: 'said here');
      await cubit.close();
    });

    test(
        'a page that closes while paused leaves the file paused, and it never '
        "holds somebody else's", () async {
      final a = h.jobs['a.pdf'] = HandJob();
      final cubit = h.lockFlow(LockTarget.person(nino));
      await cubit.addFiles([h.own('a.pdf')]);
      await cubit.lock();
      await until(() => h.started.length == 1);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      cubit.pause();
      await until(() => cubit.state.isPaused);
      await cubit.close();
      expect(a.calls, ['pause']);
      expect(h.fileQueue.state.runs.values.single.isPaused, isTrue);

      final moms = h.fileQueue.lock(
        mom,
        [ListedFile(await h.recognition.recogniseIncoming(h.own('m.pdf')))],
      );
      await moms.ended;
      expect(outcomeOf('m.pdf'), isA<FileWasLocked>());
      h.resumeAll();
      a.complete();
      await until(() => h.runs.isEmpty);
      expect(outcomeOf('a.pdf'), isA<FileWasLocked>());
    });

    test('one file for a person who has a run already joins it', () async {
      final a = h.jobs['a.pdf'] = HandJob();
      final first = h.lockFlow(LockTarget.person(nino));
      await first.addFiles([h.own('a.pdf'), h.own('b.pdf')]);
      await lockAll(first);
      await first.close();
      final second = h.lockFlow(LockTarget.person(nino));
      await second.addFiles([h.own('0.pdf')]);
      await lockAll(second);
      await second.close();
      await until(() => h.started.length == 1);
      a.complete();
      await until(() => h.runs.isEmpty);
      expect(h.started, ['a.pdf', 'b.pdf', '0.pdf']);
    });
  });

  group('with a password', () {
    test(
        'one password locks them all; a failure in the middle does not stop '
        'the rest', () async {
      h.refusals['b.pdf'] = CryptoCoreFailureType.io;
      final cubit = h.lockFlow(const LockTarget.password());
      await cubit.addFiles([h.own('a.pdf'), h.own('b.pdf'), h.own('c.pdf')]);
      await cubit.lock(password: 'weak');
      expect(cubit.state.failure, LockFailure.passwordNotGood);
      await lockAll(cubit, password: _password);
      await until(() => h.runs.isEmpty);
      expect(h.started, ['a.pdf', 'b.pdf', 'c.pdf']);
      expect(
        lockedItems().map((i) => path.basename(i.lockedFilePath!)),
        ['a.pdf.fuzz', 'c.pdf.fuzz'],
      );
      expect(failureOf('b.pdf'), LockFailure.failed);
      expect(lockedItems().map((item) => item.historyRowId), [null, null]);
      await cubit.close();
    });

    test('Pause holds the running file; Cancel stops it and the rest',
        () async {
      final b = h.jobs['b.pdf'] = HandJob();
      final cubit = h.lockFlow(const LockTarget.password());
      await cubit.addFiles([h.own('a.pdf'), h.own('b.pdf'), h.own('c.pdf')]);
      await lockAll(cubit, password: _password);
      await until(() => h.started.length == 2);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      h
        ..pauseAll()
        ..resumeAll()
        ..cancelAll();
      await until(() => h.runs.isEmpty);
      expect(b.calls, ['pause', 'resume', 'cancel']);
      expect(h.started, ['a.pdf', 'b.pdf']);
      expect(h.entry('c.pdf').wasStopped, isTrue);
      await cubit.close();
    });
  });

  group("a phone's picker copies", () {
    setUp(() async {
      await h.dispose();
      h = ManyFilesHarness(isPhone: true);
    });

    Map<String, bool> left(List<String> paths) => {
          for (final filePath in paths)
            path.basename(filePath): File(filePath).existsSync(),
        };

    for (final target in [
      LockTarget.person(nino),
      const LockTarget.password(),
    ]) {
      final who = target.isPassword ? 'a password' : 'a person';
      test('go after success, failure and Cancel ($who)', () async {
        h.refusals['b.jpg'] = CryptoCoreFailureType.io;
        h.jobs['c.jpg'] = HandJob();
        final cubit = h.lockFlow(target);
        final copies = [
          for (final name in ['a.jpg', 'b.jpg', 'c.jpg', 'd.jpg'])
            h.picked(name),
        ];
        await cubit.addFiles(copies);
        await lockAll(cubit, password: _password);
        await until(() => h.started.length == 3);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        h.cancelAll();
        await until(() => h.runs.isEmpty);
        await until(() => !left(copies).containsValue(true), reason: 'gone');
        // Their plain copies went at once, so they have to be picked again.
        expect(failureOf('c.jpg'), LockFailure.stopped);
        expect(failureOf('d.jpg'), LockFailure.stopped);
        await cubit.close();
      });
    }

    test(
        'go when a file leaves the list, is changed for another, and when '
        'the flow closes', () async {
      final cubit = h.lockFlow(LockTarget.person(nino));
      final [
        a,
        b,
        c
      ] = [h.picked('a.jpg'), h.picked('b.jpg'), h.picked('c.jpg')];
      await cubit.addFiles([a, b]);
      await cubit.removeFile(a);
      expect(left([a, b]), {'a.jpg': false, 'b.jpg': true});
      await cubit.chooseFiles([c]);
      expect(left([b, c]), {'b.jpg': false, 'c.jpg': true});
      await cubit.close();
      expect(left([c]), {'c.jpg': false});
    });

    test('that are locked already go on to Open untouched', () async {
      h.isFrom(nino, 'x.fuzz');
      final cubit = h.lockFlow(LockTarget.person(nino));
      final copy = h.picked('x.fuzz');
      await cubit.addFiles([copy]);
      expect(cubit.handOverAlreadyLocked(), [copy]);
      await cubit.close();
      expect(File(copy).existsSync(), isTrue);
    });

    test(
        'given by another screen stay its own when this flow did not use '
        'them', () async {
      final cubit = h.lockFlow(const LockTarget.password(), ownsFiles: false);
      final copy = h.picked('a.jpg');
      await cubit.start([copy]);
      expect(names(cubit), ['a.jpg']);
      await cubit.close();
      expect(File(copy).existsSync(), isTrue);
    });
  });

  test(
      'left while it reads the files another screen gave: nothing is locked, '
      'and they stay with that screen (last look, G)', () async {
    final cubit = h.lockFlow(const LockTarget.password(), ownsFiles: false);
    final files = [for (var i = 1; i <= 6; i++) h.own('p $i.jpg')];
    final starting = cubit.start(files);
    expect(cubit.state.isReading, isTrue);
    await cubit.lock(password: _password);
    await cubit.close();
    await starting;
    expect(h.started, isEmpty);
    expect(h.fileQueue.state.files, isEmpty);
  });
}
