import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// "Erase everything" on an Android whose secure-storage plugin cannot
/// start goes through the runner (security analysis round 2, 2026-12-22):
/// it removes the plugin's own files and Keystore keys by name. The names
/// are the pinned plugin's; this pins both sides, since a Dart test cannot
/// run the Kotlin.
void main() {
  final activity = File(
    'android/app/src/main/kotlin/com/fuzzzycore/ink/MainActivity.kt',
  ).readAsStringSync();

  test('the plugin version the names were read from is still the pinned one',
      () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('flutter_secure_storage: 10.3.4'));
  });

  test('the runner answers clearSecureStorage on the device channel', () {
    expect(activity, contains('"clearSecureStorage" ->'));
    expect(activity, contains('"com.fuzzzycore.ink/device"'));
  });

  test("it clears the plugin's data, key and marker files", () {
    for (final name in [
      '"FlutterSecureStorage"',
      '"FlutterSecureKeyStorage"',
      '"FlutterSecureStorageConfiguration"',
      '"FlutterSecureStorageConfiguration:FlutterSecureStorage"',
    ]) {
      expect(activity, contains(name));
    }
    expect(activity, contains('.edit().clear().commit()'));
  });

  test('it deletes both Keystore keys the plugin can have made', () {
    expect(activity, contains('".FlutterSecureStoragePluginKey"'));
    expect(activity, contains('".FlutterSecureStoragePluginKeyOAEP"'));
    expect(activity, contains('KeyStore.getInstance("AndroidKeyStore")'));
    expect(activity, contains('keyStore.deleteEntry(alias)'));
  });
}
