import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:fuzzzy_ink/lib.dart';
import 'package:path/path.dart' as path;

/// A text the core opened or locked, and whether this phone's history has
/// it yet.
class KeptText {
  const KeptText.failed(CryptoCoreFailureType this.failure)
      : text = null,
        blob = null,
        historyRowId = null;

  const KeptText.done({
    required String this.text,
    required this.blob,
    required this.historyRowId,
  }) : failure = null;

  /// Set when the core refused: nothing was spent and nothing is kept.
  final CryptoCoreFailureType? failure;

  /// The opened text, or the text that was locked.
  final String? text;

  /// A locked message: the `Fuzz/` blob to hand over.
  final String? blob;

  /// The new history row, or `null` when the row could not be written now:
  /// the core still keeps the result, and the next unlock writes the row.
  final int? historyRowId;
}

/// Nothing the core spent a key for is lost before this phone has saved it
/// (`PROTOCOL.md` §10.3a, `APP_LOGIC.md` §8.5).
///
/// The core keeps the result of every message opened or locked, every chat
/// file received and every pairing completed inside the chat's sealed
/// state, in the same write that spends the key. Here the app writes its
/// own record from that result and only then acknowledges it. Whatever was
/// never acknowledged — the app was killed, the database failed, the app
/// locked in between — is written by [replay] right after the next unlock.
///
/// A result a running flow is still saving is claimed, so a replay never
/// writes it a second time; every spending call and every replay take turns
/// on one queue, so a replay never sees a result before its flow claimed it.
class PendingWorkRepository {
  PendingWorkRepository({
    required this.cryptoCoreService,
    required this.messageDataRepository,
    required this.chatRepository,
    required this.userFileStore,
  });

  final CryptoCoreService cryptoCoreService;
  final MessageDataRepository messageDataRepository;
  final ChatGeneralDataListRepository chatRepository;
  final UserFileStore userFileStore;

  Future<void> _queue = Future<void>.value();
  final Set<String> _claimed = {};

  /// Chat ids whose invite this process made: never swept as orphans.
  final Set<String> _createdHere = {};

  Future<T> _inTurn<T>(Future<T> Function() work) {
    final result = _queue.then((_) => work());
    _queue = result.then<void>((_) {}, onError: (_) {});
    return result;
  }

  /// One spending core call in its turn; its receipt is claimed before any
  /// replay can run. A chat with too many unsaved results (`io`) gets one
  /// replay, which empties the list whenever the database works, and one
  /// more try.
  Future<CryptoCoreResponse<T>> _spend<T>(
    Future<CryptoCoreResponse<T>> Function() call,
    String Function(T result) receiptOf,
  ) {
    return _inTurn(() async {
      var res = await call();
      if (res is CryptoCoreFailure<T> && res.type == CryptoCoreFailureType.io) {
        await _replayNow();
        res = await call();
      }
      if (res is CryptoCoreSuccess<T>) _claimed.add(receiptOf(res.data));
      return res;
    });
  }

  /// The flow is done with [receipt]; when its record was not saved, one
  /// replay tries again at once (and the next unlock after that).
  void _release(String receipt, {required bool saved}) {
    _claimed.remove(receipt);
    if (!saved) unawaited(replay());
  }

  Future<void> _acknowledge(String chatId, String receipt) async {
    final res = await cryptoCoreService.acknowledge(
      chatId: chatId,
      receipt: receipt,
    );
    if (res is CryptoCoreFailure<void>) {
      // The record is saved; the next replay finds it and acknowledges.
      logger.w('KEPT: a saved result was not acknowledged: ${res.type}');
    }
  }

  /// Acknowledges a kept received file, after its container at
  /// [containerPath] (absolute, under its final name) is on disk for good.
  ///
  /// The row is written with full durability, but the container's rename
  /// is not: acknowledged before the name is on disk, a power loss could
  /// leave a row that points at a name the folder no longer has, while the
  /// core has already dropped its copy of the key and nothing is pending
  /// to repair it (security analysis round 3, 2026-12-22). So the core
  /// syncs the file and its folder entry first. If that fails, nothing is
  /// acknowledged: the item stays kept, and the next unlock's replay finds
  /// the row, tries again and acknowledges then.
  Future<void> _acknowledgeFile(
    String chatId,
    String receipt,
    String containerPath,
  ) async {
    final synced = await cryptoCoreService.syncKeptFile(containerPath);
    if (synced is CryptoCoreFailure<void>) {
      logger.w('KEPT: a kept container is not on disk yet: ${synced.type}');
      return;
    }
    await _acknowledge(chatId, receipt);
  }

