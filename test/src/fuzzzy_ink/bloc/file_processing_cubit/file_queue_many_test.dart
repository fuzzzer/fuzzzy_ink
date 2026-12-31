import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as path;

import '../../../../helpers/many_files_harness.dart';

/// The app's one queue with several flows in it: each entry has its own id,
/// and a flow holds or stops only what it added itself.
void main() {
  late ManyFilesHarness h;

  setUp(() => h = ManyFilesHarness());
  tearDown(() => h.dispose());

  List<int> send(List<String> paths, {bool isFollowed = false}) =>
      h.sendQueue.addFilesToProcess(
        chatId: ninoId,
        chatName: 'Nino',
        filePaths: paths,
        isFollowed: isFollowed,
      );

  FileProcessingData ended(int id) =>
      h.sendQueue.state.processedFiles.singleWhere((file) => file.id == id);

  test(
      'two entries for one path are two entries: each runs, and one ending '
      'does not take the other off the queue', () async {
    final photo = h.own('photo.jpg');
    final job = h.jobs['photo.jpg'] = HandJob();
    final [first, second] = [
      ...send([photo]),
      ...send([photo]),
    ];
    expect(first, isNot(second));
    await until(() => h.started.length == 1);
    h.jobs.remove('photo.jpg');
    job.complete();
    await until(() => h.sendQueue.state.processedFiles.length == 2);
    expect(h.started, ['photo.jpg', 'photo.jpg']);
    expect(ended(first).status, FileProcessingStatus.completed);
    expect(ended(second).status, FileProcessingStatus.completed);
    expect(
      ended(first).outputFilePath,
      isNot(ended(second).outputFilePath),
    );
  });

  test(
      "Cancel stops this flow's running and waiting files; what another flow "
      'queued before and after goes on', () async {
    final before = h.jobs['before.txt'] = HandJob();
    final [theirs] = send([h.own('before.txt')]);
    final mine = send([h.own('a.txt'), h.own('b.txt')]);
    final [theirsToo] = send([h.own('after.txt')]);
    await until(() => h.started.length == 1);

    expect(h.sendQueue.cancelFiles(mine), mine.toSet());
    expect(before.calls, isEmpty, reason: 'the running file is not mine');
    before.complete();
    await until(() => h.sendQueue.state.processedFiles.length == 2);
    expect(h.started, ['before.txt', 'after.txt']);
    expect(ended(theirs).status, FileProcessingStatus.completed);
    expect(ended(theirsToo).status, FileProcessingStatus.completed);
  });

  test(
      'the running file ends as cancelled and the next one of someone else '
      'starts', () async {
    final a = h.jobs['a.txt'] = HandJob();
    final mine = send([h.own('a.txt'), h.own('b.txt')]);
    send([h.own('theirs.txt')]);
    await until(() => h.sendQueue.state.currentProcessingFile != null);
    await until(() => h.started.length == 1);
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(h.sendQueue.cancelFiles(mine), {mine.last});
    expect(a.calls, ['cancel']);
    await until(() => h.sendQueue.state.processedFiles.length == 2);
    expect(ended(mine.first).status, FileProcessingStatus.canceled);
    expect(h.started, ['a.txt', 'theirs.txt']);
  });

  test(
      'Pause holds the next file of the same flow too, and never someone '
      "else's: theirs goes on in the meantime", () async {
    final a = h.jobs['a.txt'] = HandJob();
    final b = h.jobs['b.txt'] = HandJob();
    final c = h.jobs['c.txt'] = HandJob();
    final mine = send([h.own('a.txt'), h.own('b.txt')]);
    final [theirs] = send([h.own('c.txt')]);
    await until(() => h.started.length == 1);
    await Future<void>.delayed(const Duration(milliseconds: 20));

    h.sendQueue.pauseFiles(mine);
    expect(a.calls, ['pause']);
    await until(() => h.started.length == 2);
    expect(h.started, ['a.txt', 'c.txt']);
    // Its last chunk was faster than the pause.
    a.complete();
    await until(() => h.sendQueue.state.processedFiles.length == 1);
    expect(h.sendQueue.state.currentProcessingFile!.id, theirs);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    c.complete();
    await until(() => h.sendQueue.state.processedFiles.length == 2);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(h.started, ['a.txt', 'c.txt'], reason: 'b.txt is still held');
    expect(h.sendQueue.state.currentProcessingFile, isNull);

    h.sendQueue.resumeFiles(mine);
    await until(() => h.started.length == 3);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(c.calls, isEmpty);
    expect(b.calls, isEmpty);
    b.complete();
    await until(() => h.sendQueue.state.processedFiles.length == 3);
  });

  test(
      'a file paused in the middle keeps its place: it goes on where it was, '
      "once somebody else's running file is done", () async {
    final a = h.jobs['a.txt'] = HandJob();
    final c = h.jobs['c.txt'] = HandJob();
    final mine = send([h.own('a.txt')]);
    send([h.own('c.txt'), h.own('d.txt')]);
    await until(() => h.started.length == 1);
    a.progress(0.4);
    await until(() => h.sendQueue.state.progress == 0.4);
    h.sendQueue.pauseFiles(mine);
    await until(() => h.started.length == 2);
    await Future<void>.delayed(const Duration(milliseconds: 20));

    h.sendQueue.resumeFiles(mine);
    expect(a.calls, ['pause'], reason: 'one file at a time');
    c.complete();
    await until(() => a.calls.length == 2);
    expect(a.calls, ['pause', 'resume']);
    expect(h.sendQueue.state.progress, 0.4);
    expect(h.started, ['a.txt', 'c.txt']);
    a.complete();
    await until(() => h.sendQueue.state.processedFiles.length == 3);
    expect(h.started, ['a.txt', 'c.txt', 'd.txt']);
  });

  test('a paused file can be cancelled while another runs', () async {
    final a = h.jobs['a.txt'] = HandJob();
    final c = h.jobs['c.txt'] = HandJob();
    final [mine] = send([h.own('a.txt')]);
    send([h.own('c.txt')]);
    await until(() => h.started.length == 1);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    h.sendQueue.pauseFiles([mine]);
    await until(() => h.started.length == 2);
    expect(h.sendQueue.cancelFiles([mine]), isEmpty);
    await until(() => h.sendQueue.state.processedFiles.length == 1);
    expect(a.calls, ['pause', 'cancel']);
    expect(ended(mine).status, FileProcessingStatus.canceled);
    expect(
      h.sendQueue.state.currentProcessingFile!.inputFilePath,
      endsWith('c.txt'),
    );
    c.complete();
    await until(() => h.sendQueue.state.processedFiles.length == 2);
  });

  test(
      'a received file cancelled while it is being prepared spends nothing '
      'and keeps nothing', () async {
    final file = h.own('lease.pdf.fuzz');
    final ids = h.receiveQueue.addFilesToProcess(
      chatId: ninoId,
      chatName: 'Nino',
      filePaths: [file],
    );
    expect(h.receiveQueue.cancelFiles(ids), isEmpty, reason: 'it is running');
    await until(() => h.receiveQueue.state.processedFiles.isNotEmpty);
    final done = h.receiveQueue.state.processedFiles.single;
    expect(done.status, FileProcessingStatus.canceled);
    expect(done.failure!.type, FileProcessingFailureType.stoppedBeforeStart);
    verifyNever(
      () => h.crypto.decryptFileForChat(
        chatId: any(named: 'chatId'),
        inputPath: any(named: 'inputPath'),
        outputDirectoryPath: any(named: 'outputDirectoryPath'),
        keptTag: any(named: 'keptTag'),
      ),
    );
    expect(File(file).existsSync(), isTrue, reason: "the person's own file");
    final kept = Directory(path.join(h.store.sealedRootPath, 'chats'))
        .listSync(recursive: true)
        .whereType<File>();
    expect(kept, isEmpty);
  });

  test(
      "a phone's copies of files that left the queue are deleted; one that "
      'another entry still needs stays', () async {
    await h.dispose();
    h = ManyFilesHarness(isPhone: true);
    final running = h.jobs['running.jpg'] = HandJob();
    send([h.picked('running.jpg')]);
    final alone = h.picked('alone.jpg');
    final shared = h.picked('shared.jpg');
    final mine = send([alone, shared]);
    send([shared]);
    h.sendQueue.cancelFiles(mine);
    await until(() => !File(alone).existsSync());
    expect(File(shared).existsSync(), isTrue);
    running.complete();
    await until(() => h.sendQueue.state.processedFiles.length == 2);
    expect(File(shared).existsSync(), isFalse, reason: 'used now');
  });

  test(
      'a followed file says nothing in the app-wide message; once its screen '
      'closed it does', () async {
    final injector = ChatFileInjectorCubit(messageDataRepository: h.messages);
    h.refusals['a.txt'] = CryptoCoreFailureType.internal;
    h.refusals['b.txt'] = CryptoCoreFailureType.internal;
    final hold = h.jobs['hold.txt'] = HandJob();
    send([h.own('a.txt')], isFollowed: true);
    send([h.own('hold.txt')]);
    final left = send([h.own('b.txt')], isFollowed: true);
    await until(() => h.started.length == 2);
    h.sendQueue.unfollowFiles(left);
    hold.complete();
    await until(() => h.sendQueue.state.processedFiles.length == 3);
    await injector.injectProcessedFile(
      processedFiles: h.sendQueue.state.processedFiles,
      filesAreEncrypted: true,
    );
    expect(
      injector.state.failedToAddProcessedFiles!
          .map((file) => path.basename(file.inputFilePath)),
      ['b.txt'],
    );
    await injector.close();
  });

  test(
      'a received file that waited its turn is not made to wait again for '
      'its size to settle; one that grew meanwhile is measured anew', () async {
    final running = h.jobs['a.fuzz'] = HandJob();
    final grew = h.own('c.fuzz', 'half');
    h.receiveQueue.addFilesToProcess(
      chatId: ninoId,
      chatName: 'Nino',
      filePaths: [h.own('a.fuzz'), h.own('b.fuzz'), grew],
    );
    await until(() => h.started.length == 1);
    await Future<void>.delayed(
      FileProcessingCubit.inputStabilityProbeDuration * 2,
    );
    File(grew).writeAsStringSync('all of it');
    final watch = Stopwatch()..start();
    running.complete();
    await until(() => h.started.length == 2);
    expect(
      watch.elapsed,
      lessThan(FileProcessingCubit.inputStabilityProbeDuration),
    );
    await until(() => h.receiveQueue.state.processedFiles.length == 3);
    expect(
      watch.elapsed,
      greaterThan(FileProcessingCubit.inputStabilityProbeDuration),
    );
    expect(
      h.receiveQueue.state.processedFiles.map((file) => file.status),
      everyElement(FileProcessingStatus.completed),
    );
  });

  group('cancelled at the last moment (review finding 8)', () {
    test('a send still being prepared never reaches the core: no key is spent',
        () async {
      final ids = send([h.own('a.txt')]);
      expect(h.sendQueue.state.currentProcessingFile, isNotNull);
      h.sendQueue.cancelFiles(ids);
      await until(() => h.sendQueue.state.processedFiles.isNotEmpty);
      expect(ended(ids.single).status, FileProcessingStatus.canceled);
      expect(
        ended(ids.single).failure!.type,
        FileProcessingFailureType.stoppedBeforeStart,
      );
      verifyNever(
        () => h.crypto.encryptFileForChat(
          chatId: any(named: 'chatId'),
          inputPath: any(named: 'inputPath'),
          outputPath: any(named: 'outputPath'),
        ),
      );
    });

    test(
        'a cancel that comes while the core prepares the file reaches its job '
        'as soon as there is one', () async {
      final job = HandJob();
      final preparing = Completer<void>();
      var asked = false;
      when(
        () => h.crypto.encryptFileForChat(
          chatId: any(named: 'chatId'),
          inputPath: any(named: 'inputPath'),
          outputPath: any(named: 'outputPath'),
        ),
      ).thenAnswer((_) async {
        asked = true;
        await preparing.future;
        return CryptoCoreSuccess(job.handler);
      });
      final ids = send([h.own('a.txt')]);
      await until(() => asked);
      h.sendQueue.cancelFiles(ids);
      preparing.complete();
      await until(() => h.sendQueue.state.processedFiles.isNotEmpty);
      expect(job.calls, ['cancel']);
      expect(ended(ids.single).status, FileProcessingStatus.canceled);
    });
  });

  group('when the app locks (review finding 2)', () {
    tearDown(UnfinishedFiles.forget);

    test('waiting files leave the queues, unspent; the running one ends',
        () async {
      final running = h.jobs['a.txt'] = HandJob();
      send([h.own('a.txt'), h.own('b.txt'), h.own('c.txt')]);
      await until(() => h.started.length == 1);
      await Future<void>.delayed(const Duration(milliseconds: 20));
      expect(h.sendQueue.dropWaitingAtLock(), 2);
      expect(h.receiveQueue.dropWaitingAtLock(), 0);
      expect(running.calls, isEmpty);
      running.complete();
      await until(() => h.sendQueue.state.processedFiles.isNotEmpty);
      expect(h.started, ['a.txt']);
      expect(h.sendQueue.state.toBeProcessedFiles, isEmpty);
    });

    test(
        'a file that finds the store closed is counted, once, and never '
        'handed to the app-wide message', () async {
      h.refusals['a.txt'] = CryptoCoreFailureType.storeLocked;
      final [id] = send([h.own('a.txt')]);
      await until(() => h.sendQueue.state.processedFiles.isNotEmpty);
      expect(ended(id).failure!.type, FileProcessingFailureType.appLocked);
      final injector = ChatFileInjectorCubit(messageDataRepository: h.messages);
      await injector.injectProcessedFile(
        processedFiles: h.sendQueue.state.processedFiles,
        filesAreEncrypted: true,
      );
      expect(injector.state.failedToAddProcessedFiles, isEmpty);
      expect(UnfinishedFiles.takeAtUnlock(), 1);
      expect(UnfinishedFiles.takeAtUnlock(), 0);
      await injector.close();
    });
  });
}
