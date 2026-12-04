part of 'safety_number_cubit.dart';

class SafetyNumberState {
  final StateStatus status;

  /// The digits and the version of the computation that produced them; the
  /// page shows both.
  final SafetyNumber? safetyNumber;

  /// The safety pictures (safety check version 2): their status and, when
  /// ready, the 4 indices. The picture screen shows them.
  final SafetyPictures? safetyPictures;
  final bool isVerified;
  final DefaultFailure? failure;

  const SafetyNumberState({
    required this.status,
    this.safetyNumber,
    this.safetyPictures,
    this.isVerified = false,
    this.failure,
  });

  SafetyNumberState copyWith({
    StateStatus? status,
    SafetyNumber? safetyNumber,
    SafetyPictures? safetyPictures,
    bool? isVerified,
    DefaultFailure? failure,
  }) {
    return SafetyNumberState(
      status: status ?? this.status,
      safetyNumber: safetyNumber ?? this.safetyNumber,
      safetyPictures: safetyPictures ?? this.safetyPictures,
      isVerified: isVerified ?? this.isVerified,
      failure: failure ?? this.failure,
    );
  }

  @override
  String toString() =>
      'SafetyNumberState(status: $status, safetyNumber: ${safetyNumber?.version}/${safetyNumber?.digits}, safetyPictures: ${safetyPictures?.status}/${safetyPictures?.indices}, isVerified: $isVerified, failure: $failure)';
}