  /// Opens a pasted message [blob] of [chatId] and writes its history row
  /// from the seal the core made in the same step.
  Future<KeptText> openText({
    required String chatId,
    required String blob,
  }) async {
    final res = await _spend(
      () => cryptoCoreService.decryptTextKept(chatId: chatId, blob: blob),
      (opened) => opened.receipt,
    );
    if (res is CryptoCoreFailure<CryptoCoreOpenedText>) {
      return KeptText.failed(res.type);
    }
    final opened = (res as CryptoCoreSuccess<CryptoCoreOpenedText>).data;
    final id = await _saveText(
      chatId: chatId,
      isSent: false,
      encryptedMessage: opened.encryptedMessage,
      text: opened.text,
      seal: opened.seal,
      receipt: opened.receipt,
    );
    _release(opened.receipt, saved: id != null);
    return KeptText.done(text: opened.text, blob: null, historyRowId: id);
  }

  /// Locks [text] for [chatId] and writes the sent row from the seal the
  /// core made in the same step. The blob comes back even when the row
  /// could not be written: the core has spent its keys for it.
  Future<KeptText> lockText({
    required String chatId,
    required String text,
  }) async {
    final res = await _spend(
      () => cryptoCoreService.encryptTextKept(chatId: chatId, text: text),
      (sent) => sent.receipt,
    );
    if (res is CryptoCoreFailure<CryptoCoreSentText>) {
      return KeptText.failed(res.type);
    }
    final sent = (res as CryptoCoreSuccess<CryptoCoreSentText>).data;
    final id = await _saveText(
      chatId: chatId,
      isSent: true,
      encryptedMessage: sent.encryptedMessage,
      text: text,
      seal: sent.seal,
      receipt: sent.receipt,
    );
    _release(sent.receipt, saved: id != null);
    return KeptText.done(text: text, blob: sent.blob, historyRowId: id);
  }

  /// Row, then acknowledgement. `null` when the row could not be written.
  Future<int?> _saveText({
    required String chatId,
    required bool isSent,
    required String encryptedMessage,
    required String text,
    required Uint8List seal,
    required String receipt,
  }) async {
    final int id;
    try {
      id = await messageDataRepository.addMessage(
        MessageData(
          id: 0,
          chatId: chatId,
          type: MessageType.text,
          encryptedMessage: encryptedMessage,
          decryptedMessage: text,
          sentAt: DateTime.now(),
          isSent: isSent,
        ),
        notifyListeners: true,
        seal: seal,
      );
    } catch (error) {
      logger.e('KEPT: a message row could not be written: $error');
      if (!_canNeverBeSaved(encryptedMessage, seal)) return null;
      return _savePlaceholder(chatId: chatId, isSent: isSent, receipt: receipt);
    }
    await _acknowledge(chatId, receipt);
    return id;
  }

  /// A row the database refuses for a reason that never passes: it is over
  /// what one record can hold. Only a result an earlier build kept can be
  /// that large; the core now caps a message's text at 1 MiB.
  static bool _canNeverBeSaved(String encryptedMessage, Uint8List seal) =>
      encryptedMessage.length + seal.length * 4 ~/ 3 > _largestRow;

  /// Half of what the database takes in one record (16 MiB), counted in
  /// characters: under it, a failed write is taken as passing and the
  /// result stays kept for the next replay.
  static const _largestRow = 8 << 20;

  /// The history gets a short row that says a message was here and was too
  /// large to keep, and the result is acknowledged. Without it the result
  /// would stay kept for good, fill the chat's list of kept results, and
  /// every later open or send in that chat would be refused (security
  /// analysis round 2, 2026-12-22). `null` when even that row cannot be
  /// written now; the next replay tries again.
  Future<int?> _savePlaceholder({
    required String chatId,
    required bool isSent,
    required String receipt,
  }) async {
    final int id;
    try {
      id = await messageDataRepository.addMessage(
        MessageData(
          id: 0,
          chatId: chatId,
          type: MessageType.text,
          encryptedMessage: '',
          decryptedMessage: currentContextLocalization.historyTooLargeToKeep,
          sentAt: DateTime.now(),
          isSent: isSent,
        ),
        notifyListeners: true,
      );
    } catch (error) {
      logger.e('KEPT: no placeholder row could be written: $error');
      return null;
    }
    logger.w('KEPT: a result too large for the history got a placeholder row');
    await _acknowledge(chatId, receipt);
    return id;
  }

