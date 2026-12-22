import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/lib.dart';

void main() {
  group('secure storage options (THREAT_MODEL §2.8 / D-8)', () {
    test('iOS keychain items are ThisDeviceOnly', () {
      expect(
        secureStorageIosOptions.toMap()['accessibility'],
        'unlocked_this_device',
      );
    });

    test(
        'Android: a storage error is never "no data" — no reset on error '
        '(security analysis round 1, 2026-12-21)', () {
      final options = secureStorageAndroidOptions.toMap();
      expect(options['resetOnError'], 'false');
      expect(options['migrateOnAlgorithmChange'], 'true');
    });

    test(
        'Android: no "migrate with backup" — in the pinned plugin that path '
        'deletes every key wrap after a passing Keystore error at start '
        '(security analysis round 2, 2026-12-22)', () {
      final options = secureStorageAndroidOptions.toMap();
      expect(options['migrateWithBackup'], 'false');
      expect(options['resetOnError'], 'false');
    });

    test('macOS keychain items are ThisDeviceOnly', () {
      expect(
        secureStorageMacOsOptions.toMap()['accessibility'],
        'unlocked_this_device',
      );
    });
  });
}
