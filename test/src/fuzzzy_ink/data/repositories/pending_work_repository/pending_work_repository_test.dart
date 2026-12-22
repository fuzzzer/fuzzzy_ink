import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:path/path.dart' as path;

import '../../../../../helpers/crypto_core_test_init.dart';

// ---------------------------------------------------------------------------
// Nothing the core spent a key for is lost before this phone has saved it
// (PROTOCOL.md §10.3a, APP_LOGIC.md §8.5). The real crypto core, two stores;
// the database is an in-memory stand-in that can be made to fail. A "kill"
// closes the store, forgets every flow in flight and opens the store again,
// so only what is on disk is left: the core's state files and the rows the
// database took.
// ---------------------------------------------------------------------------

const _chatId = '6f1e9b2c-3d4a-4f5b-8c6d-7e8f9a0b1c2d';
const _otherId = '0a1b2c3d-4e5f-4a6b-8c7d-9e0f1a2b3c4d';
const _password = 'test password';

T _dataOf<T>(CryptoCoreResponse<T> res) => (res as CryptoCoreSuccess<T>).data;

/// The message table, in memory. [failing] makes every write throw, as a
/// full disk or a broken database does; [gate] holds a write until released.
class _Rows extends Fake implements MessageDataLocalDataSource {
  final rows = <StoredMessageData>[];
  bool failing = false;
  Completer<void>? gate;
  int _nextId = 1;

  @override
  Future<int> addMessage(StoredMessageData messageData) async {
    await gate?.future;
    if (failing) throw StateError('database is full');
    messageData.id = _nextId++;
    rows.add(messageData);
    return messageData.id;
  }

  @override
  Future<int> updateMessage(StoredMessageData messageData) async {
    if (failing) throw StateError('database is full');
    return messageData.id;
  }

  @override
  Future<List<StoredMessageData>> getMessagesForChat(String chatId) async =>
      rows.where((row) => row.chatId == chatId).toList();

  @override
  Future<StoredMessageData?> findTextRow({
    required String chatId,
    required bool isSent,
    required String encryptedMessage,
  }) async =>
      rows
          .where(
            (row) =>
                row.chatId == chatId &&
                row.isSent == isSent &&
                row.messageType == MessageType.text.name &&
                row.encryptedMessage == encryptedMessage,
          )
          .firstOrNull;

  @override
  Future<StoredMessageData?> findReceivedFileRow({
    required String chatId,
    required String keptFileKey,
  }) async =>
      rows
          .where(
            (row) =>
                row.chatId == chatId &&
                !row.isSent &&
                row.messageType == MessageType.file.name &&
                row.sealedPlaintext == keptFileKey,
          )
          .firstOrNull;
}

/// The chat table and the remembered replies, in memory.
class _Chats extends Fake implements ChatGeneralDataListRepository {
  final chats = <String, ChatGeneralData>{};
  final acceptances = <String, String>{};
  bool failing = false;

  @override
  Future<List<ChatGeneralData>> getAllChats() async => chats.values.toList();

  @override
  Future<ChatGeneralData?> getChatById(String chatId) async {
    if (failing) throw StateError('database is unreadable');
    return chats[chatId];
  }

  @override
  Future<void> addChat(ChatGeneralData chat) async {
    if (failing) throw StateError('database is full');
    chats[chat.chatId] = chat;
  }

  @override
  Future<void> updateChat(ChatGeneralData chat) async {
    if (failing) throw StateError('database is full');
    chats[chat.chatId] = chat;
  }

  @override
  Future<void> rememberPairedAcceptance(
    String chatId,
    String acceptance,
  ) async {
    if (failing) throw StateError('preferences are unwritable');
    acceptances[chatId] = acceptance.replaceAll(RegExp(r'\s'), '');
  }

  @override
  Future<bool> isPairedAcceptance(String chatId, String acceptance) async =>
      acceptances[chatId] == acceptance.replaceAll(RegExp(r'\s'), '');
}