  /// Completes the pairing of [chatId] with the pasted [acceptance] and
  /// marks the person connected. The answer is the connected chat, or the
  /// failure. A reply the core says was already used is checked against
  /// what an interrupted earlier try left: when that try's kept reply is
  /// this one, the pairing is finished instead of refused.
  Future<({ChatGeneralData? chat, CryptoCoreFailureType? failure})>
      completeHandshake({
    required String chatId,
    required String acceptance,
  }) async {
    final res = await _spend(
      () => cryptoCoreService.completeHandshakeKept(
        chatId: chatId,
        acceptance: acceptance,
      ),
      (receipt) => receipt,
    );
    if (res is CryptoCoreFailure<String>) {
      if (res.type == CryptoCoreFailureType.invitationAlreadyUsed) {
        await replay();
        final chat = await chatRepository.getChatById(chatId);
        if (chat != null &&
            chat.setupStatus == ChatSetupStatus.connected &&
            await chatRepository.isPairedAcceptance(chatId, acceptance)) {
          return (chat: chat, failure: null);
        }
      }
      return (chat: null, failure: res.type);
    }
    final receipt = (res as CryptoCoreSuccess<String>).data;
    ChatGeneralData? chat;
    try {
      chat = await _savePairing(chatId, acceptance, receipt);
    } catch (error) {
      logger.e('KEPT: a completed pairing could not be saved: $error');
    }
    _release(receipt, saved: chat != null);
    return chat == null
        ? (chat: null, failure: CryptoCoreFailureType.io)
        : (chat: chat, failure: null);
  }

  /// Remembers the reply, marks the person connected, acknowledges. `null`
  /// when this phone has no row for the chat.
  Future<ChatGeneralData?> _savePairing(
    String chatId,
    String acceptance,
    String receipt,
  ) async {
    final chat = await chatRepository.getChatById(chatId);
    if (chat == null) return null;
    await chatRepository.rememberPairedAcceptance(chatId, acceptance);
    final connected = chat.copyWith(setupStatus: ChatSetupStatus.connected);
    if (chat.setupStatus != ChatSetupStatus.connected) {
      await chatRepository.updateChat(connected);
    }
    await _acknowledge(chatId, receipt);
    return connected;
  }

  /// Makes the invite of a new chat [chatId]: the core's state first, then
  /// this phone's row ([addRow]). When the row cannot be written the state
  /// is deleted again, so no orphan stays; a kill in between is cleaned by
  /// the next [replay].
  Future<CryptoCoreResponse<CryptoCoreInvitation>> createInvitation({
    required String chatId,
    required Future<void> Function() addRow,
  }) async {
    _createdHere.add(chatId);
    final res = await cryptoCoreService.createInvitation(chatId);
    if (res is CryptoCoreFailure<CryptoCoreInvitation>) return res;
    try {
      await addRow();
    } catch (error) {
      logger.e('KEPT: a new invite has no row, its state is deleted: $error');
      await cryptoCoreService.deleteChat(chatId);
      rethrow;
    }
    return res;
  }

  /// Starts receiving the kept container at [containerPath] (already copied
  /// into the chat's folder): the core spends its key message and keeps the
  /// sealed file key in one step.
  Future<CryptoCoreResponse<CryptoCoreReceivedFile>> receiveFile({
    required String chatId,
    required String containerPath,
    required String outputDirectoryPath,
  }) {
    return _spend(
      () => cryptoCoreService.decryptFileForChat(
        chatId: chatId,
        inputPath: containerPath,
        outputDirectoryPath: outputDirectoryPath,
        keptTag: userFileStore.storedPathOf(containerPath),
      ),
      (received) => received.receipt,
    );
  }

  /// Writes the history row of a received container whose key is spent,
  /// names the container after the name its sender sealed inside it, and
  /// acknowledges. The row is written first, with the name the container is
  /// about to get, so a kill in between is finished by [replay] without any
  /// guessing. `null` when the row could not be written now.
  Future<MessageData?> saveReceivedFile({
    required String chatId,
    required String receipt,
    required Uint8List keptKey,
    required String containerPath,
    required String innerName,
  }) async {
    MessageData? row;
    try {
      row = await _saveFile(
        chatId: chatId,
        receipt: receipt,
        keptFileKey: base64Encode(keptKey),
        containerPath: containerPath,
        innerName: innerName,
      );
    } catch (error) {
      logger.e('KEPT: a received file row could not be written: $error');
    }
    _release(receipt, saved: row != null);
    return row;
  }

