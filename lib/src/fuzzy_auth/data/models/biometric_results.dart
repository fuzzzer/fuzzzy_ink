import 'dart:typed_data';

/// What reading a quick-unlock copy gave.
sealed class BiometricRead {
  const BiometricRead();
}

/// The random [secret] the device released after its fingerprint or face
/// check and the key [wrap] it opens. Never a password.
final class BiometricSecret extends BiometricRead {
  const BiometricSecret({required this.secret, required this.wrap});

  final String secret;
  final Uint8List wrap;
}

/// The password a copy made by an older version held, released after the
/// fingerprint or face check. Read for one unlock only, which replaces the
/// copy with a [BiometricSecret] one; never stored again.
final class BiometricLegacyPassword extends BiometricRead {
  const BiometricLegacyPassword(this.password);

  final String password;
}

/// The copy no longer exists: a new fingerprint or face invalidated its key,
/// its wrap is gone, or nothing was stored. Only this — and a copy that no
/// longer opens — turns biometric unlock off.
final class BiometricCopyGone extends BiometricRead {
  const BiometricCopyGone();
}

/// Nothing was read — the prompt was cancelled, too many tries locked the
/// sensor, or it failed — but the copy is still there: the setting stays and
/// the user types the password.
final class BiometricNotRead extends BiometricRead {
  const BiometricNotRead();
}

/// The outcome of turning biometric unlock on.
enum BiometricEnableResult {
  enabled,

  /// The caller's own password check failed; the repository never answers
  /// this.
  wrongPassword,

  /// The prompt was cancelled or timed out.
  cancelled,

  /// Android could not make a key for strong biometrics: the device has only
  /// weak (class 2) biometrics, or none of its strong ones is enrolled.
  notStrongEnough,

  failed,
}
