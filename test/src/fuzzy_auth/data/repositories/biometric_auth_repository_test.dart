import 'dart:convert';

import 'package:biometric_storage/biometric_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/src/src.dart';

class _FakeStorageFile extends Fake implements BiometricStorageFile {
  _FakeStorageFile(this.name, {this.failDelete = false});

  @override
  final String name;
  bool failDelete;
  final List<String> calls = [];
  String? value;
  Exception? readError;
  Exception? writeError;

  @override
  Future<String?> read({PromptInfo? promptInfo}) async {
    calls.add('read');
    if (readError != null) throw readError!;
    return value;
  }

  @override
  Future<void> write(String content, {PromptInfo? promptInfo}) async {
    calls.add('write');
    if (writeError != null) throw writeError!;
    value = content;
  }

  @override
  Future<void> delete({PromptInfo? promptInfo}) async {
    calls.add('delete');
    if (failDelete) throw Exception('keystore busy');
  }
}

class _FakeBiometricStorage extends Fake implements BiometricStorage {
  _FakeBiometricStorage({this.failDelete = false});

  bool failDelete;
  final Map<String, _FakeStorageFile> files = {};
  final List<StorageFileInitOptions?> options = [];
  CanAuthenticateResponse canAuthenticateAnswer =
      CanAuthenticateResponse.success;

  @override
  Future<CanAuthenticateResponse> canAuthenticate({
    StorageFileInitOptions? options,
  }) async =>
      canAuthenticateAnswer;

  @override
  Future<BiometricStorageFile> getStorage(
    String name, {
    StorageFileInitOptions? options,
    bool forceInit = false,
    PromptInfo promptInfo = PromptInfo.defaultValues,
  }) async {
    this.options.add(options);
    return files.putIfAbsent(
      name,
      () => _FakeStorageFile(name, failDelete: failDelete),
    );
  }
}

