part of 'chat_general_data_list_cubit.dart';

class ChatGeneralDataListState {
  final StateStatus status;
  final List<ChatGeneralData>? chatList;
  final DefaultFailure? failure;

  /// Connected chats the core answered "verified" for. Only these show as
  /// checked: a chat missing from the set (not checked, unreadable, or
  /// added since the last read) shows as not checked — fail closed
  /// (security analysis round 1, 2026-12-21).
  final Set<String> verifiedChatIds;

  /// Each connected chat's post-quantum status, by chat id (missing when it
  /// could not be read).
  final Map<String, PqStatus> protectionOf;

  /// Chats whose one-time "compare the new number" offer is still to show.
  final Set<String> quantumCheckOfferIds;

  /// Chats whose quantum check the core withdrew (the partner's side of the
  /// protection was set up again): they say so, calmly, until the numbers
  /// are compared again.
  final Set<String> quantumRecheckIds;

  final StateStatus actionStatus;
  final ActionType actionType;
  final DefaultFailure? actionFailure;

  const ChatGeneralDataListState({
    required this.status,
    this.chatList,
    this.failure,
    this.verifiedChatIds = const {},
    this.protectionOf = const {},
    this.quantumCheckOfferIds = const {},
    this.quantumRecheckIds = const {},
    this.actionStatus = StateStatus.initial,
    this.actionType = ActionType.none,
    this.actionFailure,
  });

  ChatGeneralDataListState copyWith({
    StateStatus? status,
    List<ChatGeneralData>? chatList,
    DefaultFailure? failure,
    Set<String>? verifiedChatIds,
    Map<String, PqStatus>? protectionOf,
    Set<String>? quantumCheckOfferIds,
    Set<String>? quantumRecheckIds,
    StateStatus? actionStatus,
    ActionType? actionType,
    DefaultFailure? actionFailure,
  }) {
    return ChatGeneralDataListState(
      status: status ?? this.status,
      chatList: chatList ?? this.chatList,
      failure: failure ?? this.failure,
      verifiedChatIds: verifiedChatIds ?? this.verifiedChatIds,
      protectionOf: protectionOf ?? this.protectionOf,
      quantumCheckOfferIds: quantumCheckOfferIds ?? this.quantumCheckOfferIds,
      quantumRecheckIds: quantumRecheckIds ?? this.quantumRecheckIds,
      actionStatus: actionStatus ?? this.actionStatus,
      actionType: actionType ?? this.actionType,
      actionFailure: actionFailure ?? this.actionFailure,
    );
  }

  @override
  String toString() {
    return 'ChatGeneralDataListState(status: $status, chatList: $chatList, failure: $failure, verifiedChatIds: $verifiedChatIds, actionStatus: $actionStatus, actionType: $actionType, actionFailure: $actionFailure)';
  }
}
