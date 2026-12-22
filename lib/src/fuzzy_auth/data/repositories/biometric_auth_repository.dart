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
  /// older build used: the items of older builds held a password
  /// ([_legacyStorageNames]).
  String get _storageName => 'fuzzy_quick_unlock_secret_$name';

  /// The one old item that sat behind strong, every-use biometrics: on
  /// Android the copies of version 2, elsewhere every copy. It is read for
  /// one unlock that makes the new copy ([_legacyConvertKey]).
  String get _legacyReadableName => _isAndroid
      ? 'fuzzy_biometric_password_v2_$name'
      : 'fuzzy_biometric_password_$name';

  /// Set while an old copy waits for the one unlock that converts it.
  /// Independent of [_flagKey], which [BiometricAuthRepository.enable]
  /// clears first: an interrupted conversion still finds the old copy.
  String get _legacyConvertKey => 'biometric_legacy_convert_$name';

  /// When the old copy stops waiting, as milliseconds since the epoch on
  /// the device's date ([BiometricAuthRepository.legacyCopyKeptFor] after
  /// this build first found it).
  String get _legacyUntilKey => 'biometric_legacy_convert_until_$name';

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

/// What the update found where an older build kept its copy.
enum OutdatedBiometricCopy {
  /// Nothing older than [biometricKeyVersion] is there.
  none,

  /// A copy under the old, weaker Android key was deleted unread; the
  /// person turns quick unlock on again.
  dropped,

