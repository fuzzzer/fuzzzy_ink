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
  /// cannot.
  bool get needsQuantumCheck {
    final protection = this.protection;
    return isVerified &&
        safetyNumber?.version == 3 &&
        protection != null &&
        !protection.fromStart &&
        !protection.checked;
  }

  @override
  String toString() =>
      'SafetyNumberState(status: $status, safetyNumber: ${safetyNumber?.version}/${safetyNumber?.digits}, safetyPictures: ${safetyPictures?.status}/${safetyPictures?.indices}, isVerified: $isVerified, failure: $failure)';
}
