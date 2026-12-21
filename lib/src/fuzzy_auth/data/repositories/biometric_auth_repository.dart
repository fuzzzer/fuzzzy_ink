// ignore_for_file: avoid_redundant_argument_values

import 'dart:convert';

import 'package:biometric_storage/biometric_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fuzzzy_ink/lib.dart';

enum BiometricScope { chat, vault }

extension on BiometricScope {
  String get _flagKey => 'biometric_enabled_$name';

  /// Written with every copy made under [biometricKeyVersion].
  String get _versionKey => 'biometric_key_version_$name';

  /// Where the quick-unlock wrap is kept (base64), beside the other key
  /// wraps: the store's key (chat) or the safe's key (vault) under the
  /// random secret the biometric storage holds (`PROTOCOL.md` §10.2a).
  /// Deleting it ends the copy, with no biometric prompt.
  String get _wrapKey => 'quick_unlock_wrap_$name';

  /// The biometric-gated item that holds the quick-unlock secret. A name no
  /// older build used: the items of older builds held a password and are
  /// never read again, only deleted ([_legacyStorageNames]).
  String get _storageName => 'fuzzy_quick_unlock_secret_$name';

  /// The items older builds kept a password in.
  List<String> get _legacyStorageNames => [
        'fuzzy_biometric_password_$name',
        'fuzzy_biometric_password_v2_$name',
      ];

  /// Set while old copies still have to be deleted; cleared once they are
  /// gone, so a failed delete is tried again at the next start.
  String get _legacyCleanupKey => 'biometric_legacy_cleanup_$name';
}

/// Copies written before this version held the master or the safe's
/// password itself (and before version 2, on Android, sat under a key that
/// also accepted the device PIN). From this version on the biometric
/// storage holds a random secret that opens one key wrap on this device and
/// nothing else (security analysis round 1, 2026-12-21).
@visibleForTesting
const biometricKeyVersion = '3';

bool get _isAndroid => defaultTargetPlatform == TargetPlatform.android;

/// The system fingerprint / Face ID prompt in the app's language (T-0413).
/// Chats reuse the unlock screen's title; the Android cancel button reuses
/// the dialogs' Cancel.
@visibleForTesting
PromptInfo biometricPromptInfo(
  BiometricScope scope,
  FuzzzyInkLocalizations localizations,
) {
  final accessTitle = switch (scope) {
    BiometricScope.chat => localizations.biometricUnlockChats,
    BiometricScope.vault => localizations.biometricUnlockVault,
  };
  final darwinPromptInfo = IosPromptInfo(
    saveTitle: localizations.biometricSavePassword,
    accessTitle: accessTitle,
  );
  return PromptInfo(
    iosPromptInfo: darwinPromptInfo,
    macOsPromptInfo: darwinPromptInfo,
    androidPromptInfo: AndroidPromptInfo(
      title: switch (scope) {
        BiometricScope.chat => localizations.chatUnlockTitle,
        BiometricScope.vault => localizations.biometricUnlockVaultTitle,
      },
      subtitle: accessTitle,
      negativeButton: localizations.cancel,
    ),
  );
}

class BiometricAuthRepository {
  BiometricAuthRepository({
    FlutterSecureStorage? secureStorage,
    BiometricStorage? biometricStorage,
    InkDeviceChannel device = const InkDeviceChannel(),
  })  : _secureStorage = secureStorage ??
            const FlutterSecureStorage(
              aOptions: secureStorageAndroidOptions,
              iOptions: secureStorageIosOptions,
              mOptions: secureStorageMacOsOptions,
            ),
        _biometricStorage = biometricStorage ?? BiometricStorage(),
        _device = device;

  final FlutterSecureStorage _secureStorage;
  final BiometricStorage _biometricStorage;
  final InkDeviceChannel _device;

