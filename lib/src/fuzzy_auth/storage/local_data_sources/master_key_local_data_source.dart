import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fuzzzy_ink/src/src.dart';

/// The master key's blobs in the platform secure storage: the master key
/// wrapped under the master password and under the recovery key (0x10), the
/// store key wrapped under the master key (0x20), the recovery lock under the
/// store key (0x20) and, for a vault with its own password, the vault key
/// sealed to that lock (0x11). Only wrapped forms ever reach Dart; storage
/// errors are thrown to the repository.
class MasterKeyLocalDataSource {
  MasterKeyLocalDataSource({
    FlutterSecureStorage? secureStorage,
    FlutterSecureStorage? legacyStorage,
    InkDeviceChannel device = const InkDeviceChannel(),
  })  : _device = device,
        _secureStorage = secureStorage ??
            const FlutterSecureStorage(
              aOptions: secureStorageAndroidOptions,
              iOptions: secureStorageIosOptions,
              mOptions: secureStorageMacOsOptions,
            ),
        _legacyStorage = legacyStorage ??
            const FlutterSecureStorage(
              aOptions: secureStorageAndroidOptions,
              iOptions: legacySecureStorageIosOptions,
              mOptions: legacySecureStorageMacOsOptions,
            );

  static const passwordWrapKey = 'master_key_password_v2';
  static const recoveryWrapKey = 'master_key_recovery_v2';
  static const storeWrapKey = 'store_key_wrap_v2';
  static const recoveryLockKey = 'recovery_lock_v2';
  static const vaultRecoveryKey = 'vault_key_recovery_v2';

  /// A new recovery key is first written beside the one it replaces
  /// (these three, then [nextRecoveryReadyKey]), and only then over it, so a
  /// crash never leaves the device with neither (security analysis round 1,
  /// 2026-12-21).
  static const nextRecoveryWrapKey = 'master_key_recovery_next_v2';
  static const nextRecoveryLockKey = 'recovery_lock_next_v2';
  static const nextVaultRecoveryKey = 'vault_key_recovery_next_v2';

  /// Set once the new key is complete beside the old: `vault` when it has a
  /// vault copy, `none` when not. A read that finds it finishes the switch.
  static const nextRecoveryReadyKey = 'recovery_next_ready_v2';

  /// The store key wrapped straight under the app-lock password, as builds
  /// before the master password kept it (the lock could be off then).
  static const legacyStoreKeyKey = 'crypto_store_key_v1';

  /// Every name this app keeps in the keychain, and so every name an
  /// earlier build kept under the plugin's shared default service (before
  /// `secureStorageService`): those are looked for as leftovers and removed
  /// one by one, never with a wildcard — in the macOS login keychain that
  /// service is shared with other apps.
  static const legacyNamespaceKeys = [
    legacyStoreKeyKey,
    passwordWrapKey,
    recoveryWrapKey,
    storeWrapKey,
    recoveryLockKey,
    vaultRecoveryKey,
    'app_lock_throttle_v1',
    'vault_password_throttle_v1',
    'auto_lock_settings_v1',
    'biometric_enabled_chat',
    'biometric_enabled_vault',
    'biometric_key_version_chat',
    'biometric_key_version_vault',
    'biometric_legacy_cleanup_chat',
    'biometric_legacy_cleanup_vault',
    'biometric_legacy_convert_chat',
    'biometric_legacy_convert_vault',
    'quick_unlock_wrap_chat',
    'quick_unlock_wrap_vault',
    nextRecoveryWrapKey,
    nextRecoveryLockKey,
    nextVaultRecoveryKey,
    nextRecoveryReadyKey,
  ];

  /// The keys whose presence under the old service means an earlier build
  /// was set up here.
  static const _legacyMarkers = [
    legacyStoreKeyKey,
    passwordWrapKey,
    storeWrapKey,
  ];

  final FlutterSecureStorage _secureStorage;
  final FlutterSecureStorage _legacyStorage;
  final InkDeviceChannel _device;

