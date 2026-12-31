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
    this.stopFilesOf,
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
    // Any message or file, sent or opened, from any screen (Home, a link,
    // a shared file, the unlock replay) can move a chat's protection on or
    // make the core take a check back: the chips follow every history row,
    // not only the flows started from a person's page (security analysis
    // round 2, 2026-12-22).
    _newMessageSubscription = messageDataRepository.newMessageUpdates
        .listen((_) => unawaited(refreshVerification()));
  }

  final CryptoCoreService cryptoCoreService;

  final ChatGeneralDataListRepository chatRepository;
  final MessageDataRepository messageDataRepository;
  final UserFileStore userFileStore;

  /// Lets go of a chat's folder before it is deleted: nothing of that chat may
  /// be locked or opened any more ([FileQueueCubit.forgetChat]).
  final Future<void> Function(String chatId)? stopFilesOf;
  late final StreamSubscription<ChatGeneralDataListUpdated>
      _chatListUpdatesSubscription;
  late final StreamSubscription<AppDataErased> _appDataErasedSubscription;
  late final StreamSubscription<NewMessageAdded> _newMessageSubscription;

  /// Counts trust reads; a read whose list is older than the last one
  /// started is dropped.
  int _trustGeneration = 0;

  @override
  Future<void> close() {
    _chatListUpdatesSubscription.cancel();
    _appDataErasedSubscription.cancel();
    _newMessageSubscription.cancel();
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
      await _emitListWithTrust(chats, status: StateStatus.success);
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
      await _emitListWithTrust(chats);
    } catch (ex) {
      emit(
        state.copyWith(
          status: StateStatus.failed,
          failure: DefaultFailure(),
        ),
      );
    }
  }

  /// Shows [chats] with their trust. A trust read that a newer one overtook
  /// (an unmark and its refresh finished while this fetch was still reading
  /// the core) is dropped, as [refreshVerification] drops its own: the list
  /// is shown with the trust already in place, and trust is read once more
  /// for it. Before, the older answer was shown last and put a stale
  /// "checked" back (security analysis round 2, 2026-12-22).
  Future<void> _emitListWithTrust(
    List<ChatGeneralData> chats, {
    StateStatus? status,
  }) async {
    final generation = ++_trustGeneration;
    final trust = await _trustOf(chats);
    if (isClosed) return;
    if (generation != _trustGeneration) {
      emit(state.copyWith(status: status, chatList: chats));
      await refreshVerification();
      return;
    }
    emit(
      state.copyWith(
        status: status,
        chatList: chats,
        verifiedChatIds: trust.verified,
        protectionOf: trust.protection,
        quantumCheckOfferIds: trust.offers,
        picturesMismatchIds: trust.mismatches,
      ),
    );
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
        picturesMismatchIds: trust.mismatches,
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
        Set<String> mismatches,
      })> _trustOf(List<ChatGeneralData> chats) async {
    final verified = <String>{};
    final protection = <String, PqStatus>{};
    final offers = <String>{};
    final mismatches = <String>{};
    for (final chat in chats) {
      if (chat.setupStatus != ChatSetupStatus.connected) continue;
      final verifiedRes = await cryptoCoreService.isVerified(chat.chatId);
      final isVerified =
          verifiedRes is CryptoCoreSuccess<bool> && verifiedRes.data;
      if (isVerified) {
        verified.add(chat.chatId);
      } else {
        // The one case in which the core itself takes a check back: the
        // inviter's revealed secret did not match the invite this phone
        // accepted. It clears both checks, so only a chat that is not
        // checked is asked. (The other case the core has, answering a
        // partner who set the protection up again, can only happen before
        // the app offers the check at all; the person's own unmark needs
        // no telling.)
        final picturesRes = await cryptoCoreService.safetyPictures(chat.chatId);
        if (picturesRes is CryptoCoreSuccess<SafetyPictures> &&
            picturesRes.data.status == SafetyPicturesStatus.commitMismatch) {
          mismatches.add(chat.chatId);
        }
      }

      final statusRes = await cryptoCoreService.pqStatus(chat.chatId);
      if (statusRes is! CryptoCoreSuccess<PqStatus>) continue;
      final status = statusRes.data;
      protection[chat.chatId] = status;
      if (isQuantumCheckDue(status) &&
          !chatRepository.wasQuantumCheckOffered(chat.chatId)) {
        offers.add(chat.chatId);
      }
    }
    return (
      verified: verified,
      protection: protection,
      offers: offers,
      mismatches: mismatches,
    );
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
      await stopFilesOf?.call(chatId);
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
