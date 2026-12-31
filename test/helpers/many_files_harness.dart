import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as path;

import 'kept_results.dart';

class MockCryptoCore extends Mock implements CryptoCoreService {}

class MockPeople extends Mock implements ChatGeneralDataListRepository {}

class MockMessages extends Mock implements MessageDataRepository {}

const ninoId = '6f1e9b2c-3d4a-4f5b-8c6d-7e8f9a0b1c2d';
const momId = '0a1b2c3d-4e5f-4a6b-8c7d-9e0f1a2b3c4d';
const lukaId = '22222222-2222-4333-8444-555555555555';
const strangerId = '11111111-2222-4333-8444-555555555555';

final nino = ChatGeneralData(
  chatId: ninoId,
  chatName: 'Nino',
  setupStatus: ChatSetupStatus.connected,
  didAcceptInvitation: false,
);
final mom = ChatGeneralData(
  chatId: momId,
  chatName: 'Mom',
  setupStatus: ChatSetupStatus.connected,
  didAcceptInvitation: false,
);

/// Invited, has not accepted yet.
final luka = ChatGeneralData(
  chatId: lukaId,
  chatName: 'Luka',
  setupStatus: ChatSetupStatus.invited,
  didAcceptInvitation: false,
);

/// A core job the test runs by hand.
class HandJob {
  HandJob() {
    handler = FileProcessingHandler(
      progressStream: _events.stream,
      pause: () => calls.add('pause'),
      resume: () => calls.add('resume'),
      cancel: () {
        calls.add('cancel');
        if (!_events.isClosed) {
          _events.add(FileProcessingProgress(progress: 0.5, isCancelled: true));
        }
      },
    );
  }

  final _events = StreamController<FileProcessingProgress>();
  final calls = <String>[];
  late final FileProcessingHandler handler;

  void progress(double value) =>
      _events.add(FileProcessingProgress(progress: value));

  void complete() => _events.add(FileProcessingProgress.completed());

  void fail(CryptoCoreFailureType type) => _events.add(
        FileProcessingProgress.completedWithFailure(
          message: type.name,
          currentProgress: 0.5,
        ),
      );
}