/// The real core, whose sync of a kept container can be made to fail (a
/// full or failing disk), and which notes every path it was asked to sync
/// and whether the receipt was acknowledged by then.
class _Core extends CryptoCoreService {
  _Core({required super.storeDirectoryPath});

  bool syncFails = false;
  final synced = <String>[];
  final acknowledged = <String>[];

  /// What was acknowledged at the moment of each sync.
  final acknowledgedAtSync = <List<String>>[];

  @override
  Future<CryptoCoreResponse<void>> syncKeptFile(String path) async {
    acknowledgedAtSync.add([...acknowledged]);
    if (syncFails) return const CryptoCoreFailure(CryptoCoreFailureType.io);
    synced.add(path);
    return super.syncKeptFile(path);
  }

  @override
  Future<CryptoCoreResponse<void>> acknowledge({
    required String chatId,
    required String receipt,
  }) {
    acknowledged.add(receipt);
    return super.acknowledge(chatId: chatId, receipt: receipt);
  }
}

/// One phone: its core store, its two tables and its sealed files folder.
class _Phone {
  _Phone._(this.dir, this.service, this._setup) {
    files = UserFileStore(
      supportDirectoryPath: path.join(dir.path, 'support'),
      temporaryDirectoryPath: path.join(dir.path, 'tmp'),
      documentsDirectoryPath: dir.path,
    );
    messages = MessageDataRepository(
      localDataSource: rows,
      cryptoCoreService: service,
    );
    kept = _newKept();
  }

  final Directory dir;
  final _Core service;
  final CryptoCoreMasterKeySetup _setup;
  final rows = _Rows();
  final chats = _Chats();
  late final UserFileStore files;
  late final MessageDataRepository messages;
  late PendingWorkRepository kept;

  static Future<_Phone> start(String name) async {
    final dir = Directory.systemTemp.createTempSync('pending_work_$name');
    final service = _Core(storeDirectoryPath: dir.path);
    final setup = _dataOf(await service.createMasterKey(_password));
    return _Phone._(dir, service, setup);
  }

  PendingWorkRepository _newKept() => PendingWorkRepository(
        cryptoCoreService: service,
        messageDataRepository: messages,
        chatRepository: chats,
        userFileStore: files,
      );

  /// The app is killed and started again: the store is closed and opened
  /// with the password, and nothing a flow held in memory is left.
  Future<void> killAndUnlock() async {
    await service.close();
    _dataOf(
      await service.openStore(
        passwordWrap: _setup.passwordWrap,
        storeWrap: _setup.storeWrap,
        password: _password,
      ),
    );
    kept = _newKept();
  }

  Future<int> pendingCount(String chatId) async =>
      _dataOf(await service.pendingItems(chatId)).length;

  Future<List<String>> texts(String chatId) async => [
        for (final message in await messages.getMessagesForChat(chatId))
          if (message.type == MessageType.text)
            (message.isSent ? 'sent: ' : 'received: ') +
                (message.isUnreadable
                    ? '<unreadable>'
                    : message.decryptedMessage),
      ];

  Future<void> dispose() async {
    await service.close();
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  }
}

