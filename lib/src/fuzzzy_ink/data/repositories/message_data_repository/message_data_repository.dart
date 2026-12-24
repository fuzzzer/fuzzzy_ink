import 'dart:convert';
import 'dart:typed_data';
import 'package:fuzzzy_ink/lib.dart';

export 'events/events.dart';

/// A text row was refused because its seal could not be made (the store
/// locked in between, say): nothing was written.
class MessageNotSealed implements Exception {
  const MessageNotSealed(this.type);

  final CryptoCoreFailureType type;

  @override
  String toString() => 'MessageNotSealed($type)';
}

class MessageDataRepository {
  final MessageDataLocalDataSource localDataSource;
  final CryptoCoreService cryptoCoreService;

  Stream<NewMessageAdded> get newMessageUpdates =>
      fuzzyHub.on<NewMessageAdded>();

  MessageDataRepository({
    required this.localDataSource,
    required this.cryptoCoreService,
  });

  /// A text message's plaintext is sealed locally (0x20) under the chat's
  /// own history key before the row is written: under the ratchet a blob
  /// decrypts once and a sender can never decrypt its own output, so the
  /// seal is the only readable copy.
  ///
  /// [seal] is the seal the core made together with the message
  /// (`CryptoCoreService.decryptTextKept` / `encryptTextKept`): the row is
  /// written from it, with no second core call that a lock could stop. A
  /// text row is never written without a seal: when none is given and none
  /// can be made this throws [MessageNotSealed] and writes nothing.
  Future<int> addMessage(
    MessageData message, {
    bool notifyListeners = false,
    Uint8List? seal,
  }) async {
    final storedMessage = StoredMessageData()
      ..chatId = message.chatId
      ..isSent = message.isSent
      ..messageType = message.type.name
      ..encryptedMessage = message.encryptedMessage
      ..sealedPlaintext =
          seal != null ? base64Encode(seal) : await _sealPlaintext(message);

    final id = await localDataSource.addMessage(storedMessage);

    if (notifyListeners) {
      fuzzyHub.sendSignal(
        NewMessageAdded(
          message: message.copyWith(
            id: storedMessage.id,
            sentAt: storedMessage.sentAt,
          ),
        ),
      );
    }

    return id;
  }

  /// The id of [chatId]'s text row in that direction holding
  /// [encryptedMessage], or `null`: whether a message the core still keeps
  /// is already in the history.
  Future<int?> textRowId({
    required String chatId,
    required bool isSent,
    required String encryptedMessage,
  }) async {
    final row = await localDataSource.findTextRow(
      chatId: chatId,
      isSent: isSent,
      encryptedMessage: encryptedMessage,
    );
    return row?.id;
  }

  /// [chatId]'s received file row that keeps [keptFileKey], or `null`.
  Future<MessageData?> receivedFileRow({
    required String chatId,
    required String keptFileKey,
  }) async {
    final row = await localDataSource.findReceivedFileRow(
      chatId: chatId,
      keptFileKey: keptFileKey,
    );
    return row == null ? null : _openStored(row);
  }

  /// Points [chatId]'s received file row that keeps [keptFileKey] at
  /// [storedPath]: where its kept container really is.
  Future<void> moveReceivedFileRow({
    required String chatId,
    required String keptFileKey,
    required String storedPath,
  }) async {
    final row = await localDataSource.findReceivedFileRow(
      chatId: chatId,
      keptFileKey: keptFileKey,
    );
    if (row == null) return;
    row.encryptedMessage = storedPath;
    await localDataSource.updateMessage(row);
  }

  /// The chat a pasted message [blob] was already opened in, from this
  /// phone's own history (which keeps the text of every opened blob), or
  /// `null`. The core cannot say it for a protected message once its key is
  /// gone (`PQ_LAYER.md` §9.6).
  Future<String?> chatIdOfOpenedMessage(String blob) async {
    var compact = blob.replaceAll(RegExp(r'\s'), '');
    if (compact.startsWith(fuzzIdentificator)) {
      compact = compact.substring(fuzzIdentificator.length);
    }
    if (compact.isEmpty) return null;
    final row = await localDataSource.findReceivedTextRow(compact);
    return row?.chatId;
  }

  Future<List<MessageData>> getMessagesForChat(String chatId) async {
    final storedMessages = await localDataSource.getMessagesForChat(chatId);
    return Future.wait(storedMessages.map(_openStored));
  }

  Future<List<MessageData>> getMessagesForChatPaginated(
    String chatId, {
    required int pageSize,
    required int pageIndex,
  }) async {
    final storedMessages = await localDataSource.getMessagesForChatPaginated(
      chatId,
      pageSize: pageSize,
      pageIndex: pageIndex,
    );

    return Future.wait(storedMessages.map(_openStored));
  }