/// The real queues, file store and recognition over a core that answers what
/// a test tells it: files live in a temporary folder that stands for the
/// person's own ([own]) or for a phone's picker cache ([picked]).
class ManyFilesHarness {
  ManyFilesHarness({bool isPhone = false, this.heldAtOnce = 2}) {
    root = Directory(
      Directory.systemTemp
          .createTempSync('many_files_')
          .resolveSymbolicLinksSync(),
    );
    store = UserFileStore(
      supportDirectoryPath: path.join(root.path, 'support'),
      temporaryDirectoryPath: path.join(root.path, 'cache'),
      documentsDirectoryPath: path.join(root.path, 'documents'),
      platform: isPhone ? TargetPlatform.android : null,
      clearPickerCache: () async {},
    );
    stubKeptCore(crypto);
    when(people.getAllChats).thenAnswer((_) async => [nino, mom, luka]);
    when(() => people.getChatById(any())).thenAnswer(
      (call) async => {
        ninoId: nino,
        momId: mom,
        lukaId: luka,
      }[call.positionalArguments.single],
    );
    when(() => people.isPairedAcceptance(any(), any()))
        .thenAnswer((_) async => false);
    when(() => messages.newMessageUpdates).thenAnswer((_) => rows.stream);
    when(() => messages.chatIdOfOpenedMessage(any()))
        .thenAnswer((_) async => null);
    when(() => messages.getReceivedFilePathsForChat(any()))
        .thenAnswer((_) async => const []);
    when(
      () => messages.newestReceived(any(), limit: any(named: 'limit')),
    ).thenAnswer((_) async => const []);
    when(
      () => messages.addMessage(
        any(),
        notifyListeners: any(named: 'notifyListeners'),
        seal: any(named: 'seal'),
      ),
    ).thenAnswer((call) async {
      final id = ++_lastRowId;
      final row = call.positionalArguments.single as MessageData;
      addedRows.add(row.copyWith(id: id));
      rows.add(NewMessageAdded(message: row.copyWith(id: id)));
      return id;
    });
    when(
      () => crypto.peekFile(
        inputPath: any(named: 'inputPath'),
        chatIds: any(named: 'chatIds'),
      ),
    ).thenAnswer((call) async {
      final name = path.basename(call.namedArguments[#inputPath] as String);
      final failure = peekFailures[name];
      if (failure != null) return CryptoCoreFailure(failure);
      return CryptoCoreSuccess(
        peeks[name] ?? const CryptoCorePeek(kind: CryptoCorePeekKind.notFuzzzy),
      );
    });
    when(
      () => crypto.encryptFileForChat(
        chatId: any(named: 'chatId'),
        inputPath: any(named: 'inputPath'),
        outputPath: any(named: 'outputPath'),
      ),
    ).thenAnswer(
      (call) => _start(
        call.namedArguments[#inputPath] as String,
        output: call.namedArguments[#outputPath] as String,
      ),
    );
    when(
      () => crypto.encryptFileWithPassword(
        password: any(named: 'password'),
        inputPath: any(named: 'inputPath'),
        outputPath: any(named: 'outputPath'),
      ),
    ).thenAnswer(
      (call) => _start(
        call.namedArguments[#inputPath] as String,
        output: call.namedArguments[#outputPath] as String,
      ),
    );
    when(
      () => crypto.openKeptFileForChat(
        chatId: any(named: 'chatId'),
        inputPath: any(named: 'inputPath'),
        keptKey: any(named: 'keptKey'),
        outputPath: any(named: 'outputPath'),
      ),
    ).thenAnswer((call) async {
      final name = path.basename(call.namedArguments[#inputPath] as String);
      openedAgain.add(name);
      final plain = call.namedArguments[#outputPath] as String;
      File(plain).writeAsStringSync('plain');
      plainProofs.add(plain);
      return CryptoCoreSuccess(
        reopened[name]?.handler ??
            FileProcessingHandler(
              progressStream: Stream.value(FileProcessingProgress.completed()),
              pause: () {},
              resume: () {},
              cancel: () {},
            ),
      );
    });
    when(
      () => crypto.decryptFileForChat(
        chatId: any(named: 'chatId'),
        inputPath: any(named: 'inputPath'),
        outputDirectoryPath: any(named: 'outputDirectoryPath'),
        keptTag: any(named: 'keptTag'),
      ),
    ).thenAnswer((call) async {
      final name = path.basename(call.namedArguments[#inputPath] as String);
      final res = await _start(name);
      if (res is CryptoCoreFailure<FileProcessingHandler>) {
        return CryptoCoreFailure(res.type);
      }
      final inner = UserFileNames.withoutFuzz(name);
      final plain = path.join(
        call.namedArguments[#outputDirectoryPath] as String,
        inner,
      );
      File(plain).writeAsStringSync('plain');
      plainProofs.add(plain);
      return CryptoCoreSuccess(
        CryptoCoreReceivedFile(
          outputPath: plain,
          keptKey: Uint8List.fromList([1, 2, 3]),
          receipt: 'receipt-$name',
          originalName: inner,
          handler: (res as CryptoCoreSuccess<FileProcessingHandler>).data,
        ),
      );
    });
  }

  /// Kept containers that were opened again (a paused one that went on), by
  /// name; run by hand when [reopened] has a job.
  final openedAgain = <String>[];
  final reopened = <String, HandJob>{};

  late final Directory root;
  late final UserFileStore store;
  final crypto = MockCryptoCore();
  final people = MockPeople();
  final messages = MockMessages();
  final rows = StreamController<NewMessageAdded>.broadcast();
  final addedRows = <MessageData>[];
  int _lastRowId = 0;

  /// What the core says about a file, by its name; ordinary by default.
  final peeks = <String, CryptoCorePeek>{};
  final peekFailures = <String, CryptoCoreFailureType>{};

  /// The files the core was asked to run, in order, and how: a job by hand,
  /// a refusal, or done at once (the default).
  final started = <String>[];
  final jobs = <String, HandJob>{};
  final refusals = <String, CryptoCoreFailureType>{};
  final plainProofs = <String>[];

  Future<CryptoCoreResponse<FileProcessingHandler>> _start(
    String inputPath, {
    String? output,
  }) async {
    final name = path.basename(inputPath);
    started.add(name);
    final refusal = refusals[name];
    if (refusal != null) return CryptoCoreFailure(refusal);
    if (output != null) File(output).writeAsStringSync('locked $name');
    final job = jobs[name];
    if (job != null) return CryptoCoreSuccess(job.handler);
    return CryptoCoreSuccess(
      FileProcessingHandler(
        progressStream: Stream.value(FileProcessingProgress.completed()),
        pause: () {},
        resume: () {},
        cancel: () {},
      ),
    );
  }

  late final pendingWork = PendingWorkRepository(
    cryptoCoreService: crypto,
    messageDataRepository: messages,
    chatRepository: people,
    userFileStore: store,
  );
  late final recognition = RecognitionRepository(
    cryptoCoreService: crypto,
    chatRepository: people,
    messageDataRepository: messages,
    userFileStore: store,
  );
  late final sendQueue = FileProcessingCubit<FileEncryptionOption>(
    cryptoCoreService: crypto,
    userFileStore: store,
    processingOption: const FileEncryptionOption(),
  );
  late final receiveQueue = FileProcessingCubit<FileDecryptionOption>(
    cryptoCoreService: crypto,
    userFileStore: store,
    processingOption: const FileDecryptionOption(),
    pendingWork: pendingWork,
  );

  /// The app's owner of runs: the pages below only show it.
  late final fileQueue = FileQueueCubit(
    cryptoCoreService: crypto,
    userFileStore: store,
    messageDataRepository: messages,
    recognition: recognition,
    pendingWork: pendingWork,
    sendQueue: sendQueue,
    receiveQueue: receiveQueue,
    heldAtOnce: heldAtOnce,
  );

  /// [FileQueueCubit.heldAtOnce], the same on every machine.
  final int heldAtOnce;

  LockFlowCubit lockFlow(LockTarget target, {bool ownsFiles = true}) =>
      LockFlowCubit(
        target: target,
        cryptoCoreService: crypto,
        userFileStore: store,
        passwordStrengthService: PasswordStrengthService(),
        queue: fileQueue,
        pendingWork: pendingWork,
        recognition: recognition,
        ownsFiles: ownsFiles,
      );

  FilesFlowCubit filesFlow({ChatGeneralData? person}) => FilesFlowCubit(
        recognition: recognition,
        queue: fileQueue,
        person: person,
      );

  /// The runs that go on, one for each kind and person.
  List<FileRun> get runs => fileQueue.state.runs.keys.toList();

  /// The names of the queue's files that pass [test].
  List<String> queued([bool Function(ListedFile file)? test]) => [
        for (final file in fileQueue.state.files)
          if (test == null || test(file)) file.file.name,
      ];

  /// Pause, Go on or Cancel under every heading.
  void pauseAll() => runs.forEach(fileQueue.pause);
  void resumeAll() => runs.forEach(fileQueue.resume);
  void cancelAll() => runs.forEach(fileQueue.cancel);

  ListedFile entry(String name) =>
      fileQueue.state.files.singleWhere((file) => file.file.name == name);

  String _file(String folder, String name, String content) {
    final file = File(path.join(root.path, folder, name))
      ..createSync(recursive: true)
      ..writeAsStringSync(content);
    return file.path;
  }

  /// What the app itself does with every file sent (`GlobalBlocListeners`):
  /// its history row is written and the queue's list cleared.
  Future<void> Function() keepSentRows() {
    final injector = ChatFileInjectorCubit(messageDataRepository: messages);
    var known = 0;
    final listener = sendQueue.stream.listen((queue) {
      final done = queue.processedFiles;
      final isNew = done.length != known;
      known = done.length;
      if (done.isEmpty || !isNew) return;
      injector.injectProcessedFile(
        processedFiles: done,
        filesAreEncrypted: true,
      );
      sendQueue.markProcessedFilesAsReadAndClear(readProcessedFiles: done);
    });
    return () async {
      await listener.cancel();
      await injector.close();
    };
  }

  /// A file of the person's own, as a computer drops it.
  String own(String name, [String content = 'content']) =>
      _file('own', name, content);

  /// A copy the phone's picker made.
  String picked(String name, [String content = 'content']) =>
      _file('cache/file_picker', name, content);

  /// The file [name] is a locked file from [chat].
  void isFrom(ChatGeneralData chat, String name) => peeks[name] =
      CryptoCorePeek(kind: CryptoCorePeekKind.chatFile, chatId: chat.chatId);

  /// The file [name] holds locked text of [kind].
  void isText(String name, CryptoCorePeekKind kind, {String? chatId}) =>
      peeks[name] =
          CryptoCorePeek(kind: kind, chatId: chatId, isTextFile: true);

  Future<void> dispose() async {
    await fileQueue.close();
    await sendQueue.close();
    await receiveQueue.close();
    await rows.close();
    if (root.existsSync()) root.deleteSync(recursive: true);
  }
}

/// Until [condition] holds; the queues work on real files, so there is no
/// clock to turn.
Future<void> until(bool Function() condition, {String? reason}) async {
  final watch = Stopwatch()..start();
  while (!condition()) {
    if (watch.elapsed > const Duration(seconds: 10)) {
      throw StateError('Never happened: ${reason ?? condition}');
    }
    await Future<void>.delayed(const Duration(milliseconds: 5));
  }
}
