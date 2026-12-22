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
        bootClock: () => const Duration(hours: 1),
      );
      final data = await repository.read();
      expect(data.remainingAt(wall), const Duration(seconds: 30));
    });
  });

  group('security analysis round 2 (2026-12-22): one clock that cannot be set',
      () {
    late Duration boot;
    AppLockThrottleRepository process({
      AppLockThrottleLocalDataSource? source,
    }) =>
        AppLockThrottleRepository(
          localDataSource: source ?? AppLockThrottleLocalDataSource(),
          now: () => wall,
          bootClock: () => boot,
        );

    /// Real time passes: both clocks move.
    void pass(Duration time) {
      wall = wall.add(time);
      boot += time;
    }

    /// [times] wrong passwords, each after the wait before it.
    Future<void> failWaiting(AppLockThrottleRepository repo, int times) async {
      for (var i = 0; i < times; i++) {
        final data = await repo.read();
        pass(data.remainingAt(wall));
        await repo.save((await repo.read()).afterFailure(wall));
      }
    }

    setUp(() => boot = const Duration(hours: 5));

    test(
        'a phone that slept through the wait has served it: after 20 '
        'minutes the 15-minute wait is over', () async {
      final repository = process();
      await failWaiting(repository, 10);
      expect(
        (await repository.read()).remainingAt(wall),
        const Duration(minutes: 15),
      );

      pass(const Duration(minutes: 20));

      expect(repository.remainingNow(), Duration.zero);
      final data = await repository.read();
      expect(data.remainingAt(wall), Duration.zero);
      expect(data.failedAttempts, 10);
    });

    test(
        'a new process waits only the rest: 14:50 with the app closed and '
        'no try leaves 10 seconds, not 15 minutes again', () async {
      await failWaiting(process(), 10);
      pass(const Duration(minutes: 14, seconds: 50));

      final restarted = process();
      expect(restarted.remainingNow(), isNull);
      expect(
        (await restarted.read()).remainingAt(wall),
        const Duration(seconds: 10),
      );
      expect(restarted.remainingNow(), const Duration(seconds: 10));
    });

    test('the date moved forward or back changes nothing', () async {
      final repository = process();
      await failWaiting(repository, 6);
      pass(const Duration(seconds: 20));

      wall = wall.add(const Duration(days: 400));
      expect(
        (await repository.read()).remainingAt(wall),
        const Duration(seconds: 40),
      );
      expect(
        (await process().read()).remainingAt(wall),
        const Duration(seconds: 40),
      );
      wall = wall.subtract(const Duration(days: 900));
      expect(
        (await process().read()).remainingAt(wall),
        const Duration(seconds: 40),
      );
      expect(repository.remainingNow(), const Duration(seconds: 40));
    });

    test(
        'after the device restarted, the recorded part counts and the rest '
        'is waited again; then the wait ends', () async {
      final repository = process();
      await failWaiting(repository, 6);
      // Read while it runs (the lock screen's countdown): progress is
      // recorded once it moved by five seconds.
      pass(const Duration(seconds: 4));
      await repository.read();
      pass(const Duration(seconds: 19));
      await repository.read();
      pass(const Duration(seconds: 3));

      // Off and on again: the boot clock starts over, an hour passes.
      wall = wall.add(const Duration(hours: 1));
      boot = const Duration(seconds: 50);
      final afterBoot = process();
      expect(
        (await afterBoot.read()).remainingAt(wall),
        const Duration(seconds: 37),
      );
      pass(const Duration(seconds: 36));
      expect(
        (await afterBoot.read()).remainingAt(wall),
        const Duration(seconds: 1),
      );
      pass(const Duration(seconds: 1));
      expect((await afterBoot.read()).remainingAt(wall), Duration.zero);
      expect((await process().read()).remainingAt(wall), Duration.zero);
    });

    test(
        'a count that cannot be read heals: it is replaced by a readable '
        '30-second wait once, and the right password then clears it', () async {
      final source = _FailingThrottle()..readsFail = 1;
      final repository = process(source: source);

      expect(
        (await repository.read()).remainingAt(wall),
        const Duration(seconds: 30),
      );
      expect(source.writes, 1);

      // The entry is readable now: the same wait, counted down, no new one.
      pass(const Duration(seconds: 12));
      final later = await repository.read();
      expect(later.remainingAt(wall), const Duration(seconds: 18));
      expect(later.failedAttempts, AppLockThrottleData.freeAttempts);
      pass(const Duration(seconds: 18));
      expect((await repository.read()).remainingAt(wall), Duration.zero);

      await repository.clear();
      expect(await repository.read(), AppLockThrottleData.none);
    });

    test(
        'a damaged value is never "no wrong tries": it is a wait, and it '
        'heals the same way', () async {
      await const FlutterSecureStorage().write(
        key: AppLockThrottleLocalDataSource.storageKey,
        value: 'garbage',
      );
      final repository = process();
      expect(
        (await repository.read()).remainingAt(wall),
        const Duration(seconds: 30),
      );
      expect(
        await const FlutterSecureStorage()
            .read(key: AppLockThrottleLocalDataSource.storageKey),
        startsWith('5;'),
      );
      pass(const Duration(hours: 5));
      expect((await process().read()).remainingAt(wall), Duration.zero);
    });

    test(
        'a storage that takes no read and no write: still a wait, then the '
        'password may be tried; wrong tries count on in memory; never '
        'refused for good', () async {
      final source = _FailingThrottle()
        ..readsFail = 1 << 30
        ..writesFail = true;
      final repository = process(source: source);

      for (var i = 0; i < 5; i++) {
        expect(
          (await repository.read()).remainingAt(wall),
          Duration(seconds: 30 - 6 * i),
        );
        pass(const Duration(seconds: 6));
      }
      // Served: a try is allowed. A wrong one earns the next wait.
      final served = await repository.read();
      expect(served.remainingAt(wall), Duration.zero);
      await repository.save(served.afterFailure(wall));
      final next = await repository.read();
      expect(next.failedAttempts, AppLockThrottleData.freeAttempts + 1);
      expect(next.remainingAt(wall), const Duration(minutes: 1));
      pass(const Duration(hours: 5));
      expect((await repository.read()).remainingAt(wall), Duration.zero);
    });
  });

  group('security analysis round 3 (2026-12-22)', () {
    late Duration boot;
    AppLockThrottleRepository process() => AppLockThrottleRepository(
          localDataSource: AppLockThrottleLocalDataSource(),
          now: () => wall,
          bootClock: () => boot,
        );

    void pass(Duration time) {
      wall = wall.add(time);
      boot += time;
    }

    Future<String?> stored() => const FlutterSecureStorage()
        .read(key: AppLockThrottleLocalDataSource.storageKey);

    setUp(() => boot = const Duration(hours: 5));

    test(
        'a wait served with the app closed is recorded as over, so a '
        'restart of the device does not impose it again', () async {
      final first = process();
      for (var i = 0; i < 10; i++) {
        final data = await first.read();
        pass(data.remainingAt(wall));
        await first.save((await first.read()).afterFailure(wall));
      }
      expect(
        (await first.read()).remainingAt(wall),
        const Duration(minutes: 15),
      );

      // The app is closed for an hour: the wait is over.
      pass(const Duration(hours: 1));
      final second = process();
      final seen = await second.read();
      expect(seen.remainingAt(wall), Duration.zero);
      expect(seen.failedAttempts, 10);
      // Recorded: the same count, no wait left to repeat.
      final record = await AppLockThrottleLocalDataSource().read();
      expect(record.failedAttempts, 10);
      expect(record.lockedUntil, isNull);
      final written = await stored();
      // A second read writes nothing more.
      await second.read();
      expect(await stored(), written);

      // The device restarts, twice: no wait either time.
      for (final uptime in [40, 15]) {
        boot = Duration(seconds: uptime);
        wall = wall.add(const Duration(minutes: 2));
        final again = await process().read();
        expect(again.remainingAt(wall), Duration.zero);
        expect(again.failedAttempts, 10);
      }

      // The next wrong password still moves on from the same count.
      final last = process();
      await last.save((await last.read()).afterFailure(wall));
      final next = await last.read();
      expect(next.failedAttempts, 11);
      expect(next.remainingAt(wall), const Duration(minutes: 15));
    });

    test('a wait not yet served is still waited after a restart', () async {
      final first = process();
      for (var i = 0; i < AppLockThrottleData.freeAttempts; i++) {
        await first.save((await first.read()).afterFailure(wall));
      }
      boot = const Duration(seconds: 10);
      expect(
        (await process().read()).remainingAt(wall),
        const Duration(seconds: 30),
      );
    });
  });

  test('the device has a boot clock here, and it moves forward', () async {
    final first = BootClock.read() ?? Duration.zero;
    expect(first, greaterThan(Duration.zero));
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(BootClock.read() ?? Duration.zero, greaterThan(first));
  });
}

class _UnreadableThrottle extends AppLockThrottleLocalDataSource {
  @override
  Future<AppLockThrottleData> read() async =>
      throw Exception('storage unreadable');
}

/// A count whose first [readsFail] reads throw, and whose writes throw
/// while [writesFail] is set.
class _FailingThrottle extends AppLockThrottleLocalDataSource {
  int readsFail = 0;
  bool writesFail = false;
  int writes = 0;

  @override
  Future<AppLockThrottleData> read() async {
    if (readsFail > 0) {
      readsFail--;
      throw Exception('storage unreadable');
    }
    return super.read();
  }

  @override
  Future<void> write(AppLockThrottleData data) async {
    if (writesFail) throw Exception('storage read-only');
    writes++;
    return super.write(data);
  }
}
