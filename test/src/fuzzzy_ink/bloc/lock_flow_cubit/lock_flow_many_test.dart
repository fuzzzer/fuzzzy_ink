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

  group('for a person', () {
    test('all are locked in the order of their names, and the rows are caught',
        () async {
      final cubit = h.lockFlow(LockTarget.person(nino));
      final stop = h.keepSentRows();
      await cubit.addFiles([for (var i = 12; i > 0; i--) h.own('scan $i.pdf')]);
      await cubit.lock();
      await until(() => cubit.state.phase == LockPhase.locked);
      expect(h.started, [for (var i = 1; i <= 12; i++) 'scan $i.pdf']);
      expect(cubit.state.item, isNull);
      expect(cubit.state.lockedItems, hasLength(12));
      expect(cubit.state.lockedPaths, hasLength(12));
      await until(
        () => cubit.state.lockedItems.every((i) => i.historyRowId != null),
        reason: 'every row',
      );
      expect(cubit.state.historyRowId, 12);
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
      await cubit.lock();
      expect(cubit.state.phase, LockPhase.working);
      await until(() => h.started.length == 1);
      a.progress(0.5);
      await until(() => cubit.state.progress == 0.5);
      expect(cubit.state.position, 1);
      a.complete();
      await until(() => cubit.state.position == 2);
      expect(cubit.state.currentFile!.name, 'b.pdf');
      b.fail(CryptoCoreFailureType.io);
      await until(() => cubit.state.position == 3);
      c.complete();
      await until(() => cubit.state.phase == LockPhase.locked);
      expect(
        [
          for (final result in cubit.state.results)
            (result.file.name, result.failure),
        ],
        [('a.pdf', null), ('b.pdf', LockFailure.failed), ('c.pdf', null)],
      );
      await cubit.close();
    });

    test('a file moved away after it was chosen says so', () async {
      final cubit = h.lockFlow(LockTarget.person(nino));
      final gone = h.own('b.pdf');
      h.refusals['b.pdf'] = CryptoCoreFailureType.io;
      await cubit.addFiles([h.own('a.pdf'), gone]);
      File(gone).deleteSync();
      await cubit.lock();
      await until(() => cubit.state.phase == LockPhase.locked);
      expect(cubit.state.results.last.failure, LockFailure.missing);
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
      await cubit.lock();
      h.sendQueue.addFilesToProcess(
        chatId: momId,
        chatName: 'Mom',
        filePaths: [h.own('theirs.pdf')],
      );
      await until(() => cubit.state.position == 2);
      await until(() => h.started.length == 2);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      cubit.cancel();
      await until(() => cubit.state.phase == LockPhase.locked);
      expect(b.calls, ['cancel']);
      expect(
        cubit.state.results.map((result) => result.failure),
        [null, LockFailure.stopped, LockFailure.stopped, LockFailure.stopped],
      );
      await until(() => h.started.length == 3);
      expect(h.started, ['a.pdf', 'b.pdf', 'theirs.pdf']);
      await cubit.close();
    });

    test(
        'Cancel before anything was locked goes back with the files still '
        'chosen, on a computer', () async {
      h.jobs['a.pdf'] = HandJob();
      final cubit = h.lockFlow(LockTarget.person(nino));
      await cubit.addFiles([h.own('a.pdf'), h.own('b.pdf')]);
      await cubit.lock();
      await until(() => h.started.length == 1);
      cubit.cancel();
      await until(() => cubit.state.phase == LockPhase.what);
      expect(cubit.state.failure, LockFailure.stopped);
      expect(names(cubit), ['a.pdf', 'b.pdf']);
      await cubit.close();
    });

    test('a flow that closes while paused never leaves the queue standing',
        () async {
      final a = h.jobs['a.pdf'] = HandJob();
      final cubit = h.lockFlow(LockTarget.person(nino));
      await cubit.addFiles([h.own('a.pdf'), h.own('b.pdf')]);
      await cubit.lock();
      await until(() => h.started.length == 1);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      cubit.pause();
      expect(cubit.state.isPaused, isTrue);
      await cubit.close();
      expect(a.calls, ['pause', 'resume']);
      a.complete();
      await until(() => h.sendQueue.state.processedFiles.length == 2);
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
      await cubit.lock(password: _password);
      await until(() => cubit.state.phase == LockPhase.locked);
      expect(h.started, ['a.pdf', 'b.pdf', 'c.pdf']);
      expect(
        cubit.state.lockedItems.map((i) => path.basename(i.lockedFilePath!)),
        ['a.pdf.fuzz', 'c.pdf.fuzz'],
      );
      expect(cubit.state.results[1].failure, LockFailure.failed);
      expect(cubit.state.historyRowId, isNull);
      await cubit.close();
    });

    test('Pause holds the running file; Cancel stops it and the rest',
        () async {
      final b = h.jobs['b.pdf'] = HandJob();
      final cubit = h.lockFlow(const LockTarget.password());
      await cubit.addFiles([h.own('a.pdf'), h.own('b.pdf'), h.own('c.pdf')]);
      await cubit.lock(password: _password);
      await until(() => h.started.length == 2);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      cubit
        ..pause()
        ..resume()
        ..cancel();
      await until(() => cubit.state.phase == LockPhase.locked);
      expect(b.calls, ['pause', 'resume', 'cancel']);
      expect(h.started, ['a.pdf', 'b.pdf']);
      expect(cubit.state.results.last.failure, LockFailure.stopped);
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
        await cubit.lock(password: _password);
        await until(() => h.started.length == 3);
        await Future<void>.delayed(const Duration(milliseconds: 20));
        cubit.cancel();
        await until(() => cubit.state.phase == LockPhase.locked);
        await until(() => !left(copies).containsValue(true), reason: 'gone');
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

  group('left (last look, G)', () {
    test('while it reads: nothing is locked, also not when asked again',
        () async {
      final cubit = h.lockFlow(LockTarget.person(nino), ownsFiles: false);
      final files = [for (var i = 1; i <= 6; i++) h.own('p $i.jpg')];
      final starting = cubit.start(files);
      expect(cubit.state.isReading, isTrue);
      expect(cubit.leave(), isTrue);
      await starting;
      await cubit.lock();
      expect(h.started, isEmpty);
      expect(h.sendQueue.state.toBeProcessedFiles, isEmpty);
      expect(cubit.state.isReading, isTrue, reason: 'no other screen flashes');
      await cubit.close();
    });

    test('in the moment locking began: it is stopped, and says how it ended',
        () async {
      final cubit = h.lockFlow(LockTarget.person(nino), ownsFiles: false);
      h.jobs['p 1.jpg'] = HandJob();
      await cubit.start([for (var i = 1; i <= 6; i++) h.own('p $i.jpg')]);
      expect(cubit.leave(), isFalse);
      await until(() => !cubit.state.phase.isWorking);
      expect(cubit.state.lockedPaths, isEmpty);
      expect(h.started.length, lessThan(2));
      await cubit.close();
    });
  });
}
