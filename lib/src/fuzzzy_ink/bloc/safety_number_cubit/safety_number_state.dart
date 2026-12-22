part of 'safety_number_cubit.dart';

class SafetyNumberState {
  final StateStatus status;

  /// The digits and the version of the computation that produced them; the
  /// page shows both.
  final SafetyNumber? safetyNumber;

  /// The safety pictures (safety check version 2): their status and, when
  /// ready, the 4 indices. The picture screen shows them.
  final SafetyPictures? safetyPictures;

  /// The pictures could not be read; the number still shows.
  final bool picturesFailed;
  final bool isVerified;

  /// The chat's post-quantum status, for the words under the number and the
  /// one quantum re-check; `null` if it could not be read.
  final PqStatus? protection;

  /// The person tapped "Different pictures" on this visit (not saved).
  final bool picturesDifferent;

  /// The person said the inviter already sent a message (not saved).
  final bool saidMessageSent;
  final DefaultFailure? failure;

  const SafetyNumberState({
    required this.status,
    this.safetyNumber,
    this.safetyPictures,
    this.picturesFailed = false,
    this.isVerified = false,
    this.protection,
    this.picturesDifferent = false,
    this.saidMessageSent = false,
    this.failure,
  });

  SafetyNumberState copyWith({
    StateStatus? status,
    SafetyNumber? safetyNumber,
    SafetyPictures? safetyPictures,
    bool? picturesFailed,
    bool? isVerified,
    PqStatus? protection,
    bool? picturesDifferent,
    bool? saidMessageSent,
    DefaultFailure? failure,
  }) {
    return SafetyNumberState(
      status: status ?? this.status,
      safetyNumber: safetyNumber ?? this.safetyNumber,
      safetyPictures: safetyPictures ?? this.safetyPictures,
      picturesFailed: picturesFailed ?? this.picturesFailed,
      isVerified: isVerified ?? this.isVerified,
      protection: protection ?? this.protection,
      picturesDifferent: picturesDifferent ?? this.picturesDifferent,
      saidMessageSent: saidMessageSent ?? this.saidMessageSent,
      failure: failure ?? this.failure,
    );
  }

  /// A chat that turned quantum protection on after it was checked: the
  /// check covered who the person is, not the new keys. Comparing the
  /// version 3 number confirms them (`PQ_LAYER.md` §11.5); the pictures
  /// cannot. Only once the chat is [PqChatState.protected]: before that
  /// the partner's phone may still show version 1, and a compare would be a
  /// sure false mismatch (security analysis round 1, 2026-12-21).
  bool get needsQuantumCheck {
    final protection = this.protection;
    return isVerified &&
        safetyNumber?.version == 3 &&
        protection != null &&
        protection.state == PqChatState.protected &&
        !protection.fromStart &&
        !protection.checked;
  }

  /// A chat that turned protection on here, while the partner's phone has
  /// not switched yet: it shows the new number only after it opens one of
  /// this phone's new messages, so the compare waits. For a chat never
  /// checked as much as for a checked one: this phone shows version 3 and
  /// the partner's version 1, a sure mismatch, and "Different numbers"
  /// leads to Remove (security analysis round 2, 2026-12-22).
  bool get waitsForPartnerNumber {
    final protection = this.protection;
    return safetyNumber?.version == 3 &&
        protection != null &&
        protection.state != PqChatState.protected &&
        !protection.fromStart &&
        !protection.checked;
  }

  /// The digits are version 3 but the chat's protection could not be read:
  /// the screen claims nothing it cannot back (no "checked before", no
  /// Same) and uses the strict wording.
  bool get protectionUnknown =>
      protection == null && safetyNumber?.version == 3;

  @override
  String toString() =>
      'SafetyNumberState(status: $status, safetyNumber: ${safetyNumber?.version}/${safetyNumber?.digits}, safetyPictures: ${safetyPictures?.status}/${safetyPictures?.indices}, isVerified: $isVerified, failure: $failure)';
}
