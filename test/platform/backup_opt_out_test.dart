import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The crypto store, the Isar database and the wrapped store key never leave
/// the device through an OS/cloud backup (THREAT_MODEL.md §2.8 / R34 / D-8).
/// These assertions pin the platform files a Dart test cannot exercise.
void main() {
  const domains = ['root', 'file', 'database', 'sharedpref', 'external'];

  group('Android', () {
    final manifest =
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync();

    test('Auto Backup is disabled', () {
      expect(manifest, contains('android:allowBackup="false"'));
    });

    test('API ≤ 30 rules exclude every domain', () {
      expect(
        manifest,
        contains('android:fullBackupContent="@xml/backup_rules"'),
      );
      final rules = File('android/app/src/main/res/xml/backup_rules.xml')
          .readAsStringSync();
      expect(rules, isNot(contains('<include')));
      for (final domain in domains) {
        expect(rules, contains('<exclude domain="$domain" path="." />'));
      }
    });

    test('API 31+ rules exclude every domain from backup and transfer', () {
      expect(
        manifest,
        contains('android:dataExtractionRules="@xml/data_extraction_rules"'),
      );
      final rules =
          File('android/app/src/main/res/xml/data_extraction_rules.xml')
              .readAsStringSync();
      expect(rules, isNot(contains('<include')));
      for (final section in ['cloud-backup', 'device-transfer']) {
        final body = RegExp('<$section[^>]*>(.*?)</$section>', dotAll: true)
            .firstMatch(rules)
            ?.group(1);
        expect(body, isNotNull, reason: '<$section> missing');
        for (final domain in domains) {
          expect(body, contains('<exclude domain="$domain" path="." />'));
        }
      }
    });
  });

  group('iOS / macOS', () {
    test('Application Support is excluded from backups at launch', () {
      for (final path in [
        'ios/Runner/AppDelegate.swift',
        'macos/Runner/MainFlutterWindow.swift',
      ]) {
        final source = File(path).readAsStringSync();
        expect(source, contains('.applicationSupportDirectory'), reason: path);
        expect(source, contains('isExcludedFromBackup = true'), reason: path);
        expect(
          source,
          contains('excludeAppFoldersFromBackup()'),
          reason: path,
        );
      }
    });

    // T-0432: Documents holds every chat's folder (decrypted files in the
    // clear) and the vault; Caches holds temporary copies.
    test('Documents, the folders already in it, and Caches are excluded too',
        () {
      final ios = File('ios/Runner/AppDelegate.swift').readAsStringSync();
      expect(ios, contains('.documentDirectory'));
      expect(ios, contains('.cachesDirectory'));
      expect(ios, contains('excludeChildFoldersFromBackup(of: url)'));

      final macos =
          File('macos/Runner/MainFlutterWindow.swift').readAsStringSync();
      expect(macos, contains('.documentDirectory'));
      expect(macos, contains('.cachesDirectory'));
      expect(macos, contains('excludeChildFoldersFromBackup(of: documents)'));
      // Outside the sandbox Documents would be the user's own folder.
      expect(macos, contains('APP_SANDBOX_CONTAINER_ID'));
      for (final name in ['Release', 'DebugProfile']) {
        expect(
          File('macos/Runner/$name.entitlements').readAsStringSync(),
          contains('<key>com.apple.security.app-sandbox</key>\n\t<true/>'),
        );
      }
    });

    test('folders created later are marked through the backup channel', () {
      for (final path in [
        'ios/Runner/AppDelegate.swift',
        'macos/Runner/MainFlutterWindow.swift',
      ]) {
        final source = File(path).readAsStringSync();
        expect(source, contains('"com.fuzzzycore.ink/backup"'), reason: path);
        expect(source, contains('"excludeFromBackup"'), reason: path);
        expect(source, contains('registerBackupChannel('), reason: path);
      }
    });
  });

  group('Linux (security analysis round 1, 2026-12-21)', () {
    final main = File('linux/runner/main.cc').readAsStringSync();

    test('the app creates every file and folder for its owner only', () {
      expect(main, contains('umask(077);'));
    });

    test('its data folder is closed to other users before Flutter starts', () {
      expect(main, contains('g_chmod(folder, 0700)'));
      expect(main, contains('APPLICATION_ID'));
      expect(
        main.indexOf('keep_data_private();'),
        lessThan(main.indexOf('my_application_new()')),
      );
    });
  });
}
