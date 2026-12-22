import 'package:fuzzzy_ink/lib.dart';

export 'events/events.dart';

class ChatGeneralDataListRepository {
  final ChatGeneralDataLocalDataSource localDataSource;
  final PairedAcceptanceLocalDataSource pairedAcceptanceDataSource;
  final QuantumCheckOfferLocalDataSource quantumCheckOfferDataSource;

  Stream<ChatGeneralDataListUpdated> get chatListUpdates =>
      fuzzyHub.on<ChatGeneralDataListUpdated>();

  /// "Erase everything" emptied the storage: the list starts over.
  Stream<AppDataErased> get appDataErased => fuzzyHub.on<AppDataErased>();

  ChatGeneralDataListRepository({
    required this.localDataSource,
    required this.pairedAcceptanceDataSource,
    required this.quantumCheckOfferDataSource,
  });

  Future<List<ChatGeneralData>> getAllChats() async {
    return (await localDataSource.getAllChats())
        .map(
          ChatGeneralData.fromStored,
        )
        .toList();
  }

  Future<void> addChat(ChatGeneralData chat) async {
    final storedChatGeneralData = StoredChatGeneralData()
      ..chatId = chat.chatId
      ..chatName = chat.chatName
      ..setupStatus = chat.setupStatus
      ..didAcceptInvitation = chat.didAcceptInvitation;

    await localDataSource.addChat(
      storedChatGeneralData,
    );

    fuzzyHub.sendSignal(ChatGeneralDataListUpdated());
  }

  Future<ChatGeneralData?> getChatById(String chatId) async {
    final storedChat = await localDataSource.getChatById(chatId);
    if (storedChat != null) {
      return ChatGeneralData.fromStored(storedChat);
    }
    return null;
  }

  Future<ChatGeneralData?> getChatByName(String name) async {
    final storedChat = await localDataSource.getChatByName(name);
    if (storedChat != null) {
      return ChatGeneralData.fromStored(storedChat);
    }
    return null;
  }

  Future<void> updateChat(ChatGeneralData chat) async {
    final storedGeneralChatData =
        await localDataSource.getChatById(chat.chatId);

    if (storedGeneralChatData != null) {
      storedGeneralChatData
        ..chatName = chat.chatName
        ..setupStatus = chat.setupStatus
        ..didAcceptInvitation = chat.didAcceptInvitation;

      await localDataSource.updateChat(storedGeneralChatData);
    }

    fuzzyHub.sendSignal(ChatGeneralDataListUpdated());
  }

  Future<void> deleteChat(String chatId) async {
    await localDataSource.deleteChat(chatId);
    await pairedAcceptanceDataSource.delete(chatId);
    await quantumCheckOfferDataSource.delete(chatId);

    fuzzyHub.sendSignal(ChatGeneralDataListUpdated());
  }

  /// Remembers the acceptance that completed [chatId]'s pairing.
  Future<void> rememberPairedAcceptance(String chatId, String acceptance) =>
      pairedAcceptanceDataSource.write(chatId, _compact(acceptance));

  /// Whether [acceptance] is the one that completed [chatId]'s pairing. False
  /// when none was remembered: a different acceptance is then assumed.
  Future<bool> isPairedAcceptance(String chatId, String acceptance) async =>
      pairedAcceptanceDataSource.read(chatId) == _compact(acceptance);

  /// Whether [chatId]'s one-time "compare the new number" offer was shown.
  bool wasQuantumCheckOffered(String chatId) =>
      quantumCheckOfferDataSource.wasOffered(chatId);

  /// The offer was shown: it is not shown again.
  Future<void> rememberQuantumCheckOffered(String chatId) =>
      quantumCheckOfferDataSource.markOffered(chatId);

  /// Follows [chatId]'s quantum check as the core reports it ([checked]),
  /// and answers whether a check that was in place has gone without the
  /// person taking it back: the core withdraws it when the partner's side
  /// of the protection is set up again, and the app must not stay silent
  /// about that (security analysis round 2, 2026-12-22).
  Future<bool> followQuantumCheck(
    String chatId, {
    required bool checked,
  }) async {
    if (checked) {
      if (!quantumCheckOfferDataSource.wasChecked(chatId) ||
          quantumCheckOfferDataSource.needsRecheck(chatId)) {
        await quantumCheckOfferDataSource.markChecked(chatId);
      }
      return false;
    }
    if (quantumCheckOfferDataSource.wasChecked(chatId)) {
      await quantumCheckOfferDataSource.markRecheckNeeded(chatId);
    }
    return quantumCheckOfferDataSource.needsRecheck(chatId);
  }

  /// The person marked [chatId] as not checked themselves: a missing check
  /// is then nothing to warn about.
  Future<void> forgetQuantumCheck(String chatId) =>
      quantumCheckOfferDataSource.forgetChecked(chatId);

  /// Whether a reply that completed [chatId]'s pairing was remembered at
  /// all. Not for a pairing repaired from an older build's half-finished
  /// handshake, nor for one made before replies were remembered.
  bool hasPairedAcceptance(String chatId) =>
      pairedAcceptanceDataSource.read(chatId) != null;

  /// The core ignores whitespace inside a blob (PROTOCOL.md §6.1).
  static String _compact(String blob) => blob.replaceAll(RegExp(r'\s'), '');
}
