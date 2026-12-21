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
      expect(options['migrateWithBackup'], 'true');
    });

    test('macOS keychain items are ThisDeviceOnly', () {
      expect(
        secureStorageMacOsOptions.toMap()['accessibility'],
        'unlocked_this_device',
      );
    });
  });
}
