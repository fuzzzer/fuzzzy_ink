part of 'master_password_recovery_cubit.dart';

class MasterPasswordRecoveryState {
  const MasterPasswordRecoveryState({
    this.status = StateStatus.initial,
    this.emptyPassword = false,
    this.failureType,
  });

  final StateStatus status;

  /// Nothing was typed as the new password; the page's button is off then,
  /// so this is a second line.
  final bool emptyPassword;

  /// `corrupt`: a typo in the key; `wrongPassword`: a key that does not open
  /// this device (or none was saved).
  final CryptoCoreFailureType? failureType;
}