  /// The old shared service is a different place only on iPhone and Mac
  /// (its options differ there alone). On Android, Linux and Windows the
  /// "old" storage is the current one, so a wrap found in it is this
  /// build's own and says nothing about an earlier build (security
  /// analysis round 2, 2026-12-22).
  static bool get _hasSeparateLegacyStorage =>
      defaultTargetPlatform == TargetPlatform.iOS ||
      defaultTargetPlatform == TargetPlatform.macOS;

  /// `null` until the first run has finished: the password wrap is written
  /// last, so a run that stopped half-way reads as "not set up".
  Future<MasterKeyBlobs?> read() async {
    await _finishRecoverySwitch();
    final passwordWrap = await _readBytes(passwordWrapKey);
    final storeWrap = await _readBytes(storeWrapKey);
    if (passwordWrap == null || storeWrap == null) return null;
    return MasterKeyBlobs(
      passwordWrap: passwordWrap,
      storeWrap: storeWrap,
      recoveryWrap: await _readBytes(recoveryWrapKey),
      recoveryLock: await _readBytes(recoveryLockKey),
      vaultRecovery: await _readBytes(vaultRecoveryKey),
    );
  }

  /// Whether an earlier build left its keys: the app-lock store key of the
  /// builds before the master password (under either service), or, on
  /// iPhone and Mac, a master key kept under the old shared service.
  Future<bool> hasLegacyKey() async {
    if (await _secureStorage.containsKey(key: legacyStoreKeyKey)) return true;
    if (!_hasSeparateLegacyStorage) return false;
    for (final key in _legacyMarkers) {
      if (await _legacyStorage.containsKey(key: key)) return true;
    }
    return false;
  }

  /// Whether any of this build's own key wraps is there. With [read]
  /// answering null it means a set that lost a part: never a first run.
  Future<bool> hasAnyWrap() async {
    for (final key in const [
      passwordWrapKey,
      storeWrapKey,
      recoveryWrapKey,
      recoveryLockKey,
    ]) {
      if (await _secureStorage.containsKey(key: key)) return true;
    }
    return false;
  }

  /// The two wraps a recovery key needs. They are enough when the password
  /// wrap is the part that went missing: the recovery writes a new one.
  Future<({Uint8List storeWrap, Uint8List recoveryWrap})?>
      readRecoveryPair() async {
    await _finishRecoverySwitch();
    final storeWrap = await _readBytes(storeWrapKey);
    final recoveryWrap = await _readBytes(recoveryWrapKey);
    if (storeWrap == null || recoveryWrap == null) return null;
    return (storeWrap: storeWrap, recoveryWrap: recoveryWrap);
  }

  /// The store wrap and the recovery wrap first, the password wrap last: it
  /// is the mark that the first run is complete.
  Future<void> writeSetup(MasterKeyBlobs blobs) async {
    await _writeBytes(storeWrapKey, blobs.storeWrap);
    final recoveryWrap = blobs.recoveryWrap;
    if (recoveryWrap != null) {
      await _writeBytes(recoveryWrapKey, recoveryWrap);
    }
    await _writeBytes(passwordWrapKey, blobs.passwordWrap);
  }

  Future<void> writePasswordWrap(Uint8List wrap) =>
      _writeBytes(passwordWrapKey, wrap);

  /// A recovery key the user saved. It is written beside the key it
  /// replaces first (wrap, lock, vault copy, then the ready mark), and only
  /// then over it: the vault copy and the lock, the recovery wrap last — its
  /// presence is what "a recovery key is set" means. A crash before the
  /// mark leaves the old key working; after it, the next read finishes the
  /// switch. Without [vaultRecovery] any older vault copy is removed.
  Future<void> writeRecovery({
    required Uint8List recoveryWrap,
    required Uint8List recoveryLock,
    Uint8List? vaultRecovery,
  }) async {
    await _writeBytes(nextRecoveryWrapKey, recoveryWrap);
    await _writeBytes(nextRecoveryLockKey, recoveryLock);
    if (vaultRecovery != null) {
      await _writeBytes(nextVaultRecoveryKey, vaultRecovery);
    } else {
      await _secureStorage.deleteIfPresent(nextVaultRecoveryKey);
    }
    await _secureStorage.write(
      key: nextRecoveryReadyKey,
      value: vaultRecovery != null ? 'vault' : 'none',
    );
    await _finishRecoverySwitch();
  }