  /// A copy behind strong biometrics is kept for one more unlock, which
  /// replaces it with the quick-unlock secret
  /// ([BiometricAuthRepository.readLegacyPassword]).
  kept,
}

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
    DateTime Function()? now,
  })  : _now = now ?? DateTime.now,
        _secureStorage = secureStorage ??
            const FlutterSecureStorage(
              aOptions: secureStorageAndroidOptions,
              iOptions: secureStorageIosOptions,
              mOptions: secureStorageMacOsOptions,
            ),
        _biometricStorage = biometricStorage ?? BiometricStorage(),
        _device = device;

  /// How long a copy an older build made may wait for its one converting
  /// unlock. It holds a password, so it must not wait without end: the
  /// safe's copy in particular is only reached by opening the safe, which
  /// some people never do again (security analysis round 3, 2026-12-22).
  /// After this time it is deleted unread and the person turns quick unlock
  /// on again, as for a copy that was dropped at the update.
  static const legacyCopyKeptFor = Duration(days: 90);

  final DateTime Function() _now;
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

  /// On for a copy of this version, and for an older one that waits for
  /// its one converting unlock ([checkOutdatedCopy]).
  Future<bool> isEnabled(BiometricScope scope) async {
    if (await checkOutdatedCopy(scope) == OutdatedBiometricCopy.kept) {
      return true;
    }
    return _hasCurrentCopy(scope);
  }

  Future<bool> _hasCurrentCopy(BiometricScope scope) async {
    return await _secureStorage.read(key: scope._flagKey) == 'true' &&
        await _secureStorage.read(key: scope._versionKey) ==
            biometricKeyVersion;
  }

  /// Whether an older copy waits for its converting unlock. Never throws.
  Future<bool> hasLegacyCopy(BiometricScope scope) async {
    try {
      return await _secureStorage.read(key: scope._legacyConvertKey) == 'true';
    } catch (e) {
      logger.w('Outdated biometric copy not checked: scope=$scope, $e');
      return false;
    }
  }

  /// One-time upgrade, on every platform: a copy made before
  /// [biometricKeyVersion] held a password.
  ///
  /// It is not deleted at once any more (security analysis round 2,
  /// 2026-12-22): a person who only ever used the fingerprint or face and
  /// forgot the password would be locked out for good by the update. A
  /// copy that sat behind strong, every-use biometrics is kept, unread, for
  /// exactly one unlock; that unlock makes the new copy and only then
  /// deletes the old one. An unlock with the typed password, a recovery or
  /// turning quick unlock off deletes it as well. Only the copies under the
  /// old, weaker Android key (before version 2) are still deleted unread.
  ///
  /// A kept copy does not wait without end: [legacyCopyKeptFor] after this
  /// build first found it, it is deleted unread and the answer is
  /// [OutdatedBiometricCopy.dropped] (security analysis round 3).
  ///
  /// Old items whose delete failed are deleted on a later call (the next
  /// start). Never throws.
  Future<OutdatedBiometricCopy> checkOutdatedCopy(BiometricScope scope) async {
    await _retryLegacyCleanup(scope);
    try {
      final flagged = await _secureStorage.read(key: scope._flagKey) == 'true';
      final version = await _secureStorage.read(key: scope._versionKey);
      final isCurrent = flagged && version == biometricKeyVersion;
      if (await _secureStorage.read(key: scope._legacyConvertKey) == 'true') {
        if (isCurrent) {
          // The new copy was made and the app stopped before the old one
          // went: finish that now.
          await _endLegacyCopy(scope);
          return OutdatedBiometricCopy.none;
        }
        if (!await _legacyCopyExpired(scope)) return OutdatedBiometricCopy.kept;
        logger.i('Biometric copy waited too long for its unlock: $scope');
        await _endLegacyCopy(scope, clearOldFlag: true);
        return OutdatedBiometricCopy.dropped;
      }
      if (!flagged || isCurrent) return OutdatedBiometricCopy.none;
      if (_waitsForConversion(flagged: flagged, version: version)) {
        logger.i('Biometric copy waits for its converting unlock: $scope');
        // The end of the wait first: a copy marked as waiting always has
        // one.
        await _secureStorage.write(
          key: scope._legacyUntilKey,
          value: '${_now().add(legacyCopyKeptFor).millisecondsSinceEpoch}',
        );
        await _secureStorage.write(
          key: scope._legacyConvertKey,
          value: 'true',
        );
        return OutdatedBiometricCopy.kept;
      }
      logger.i('Biometric copy predates strong biometrics: $scope');
      // Noted before the flag goes, so the clean-up is never forgotten.
      await _secureStorage.write(key: scope._legacyCleanupKey, value: 'true');
      await _secureStorage.deleteIfPresent(scope._flagKey);
    } catch (e) {
      logger.w('Outdated biometric copy not checked: scope=$scope, $e');
      return OutdatedBiometricCopy.none;
    }
    // The flag is gone, so the old copy is never read again; deleting its
    // file and key is clean-up.
    await _deleteLegacyCopies(scope);
    return OutdatedBiometricCopy.dropped;
  }

  /// An older build's flag over a copy that sat behind strong, every-use
  /// biometrics: on Android only the copies of version 2, elsewhere every
  /// copy. Such a copy is kept for one unlock.
  bool _waitsForConversion({required bool flagged, required String? version}) =>
      flagged &&
      version != biometricKeyVersion &&
      (!_isAndroid || version == '2');

  /// Whether a waiting copy's time is up. A missing end (a mark written by
  /// an earlier build of this version, which set none) starts the time now;
  /// an unreadable one is up.
  Future<bool> _legacyCopyExpired(BiometricScope scope) async {
    final stored = await _secureStorage.read(key: scope._legacyUntilKey);
    if (stored == null) {
      await _secureStorage.write(
        key: scope._legacyUntilKey,
        value: '${_now().add(legacyCopyKeptFor).millisecondsSinceEpoch}',
      );
      return false;
    }
    final until = int.tryParse(stored);
    return until == null || _now().millisecondsSinceEpoch >= until;
  }

  /// Reads the kept old copy behind the system's fingerprint or face
  /// prompt, for the one unlock that converts it. Never throws; the answers
  /// are those of [readSecret], with [BiometricLegacyPassword] for a read
  /// that worked.
  Future<BiometricRead> readLegacyPassword(BiometricScope scope) async {
    logger.i('Biometric read of the copy an older version kept: scope=$scope');
    try {
      final storage = await _biometricStorage.getStorage(
        scope._legacyReadableName,
        options: storageOptions,
        promptInfo: biometricPromptInfo(scope, currentContextLocalization),
      );
      final value = await storage.read();
      return value == null
          ? const BiometricCopyGone()
          : BiometricLegacyPassword(value);
    } catch (e) {
      logger.w('Old biometric copy did not unlock: scope=$scope, $e');
      return const BiometricNotRead();
    }
  }

  /// Ends a kept old copy without converting it: the person typed the
  /// password, or the copy no longer opens anything. Answers whether there
  /// was one. Never throws; what could not be deleted is deleted at the
  /// next start.
  Future<bool> dropLegacyCopy(BiometricScope scope) async {
    if (!await hasLegacyCopy(scope)) return false;
    try {
      await _endLegacyCopy(scope, clearOldFlag: true);
    } catch (e) {
      logger.w('Outdated biometric copy not dropped: scope=$scope, $e');
    }
    return true;
  }

  /// The old copy goes: the clean-up is noted first, so a delete that fails
  /// or is interrupted is finished at the next start; the note that it
  /// waits goes before its items, so it is never offered once any of them
  /// may be gone.
  Future<void> _endLegacyCopy(
    BiometricScope scope, {
    bool clearOldFlag = false,
  }) async {
    await _secureStorage.write(key: scope._legacyCleanupKey, value: 'true');
    if (clearOldFlag && !await _hasCurrentCopy(scope)) {
      await _secureStorage.deleteIfPresent(scope._flagKey);
    }
    await _secureStorage.deleteIfPresent(scope._legacyConvertKey);
    await _secureStorage.deleteIfPresent(scope._legacyUntilKey);
    await _deleteLegacyCopies(scope);
  }

  /// Finishes a clean-up that was noted and not completed.
  ///
  /// The note can also be one the published 1.1.7 left on Android (its
  /// delete of the first, weak copy failed) while the person had turned
  /// quick unlock on again there, which made a version-2 copy. That copy
  /// is the one to keep for its converting unlock, and this runs before
  /// [checkOutdatedCopy] has marked it: so the copy is recognised here by
  /// the old flag and version as well, and only the other old item is
  /// deleted (security analysis round 3, 2026-12-22: the version-2 copy
  /// was deleted unread and the lock screen then offered a fingerprint
  /// unlock that found nothing). The note stays, and the full clean-up
  /// runs when the kept copy ends.
  Future<void> _retryLegacyCleanup(BiometricScope scope) async {
    final bool keepReadable;
    try {
      if (await _secureStorage.read(key: scope._legacyCleanupKey) != 'true') {
        return;
      }
      // A copy that still waits is never cleaned away under it.
      if (await _secureStorage.read(key: scope._legacyConvertKey) == 'true') {
        return;
      }
      keepReadable = _waitsForConversion(
        flagged: await _secureStorage.read(key: scope._flagKey) == 'true',
        version: await _secureStorage.read(key: scope._versionKey),
      );
    } catch (e) {
      logger.w('Outdated biometric clean-up not checked: scope=$scope, $e');
      return;
    }
    await _deleteLegacyCopies(scope, keepReadable: keepReadable);
  }

  /// Deletes the old copies' files and keys, then the pending note; on
  /// failure the note stays for the next try. With [keepReadable] the one
  /// item that waits for its converting unlock is left alone, and so is
  /// the note.
  Future<void> _deleteLegacyCopies(
    BiometricScope scope, {
    bool keepReadable = false,
  }) async {
    try {
      for (final name in scope._legacyStorageNames) {
        if (keepReadable && name == scope._legacyReadableName) continue;
        final legacy = await _biometricStorage.getStorage(
          name,
          options: storageOptions,
        );
        await legacy.delete();
      }
      if (keepReadable) return;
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
    // The new copy is complete: only now does a kept old one go. If this
    // is interrupted, the next start finishes it ([checkOutdatedCopy]).
    try {
      if (await hasLegacyCopy(scope)) await _endLegacyCopy(scope);
    } catch (e) {
      logger.w('Outdated biometric copy not ended: scope=$scope, $e');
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

  /// Ends the copy, and a kept older one. The wrap goes first and its delete is awaited (it needs
  /// no biometric prompt and its failure is the caller's to see): without
  /// the wrap the secret opens nothing, so a biometric item that cannot be
  /// deleted afterwards is no usable copy.
  ///
  /// [everyCopy] is "erase everything": the notes in the secure storage are
  /// gone by then, so the items older versions made are deleted whether or
  /// not anything still points at them.
  Future<void> disable(BiometricScope scope, {bool everyCopy = false}) async {
    await _secureStorage.deleteIfPresent(scope._wrapKey);
    await _secureStorage.deleteIfPresent(scope._flagKey);
    // Off means off: a copy an older version kept goes too.
    final dropped = await dropLegacyCopy(scope);
    if (everyCopy && !dropped) await _deleteLegacyCopies(scope);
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