  /// Strong biometrics are there and enrolled. On iOS and macOS the
  /// plugin's own check also passes with only a passcode (it asks for
  /// "device owner" authentication), which offered the fingerprint step on a
  /// phone with no face or finger enrolled (QA 2026-10-26), so Face ID /
  /// Touch ID enrolment is asked natively as well.
  Future<bool> canUseBiometrics() async {
    final response = await _biometricStorage.canAuthenticate();
    logger.i('BiometricStorage.canAuthenticate -> $response');
    if (response != CanAuthenticateResponse.success) return false;
    if (!InkDeviceChannel.isAvailable) return true;
    try {
      return await _device.hasStrongBiometrics();
    } on PlatformException catch (e) {
      logger.w('Biometric enrolment unknown: ${e.code}');
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  BiometricKind? _kind;

  /// Which quick unlock the device has (Face ID, Touch ID, a fingerprint
  /// reader…), asked once. Never throws: [BiometricKind.other] when the
  /// platform does not say.
  Future<BiometricKind> biometricKind() async {
    final known = _kind;
    if (known != null) return known;
    if (!InkDeviceChannel.hasBiometricKind) return _kind = BiometricKind.other;
    try {
      return _kind = BiometricKind.fromName(await _device.biometricKind());
    } on PlatformException catch (e) {
      logger.w('Biometric kind unknown: ${e.code}');
    } on MissingPluginException {
      // An older runner without the call.
    }
    return BiometricKind.other;
  }

  /// A copy made before [biometricKeyVersion] is dropped here first, so it
  /// reads as disabled and the user falls back to the password.
  Future<bool> isEnabled(BiometricScope scope) async {
    await discardOutdatedCopy(scope);
    final value = await _secureStorage.read(key: scope._flagKey);
    return value == 'true';
  }

  /// One-time upgrade, on every platform: a copy made before
  /// [biometricKeyVersion] held a password. It is never read again: the
  /// scope is turned off, the old items are deleted, and the user turns
  /// biometrics on again once. Returns whether a copy was dropped. Old
  /// items whose delete failed are deleted on a later call (the next
  /// start). Never throws.
  Future<bool> discardOutdatedCopy(BiometricScope scope) async {
    await _retryLegacyCleanup(scope);
    try {
      if (await _secureStorage.read(key: scope._flagKey) != 'true') {
        return false;
      }
      if (await _secureStorage.read(key: scope._versionKey) ==
          biometricKeyVersion) {
        return false;
      }
      logger.i('Biometric copy predates the quick-unlock secret: $scope');
      // Noted before the flag goes, so the clean-up is never forgotten.
      await _secureStorage.write(key: scope._legacyCleanupKey, value: 'true');
      await _secureStorage.deleteIfPresent(scope._flagKey);
    } catch (e) {
      logger.w('Outdated biometric copy not checked: scope=$scope, $e');
      return false;
    }
    // The flag is gone, so the old copy is never read again; deleting its
    // file and key is clean-up.
    await _deleteLegacyCopies(scope);
    return true;
  }

  Future<void> _retryLegacyCleanup(BiometricScope scope) async {
    try {
      if (await _secureStorage.read(key: scope._legacyCleanupKey) != 'true') {
        return;
      }
    } catch (e) {
      logger.w('Outdated biometric clean-up not checked: scope=$scope, $e');
      return;
    }
    await _deleteLegacyCopies(scope);
  }

  /// Deletes the old copies' files and keys, then the pending note; on
  /// failure the note stays for the next try.
  Future<void> _deleteLegacyCopies(BiometricScope scope) async {
    try {
      for (final name in scope._legacyStorageNames) {
        final legacy = await _biometricStorage.getStorage(
          name,
          options: storageOptions,
        );
        await legacy.delete();
      }
      await _secureStorage.deleteIfPresent(scope._legacyCleanupKey);
    } catch (e) {
      logger.w('Outdated biometric copy not deleted: scope=$scope, $e');
    }
  }

  /// Keeps the quick-unlock [copy] the core just made: its wrap beside the
  /// other key wraps, its secret behind the device's biometrics. Never a
  /// password. Never throws. On Android a key that needs strong biometrics
  /// on every use cannot be made while none is enrolled — the case of a
  /// device with only weak (class 2) biometrics, which `canAuthenticate`
  /// still reports as available — so a failure there that is not the
  /// prompt's own error is [BiometricEnableResult.notStrongEnough]. A copy
  /// that was not fully kept leaves no wrap behind.
  Future<BiometricEnableResult> enable(
    BiometricScope scope,
    CryptoCoreQuickUnlock copy,
  ) async {
    logger.i('Biometric enable: scope=$scope');
    try {
      // The flag goes first: a half-made copy is never offered.
      await _secureStorage.deleteIfPresent(scope._flagKey);
      await _secureStorage.write(
        key: scope._wrapKey,
        value: base64Encode(copy.wrap),
      );
    } catch (e) {
      logger.w('Quick-unlock wrap not saved: scope=$scope, $e');
      await _dropWrap(scope);
      return BiometricEnableResult.failed;
    }
    try {
      final storage = await _openStorage(scope);
      await storage.write(copy.secret);
    } on AuthException catch (e) {
      logger.w('Biometric enable refused: scope=$scope, ${e.code}');
      await _dropWrap(scope);
      return switch (e.code) {
        AuthExceptionCode.userCanceled ||
        AuthExceptionCode.canceled ||
        AuthExceptionCode.timeout =>
          BiometricEnableResult.cancelled,
        _ => BiometricEnableResult.failed,
      };
    } catch (e) {
      logger.w('Biometric enable failed: scope=$scope, $e');
      await _dropWrap(scope);
      return _isAndroid
          ? BiometricEnableResult.notStrongEnough
          : BiometricEnableResult.failed;
    }
    try {
      await _secureStorage.write(
        key: scope._versionKey,
        value: biometricKeyVersion,
      );
      await _secureStorage.write(key: scope._flagKey, value: 'true');
    } catch (e) {
      logger.w('Biometric flag not saved: scope=$scope, $e');
      await _dropWrap(scope);
      return BiometricEnableResult.failed;
    }
    logger.i('Biometric enabled: scope=$scope');
    return BiometricEnableResult.enabled;
  }

  Future<void> _dropWrap(BiometricScope scope) async {
    try {
      await _secureStorage.deleteIfPresent(scope._wrapKey);
    } catch (e) {
      logger.w('Quick-unlock wrap not deleted: scope=$scope, $e');
    }
  }

  /// Never throws. A missing wrap (no prompt is shown then), or a missing
  /// secret — the plugin deletes one whose key a new enrolment invalidated
  /// (Android), or the Keychain no longer returns it (`biometryCurrentSet`,
  /// iOS/macOS) — is [BiometricCopyGone]; a cancel, a sensor lockout or any
  /// other error is [BiometricNotRead].
  Future<BiometricRead> readSecret(BiometricScope scope) async {
    logger.i('Biometric read: scope=$scope');
    try {
      final stored = await _secureStorage.read(key: scope._wrapKey);
      if (stored == null) return const BiometricCopyGone();
      final Uint8List wrap;
      try {
        wrap = base64Decode(stored);
      } on FormatException {
        return const BiometricCopyGone();
      }
      final storage = await _openStorage(scope);
      final value = await storage.read();
      logger.i('Biometric read done: scope=$scope, hasValue=${value != null}');
      return value == null
          ? const BiometricCopyGone()
          : BiometricSecret(secret: value, wrap: wrap);
    } catch (e) {
      logger.w('Biometric read did not unlock: scope=$scope, $e');
      return const BiometricNotRead();
    }
  }

  /// Ends the copy. The wrap goes first and its delete is awaited (it needs
  /// no biometric prompt and its failure is the caller's to see): without
  /// the wrap the secret opens nothing, so a biometric item that cannot be
  /// deleted afterwards is no usable copy.
  Future<void> disable(BiometricScope scope) async {
    await _secureStorage.deleteIfPresent(scope._wrapKey);
    await _secureStorage.deleteIfPresent(scope._flagKey);
    try {
      final storage = await _openStorage(scope);
      await storage.delete();
    } catch (_) {
      // Storage may already be cleared or biometrics unavailable; ignore.
    }
  }

  Future<BiometricStorageFile> _openStorage(BiometricScope scope) {
    return _biometricStorage.getStorage(
      scope._storageName,
      options: storageOptions,
      promptInfo: biometricPromptInfo(scope, currentContextLocalization),
    );
  }

  /// `-1`: a biometric prompt on every read, strong biometrics only. Android
  /// makes the key with `AUTH_BIOMETRIC_STRONG` and timeout 0 (a positive
  /// value would also accept the device PIN and leave a no-prompt window);
  /// iOS/macOS get no Touch ID / Face ID reuse window.
  @visibleForTesting
  static final storageOptions = StorageFileInitOptions(
    authenticationValidityDurationSeconds: -1,
    androidBiometricOnly: true,
    darwinBiometricOnly: true,
  );
}