  /// A received container the first run proved damaged: it can never open,
  /// so it is deleted and the core's copy of its key dropped.
  Future<void> dropReceivedFile({
    required String chatId,
    required String receipt,
    required String containerPath,
  }) async {
    await _deleteFile(containerPath);
    await _acknowledge(chatId, receipt);
    _release(receipt, saved: true);
  }

  Future<MessageData?> _saveFile({
    required String chatId,
    required String receipt,
    required String keptFileKey,
    required String containerPath,
    required String innerName,
  }) async {
    final target = await _innerNamePath(containerPath, innerName);
    try {
      return await _saveFileAs(
        target,
        chatId: chatId,
        receipt: receipt,
        keptFileKey: keptFileKey,
        containerPath: containerPath,
      );
    } finally {
      // The container has its name now, or keeps the one it had.
      UserFileNames.releaseOutputPath(target);
    }
  }

  Future<MessageData?> _saveFileAs(
    String target, {
    required String chatId,
    required String receipt,
    required String keptFileKey,
    required String containerPath,
  }) async {
    final message = MessageData(
      id: 0,
      chatId: chatId,
      type: MessageType.file,
      encryptedMessage: userFileStore.storedPathOf(target),
      decryptedMessage: '',
      sentAt: DateTime.now(),
      isSent: false,
      keptFileKey: keptFileKey,
    );
    final id = await messageDataRepository.addMessage(
      message,
      notifyListeners: true,
    );
    var storedPath = message.encryptedMessage;
    var finalPath = target;
    if (!path.equals(target, containerPath)) {
      try {
        await File(containerPath).rename(target);
      } on FileSystemException catch (error) {
        // The container keeps the name it arrived under.
        logger.w('KEPT: a kept container keeps its name: $error');
        finalPath = containerPath;
        storedPath = userFileStore.storedPathOf(containerPath);
        await messageDataRepository.moveReceivedFileRow(
          chatId: chatId,
          keptFileKey: keptFileKey,
          storedPath: storedPath,
        );
      }
    }
    await _acknowledgeFile(chatId, receipt, finalPath);
    return message.copyWith(id: id, encryptedMessage: storedPath);
  }

  /// A kept received container is named after the name its sender sealed
  /// inside it — checked and made safe by the core — not after its outside
  /// file name, which anyone on the way could have changed
  /// (`notes.txt.fuzz` renamed `notes.bat.fuzz`). Security review
  /// 2026-10-26.
  Future<String> _innerNamePath(String containerPath, String innerName) async {
    final desired = path.join(
      path.dirname(containerPath),
      '${path.basename(innerName)}.$fuzzedFileIdentificator',
    );
    if (path.equals(desired, containerPath)) return containerPath;
    return UserFileNames.reserveOutputPath(desired);
  }

