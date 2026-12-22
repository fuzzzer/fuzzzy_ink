import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:mocktail/mocktail.dart';

class MockAppResetLocalDataSource extends Mock
    implements AppResetLocalDataSource {}

class MockBiometricAuthRepository extends Mock
    implements BiometricAuthRepository {}

class MockCryptoCoreService extends Mock implements CryptoCoreService {}

class MockSecureStorage extends Mock implements FlutterSecureStorage {}

/// "Erase everything" is the one way out of a device whose keys cannot be
/// read. It must work exactly then (security analysis round 2, 2026-12-22):
/// before, an Android key storage that failed for good failed the erase at
/// its first step, with nothing erased and no other way on.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const deviceChannel = MethodChannel('com.fuzzzycore.ink/device');
  final broken = PlatformException(
    code: 'Exception',
    message: 'Migration failed after algorithm change',
  );

  late MockAppResetLocalDataSource data;
  late MockBiometricAuthRepository biometrics;
  late MockSecureStorage storage;
  late List<String> steps;
  late AppResetRepository repository;

  setUpAll(() => registerFallbackValue(BiometricScope.chat));

  setUp(() {
    steps = [];
    data = MockAppResetLocalDataSource();
    when(data.clearDatabase).thenAnswer((_) async => steps.add('database'));
    when(data.deleteChatStates).thenAnswer((_) async => steps.add('chats'));
    when(data.deleteVault).thenAnswer((_) async => steps.add('safe'));
    when(data.deleteSealedFiles).thenAnswer((_) async => steps.add('files'));
    when(data.wipePlainCopies).thenAnswer((_) async => steps.add('plain'));
    when(
      () => data.clearPreferences(
        keepFirstRunChoices: any(named: 'keepFirstRunChoices'),
      ),
    ).thenAnswer((_) async => steps.add('preferences'));
    when(data.discardPendingLink).thenReturn(null);
    biometrics = MockBiometricAuthRepository();
    when(() => biometrics.disable(any(), everyCopy: true))
        .thenAnswer((_) async => steps.add('biometrics'));
    storage = MockSecureStorage();
    when(() => storage.deleteAll()).thenAnswer((_) async {});
    when(() => storage.containsKey(key: any(named: 'key')))
        .thenAnswer((_) async => false);
    final core = MockCryptoCoreService();
    when(core.close).thenAnswer((_) async => const CryptoCoreSuccess(null));
    repository = AppResetRepository(
      localDataSource: data,
      masterKeyLocalDataSource: MasterKeyLocalDataSource(
        secureStorage: storage,
        legacyStorage: storage,
      ),
      biometricAuthRepository: biometrics,
      cryptoCoreService: core,
    );
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(deviceChannel, null);
  });

  void brokenAndroidStorage({required bool runnerClears}) {
    debugDefaultTargetPlatformOverride = TargetPlatform.android;
    when(() => storage.deleteAll()).thenThrow(broken);
    when(() => storage.containsKey(key: any(named: 'key'))).thenThrow(broken);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(deviceChannel, (call) async {
      if (call.method != 'clearSecureStorage') return null;
      if (!runnerClears) throw PlatformException(code: 'clear_failed');
      steps.add('runner cleared the key storage');
      // The plugin never started, so it starts clean on its next call.
      when(() => storage.containsKey(key: any(named: 'key')))
          .thenAnswer((_) async => false);
      return null;
    });
  }

  const everything = [
    'biometrics',
    'biometrics',
    'database',
    'chats',
    'safe',
    'files',
    'plain',
    'preferences',
  ];

  test('a working storage: keys first, then every piece of data', () async {
    final res = await repository.eraseEverything();

    expect(res, isA<CryptoCoreSuccess<void>>());
    expect(steps, everything);
    verify(() => storage.deleteAll()).called(1);
  });

  test(
      'Android, key storage failing for good: the erase goes through, keys '
      'first, then every piece of data', () async {
    brokenAndroidStorage(runnerClears: true);

    final res = await repository.eraseEverything();

    expect(res, isA<CryptoCoreSuccess<void>>());
    expect(steps, ['runner cleared the key storage', ...everything]);
  });

  test(
      'the keys could not be removed at all: the erase fails and no data '
      'is touched (the keys go first)', () async {
    brokenAndroidStorage(runnerClears: false);

    final res = await repository.eraseEverything();

    expect((res as CryptoCoreFailure<void>).type, CryptoCoreFailureType.io);
    expect(steps, isEmpty);
  });

  test('a biometric copy that cannot be deleted never stops the erase',
      () async {
    when(() => biometrics.disable(any(), everyCopy: true))
        .thenThrow(PlatformException(code: 'keystore busy'));

    final res = await repository.eraseEverything();

    expect(res, isA<CryptoCoreSuccess<void>>());
    expect(steps, everything.sublist(2));
  });
}
