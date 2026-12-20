part of 'chat_general_data_list_cubit.dart';

class ChatGeneralDataListState {
  final StateStatus status;
  final List<ChatGeneralData>? chatList;
  final DefaultFailure? failure;

  /// Connected chats whose safety number is not marked verified (or could
  /// not be read). Each shows an "unverified" mark until it is verified.
  final Set<String> unverifiedChatIds;

  /// Each connected chat's post-quantum status, by chat id (missing when it
  /// could not be read).
  final Map<String, PqStatus> protectionOf;

  /// Chats whose one-time "compare the new number" offer is still to show.
  final Set<String> quantumCheckOfferIds;

  final StateStatus actionStatus;
  final ActionType actionType;
  final DefaultFailure? actionFailure;

  const ChatGeneralDataListState({
    required this.status,
    this.chatList,
    this.failure,
    this.unverifiedChatIds = const {},
    this.protectionOf = const {},
    this.quantumCheckOfferIds = const {},
    this.actionStatus = StateStatus.initial,
    this.actionType = ActionType.none,
    this.actionFailure,
  });

  ChatGeneralDataListState copyWith({
    StateStatus? status,
    List<ChatGeneralData>? chatList,
    DefaultFailure? failure,
    Set<String>? unverifiedChatIds,
    Map<String, PqStatus>? protectionOf,
    Set<String>? quantumCheckOfferIds,
    StateStatus? actionStatus,
    ActionType? actionType,
    DefaultFailure? actionFailure,
  }) {
    return ChatGeneralDataListState(
      status: status ?? this.status,
      chatList: chatList ?? this.chatList,
      failure: failure ?? this.failure,
      unverifiedChatIds: unverifiedChatIds ?? this.unverifiedChatIds,
      protectionOf: protectionOf ?? this.protectionOf,
      quantumCheckOfferIds: quantumCheckOfferIds ?? this.quantumCheckOfferIds,
      actionStatus: actionStatus ?? this.actionStatus,
      actionType: actionType ?? this.actionType,
      actionFailure: actionFailure ?? this.actionFailure,
    );
  }

  @override
  String toString() {
    return 'ChatGeneralDataListState(status: $status, chatList: $chatList, failure: $failure, unverifiedChatIds: $unverifiedChatIds, actionStatus: $actionStatus, actionType: $actionType, actionFailure: $actionFailure)';
  }
}
