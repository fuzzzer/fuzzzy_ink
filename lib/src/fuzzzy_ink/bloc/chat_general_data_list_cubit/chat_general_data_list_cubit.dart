import 'dart:async';

import 'package:bloc/bloc.dart';
import 'package:fuzzzy_ink/lib.dart';

part 'chat_general_data_list_state.dart';

class ChatGeneralDataListCubit extends Cubit<ChatGeneralDataListState> {
  ChatGeneralDataListCubit({
    required this.cryptoCoreService,
    required this.chatRepository,
    required this.messageDataRepository,
    required this.userFileStore,
  }) : super(
          const ChatGeneralDataListState(
            status: StateStatus.initial,
          ),
        ) {
    _chatListUpdatesSubscription = chatRepository.chatListUpdates.listen((_) {
      _fetchChatsInBackground();
    });
    _appDataErasedSubscription =
        chatRepository.appDataErased.listen((_) => _startOver());
  }

  final CryptoCoreService cryptoCoreService;

  final ChatGeneralDataListRepository chatRepository;
  final MessageDataRepository messageDataRepository;
  final UserFileStore userFileStore;
  late final StreamSubscription<ChatGeneralDataListUpdated>
      _chatListUpdatesSubscription;
  late final StreamSubscription<AppDataErased> _appDataErasedSubscription;

  /// Counts trust reads; a read whose list is older than the last one
  /// started is dropped.
  int _trustGeneration = 0;

  @override
  Future<void> close() {
    _chatListUpdatesSubscription.cancel();
    _appDataErasedSubscription.cancel();
    return super.close();
  }

  /// After "Erase everything": nothing of the erased people stays in memory
  /// (their names, marks or a pending action); the list is read again from
  /// the storage, which is empty now.
  Future<void> _startOver() async {
    emit(const ChatGeneralDataListState(status: StateStatus.initial));
    await fetchChats();
  }

  Future<void> fetchChats() async {
    emit(state.copyWith(status: StateStatus.loading));

    try {
      final chats = await chatRepository.getAllChats();
      ++_trustGeneration;
      final trust = await _trustOf(chats);

      emit(
        state.copyWith(
          status: StateStatus.success,
          chatList: chats,
          verifiedChatIds: trust.verified,
          protectionOf: trust.protection,
          quantumCheckOfferIds: trust.offers,
        ),
      );
    } catch (ex) {
      emit(
        state.copyWith(
          status: StateStatus.failed,
          failure: DefaultFailure(),
        ),
      );
    }
  }

  Future<void> _fetchChatsInBackground() async {
    try {
      final chats = await chatRepository.getAllChats();
      ++_trustGeneration;
      final trust = await _trustOf(chats);

      emit(
        state.copyWith(
          chatList: chats,
          verifiedChatIds: trust.verified,
          protectionOf: trust.protection,
          quantumCheckOfferIds: trust.offers,
        ),
      );
    } catch (ex) {
      emit(
        state.copyWith(
          status: StateStatus.failed,
          failure: DefaultFailure(),
        ),
      );
    }
  }

  /// Re-reads every connected chat's verified flag and post-quantum status
  /// from the core: after a safety number is marked or unmarked, after an
  /// unlock, and after a message went out or was opened (a normal message
  /// carries the upgrade, so the status can change with any of them).
  Future<void> refreshVerification() async {
    final chats = state.chatList;
    if (chats == null) return;
    final generation = ++_trustGeneration;
    final trust = await _trustOf(chats);
    // A newer read (a fetch with a newly paired chat, say) started
    // meanwhile: its answer stands, never this older list's.
    if (isClosed || generation != _trustGeneration) return;
    emit(
      state.copyWith(
        verifiedChatIds: trust.verified,
        protectionOf: trust.protection,
        quantumCheckOfferIds: trust.offers,
      ),
    );
  }

  /// The one-time "compare the new number" offer of [chatId] was shown: it
  /// is remembered and never offered again (`PQ_LAYER.md` §11.5).
  Future<void> quantumCheckOffered(String chatId) async {
    await chatRepository.rememberQuantumCheckOffered(chatId);
    if (isClosed) return;
    emit(
      state.copyWith(
        quantumCheckOfferIds: {...state.quantumCheckOfferIds}..remove(chatId),
      ),
    );
  }