  Future<void> _deleteFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.exists()) await file.delete();
    } catch (error) {
      logger.w('KEPT: could not delete $filePath: $error');
    }
  }

  Future<void>? _replaying;

  /// Writes every record the core still keeps a result for, then
  /// acknowledges it; brings the chat rows in line with the core (a pairing
  /// the core completed is connected here too); deletes invite states no
  /// row ever pointed at. Called right after every unlock and after a save
  /// that failed. Safe to call at any time and any number of times: a
  /// record that already exists is only acknowledged.
  Future<void> replay() {
    return _replaying ??= _inTurn(_replayNow).whenComplete(() {
      _replaying = null;
    });
  }

  Future<void> _replayNow() async {
    final storedRes = await cryptoCoreService.storedChats();
    if (storedRes is! CryptoCoreSuccess<List<CryptoCoreStoredChat>>) return;
    final stored = storedRes.data;

    for (final chat in stored) {
      if (chat.pending == 0) continue;
      try {
        await _replayChat(chat.chatId);
      } catch (error) {
        logger.e('KEPT: replay of one chat failed: $error');
      }
    }

    try {
      await _alignRows(stored);
    } catch (error) {
      logger.e('KEPT: chat rows could not be compared with the core: $error');
    }
  }

  Future<void> _replayChat(String chatId) async {
    final itemsRes = await cryptoCoreService.pendingItems(chatId);
    if (itemsRes is! CryptoCoreSuccess<List<CryptoCorePendingItem>>) return;
    final chat = await chatRepository.getChatById(chatId);
    // No row for the chat: nothing here could show the record.
    if (chat == null) return;

    for (final item in itemsRes.data) {
      if (_claimed.contains(item.receipt)) continue;
      try {
        switch (item.kind) {
          case CryptoCorePendingKind.receivedText:
          case CryptoCorePendingKind.sentText:
            await _replayText(chatId, item);
          case CryptoCorePendingKind.receivedFile:
            await _replayFile(chatId, item);
          case CryptoCorePendingKind.paired:
            await _savePairing(chatId, item.rowText, item.receipt);
        }
      } catch (error) {
        logger.e('KEPT: one kept result could not be saved: $error');
      }
    }
  }

  Future<void> _replayText(String chatId, CryptoCorePendingItem item) async {
    final isSent = item.kind == CryptoCorePendingKind.sentText;
    final existing = await messageDataRepository.textRowId(
      chatId: chatId,
      isSent: isSent,
      encryptedMessage: item.encryptedMessage,
    );
    if (existing != null) return _acknowledge(chatId, item.receipt);

    final textRes = await cryptoCoreService.openLocal(
      chatId: chatId,
      row: item.row,
      blob: item.seal,
    );
    // A seal that does not open now is kept for a later try, never written
    // as an unreadable row.
    if (textRes is! CryptoCoreSuccess<Uint8List>) return;
    await _saveText(
      chatId: chatId,
      isSent: isSent,
      encryptedMessage: item.encryptedMessage,
      text: utf8.decode(textRes.data),
      seal: item.seal,
      receipt: item.receipt,
    );
  }

  Future<void> _replayFile(String chatId, CryptoCorePendingItem item) async {
    final keptFileKey = base64Encode(item.seal);
    final containerPath = userFileStore.resolve(item.rowText);
    final row = await messageDataRepository.receivedFileRow(
      chatId: chatId,
      keptFileKey: keptFileKey,
    );
    if (row != null) {
      // Killed between the row and the rename: finish the rename, or point
      // the row back at the container.
      final target = userFileStore.resolve(row.encryptedMessage);
      var finalPath = target;
      if (!await File(target).exists()) {
        if (!await File(containerPath).exists()) {
          // Neither name is there any more (deleted as damaged, or by the
          // person's system): nothing is left to make durable or to keep a
          // key for.
          return _acknowledge(chatId, item.receipt);
        }
        try {
          await File(containerPath).rename(target);
        } on FileSystemException {
          finalPath = containerPath;
          await messageDataRepository.moveReceivedFileRow(
            chatId: chatId,
            keptFileKey: keptFileKey,
            storedPath: item.rowText,
          );
        }
      }
      // Also the case of a sync that failed the first time: the row is
      // there, the container has its name, only the acknowledgement waits.
      return _acknowledgeFile(chatId, item.receipt, finalPath);
    }
    if (!await File(containerPath).exists()) {
      // The container is gone (deleted as damaged, or by the person's
      // system): there is nothing left to keep a key for.
      return _acknowledge(chatId, item.receipt);
    }
    await _saveFile(
      chatId: chatId,
      receipt: item.receipt,
      keptFileKey: keptFileKey,
      containerPath: containerPath,
      innerName: item.name ?? path.basenameWithoutExtension(containerPath),
    );
  }

  /// A pairing the core completed while this phone's row still says
  /// "invited" (an interrupted handshake, also one from an older build) is
  /// marked connected. An invite state no row points at — its creation was
  /// killed before the row was written — is deleted; never one this process
  /// made, never a connected one, and only when the row was really read.
  Future<void> _alignRows(List<CryptoCoreStoredChat> stored) async {
    for (final chat in stored) {
      final row = await chatRepository.getChatById(chat.chatId);
      if (row == null) {
        if (!chat.isConnected && !_createdHere.contains(chat.chatId)) {
          logger.i('KEPT: deleting an invite state that has no row');
          await cryptoCoreService.deleteChat(chat.chatId);
        }
        continue;
      }
      if (chat.isConnected &&
          !row.didAcceptInvitation &&
          row.setupStatus == ChatSetupStatus.invited) {
        await chatRepository.updateChat(
          row.copyWith(setupStatus: ChatSetupStatus.connected),
        );
      }
    }
  }
}