void main() {
  setUpAll(initCryptoCoreForTests);

  late _Phone a;
  late _Phone b;

  ChatGeneralData chatRow(String chatId, ChatSetupStatus status) =>
      ChatGeneralData(
        chatId: chatId,
        chatName: 'Partner',
        setupStatus: status,
        didAcceptInvitation: false,
      );

  /// Pairs [_chatId] the way the app does and gives both phones their row.
  Future<void> pair() async {
    final invitation = _dataOf(
      await a.kept.createInvitation(
        chatId: _chatId,
        addRow: () =>
            a.chats.addChat(chatRow(_chatId, ChatSetupStatus.invited)),
      ),
    ).content;
    final acceptance = _dataOf(
      await b.service.acceptInvitation(chatId: _chatId, invitation: invitation),
    ).content;
    await b.chats.addChat(
      chatRow(_chatId, ChatSetupStatus.connected)
          .copyWith(didAcceptInvitation: true),
    );
    final done = await a.kept.completeHandshake(
      chatId: _chatId,
      acceptance: acceptance,
    );
    expect(done.failure, isNull);
  }

  setUp(() async {
    a = await _Phone.start('a');
    b = await _Phone.start('b');
  });

  tearDown(() async {
    await a.dispose();
    await b.dispose();
  });

  group('a message opened', () {
    late String blob;

    setUp(() async {
      await pair();
      blob =
          (await a.kept.lockText(chatId: _chatId, text: 'see you at 6')).blob!;
    });

    test('is in the history, readable, and the core keeps nothing', () async {
      final opened = await b.kept.openText(chatId: _chatId, blob: blob);
      expect(opened.text, 'see you at 6');
      expect(opened.historyRowId, isNotNull);
      expect(await b.texts(_chatId), ['received: see you at 6']);
      expect(await b.pendingCount(_chatId), 0);
    });

    test(
        'while the database fails is still shown, and the next unlock puts '
        'it into the history', () async {
      b.rows.failing = true;
      final opened = await b.kept.openText(chatId: _chatId, blob: blob);
      // Shown once, even though no row could be written.
      expect(opened.text, 'see you at 6');
      expect(opened.failure, isNull);
      expect(opened.historyRowId, isNull);
      await pumpEventQueue();
      expect(b.rows.rows, isEmpty);
      expect(await b.pendingCount(_chatId), 1);

      // Its key is spent: pasting it again can never open it…
      final again = await b.kept.openText(chatId: _chatId, blob: blob);
      expect(again.failure, CryptoCoreFailureType.replay);

      // …but the core kept it. The app is killed, the database recovers.
      await b.killAndUnlock();
      b.rows.failing = false;
      await b.kept.replay();
      expect(await b.texts(_chatId), ['received: see you at 6']);
      expect(await b.pendingCount(_chatId), 0);

      // A second replay, and a replay after another kill, change nothing.
      await b.kept.replay();
      await b.killAndUnlock();
      await b.kept.replay();
      expect(await b.texts(_chatId), ['received: see you at 6']);
    });

    test(
        'just before a kill (core written, no row yet) is in the history after',
        () async {
      // The core call returned and the app died before its database write.
      _dataOf(await b.service.decryptTextKept(chatId: _chatId, blob: blob));
      await b.killAndUnlock();
      expect(b.rows.rows, isEmpty);

      await b.kept.replay();
      expect(await b.texts(_chatId), ['received: see you at 6']);
      expect(await b.pendingCount(_chatId), 0);
    });

    test('and saved, then killed before the acknowledgement, is not doubled',
        () async {
      final opened =
          _dataOf(await b.service.decryptTextKept(chatId: _chatId, blob: blob));
      await b.messages.addMessage(
        MessageData(
          id: 0,
          chatId: _chatId,
          type: MessageType.text,
          encryptedMessage: opened.encryptedMessage,
          decryptedMessage: opened.text,
          sentAt: DateTime.now(),
          isSent: false,
        ),
        seal: opened.seal,
      );
      await b.killAndUnlock();
      expect(await b.pendingCount(_chatId), 1);

      await b.kept.replay();
      expect(await b.texts(_chatId), ['received: see you at 6']);
      expect(await b.pendingCount(_chatId), 0);
    });

    test('and locked before its row was written loses nothing', () async {
      // The store locks right after the core call: the old flow sealed the
      // text in a second call, which then answered "store locked".
      final opened =
          _dataOf(await b.service.decryptTextKept(chatId: _chatId, blob: blob));
      expect(opened.seal, isNotEmpty, reason: 'the seal came with the text');
      await b.service.close();
      await b.kept.replay();
      expect(b.rows.rows, isEmpty, reason: 'a locked store replays nothing');

      await b.killAndUnlock();
      await b.kept.replay();
      expect(await b.texts(_chatId), ['received: see you at 6']);
    });

    test('by a flow still saving it is never written a second time by a replay',
        () async {
      b.rows.gate = Completer<void>();
      final opening = b.kept.openText(chatId: _chatId, blob: blob);
      // The flow holds the result and waits for the database; an unlock
      // replay runs meanwhile.
      await pumpEventQueue();
      final replay = b.kept.replay();
      await pumpEventQueue();
      b.rows.gate!.complete();
      b.rows.gate = null;
      await opening;
      await replay;
      await b.kept.replay();
      expect(await b.texts(_chatId), ['received: see you at 6']);
      expect(await b.pendingCount(_chatId), 0);
    });

    test('never gets a row without a seal', () async {
      await b.service.close();
      await expectLater(
        b.messages.addMessage(
          MessageData(
            id: 0,
            chatId: _chatId,
            type: MessageType.text,
            encryptedMessage: 'AwEC',
            decryptedMessage: 'unsealed',
            sentAt: DateTime.now(),
            isSent: false,
          ),
        ),
        throwsA(isA<MessageNotSealed>()),
      );
      expect(b.rows.rows, isEmpty);
    });
  });

  group('a message locked', () {
    setUp(pair);

    test(
        'while the database fails is still handed over; the next unlock '
        'writes the sent row and the partner opens the same blob', () async {
      a.rows.failing = true;
      final locked = await a.kept.lockText(chatId: _chatId, text: 'on my way');
      expect(locked.failure, isNull);
      expect(locked.blob, startsWith(fuzzIdentificator));
      expect(locked.historyRowId, isNull);
      await pumpEventQueue();

      await a.killAndUnlock();
      a.rows.failing = false;
      await a.kept.replay();
      expect(await a.texts(_chatId), ['sent: on my way']);
      expect(
        a.rows.rows.single.encryptedMessage,
        locked.blob!.substring(fuzzIdentificator.length),
      );
      expect(await a.pendingCount(_chatId), 0);

      final opened = await b.kept.openText(chatId: _chatId, blob: locked.blob!);
      expect(opened.text, 'on my way');
    });

    test(
        'more often than the core keeps unsaved results: the full list is '
        'replayed and the message still goes out', () async {
      a.rows.failing = true;
      final blobs = <String>[];
      // 32 results is all one chat keeps (PROTOCOL.md §10.3a).
      for (var i = 0; i < 32; i++) {
        blobs.add((await a.kept.lockText(chatId: _chatId, text: 'm$i')).blob!);
      }
      await pumpEventQueue();
      expect(await a.pendingCount(_chatId), 32);
      // Still failing: the next one is refused with nothing spent.
      final refused = await a.kept.lockText(chatId: _chatId, text: 'm32');
      expect(refused.failure, CryptoCoreFailureType.io);
      expect(await a.pendingCount(_chatId), 32);

      a.rows.failing = false;
      final last = await a.kept.lockText(chatId: _chatId, text: 'm32');
      expect(last.failure, isNull);
      expect(last.historyRowId, isNotNull);
      await pumpEventQueue();
      expect(await a.pendingCount(_chatId), 0);
      expect((await a.texts(_chatId)).length, 33);
      // No counter was skipped by the refused try: the partner reads all.
      for (final blob in [...blobs, last.blob!]) {
        expect(
          (await b.kept.openText(chatId: _chatId, blob: blob)).failure,
          isNull,
        );
      }
    });
  });

  group('a pairing', () {
    late String acceptance;

    setUp(() async {
      final invitation = _dataOf(
        await a.kept.createInvitation(
          chatId: _chatId,
          addRow: () =>
              a.chats.addChat(chatRow(_chatId, ChatSetupStatus.invited)),
        ),
      ).content;
      acceptance = _dataOf(
        await b.service
            .acceptInvitation(chatId: _chatId, invitation: invitation),
      ).content;
    });

    test(
        'interrupted after the core completed it is finished at the next '
        'unlock: connected, the reply remembered', () async {
      // The core call returned; the app died before it marked the row.
      _dataOf(
        await a.service
            .completeHandshakeKept(chatId: _chatId, acceptance: acceptance),
      );
      await a.killAndUnlock();
      expect(a.chats.chats[_chatId]!.setupStatus, ChatSetupStatus.invited);

      await a.kept.replay();
      expect(a.chats.chats[_chatId]!.setupStatus, ChatSetupStatus.connected);
      expect(await a.chats.isPairedAcceptance(_chatId, acceptance), isTrue);
      expect(await a.pendingCount(_chatId), 0);
    });

    test('whose row write failed is repaired by pasting the same reply again',
        () async {
      a.chats.failing = true;
      final first = await a.kept.completeHandshake(
        chatId: _chatId,
        acceptance: acceptance,
      );
      expect(first.chat, isNull);
      expect(first.failure, isNotNull);
      await pumpEventQueue();
      a.chats.failing = false;
      a.chats.chats[_chatId] = chatRow(_chatId, ChatSetupStatus.invited);

      // The core answers "already used"; the kept reply says it was this one.
      final second = await a.kept.completeHandshake(
        chatId: _chatId,
        acceptance: '  $acceptance\n',
      );
      expect(second.failure, isNull);
      expect(second.chat!.setupStatus, ChatSetupStatus.connected);
      expect(a.chats.chats[_chatId]!.setupStatus, ChatSetupStatus.connected);
      expect(await a.pendingCount(_chatId), 0);

      // The partner's messages open.
      final blob = _dataOf(
        await b.service.encryptTextKept(chatId: _chatId, text: 'hello'),
      ).blob;
      expect(
        (await a.kept.openText(chatId: _chatId, blob: blob)).text,
        'hello',
      );
    });

    test(
        'completed in the core while the row still says invited, with no '
        'kept reply (an older build), is marked connected', () async {
      _dataOf(
        await a.service
            .completeHandshake(chatId: _chatId, acceptance: acceptance),
      );
      await a.killAndUnlock();
      await a.kept.replay();
      expect(a.chats.chats[_chatId]!.setupStatus, ChatSetupStatus.connected);
    });

    test('without a chat row is a failure, and nothing is acknowledged',
        () async {
      a.chats.chats.clear();
      final done = await a.kept.completeHandshake(
        chatId: _chatId,
        acceptance: acceptance,
      );
      expect(done.chat, isNull);
      expect(done.failure, isNotNull);
      await pumpEventQueue();
      expect(await a.pendingCount(_chatId), 1);
    });
  });

  group('an invite', () {
    Future<List<String>> storedIds(_Phone phone) async => [
          for (final chat in _dataOf(await phone.service.storedChats()))
            chat.chatId,
        ];

    test('whose row cannot be written leaves no core state behind', () async {
      a.chats.failing = true;
      await expectLater(
        a.kept.createInvitation(
          chatId: _chatId,
          addRow: () =>
              a.chats.addChat(chatRow(_chatId, ChatSetupStatus.invited)),
        ),
        throwsStateError,
      );
      expect(await storedIds(a), isEmpty);
    });

    test(
        'killed before its row was written is deleted at the next unlock; '
        'an invite with a row, one made just now and a connected chat stay',
        () async {
      // Killed between the core's state and the row.
      _dataOf(await a.service.createInvitation(_otherId));
      await a.killAndUnlock();
      // An invite the person can still share, and a connected chat whose
      // row is missing (never deleted: it holds a live session).
      const waitingId = '11111111-2222-4333-8444-555555555555';
      _dataOf(await a.service.createInvitation(waitingId));
      a.chats.chats[waitingId] = chatRow(waitingId, ChatSetupStatus.invited);
      await pair();
      a.chats.chats.remove(_chatId);

      // One being made right now: its state exists, its row not yet.
      const makingId = '22222222-3333-4444-8555-666666666666';
      final rowMayBeWritten = Completer<void>();
      final making = a.kept.createInvitation(
        chatId: makingId,
        addRow: () async {
          await rowMayBeWritten.future;
          await a.chats.addChat(chatRow(makingId, ChatSetupStatus.invited));
        },
      );
      await pumpEventQueue();
      await a.kept.replay();
      rowMayBeWritten.complete();
      await making;

      expect(
        await storedIds(a),
        unorderedEquals([waitingId, _chatId, makingId]),
      );
    });

    test('is never deleted while the chat table cannot be read', () async {
      _dataOf(await a.service.createInvitation(_otherId));
      await a.killAndUnlock();
      a.chats.failing = true;
      await a.kept.replay();
      expect(await storedIds(a), [_otherId]);
    });
  });

  group('a file received', () {
    late String sealedPath;
    late String folder;
    final content = List<int>.generate(70001, (i) => i % 251);

    /// The container as the receive queue keeps it: copied into the chat's
    /// folder under its outside name.
    Future<String> keptCopy() async {
      final kept = path.join(folder, 'renamed-on-the-way.bat.fuzz');
      await File(sealedPath).copy(kept);
      return kept;
    }

    Future<List<int>> openFromHistory(MessageData row) async {
      final output = await b.files.newHandoffPath('opened.bin');
      final handler = _dataOf(
        await b.service.openKeptFileForChat(
          chatId: _chatId,
          inputPath: b.files.resolve(row.encryptedMessage),
          keptKey: base64Decode(row.keptFileKey!),
          outputPath: output,
        ),
      );
      final events = await handler.progressStream.toList();
      expect(events.last.errorMessage, isNull);
      return File(output).readAsBytesSync();
    }

    Future<List<MessageData>> fileRows() async => [
          for (final message in await b.messages.getMessagesForChat(_chatId))
            if (message.type == MessageType.file) message,
        ];

    setUp(() async {
      await pair();
      final input = File(path.join(a.dir.path, 'report.pdf'))
        ..writeAsBytesSync(content);
      sealedPath = path.join(a.dir.path, 'report.pdf.fuzz');
      final send = _dataOf(
        await a.service.encryptFileForChat(
          chatId: _chatId,
          inputPath: input.path,
          outputPath: sealedPath,
        ),
      );
      await send.progressStream.drain<void>();
      folder = await b.files.chatFolder(chatName: 'Partner', chatId: _chatId);
    });

    test('and saved gets its row under the name sealed inside it', () async {
      final kept = await keptCopy();
      final received = _dataOf(
        await b.kept.receiveFile(
          chatId: _chatId,
          containerPath: kept,
          outputDirectoryPath: await b.files.newHandoffFolder(),
        ),
      );
      await received.handler!.progressStream.drain<void>();
      final row = await b.kept.saveReceivedFile(
        chatId: _chatId,
        receipt: received.receipt,
        keptKey: received.keptKey,
        containerPath: kept,
        innerName: received.originalName,
      );
      expect(path.basename(row!.encryptedMessage), 'report.pdf.fuzz');
      expect(File(kept).existsSync(), isFalse);
      expect(await b.pendingCount(_chatId), 0);
      expect(await openFromHistory(row), content);
    });

    test(
        'whose key was spent just before a kill (no run, no row) is in the '
        'history after the next unlock, and opens', () async {
      final kept = await keptCopy();
      _dataOf(
        await b.kept.receiveFile(
          chatId: _chatId,
          containerPath: kept,
          outputDirectoryPath: await b.files.newHandoffFolder(),
        ),
      );
      await b.killAndUnlock();
      expect(await fileRows(), isEmpty);

      await b.kept.replay();
      final row = (await fileRows()).single;
      expect(path.basename(row.encryptedMessage), 'report.pdf.fuzz');
      expect(await b.pendingCount(_chatId), 0);
      expect(await openFromHistory(row), content);

      // Chosen again it is a replay, never a second row.
      await b.kept.replay();
      expect((await fileRows()).length, 1);
    });

    test(
        'while the database fails keeps its container; the next unlock '
        'writes the row', () async {
      final kept = await keptCopy();
      final received = _dataOf(
        await b.kept.receiveFile(
          chatId: _chatId,
          containerPath: kept,
          outputDirectoryPath: await b.files.newHandoffFolder(),
        ),
      );
      await received.handler!.progressStream.drain<void>();
      b.rows.failing = true;
      final row = await b.kept.saveReceivedFile(
        chatId: _chatId,
        receipt: received.receipt,
        keptKey: received.keptKey,
        containerPath: kept,
        innerName: received.originalName,
      );
      expect(row, isNull);
      await pumpEventQueue();
      expect(File(kept).existsSync(), isTrue);

      await b.killAndUnlock();
      b.rows.failing = false;
      await b.kept.replay();
      expect(await openFromHistory((await fileRows()).single), content);
    });

    test('killed between its row and the rename is finished by the replay',
        () async {
      final kept = await keptCopy();
      final received = _dataOf(
        await b.kept.receiveFile(
          chatId: _chatId,
          containerPath: kept,
          outputDirectoryPath: await b.files.newHandoffFolder(),
        ),
      );
      // The row names the container as it is about to be called; the app
      // died before the rename and the acknowledgement.
      final target = path.join(folder, 'report.pdf.fuzz');
      await b.messages.addMessage(
        MessageData(
          id: 0,
          chatId: _chatId,
          type: MessageType.file,
          encryptedMessage: b.files.storedPathOf(target),
          decryptedMessage: '',
          sentAt: DateTime.now(),
          isSent: false,
          keptFileKey: base64Encode(received.keptKey),
        ),
      );
      await b.killAndUnlock();

      await b.kept.replay();
      expect(File(target).existsSync(), isTrue);
      expect(File(kept).existsSync(), isFalse);
      expect(await b.pendingCount(_chatId), 0);
      expect(await openFromHistory((await fileRows()).single), content);
    });

    group(
        'is on disk under its final name before the core forgets its key '
        '(security analysis round 3)', () {
      Future<({String kept, CryptoCoreReceivedFile received})> receive() async {
        final kept = await keptCopy();
        final received = _dataOf(
          await b.kept.receiveFile(
            chatId: _chatId,
            containerPath: kept,
            outputDirectoryPath: await b.files.newHandoffFolder(),
          ),
        );
        await received.handler!.progressStream.drain<void>();
        return (kept: kept, received: received);
      }

      test(
          'the renamed container is synced, with its absolute final path, '
          'before the acknowledgement', () async {
        final (:kept, :received) = await receive();
        final row = await b.kept.saveReceivedFile(
          chatId: _chatId,
          receipt: received.receipt,
          keptKey: received.keptKey,
          containerPath: kept,
          innerName: received.originalName,
        );
        final target = path.join(folder, 'report.pdf.fuzz');
        expect(b.files.resolve(row!.encryptedMessage), target);
        expect(b.service.synced, [target]);
        expect(path.isAbsolute(target), isTrue);
        // Nothing was acknowledged when the sync was asked.
        expect(b.service.acknowledgedAtSync.single, isEmpty);
        expect(b.service.acknowledged, [received.receipt]);
        expect(await b.pendingCount(_chatId), 0);
      });

      test(
          'a sync that fails acknowledges nothing: the row is there, the '
          'key stays kept, and the next unlock syncs and acknowledges',
          () async {
        final (:kept, :received) = await receive();
        b.service.syncFails = true;
        final row = await b.kept.saveReceivedFile(
          chatId: _chatId,
          receipt: received.receipt,
          keptKey: received.keptKey,
          containerPath: kept,
          innerName: received.originalName,
        );
        // The file is usable now: its row is written and opens.
        expect(row, isNotNull);
        expect(await openFromHistory(row!), content);
        expect(b.service.acknowledged, isEmpty);
        expect(await b.pendingCount(_chatId), 1);

        // Still failing at the next unlock: still kept, still one row.
        await b.killAndUnlock();
        await b.kept.replay();
        expect(b.service.acknowledged, isEmpty);
        expect(await b.pendingCount(_chatId), 1);
        expect((await fileRows()).length, 1);

        // The disk takes the sync: acknowledged, nothing doubled.
        b.service.syncFails = false;
        await b.killAndUnlock();
        await b.kept.replay();
        final target = path.join(folder, 'report.pdf.fuzz');
        expect(b.service.synced, [target]);
        expect(b.service.acknowledged, [received.receipt]);
        expect(await b.pendingCount(_chatId), 0);
        expect(await openFromHistory((await fileRows()).single), content);
      });

      test(
          'a replay that finishes an interrupted rename syncs the final '
          'name before it acknowledges', () async {
        final kept = await keptCopy();
        final received = _dataOf(
          await b.kept.receiveFile(
            chatId: _chatId,
            containerPath: kept,
            outputDirectoryPath: await b.files.newHandoffFolder(),
          ),
        );
        final target = path.join(folder, 'report.pdf.fuzz');
        await b.messages.addMessage(
          MessageData(
            id: 0,
            chatId: _chatId,
            type: MessageType.file,
            encryptedMessage: b.files.storedPathOf(target),
            decryptedMessage: '',
            sentAt: DateTime.now(),
            isSent: false,
            keptFileKey: base64Encode(received.keptKey),
          ),
        );
        await b.killAndUnlock();

        await b.kept.replay();
        expect(b.service.synced, [target]);
        expect(b.service.acknowledgedAtSync.single, isEmpty);
        expect(b.service.acknowledged, [received.receipt]);
      });

      test(
          'a row whose container is gone under both names is acknowledged '
          'without a sync: nothing is left to keep a key for', () async {
        final kept = await keptCopy();
        final received = _dataOf(
          await b.kept.receiveFile(
            chatId: _chatId,
            containerPath: kept,
            outputDirectoryPath: await b.files.newHandoffFolder(),
          ),
        );
        await b.messages.addMessage(
          MessageData(
            id: 0,
            chatId: _chatId,
            type: MessageType.file,
            encryptedMessage:
                b.files.storedPathOf(path.join(folder, 'report.pdf.fuzz')),
            decryptedMessage: '',
            sentAt: DateTime.now(),
            isSent: false,
            keptFileKey: base64Encode(received.keptKey),
          ),
        );
        File(kept).deleteSync();
        await b.killAndUnlock();

        await b.kept.replay();
        expect(b.service.synced, isEmpty);
        expect(b.service.acknowledged, [received.receipt]);
        expect(await b.pendingCount(_chatId), 0);
      });
    });

    test('that the run proved damaged is dropped, key and container', () async {
      final kept = await keptCopy();
      final received = _dataOf(
        await b.kept.receiveFile(
          chatId: _chatId,
          containerPath: kept,
          outputDirectoryPath: await b.files.newHandoffFolder(),
        ),
      );
      await b.kept.dropReceivedFile(
        chatId: _chatId,
        receipt: received.receipt,
        containerPath: kept,
      );
      expect(File(kept).existsSync(), isFalse);
      expect(await b.pendingCount(_chatId), 0);
      await b.kept.replay();
      expect(await fileRows(), isEmpty);
    });
  });
}