  Future<
      ({
        Set<String> verified,
        Map<String, PqStatus> protection,
        Set<String> offers,
      })> _trustOf(List<ChatGeneralData> chats) async {
    final verified = <String>{};
    final protection = <String, PqStatus>{};
    final offers = <String>{};
    for (final chat in chats) {
      if (chat.setupStatus != ChatSetupStatus.connected) continue;
      final verifiedRes = await cryptoCoreService.isVerified(chat.chatId);
      final isVerified =
          verifiedRes is CryptoCoreSuccess<bool> && verifiedRes.data;
      if (isVerified) verified.add(chat.chatId);

      final statusRes = await cryptoCoreService.pqStatus(chat.chatId);
      if (statusRes is! CryptoCoreSuccess<PqStatus>) continue;
      final status = statusRes.data;
      protection[chat.chatId] = status;
      if (isQuantumCheckDue(status) &&
          !chatRepository.wasQuantumCheckOffered(chat.chatId)) {
        offers.add(chat.chatId);
      }
    }
    return (verified: verified, protection: protection, offers: offers);
  }

  /// A chat that upgraded itself and is now fully protected, whose new
  /// number nobody compared yet: the one-time offer applies. A chat created
  /// protected is checked as usual instead.
  static bool isQuantumCheckDue(PqStatus status) =>
      status.state == PqChatState.protected &&
      !status.fromStart &&
      !status.checked;

  Future<void> deleteChat({
    required String chatId,
  }) async {
    emit(
      state.copyWith(
        actionStatus: StateStatus.loading,
        actionType: ActionType.delete,
      ),
    );

    try {
      final deleteRes = await cryptoCoreService.deleteChat(chatId);
      if (deleteRes is CryptoCoreFailure) {
        emit(
          state.copyWith(
            actionStatus: StateStatus.failed,
            actionType: ActionType.delete,
            actionFailure: DefaultFailure(),
          ),
        );
        return;
      }
      await chatRepository.deleteChat(chatId);
      await _deleteChatFilesAndMessages(chatId);

      final updatedChats =
          state.chatList?.where((chat) => chat.chatId != chatId).toList();

      emit(
        state.copyWith(
          chatList: updatedChats,
          actionStatus: StateStatus.success,
          actionType: ActionType.delete,
        ),
      );
    } catch (ex) {
      logger.e('ERROR: $ex');

      emit(
        state.copyWith(
          actionStatus: StateStatus.failed,
          actionType: ActionType.delete,
          actionFailure: DefaultFailure(),
        ),
      );
    }
  }

  /// The chat's sealed files go with it (its kept keys died with its state
  /// above), and so do its rows, which nothing can open any more.
  Future<void> _deleteChatFilesAndMessages(String chatId) async {
    final chatName = state.chatList
            ?.firstWhereOrNull((chat) => chat.chatId == chatId)
            ?.chatName ??
        '';
    await userFileStore.deleteChatFiles(
      chatName: chatName,
      chatId: chatId,
      storedPaths: await messageDataRepository.getFilePathsForChat(chatId),
    );
    await messageDataRepository.deleteAllMessagesForChat(chatId);
  }

  Future<void> updateChat({
    required ChatGeneralData chat,
  }) async {
    emit(
      state.copyWith(
        actionStatus: StateStatus.loading,
        actionType: ActionType.update,
      ),
    );

    try {
      await chatRepository.updateChat(chat);

      final updatedChats = state.chatList?.map((existingChat) {
        return existingChat.chatId == chat.chatId ? chat : existingChat;
      }).toList();

      emit(
        state.copyWith(
          chatList: updatedChats,
          actionStatus: StateStatus.success,
          actionType: ActionType.update,
        ),
      );
    } catch (ex) {
      logger.e('ERROR: $ex');

      emit(
        state.copyWith(
          actionStatus: StateStatus.failed,
          actionType: ActionType.update,
          actionFailure: DefaultFailure(),
        ),
      );
    }
  }

  void resetActionStatus() {
    emit(
      state.copyWith(
        actionStatus: StateStatus.initial,
        actionType: ActionType.none,
      ),
    );
  }
}
