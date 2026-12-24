import 'package:fuzzzy_ink/lib.dart';
import 'package:isar_community/isar.dart';

class MessageDataLocalDataSource {
  final Isar isar;

  MessageDataLocalDataSource({required this.isar});

  Future<int> addMessage(StoredMessageData messageData) async {
    return await isar.writeTxn<int>(() async {
      return await isar.storedMessageDatas.put(messageData);
    });
  }

  Future<List<StoredMessageData>> getMessagesForChat(String chatId) async {
    return await isar.storedMessageDatas
        .filter()
        .chatIdEqualTo(chatId)
        .sortBySentAt()
        .findAll();
  }

  Future<List<StoredMessageData>> getMessagesForChatPaginated(
    String chatId, {
    required int pageSize,
    required int pageIndex,
  }) async {
    final offset = pageIndex * pageSize;

    return await isar.storedMessageDatas
        .filter()
        .chatIdEqualTo(chatId)
        .sortBySentAtDesc()
        .offset(offset)
        .limit(pageSize)
        .findAll();
  }

  /// The first received text row that holds [encryptedMessage] (the blob
  /// without `Fuzz/`), or `null`.
  Future<StoredMessageData?> findReceivedTextRow(String encryptedMessage) {
    return isar.storedMessageDatas
        .filter()
        .encryptedMessageEqualTo(encryptedMessage)
        .and()
        .isSentEqualTo(false)
        .and()
        .messageTypeEqualTo(MessageType.text.name)
        .findFirst();
  }

  /// The [limit] received rows of [chatId] written last, newest first.
  Future<List<StoredMessageData>> newestReceivedRows(
    String chatId, {
    required int limit,
  }) {
    return isar.storedMessageDatas
        .where(sort: Sort.desc)
        .anyId()
        .filter()
        .chatIdEqualTo(chatId)
        .and()
        .isSentEqualTo(false)
        .limit(limit)
        .findAll();
  }

  /// The first text row of [chatId] in that direction that holds
  /// [encryptedMessage] (the blob without `Fuzz/`), or `null`.
  Future<StoredMessageData?> findTextRow({
    required String chatId,
    required bool isSent,
    required String encryptedMessage,
  }) {
    return isar.storedMessageDatas
        .filter()
        .chatIdEqualTo(chatId)
        .and()
        .encryptedMessageEqualTo(encryptedMessage)
        .and()
        .isSentEqualTo(isSent)
        .and()
        .messageTypeEqualTo(MessageType.text.name)
        .findFirst();
  }

  /// The received file row of [chatId] that keeps [keptFileKey] (the sealed
  /// file key, base64), or `null`.
  Future<StoredMessageData?> findReceivedFileRow({
    required String chatId,
    required String keptFileKey,
  }) {
    return isar.storedMessageDatas
        .filter()
        .chatIdEqualTo(chatId)
        .and()
        .sealedPlaintextEqualTo(keptFileKey)
        .and()
        .isSentEqualTo(false)
        .and()
        .messageTypeEqualTo(MessageType.file.name)
        .findFirst();
  }

  Future<int> updateMessage(StoredMessageData messageData) async {
    return await isar.writeTxn<int>(() async {
      return await isar.storedMessageDatas.put(messageData);
    });
  }

  Future<void> deleteAllMessagesForChat(String chatId) async {
    final messages = await getMessagesForChat(chatId);
    await isar.writeTxn(() async {
      for (final message in messages) {
        await isar.storedMessageDatas.delete(message.id);
      }
    });
  }
}
