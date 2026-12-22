import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:fuzzzy_ink/src/src.dart';

/// Keeps [AppLockThrottleData] in the platform secure storage (one entry, so
/// the count and the wait are written together). Not a secret, but deleting
/// it there takes more than editing an app preferences file.
class AppLockThrottleLocalDataSource {
  AppLockThrottleLocalDataSource({
    FlutterSecureStorage? secureStorage,
    this.key = storageKey,
  }) : _secureStorage = secureStorage ??
            const FlutterSecureStorage(
              aOptions: secureStorageAndroidOptions,
              iOptions: secureStorageIosOptions,
              mOptions: secureStorageMacOsOptions,
            );

  /// The master password's count (the app lock, and every other form that
  /// takes the master password).
  static const storageKey = 'app_lock_throttle_v1';

  /// My safe's own password: its own count (security review 2026-10-26).
  static const vaultPasswordKey = 'vault_password_throttle_v1';

  /// The secure-storage entry this count lives in.
  final String key;

  final FlutterSecureStorage _secureStorage;

  /// `<failed attempts>;<locked-until milliseconds since epoch, or
  /// empty>;<served milliseconds>;<boot-clock milliseconds, or empty>` (the
  /// last two parts are absent in what older builds wrote).
  ///
  /// A value that is there but does not parse throws: it is damaged, and a
  /// damaged count is never read as "no wrong tries" (security analysis
  /// round 2, 2026-12-22).
  Future<AppLockThrottleData> read() async {
    final value = await _secureStorage.read(key: key);
    if (value == null) return AppLockThrottleData.none;
    final parts = value.split(';');
    final attempts = int.tryParse(parts.first);
    if (attempts == null || attempts < 0) {
      throw const FormatException('wrong-password count is damaged');
    }
    final untilMs = parts.length > 1 ? int.tryParse(parts[1]) : null;
    final servedMs = parts.length > 2 ? int.tryParse(parts[2]) : null;
    final markMs = parts.length > 3 ? int.tryParse(parts[3]) : null;
    return AppLockThrottleData(
      failedAttempts: attempts,
      lockedUntil:
          untilMs == null ? null : DateTime.fromMillisecondsSinceEpoch(untilMs),
      served: Duration(
        milliseconds: servedMs == null || servedMs < 0 ? 0 : servedMs,
      ),
      bootMark:
          markMs == null || markMs < 0 ? null : Duration(milliseconds: markMs),
    );
  }

  Future<void> write(AppLockThrottleData data) {
    final untilMs = data.lockedUntil?.millisecondsSinceEpoch;
    return _secureStorage.write(
      key: key,
      value: '${data.failedAttempts};${untilMs ?? ''};'
          '${data.served.inMilliseconds};'
          '${data.bootMark?.inMilliseconds ?? ''}',
    );
  }

  Future<void> delete() => _secureStorage.deleteIfPresent(key);
}
