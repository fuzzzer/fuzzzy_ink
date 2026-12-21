import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/src/src.dart';

/// The wrong-password wait (security review 2026-10-26): moving the device
/// clock forward does not end a wait while the app runs, and the safe's own
/// password has its own count.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late DateTime wall;
  AppLockThrottleRepository master() => AppLockThrottleRepository(
        localDataSource: AppLockThrottleLocalDataSource(),
        now: () => wall,
      );

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    wall = DateTime(2026, 10, 26, 12);
  });

  Future<void> fail(AppLockThrottleRepository repository, int times) async {
    for (var i = 0; i < times; i++) {
      await repository.save((await repository.read()).afterFailure(wall));
    }
  }

  test('a wait survives the clock moved forward while the app runs', () async {
    final repository = master();
    await fail(repository, AppLockThrottleData.freeAttempts);
    expect((await repository.read()).remainingAt(wall), isNot(Duration.zero));

    wall = wall.add(const Duration(days: 1));
    final remaining = (await repository.read()).remainingAt(wall);
    expect(remaining, greaterThan(const Duration(seconds: 25)));
    expect(remaining, lessThanOrEqualTo(const Duration(seconds: 30)));
  });

  test('a clock moved back never makes the wait longer than its step',
      () async {
    final repository = master();
    await fail(repository, AppLockThrottleData.freeAttempts);
    wall = wall.subtract(const Duration(days: 3));
    expect(
      (await repository.read()).remainingAt(wall),
      lessThanOrEqualTo(const Duration(seconds: 30)),
    );
  });

  test('a right password ends the wait on both clocks', () async {
    final repository = master();
    await fail(repository, AppLockThrottleData.freeAttempts);
    await repository.clear();
    wall = wall.add(const Duration(days: 1));
    expect((await repository.read()).remainingAt(wall), Duration.zero);
    expect((await repository.read()).failedAttempts, 0);
  });

  test("My safe's own password keeps its own count", () async {
    final repository = master();
    final vault = VaultPasswordThrottleRepository(
      localDataSource: AppLockThrottleLocalDataSource(
        key: AppLockThrottleLocalDataSource.vaultPasswordKey,
      ),
      now: () => wall,
    );
    await fail(vault, 2);
    expect((await vault.read()).failedAttempts, 2);
    expect((await repository.read()).failedAttempts, 0);
  });

  group('security analysis round 1 (2026-12-21)', () {
    test(
        'a restart after moving the clock forward does not end the wait: '
        'the new process waits out what was not measured', () async {
      await fail(master(), AppLockThrottleData.freeAttempts);

      wall = wall.add(const Duration(days: 1));
      final restarted = master();
      final remaining = (await restarted.read()).remainingAt(wall);
      expect(remaining, greaterThan(const Duration(seconds: 25)));
      expect(remaining, lessThanOrEqualTo(const Duration(seconds: 30)));
    });

    test('progress measured in a running app is kept across a restart',
        () async {
      await const FlutterSecureStorage().write(
        key: AppLockThrottleLocalDataSource.storageKey,
        value: '5;${wall.millisecondsSinceEpoch + 5000};20000',
      );
      final remaining = (await master().read()).remainingAt(wall);
      expect(remaining, greaterThan(const Duration(seconds: 5)));
      expect(remaining, lessThanOrEqualTo(const Duration(seconds: 10)));
    });

    test('a count written by an older build (no progress) still waits',
        () async {
      await const FlutterSecureStorage().write(
        key: AppLockThrottleLocalDataSource.storageKey,
        value: '5;${wall.millisecondsSinceEpoch - 1000}',
      );
      expect(
        (await master().read()).remainingAt(wall),
        greaterThan(const Duration(seconds: 25)),
      );
    });

    test('a wait fully measured ends', () async {
      await const FlutterSecureStorage().write(
        key: AppLockThrottleLocalDataSource.storageKey,
        value: '5;${wall.millisecondsSinceEpoch - 1000};30000',
      );
      expect((await master().read()).remainingAt(wall), Duration.zero);
    });

    test('a count that cannot be read is a wait, never "none"', () async {
      final repository = AppLockThrottleRepository(
        localDataSource: _UnreadableThrottle(),
        now: () => wall,
      );
      final data = await repository.read();
      expect(data.remainingAt(wall), const Duration(seconds: 30));
    });
  });
}

class _UnreadableThrottle extends AppLockThrottleLocalDataSource {
  @override
  Future<AppLockThrottleData> read() async =>
      throw Exception('storage unreadable');
}