  /// The stored paths of the chat's file rows (sent and kept containers),
  /// without opening any seal.
  Future<List<String>> getFilePathsForChat(String chatId) async {
    final storedMessages = await localDataSource.getMessagesForChat(chatId);
    return [
      for (final stored in storedMessages)
        if (stored.messageType == MessageType.file.name)
          stored.encryptedMessage,
    ];
  }

  /// The stored paths of the chat's received file rows (the containers kept
  /// as they arrived), without opening any seal.
  Future<List<String>> getReceivedFilePathsForChat(String chatId) async {
    final storedMessages = await localDataSource.getMessagesForChat(chatId);
    return [
      for (final stored in storedMessages)
        if (stored.messageType == MessageType.file.name && !stored.isSent)
          stored.encryptedMessage,
    ];
  }

  /// What was received last from [chatId], without opening any seal: a text
  /// row's blob (without `Fuzz/`), a file row's stored path.
  Future<List<({bool isFile, String stored})>> newestReceived(
    String chatId, {
    required int limit,
  }) async {
    final rows = await localDataSource.newestReceivedRows(chatId, limit: limit);
    return [
      for (final row in rows)
        (
          isFile: row.messageType == MessageType.file.name,
          stored: row.encryptedMessage,
        ),
    ];
  }

  Future<void> deleteAllMessagesForChat(String chatId) async {
    await localDataSource.deleteAllMessagesForChat(chatId);
  }

  /// What a seal is bound to: the row's direction and its own `Fuzz/` blob
  /// text. A seal copied onto another row, or a row flipped between sent
  /// and received, no longer opens (security review 2026-10-22).
  static Uint8List _rowBinding({
    required bool isSent,
    required String encryptedMessage,
  }) {
    return Uint8List.fromList([
      if (isSent) 1 else 0,
      ...utf8.encode(encryptedMessage),
    ]);
  }

  /// A file row carries no text seal: a received file row keeps its sealed
  /// file key there instead (`PROTOCOL.md` §9.6). A text row whose seal
  /// cannot be made is not written: it would be unreadable for good.
  Future<String?> _sealPlaintext(MessageData message) async {
    if (!message.type.isText) return message.keptFileKey;

    final sealRes = await cryptoCoreService.sealLocal(
      chatId: message.chatId,
      row: _rowBinding(
        isSent: message.isSent,
        encryptedMessage: message.encryptedMessage,
      ),
      bytes: Uint8List.fromList(utf8.encode(message.decryptedMessage)),
    );

    if (sealRes is CryptoCoreFailure<Uint8List>) {
      logger.w('Failed to seal message plaintext: ${sealRes.type}');
      throw MessageNotSealed(sealRes.type);
    }

    return base64Encode((sealRes as CryptoCoreSuccess<Uint8List>).data);
  }

  /// Text rows open their seal; a file row keeps its stored path in both
  /// fields and, when received, its sealed file key. A missing or corrupt
  /// seal reads as an empty message flagged `isUnreadable` and is logged,
  /// never thrown.
  Future<MessageData> _openStored(StoredMessageData stored) async {
    if (stored.messageType != MessageType.text.name) {
      return MessageData.fromStored(
        stored,
        decryptedMessage: stored.encryptedMessage,
        keptFileKey: stored.sealedPlaintext,
      );
    }

    final plaintext = await _openSealedPlaintext(stored);

    return MessageData.fromStored(
      stored,
      decryptedMessage: plaintext ?? '',
      isUnreadable: plaintext == null,
    );
  }

  /// `null` when the seal is missing, malformed or will not open.
  Future<String?> _openSealedPlaintext(StoredMessageData stored) async {
    final sealedPlaintext = stored.sealedPlaintext;

    if (sealedPlaintext == null) {
      logger.w('Message ${stored.id} has no sealed plaintext');
      return null;
    }

    final Uint8List sealed;
    try {
      sealed = base64Decode(sealedPlaintext);
    } on FormatException {
      logger.w('Message ${stored.id} has a malformed sealed plaintext');
      return null;
    }

    final openRes = await cryptoCoreService.openLocal(
      chatId: stored.chatId,
      row: _rowBinding(
        isSent: stored.isSent,
        encryptedMessage: stored.encryptedMessage,
      ),
      blob: sealed,
    );

    if (openRes is CryptoCoreFailure<Uint8List>) {
      logger.w('Failed to open message ${stored.id}: ${openRes.type}');
      return null;
    }

    return utf8.decode((openRes as CryptoCoreSuccess<Uint8List>).data);
  }
}
