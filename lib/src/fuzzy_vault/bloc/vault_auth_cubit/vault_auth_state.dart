part of 'vault_auth_cubit.dart';

enum VaultAuthEnum {
  initial,
  noVault,

  /// The old vault is not yet in its private folder: nothing opens, and no
  /// new vault is offered, until a restart finishes the move.
  moveUnfinished,
  locked,
  unlocking,
  unlocked,
}

class VaultAuthState {
  const VaultAuthState({
    this.status = StateStatus.initial,
    this.authState = VaultAuthEnum.initial,
    this.masterKey,
    this.failureType,
    this.biometricEnabled = false,
    this.biometricInvalidated = false,
    this.biometricReset = false,
    this.biometricLegacy = false,
    this.usesOwnPassword = false,
    this.recoverable = false,
    this.recoveryKeyKept = false,
  });

  final StateStatus status;
  final VaultAuthEnum authState;
  final VaultKey? masterKey;
  final VaultFailureType? failureType;
  final bool biometricEnabled;
  final bool biometricInvalidated;

  /// One-shot: a biometric copy an older version made was dropped; the
  /// person turns quick unlock on again.
  final bool biometricReset;

  /// The biometric copy is one an older version made and kept for a single
  /// unlock, which replaces it with the quick-unlock secret.
  final bool biometricLegacy;

  /// The vault has its own password; otherwise the master password opens it.
  final bool usesOwnPassword;

  /// A vault with its own password that the recovery key can open (a copy
  /// sealed to the recovery lock is kept).
  final bool recoverable;

  /// A recovery key is kept, so a vault that gets its own password stays
  /// recoverable.
  final bool recoveryKeyKept;

  VaultAuthState copyWith({
    StateStatus? status,
    VaultAuthEnum? authState,
    VaultKey? masterKey,
    VaultFailureType? failureType,
    bool? biometricEnabled,
    bool? biometricInvalidated,
    bool? biometricReset,
    bool? biometricLegacy,
    bool? usesOwnPassword,
    bool? recoverable,
    bool? recoveryKeyKept,
    bool clearMasterKey = false,
  }) {
    return VaultAuthState(
      status: status ?? this.status,
      authState: authState ?? this.authState,
      masterKey: clearMasterKey ? null : masterKey ?? this.masterKey,
      failureType: failureType ??
          (status == StateStatus.success ? null : this.failureType),
      biometricEnabled: biometricEnabled ?? this.biometricEnabled,
      biometricInvalidated: biometricInvalidated ?? false,
      biometricReset: biometricReset ?? false,
      biometricLegacy: biometricLegacy ?? this.biometricLegacy,
      usesOwnPassword: usesOwnPassword ?? this.usesOwnPassword,
      recoverable: recoverable ?? this.recoverable,
      recoveryKeyKept: recoveryKeyKept ?? this.recoveryKeyKept,
    );
  }
}
