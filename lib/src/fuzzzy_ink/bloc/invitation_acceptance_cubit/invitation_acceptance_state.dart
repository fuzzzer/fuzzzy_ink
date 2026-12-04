part of 'invitation_acceptance_cubit.dart';

class InvitationAcceptanceState {
  final StateStatus status;
  final ChatGeneralData? chatData;
  final CryptoCoreAcceptance? generatedAcceptance;
  final ChatCreationFailure? failure;

  const InvitationAcceptanceState({
    required this.status,
    this.chatData,
    this.generatedAcceptance,
    this.failure,
  });

  InvitationAcceptanceState copyWith({
    StateStatus? status,
    ChatGeneralData? chatData,
    CryptoCoreAcceptance? generatedAcceptance,
    ChatCreationFailure? failure,
  }) {
    return InvitationAcceptanceState(
      status: status ?? this.status,
      chatData: chatData ?? this.chatData,
      generatedAcceptance: generatedAcceptance ?? this.generatedAcceptance,
      failure: failure ?? this.failure,
    );
  }

  @override
  String toString() {
    return 'InvitationAcceptanceState(status: $status, chatData: $chatData, generatedAcceptance: $generatedAcceptance, failure: $failure)';
  }
}

/// What [InvitationAcceptanceCubit.checkInvitation] found.
enum InvitationCheck {
  /// A good invite from someone new.
  good,

  /// A good invite from someone new, made by an older Fuzzzy Ink: no
  /// pictures for that chat, only the full number can check it.
  goodFromOlderApp,

  /// Cut off, changed or not an invite.
  damaged,

  /// Made by a newer Fuzzzy Ink ("Needs a newer Fuzzzy Ink").
  newerApp,

  /// An invite this phone made.
  ownInvitation,

  /// An invite this phone already accepted.
  alreadyConnected,
}