/// Biometric copies are read with a prompt every time, strong biometrics
/// only. What sits behind the prompt is a random quick-unlock secret, never
/// a password; its key wrap sits in the ordinary secure storage. A copy an
/// older build made (it held a password) is kept for exactly one unlock that
/// replaces it, and deleted unread only where it sat under the old, weaker
/// Android key (security analysis rounds 1 and 2, 2026-12).
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const flag = 'biometric_enabled_chat';
  const version = 'biometric_key_version_chat';
  const wrapKey = 'quick_unlock_wrap_chat';
  const convert = 'biometric_legacy_convert_chat';
  const cleanup = 'biometric_legacy_cleanup_chat';
  const until = 'biometric_legacy_convert_until_chat';
  const legacyName = 'fuzzy_biometric_password_chat';
  const legacyV2Name = 'fuzzy_biometric_password_v2_chat';
  const secretName = 'fuzzy_quick_unlock_secret_chat';
  const password = 'the master password';
  final copy = CryptoCoreQuickUnlock(
    secret: 'ABCD-EFGH-JKLM-NPQR-STUV-WXYZ-2345-6789',
    wrap: Uint8List.fromList(List.generate(89, (i) => i)),
  );

  late _FakeBiometricStorage biometricStorage;
  late BiometricAuthRepository repository;
  var today = DateTime(2026, 12, 22, 12);

  Future<String?> secure(String key) => const FlutterSecureStorage().read(
        key: key,
      );

  void build(Map<String, String> secureValues, {bool failDelete = false}) {
    FlutterSecureStorage.setMockInitialValues(secureValues);
    biometricStorage = _FakeBiometricStorage(failDelete: failDelete);
    repository = BiometricAuthRepository(
      biometricStorage: biometricStorage,
      now: () => today,
    );
  }

  setUp(() => today = DateTime(2026, 12, 22, 12));
  tearDown(() => debugDefaultTargetPlatformOverride = null);

  test('the storage asks every time, for strong biometrics only', () {
    final options = BiometricAuthRepository.storageOptions;
    expect(options.authenticationValidityDurationSeconds, -1);
    expect(options.androidBiometricOnly, isTrue);
    expect(options.darwinBiometricOnly, isTrue);
    expect(options.authenticationRequired, isTrue);
  });

  for (final platform in [
    TargetPlatform.android,
    TargetPlatform.iOS,
    TargetPlatform.macOS,
  ]) {
    group('on ${platform.name}', () {
      setUp(() => debugDefaultTargetPlatformOverride = platform);

      final isAndroid = platform == TargetPlatform.android;
      final readable = isAndroid ? legacyV2Name : legacyName;

      void putOldItems() {
        biometricStorage.files[legacyName] = _FakeStorageFile(legacyName)
          ..value = password;
        biometricStorage.files[legacyV2Name] = _FakeStorageFile(legacyV2Name)
          ..value = password;
      }

      test(
          'a copy of version 2 is not deleted by the update: it is kept, '
          'unread, for one unlock (security analysis round 2)', () async {
        build({flag: 'true', version: '2'});
        putOldItems();

        expect(
          await repository.checkOutdatedCopy(BiometricScope.chat),
          OutdatedBiometricCopy.kept,
        );
        expect(await secure(convert), 'true');
        expect(biometricStorage.files[legacyName]!.calls, isEmpty);
        expect(biometricStorage.files[legacyV2Name]!.calls, isEmpty);
        // Again at the next start: still kept, still untouched.
        expect(
          await repository.checkOutdatedCopy(BiometricScope.chat),
          OutdatedBiometricCopy.kept,
        );
        expect(await repository.isEnabled(BiometricScope.chat), isTrue);
        expect(await repository.hasLegacyCopy(BiometricScope.chat), isTrue);
        expect(biometricStorage.files[readable]!.calls, isEmpty);
      });

      test(
          'the kept copy is read behind the prompt; making the new copy '
          'ends it, and only after the new one is complete', () async {
        build({flag: 'true', version: '2'});
        putOldItems();
        await repository.checkOutdatedCopy(BiometricScope.chat);

        final read = await repository.readLegacyPassword(BiometricScope.chat);
        expect(read, isA<BiometricLegacyPassword>());
        expect((read as BiometricLegacyPassword).password, password);
        expect(biometricStorage.files[readable]!.calls, ['read']);
        expect(
          biometricStorage.options,
          everyElement(BiometricAuthRepository.storageOptions),
        );

        expect(
          await repository.enable(BiometricScope.chat, copy),
          BiometricEnableResult.enabled,
        );
        expect(await secure(convert), isNull);
        expect(await secure(cleanup), isNull);
        expect(biometricStorage.files[legacyName]!.calls.last, 'delete');
        expect(biometricStorage.files[legacyV2Name]!.calls.last, 'delete');
        expect(await secure(version), biometricKeyVersion);
        expect(
          await repository.checkOutdatedCopy(BiometricScope.chat),
          OutdatedBiometricCopy.none,
        );
        expect(await repository.hasLegacyCopy(BiometricScope.chat), isFalse);
        expect(await repository.isEnabled(BiometricScope.chat), isTrue);
        expect(
          await repository.readSecret(BiometricScope.chat),
          isA<BiometricSecret>(),
        );
      });

      test(
          'a new copy that could not be made leaves the old one for the '
          'next unlock, at every point it can stop', () async {
        build({flag: 'true', version: '2'});
        putOldItems();
        await repository.checkOutdatedCopy(BiometricScope.chat);
        biometricStorage.files[secretName] = _FakeStorageFile(secretName)
          ..writeError = AuthException(AuthExceptionCode.userCanceled, 'no');

        expect(
          await repository.enable(BiometricScope.chat, copy),
          BiometricEnableResult.cancelled,
        );
        // The flag went first, the old copy did not: a new start (a kill
        // right here) still finds it.
        expect(await secure(flag), isNull);
        expect(
          await repository.checkOutdatedCopy(BiometricScope.chat),
          OutdatedBiometricCopy.kept,
        );
        expect(await repository.isEnabled(BiometricScope.chat), isTrue);
        expect(biometricStorage.files[readable]!.calls, isEmpty);
        expect(
          await repository.readLegacyPassword(BiometricScope.chat),
          isA<BiometricLegacyPassword>(),
        );
      });

      test(
          'killed after the new copy was complete and before the old one '
          'went: the next start finishes it', () async {
        build({
          flag: 'true',
          version: biometricKeyVersion,
          convert: 'true',
          wrapKey: base64Encode(copy.wrap),
        });
        putOldItems();

        expect(
          await repository.checkOutdatedCopy(BiometricScope.chat),
          OutdatedBiometricCopy.none,
        );
        expect(await secure(convert), isNull);
        expect(biometricStorage.files[legacyName]!.calls, ['delete']);
        expect(biometricStorage.files[legacyV2Name]!.calls, ['delete']);
        expect(await repository.isEnabled(BiometricScope.chat), isTrue);
      });

      test(
          'a typed password ends the kept copy unread; a failed delete is '
          'tried again at the next start', () async {
        build({flag: 'true', version: '2'}, failDelete: true);
        putOldItems();
        for (final file in biometricStorage.files.values) {
          file.failDelete = true;
        }
        await repository.checkOutdatedCopy(BiometricScope.chat);

        expect(await repository.dropLegacyCopy(BiometricScope.chat), isTrue);
        expect(await secure(convert), isNull);
        expect(await secure(flag), isNull);
        expect(await secure(cleanup), 'true');
        expect(await repository.isEnabled(BiometricScope.chat), isFalse);
        expect(await repository.dropLegacyCopy(BiometricScope.chat), isFalse);

        for (final file in biometricStorage.files.values) {
          file.failDelete = false;
        }
        expect(
          await repository.checkOutdatedCopy(BiometricScope.chat),
          OutdatedBiometricCopy.none,
        );
        expect(await secure(cleanup), isNull);
        expect(
          biometricStorage.files[readable]!.calls,
          everyElement('delete'),
        );
      });

      test(
          'erase everything deletes the old items even when no note points '
          'at them any more', () async {
        build({});
        putOldItems();

        await repository.disable(BiometricScope.chat, everyCopy: true);

        expect(biometricStorage.files[legacyName]!.calls, ['delete']);
        expect(biometricStorage.files[legacyV2Name]!.calls, ['delete']);
      });

      test('turning quick unlock off ends a kept copy too', () async {
        build({flag: 'true', version: '2'});
        putOldItems();
        await repository.checkOutdatedCopy(BiometricScope.chat);

        await repository.disable(BiometricScope.chat);

        expect(await secure(convert), isNull);
        expect(biometricStorage.files[legacyName]!.calls, ['delete']);
        expect(biometricStorage.files[legacyV2Name]!.calls, ['delete']);
        expect(await repository.isEnabled(BiometricScope.chat), isFalse);
      });

      test(
          'a copy with no version: kept where it always sat behind strong '
          'biometrics, deleted unread under the old Android key', () async {
        build({flag: 'true'});
        putOldItems();

        final outdated =
            await repository.checkOutdatedCopy(BiometricScope.chat);

        if (isAndroid) {
          expect(outdated, OutdatedBiometricCopy.dropped);
          expect(await secure(flag), isNull);
          expect(biometricStorage.files[legacyName]!.calls, ['delete']);
          expect(biometricStorage.files[legacyV2Name]!.calls, ['delete']);
          expect(await repository.isEnabled(BiometricScope.chat), isFalse);
          expect(
            await repository.checkOutdatedCopy(BiometricScope.chat),
            OutdatedBiometricCopy.none,
          );
        } else {
          expect(outdated, OutdatedBiometricCopy.kept);
          expect(biometricStorage.files[legacyName]!.calls, isEmpty);
        }
      });

      test('the safe has the same one unlock (it reads only isEnabled)',
          () async {
        build({
          'biometric_enabled_vault': 'true',
          'biometric_key_version_vault': '2',
        });

        expect(await repository.isEnabled(BiometricScope.vault), isTrue);
        expect(await repository.hasLegacyCopy(BiometricScope.vault), isTrue);
        expect(biometricStorage.files, isEmpty);
      });

      test('a copy made under the current version is kept', () async {
        build({flag: 'true', version: biometricKeyVersion});

        expect(await repository.isEnabled(BiometricScope.chat), isTrue);
        expect(biometricStorage.files, isEmpty);
      });

      test('nothing happens while biometrics are off', () async {
        build({});

        expect(
          await repository.checkOutdatedCopy(BiometricScope.chat),
          OutdatedBiometricCopy.none,
        );
        expect(biometricStorage.files, isEmpty);
      });

      test(
          'enabling keeps the secret behind biometrics under a name no old '
          'build used, and the wrap in the secure storage: no password',
          () async {
        build({});

        expect(
          await repository.enable(BiometricScope.chat, copy),
          BiometricEnableResult.enabled,
        );

        expect(biometricStorage.files.keys, [secretName]);
        final file = biometricStorage.files.values.single;
        expect(file.calls, ['write']);
        expect(file.value, copy.secret);
        expect(file.value, isNot(password));
        expect(await secure(wrapKey), base64Encode(copy.wrap));
        expect(await secure(flag), 'true');
        expect(await secure(version), biometricKeyVersion);
        expect(await repository.isEnabled(BiometricScope.chat), isTrue);

        final read = await repository.readSecret(BiometricScope.chat);
        expect(read, isA<BiometricSecret>());
        expect((read as BiometricSecret).secret, copy.secret);
        expect(read.wrap, copy.wrap);
      });
    });
  }

  group('security analysis round 3 (2026-12-22)', () {
    test(
        'Android: a clean-up note the published 1.1.7 left pending does not '
        'delete the version-2 copy that is to be kept; the one unlock still '
        'reads it', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      // 1.1.7: the delete of the first, weak copy failed (the note stays),
      // and the person turned quick unlock on again (a version-2 copy).
      build({flag: 'true', version: '2', cleanup: 'true'});
      biometricStorage.files[legacyName] = _FakeStorageFile(legacyName)
        ..value = password;
      biometricStorage.files[legacyV2Name] = _FakeStorageFile(legacyV2Name)
        ..value = password;

      expect(
        await repository.checkOutdatedCopy(BiometricScope.chat),
        OutdatedBiometricCopy.kept,
      );
      // The weak old item went; the kept one was not touched.
      expect(biometricStorage.files[legacyName]!.calls, ['delete']);
      expect(biometricStorage.files[legacyV2Name]!.calls, isEmpty);
      expect(await secure(convert), 'true');
      // The note stays for the full clean-up when the kept copy ends.
      expect(await secure(cleanup), 'true');
      expect(await repository.isEnabled(BiometricScope.chat), isTrue);

      final read = await repository.readLegacyPassword(BiometricScope.chat);
      expect(read, isA<BiometricLegacyPassword>());
      expect((read as BiometricLegacyPassword).password, password);

      // The converting unlock makes the new copy; then everything old goes.
      expect(
        await repository.enable(BiometricScope.chat, copy),
        BiometricEnableResult.enabled,
      );
      expect(biometricStorage.files[legacyV2Name]!.calls, ['read', 'delete']);
      expect(await secure(cleanup), isNull);
      expect(await secure(convert), isNull);
    });

    test(
        'Android: the same note with the old delete still failing keeps the '
        'version-2 copy as well', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      build({flag: 'true', version: '2', cleanup: 'true'}, failDelete: true);
      biometricStorage.files[legacyV2Name] =
          _FakeStorageFile(legacyV2Name, failDelete: true)..value = password;

      expect(
        await repository.checkOutdatedCopy(BiometricScope.chat),
        OutdatedBiometricCopy.kept,
      );
      expect(biometricStorage.files[legacyV2Name]!.calls, isEmpty);
      final read = await repository.readLegacyPassword(BiometricScope.chat);
      expect(read, isA<BiometricLegacyPassword>());
    });

    test(
        'Android: a pending note over a weak copy (before version 2) still '
        'deletes every old item', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      build({cleanup: 'true'});
      biometricStorage.files[legacyName] = _FakeStorageFile(legacyName)
        ..value = password;

      expect(
        await repository.checkOutdatedCopy(BiometricScope.chat),
        OutdatedBiometricCopy.none,
      );
      expect(biometricStorage.files[legacyName]!.calls, ['delete']);
      expect(biometricStorage.files[legacyV2Name]!.calls, ['delete']);
      expect(await secure(cleanup), isNull);
    });

    for (final platform in [TargetPlatform.android, TargetPlatform.iOS]) {
      final readable =
          platform == TargetPlatform.android ? legacyV2Name : legacyName;

      test(
          '${platform.name}: a kept copy does not wait without end: after '
          '${BiometricAuthRepository.legacyCopyKeptFor.inDays} days it is '
          'deleted unread and quick unlock is off', () async {
        debugDefaultTargetPlatformOverride = platform;
        build({flag: 'true', version: '2'});
        biometricStorage.files[readable] = _FakeStorageFile(readable)
          ..value = password;

        expect(
          await repository.checkOutdatedCopy(BiometricScope.chat),
          OutdatedBiometricCopy.kept,
        );
        expect(
          await secure(until),
          '${today.add(BiometricAuthRepository.legacyCopyKeptFor).millisecondsSinceEpoch}',
        );

        // One day before the end: still kept, still unread.
        today = today.add(
          BiometricAuthRepository.legacyCopyKeptFor - const Duration(days: 1),
        );
        expect(
          await repository.checkOutdatedCopy(BiometricScope.chat),
          OutdatedBiometricCopy.kept,
        );
        expect(biometricStorage.files[readable]!.calls, isEmpty);

        today = today.add(const Duration(days: 1));
        expect(
          await repository.checkOutdatedCopy(BiometricScope.chat),
          OutdatedBiometricCopy.dropped,
        );
        expect(biometricStorage.files[readable]!.calls, ['delete']);
        expect(await secure(convert), isNull);
        expect(await secure(until), isNull);
        expect(await secure(flag), isNull);
        expect(await repository.isEnabled(BiometricScope.chat), isFalse);
        expect(
          await repository.checkOutdatedCopy(BiometricScope.chat),
          OutdatedBiometricCopy.none,
        );
      });
    }

    test(
        'a copy marked as waiting by an earlier build of this version (no '
        'end written) gets its time from now', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      build({flag: 'true', version: '2', convert: 'true'});
      biometricStorage.files[legacyName] = _FakeStorageFile(legacyName)
        ..value = password;

      expect(
        await repository.checkOutdatedCopy(BiometricScope.chat),
        OutdatedBiometricCopy.kept,
      );
      expect(await secure(until), isNotNull);
      today = today.add(BiometricAuthRepository.legacyCopyKeptFor);
      expect(
        await repository.checkOutdatedCopy(BiometricScope.chat),
        OutdatedBiometricCopy.dropped,
      );
    });

    test('the converting unlock and a typed password clear the end as well',
        () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      build({flag: 'true', version: '2'});
      await repository.checkOutdatedCopy(BiometricScope.chat);
      expect(await secure(until), isNotNull);
      expect(await repository.dropLegacyCopy(BiometricScope.chat), isTrue);
      expect(await secure(until), isNull);
    });
  });

  test('the version is the one that stopped storing passwords', () {
    expect(biometricKeyVersion, '3');
  });

  group('reading the copy', () {
    setUp(() {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      build({
        flag: 'true',
        version: biometricKeyVersion,
        wrapKey: base64Encode(copy.wrap),
      });
    });

    _FakeStorageFile file() => biometricStorage.files.putIfAbsent(
          secretName,
          () => _FakeStorageFile(secretName),
        );

    test('a stored secret comes back with its wrap', () async {
      file().value = copy.secret;
      final read = await repository.readSecret(BiometricScope.chat);
      expect(read, isA<BiometricSecret>());
      expect((read as BiometricSecret).secret, copy.secret);
      expect(read.wrap, copy.wrap);
    });

    test('no secret (the plugin deleted an invalidated key) is "gone"',
        () async {
      file();
      expect(
        await repository.readSecret(BiometricScope.chat),
        isA<BiometricCopyGone>(),
      );
    });

    test('a missing wrap is "gone", and no prompt is shown for it', () async {
      build({flag: 'true', version: biometricKeyVersion});
      expect(
        await repository.readSecret(BiometricScope.chat),
        isA<BiometricCopyGone>(),
      );
      expect(biometricStorage.files, isEmpty);
    });

    test('a wrap that is not base64 is "gone"', () async {
      build({flag: 'true', version: biometricKeyVersion, wrapKey: '%%%'});
      expect(
        await repository.readSecret(BiometricScope.chat),
        isA<BiometricCopyGone>(),
      );
      expect(biometricStorage.files, isEmpty);
    });

    for (final error in <Exception>[
      AuthException(AuthExceptionCode.userCanceled, 'cancel'),
      AuthException(AuthExceptionCode.unknown, 'Too many attempts'),
      PlatformException(code: 'SecurityError'),
    ]) {
      test('$error is "not read" and keeps the setting', () async {
        file().readError = error;
        expect(
          await repository.readSecret(BiometricScope.chat),
          isA<BiometricNotRead>(),
        );
        expect(await secure(flag), 'true');
        expect(await secure(wrapKey), isNotNull);
      });
    }
  });

  group('turning biometrics off', () {
    setUp(() => debugDefaultTargetPlatformOverride = TargetPlatform.android);

    test('deletes the wrap, the flag and the secret', () async {
      build({});
      await repository.enable(BiometricScope.chat, copy);

      await repository.disable(BiometricScope.chat);

      expect(await secure(wrapKey), isNull);
      expect(await secure(flag), isNull);
      expect(biometricStorage.files[secretName]!.calls, ['write', 'delete']);
      expect(
        await repository.readSecret(BiometricScope.chat),
        isA<BiometricCopyGone>(),
      );
    });

    test(
        'a secret that cannot be deleted is no usable copy: the wrap is gone '
        'first', () async {
      build({}, failDelete: true);
      await repository.enable(BiometricScope.chat, copy);
      final file = biometricStorage.files[secretName]!;

      await repository.disable(BiometricScope.chat);

      // The secret is still behind the biometric prompt…
      expect(file.value, copy.secret);
      // …but nothing it could open is left, and nothing asks for it.
      expect(await secure(wrapKey), isNull);
      expect(await secure(flag), isNull);
      file.calls.clear();
      expect(
        await repository.readSecret(BiometricScope.chat),
        isA<BiometricCopyGone>(),
      );
      expect(file.calls, isEmpty);
    });

    test('each scope has its own wrap', () async {
      build({});
      await repository.enable(BiometricScope.chat, copy);
      await repository.enable(BiometricScope.vault, copy);

      await repository.disable(BiometricScope.vault);

      expect(await secure('quick_unlock_wrap_vault'), isNull);
      expect(await secure(wrapKey), isNotNull);
      expect(await repository.isEnabled(BiometricScope.chat), isTrue);
    });
  });

  group('turning biometrics on fails plainly', () {
    Future<BiometricEnableResult> enableWith(
      Exception error,
      TargetPlatform platform,
    ) async {
      debugDefaultTargetPlatformOverride = platform;
      build({});
      biometricStorage.files[secretName] = _FakeStorageFile(secretName)
        ..writeError = error;
      return repository.enable(BiometricScope.chat, copy);
    }

    test('a cancelled prompt is "cancelled" and enables nothing', () async {
      expect(
        await enableWith(
          AuthException(AuthExceptionCode.userCanceled, 'cancel'),
          TargetPlatform.android,
        ),
        BiometricEnableResult.cancelled,
      );
      expect(await secure(flag), isNull);
      expect(await secure(wrapKey), isNull, reason: 'no wrap is left behind');
    });

    test('Android cannot make a strong-biometric key: "not strong enough"',
        () async {
      expect(
        await enableWith(
          PlatformException(
            code: 'Unexpected Error',
            message: 'At least one biometric must be enrolled to create keys '
                'requiring user authentication for every use',
          ),
          TargetPlatform.android,
        ),
        BiometricEnableResult.notStrongEnough,
      );
      expect(await secure(flag), isNull);
      expect(await secure(wrapKey), isNull);
    });

    test('a prompt error other than cancel is "failed"', () async {
      expect(
        await enableWith(
          AuthException(AuthExceptionCode.unknown, 'lockout'),
          TargetPlatform.android,
        ),
        BiometricEnableResult.failed,
      );
      expect(await secure(wrapKey), isNull);
    });

    test('the same storage error on iOS is "failed"', () async {
      expect(
        await enableWith(
          PlatformException(code: 'SecurityError'),
          TargetPlatform.iOS,
        ),
        BiometricEnableResult.failed,
      );
    });

    test('turning it on again replaces the copy and stays on', () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      build({});
      await repository.enable(BiometricScope.chat, copy);
      final second = CryptoCoreQuickUnlock(
        secret: 'ZZZZ-ZZZZ-ZZZZ-ZZZZ-ZZZZ-ZZZZ-ZZZZ-ZZZZ',
        wrap: Uint8List.fromList([9, 9, 9]),
      );
      await repository.enable(BiometricScope.chat, second);

      final read = await repository.readSecret(BiometricScope.chat);
      expect((read as BiometricSecret).secret, second.secret);
      expect(read.wrap, second.wrap);
    });
  });

  group('whether the fingerprint step is offered', () {
    const channel = MethodChannel('com.fuzzzycore.ink/device');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;

    void enrolled({required bool answer}) => messenger.setMockMethodCallHandler(
          channel,
          (call) async => call.method == 'hasStrongBiometrics' ? answer : null,
        );

    tearDown(() => messenger.setMockMethodCallHandler(channel, null));

    for (final platform in [TargetPlatform.iOS, TargetPlatform.macOS]) {
      test(
          'on ${platform.name}, a passcode alone is not enough: Face ID or '
          'Touch ID must be enrolled', () async {
        debugDefaultTargetPlatformOverride = platform;
        build({});
        enrolled(answer: false);
        expect(await repository.canUseBiometrics(), isFalse);
        enrolled(answer: true);
        expect(await repository.canUseBiometrics(), isTrue);
        biometricStorage.canAuthenticateAnswer =
            CanAuthenticateResponse.errorNoBiometricEnrolled;
        expect(await repository.canUseBiometrics(), isFalse);
      });
    }

    test("on Android the strong-biometrics check is the plugin's", () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      build({});
      expect(await repository.canUseBiometrics(), isTrue);
    });
  });

  group("the device's quick unlock kind (final regression 2026-10-26)", () {
    const channel = MethodChannel('com.fuzzzycore.ink/device');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    var asked = 0;

    void answer(Object? Function() reply) {
      asked = 0;
      messenger.setMockMethodCallHandler(channel, (call) async {
        if (call.method != 'biometricKind') return null;
        asked++;
        return reply();
      });
    }

    tearDown(() => messenger.setMockMethodCallHandler(channel, null));

    for (final (platform, reply, kind) in [
      (TargetPlatform.iOS, 'faceId', BiometricKind.faceId),
      (TargetPlatform.iOS, 'touchId', BiometricKind.touchId),
      (TargetPlatform.macOS, 'touchId', BiometricKind.touchId),
      (TargetPlatform.android, 'fingerprint', BiometricKind.fingerprint),
      (TargetPlatform.android, 'face', BiometricKind.face),
      (TargetPlatform.android, 'other', BiometricKind.other),
      (TargetPlatform.iOS, 'opticId', BiometricKind.other),
    ]) {
      test('${platform.name} answering "$reply" is $kind, asked once',
          () async {
        debugDefaultTargetPlatformOverride = platform;
        build({});
        answer(() => reply);
        expect(await repository.biometricKind(), kind);
        expect(await repository.biometricKind(), kind);
        expect(asked, 1);
      });
    }

    test('a platform that does not say, or an error, is the generic words',
        () async {
      debugDefaultTargetPlatformOverride = TargetPlatform.windows;
      build({});
      answer(() => 'faceId');
      expect(await repository.biometricKind(), BiometricKind.other);
      expect(asked, 0);

      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      build({});
      answer(() => throw PlatformException(code: 'boom'));
      expect(await repository.biometricKind(), BiometricKind.other);
    });
  });
}
