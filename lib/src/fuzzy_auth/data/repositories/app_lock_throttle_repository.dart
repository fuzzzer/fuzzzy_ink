import 'package:flutter/foundation.dart';
import 'package:fuzzzy_ink/src/src.dart';

/// Never throws, and never answers "no wait" when it cannot tell: a count
/// that cannot be read is a wait ([AppLockThrottleData.unreadable]); a write
/// failure is logged.
///
/// The wait is kept on the wall clock (so it survives a restart) and, while
/// the app runs, on a monotonic clock as well (security review 2026-10-26):
/// moving the device clock forward does not end a wait in the running app;
/// [read] answers whichever end is later. A clock moved back never makes a
/// wait longer than its step ([AppLockThrottleData.remainingAt]).
///
/// Across a restart the wall clock alone is not trusted either (security
/// analysis round 1, 2026-12-21): the part of the wait a running app has
/// measured is stored with it ([AppLockThrottleData.served], updated at
/// every read), and a new process waits out the rest on its own monotonic
/// clock. So a restart after moving the clock forward does not end a wait;
/// the cost is that time with the app closed does not count either.
class AppLockThrottleRepository {
  AppLockThrottleRepository({
    required AppLockThrottleLocalDataSource localDataSource,
    DateTime Function()? now,
    @visibleForTesting Duration Function()? monotonic,
  })  : _localDataSource = localDataSource,
        _now = now ?? DateTime.now {
    final watch = Stopwatch()..start();
    _elapsed = monotonic ?? () => watch.elapsed;
  }

  final AppLockThrottleLocalDataSource _localDataSource;
  final DateTime Function() _now;

  /// Time on this process's monotonic clock.
  late final Duration Function() _elapsed;

  /// The end of the current wait on [_elapsed], or `null`.
  Duration? _monotonicEnd;

  Future<AppLockThrottleData> read() async {
    AppLockThrottleData data;
    try {
      data = await _localDataSource.read();
    } catch (e) {
      logger.w('App-lock throttle could not be read: $e');
      return AppLockThrottleData.unreadable(_now());
    }
    final wait = AppLockThrottleData.waitAfter(data.failedAttempts);
    if (data.failedAttempts == 0 ||
        data.lockedUntil == null ||
        wait == Duration.zero) {
      return data;
    }
    var end = _monotonicEnd;
    if (end == null) {
      // A new process: what no running app measured yet is waited out now.
      final unserved = wait - data.served;
      if (unserved <= Duration.zero) return data;
      end = _monotonicEnd = _elapsed() + unserved;
    }
    final left = end - _elapsed();
    if (left <= Duration.zero) return data;
    await _keepServed(data, wait - left);
    final monotonicUntil = _now().add(left);
    final until = data.lockedUntil;
    if (until != null && !until.isBefore(monotonicUntil)) return data;
    return AppLockThrottleData(
      failedAttempts: data.failedAttempts,
      lockedUntil: monotonicUntil,
      served: data.served,
    );
  }

  /// Stores how much of the wait was measured, when it moved by a second
  /// or more since it was last stored.
  Future<void> _keepServed(AppLockThrottleData data, Duration served) async {
    if (served - data.served < const Duration(seconds: 1)) return;
    try {
      await _localDataSource.write(data.withServed(served));
    } catch (e) {
      logger.w('App-lock throttle progress could not be saved: $e');
    }
  }

  Future<void> save(AppLockThrottleData data) async {
    final until = data.lockedUntil;
    if (until != null) {
      var left = until.difference(_now());
      final cap = AppLockThrottleData.waitAfter(data.failedAttempts);
      if (left > cap) left = cap;
      _monotonicEnd = left > Duration.zero ? _elapsed() + left : null;
    }
    try {
      await _localDataSource.write(data);
    } catch (e) {
      logger.w('App-lock throttle could not be saved: $e');
    }
  }

  Future<void> clear() async {
    _monotonicEnd = null;
    try {
      await _localDataSource.delete();
    } catch (e) {
      logger.w('App-lock throttle could not be cleared: $e');
    }
  }
}

/// My safe's own password: the same rules as the master password, its own
/// count (security review 2026-10-26).
class VaultPasswordThrottleRepository extends AppLockThrottleRepository {
  VaultPasswordThrottleRepository({
    required super.localDataSource,
    super.now,
    super.monotonic,
  });
}