  /// Moves a complete new recovery key over the old one, then removes the
  /// staged copy, the ready mark first. Without the mark a staged copy is
  /// unfinished and stays unused (the next save overwrites it).
  Future<void> _finishRecoverySwitch() async {
    final ready = await _secureStorage.read(key: nextRecoveryReadyKey);
    if (ready == null) return;
    final wrap = await _readBytes(nextRecoveryWrapKey);
    final lock = await _readBytes(nextRecoveryLockKey);
    final vault = await _readBytes(nextVaultRecoveryKey);
    if (wrap != null && lock != null && (ready != 'vault' || vault != null)) {
      if (ready == 'vault') {
        await _writeBytes(vaultRecoveryKey, vault!);
      } else {
        await _secureStorage.deleteIfPresent(vaultRecoveryKey);
      }
      await _writeBytes(recoveryLockKey, lock);
      await _writeBytes(recoveryWrapKey, wrap);
    }
    await _secureStorage.deleteIfPresent(nextRecoveryReadyKey);
    await _secureStorage.deleteIfPresent(nextRecoveryWrapKey);
    await _secureStorage.deleteIfPresent(nextRecoveryLockKey);
    await _secureStorage.deleteIfPresent(nextVaultRecoveryKey);
  }

  /// Ends the recovery key: its wrap first (the master key's path), then the
  /// vault copy and the lock.
  Future<void> deleteRecovery() async {
    await _secureStorage.deleteIfPresent(recoveryWrapKey);
    await _secureStorage.deleteIfPresent(vaultRecoveryKey);
    await _secureStorage.deleteIfPresent(recoveryLockKey);
  }

  Future<void> writeVaultRecovery(Uint8List recovery) =>
      _writeBytes(vaultRecoveryKey, recovery);

  Future<void> deleteVaultRecovery() =>
      _secureStorage.deleteIfPresent(vaultRecoveryKey);

  /// Every entry this app keeps in the secure storage: the key blobs, the
  /// legacy key, the biometric flags, the attempt counter and the sealed
  /// settings. Throws when this app's own entries could not be removed.
  /// What an earlier build left under the old shared service is removed too,
  /// as far as the system lets this build: an entry it refuses (one an
  /// earlier, differently signed build made) cannot be read by this build
  /// either, so it does not stop a fresh start.
  ///
  /// Android, when the key storage fails for good: the plugin runs its
  /// start-up before every call, delete-all included, so neither the
  /// wildcard nor the entry-by-entry delete can work and "erase everything"
  /// was a dead end (security analysis round 2, 2026-12-22). The runner
  /// then clears the plugin's own files and Keystore keys without the
  /// plugin; the plugin, which never started, starts clean on its next
  /// call.
  Future<void> deleteAll() async {
    try {
      await _secureStorage.deleteAll();
    } on PlatformException catch (ex) {
      // A development Mac refuses the plugin's iCloud half of the wildcard
      // delete (see `deleteIfPresent`): each entry this app keeps, then.
      logger.w('Keychain wildcard delete refused: ${_describe(ex)}');
      try {
        for (final key in legacyNamespaceKeys) {
          await _secureStorage.deleteIfPresent(key);
        }
      } catch (entryEx) {
        if (!InkDeviceChannel.canClearSecureStorage) rethrow;
        logger.w('Key storage cannot be used: ${_describe(entryEx)}');
        await _device.clearSecureStorage();
        return;
      }
    }
    for (final key in legacyNamespaceKeys) {
      try {
        await _legacyStorage.deleteIfPresent(key);
      } catch (ex) {
        logger.w('Leftover keychain entry not removed: ${_describe(ex)}');
      }
    }
  }

  /// A storage error for the log: its type and, for a platform error, the
  /// system's code and message (never a value).
  static String _describe(Object ex) => ex is PlatformException
      ? 'PlatformException(${ex.code}, ${ex.message})'
      : '${ex.runtimeType}';

  Future<Uint8List?> _readBytes(String key) async {
    final value = await _secureStorage.read(key: key);
    return value == null ? null : base64Decode(value);
  }

  Future<void> _writeBytes(String key, Uint8List bytes) =>
      _secureStorage.write(key: key, value: base64Encode(bytes));
}
