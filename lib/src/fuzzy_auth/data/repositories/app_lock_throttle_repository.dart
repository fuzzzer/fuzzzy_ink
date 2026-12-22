import 'package:flutter/foundation.dart';
import 'package:fuzzzy_ink/src/src.dart';

/// The wrong-password count and the wait it imposes. Never throws, and
/// never answers "no wait" when it cannot tell.
///
/// **One clock.** The wait is measured on the device's boot clock
/// ([BootClock]: time since the device started, sleep included), which
/// nobody can set (security analysis round 2, 2026-12-22). The record keeps
/// how much of the wait had passed and the boot clock's reading at that
/// moment ([AppLockThrottleData.served], [AppLockThrottleData.bootMark]);
/// whatever the clock has moved on since counts, with the app open, closed
/// or the phone asleep. So:
///
/// - moving the device's date and time changes nothing, in a running app
///   or across a restart of it (security review 2026-10-26, analysis round
///   1);
/// - a phone that slept through the wait has served it (before, the
///   process stopwatch stood still while the lock screen's countdown ran
///   down, and the right password was refused at zero);
/// - closing the app does not start the wait again;
/// - after the device itself restarted, the clock reads less than the
///   mark: only what was recorded as served counts and the rest is waited
///   again. Progress is recorded every few seconds while it is read
///   ([read], which the lock screen's countdown calls), so that rest is
///   short; a wait found fully served is recorded as over, so it is never
///   waited a second time.
///
/// What [read] answers carries the wait as an end on the wall clock of this
/// moment, for the callers' `remainingAt(now)`; [remainingNow] gives the
/// same without a storage read, for a countdown.
///
/// **A count that cannot be read** (a storage error, a damaged value) is a
/// wait, never "none". The first time it happens in a process, the entry
/// is replaced by a readable record of that wait, so a damaged count heals
/// after one wait instead of refusing every password for good. If the
/// storage takes no write either, the count lives in memory for this
/// process: still a wait, then tries, never open by default.
class AppLockThrottleRepository {
  AppLockThrottleRepository({
    required AppLockThrottleLocalDataSource localDataSource,
    DateTime Function()? now,
    @visibleForTesting Duration Function()? bootClock,
  })  : _localDataSource = localDataSource,
        _now = now ?? DateTime.now {
    // Where the device has no boot clock, this process's own: a new
    // process then reads less than any mark and waits out the unserved
    // rest, as after a restart of the device.
    final watch = Stopwatch()..start();
    _bootClock = bootClock ?? () => BootClock.read() ?? watch.elapsed;
  }

  /// How far the wait must have moved on before its progress is written
  /// again.
  static const _recordEvery = Duration(seconds: 5);

  final AppLockThrottleLocalDataSource _localDataSource;
  final DateTime Function() _now;
  late final Duration Function() _bootClock;

  /// The end of the current wait on [_bootClock]; `null` when none runs.
  Duration? _bootEnd;

  /// Whether [_bootEnd] reflects a read or a save of this process.
  bool _known = false;

  /// The count while the storage can be neither read nor written.
  AppLockThrottleData? _memory;

  /// A mark taken by this process for a record whose own mark is unusable
  /// (an older build's, or one from before the device restarted) when the
  /// new mark could not be written: the wait still ends.
  ({DateTime? lockedUntil, int failedAttempts, Duration mark})? _ownMark;

  /// The wait left right now, without a storage read; `null` before the
  /// first [read] or [save] of this process.
  Duration? remainingNow() {
    if (!_known) return null;
    final end = _bootEnd;
    if (end == null) return Duration.zero;
    final left = end - _bootClock();
    return left > Duration.zero ? left : Duration.zero;
  }

  Future<AppLockThrottleData> read() async {
    AppLockThrottleData data;
    try {
      data = await _localDataSource.read();
    } catch (e) {
      logger.w('App-lock throttle could not be read: ${e.runtimeType}');
      return _measured(await _repaired());
    }
    _memory = null;
    return _measured(data);
  }

  /// The record a damaged entry is replaced with, once per process.
  Future<AppLockThrottleData> _repaired() async {
    final kept = _memory;
    if (kept != null) return kept;
    final fresh = AppLockThrottleData.unreadable(
      _now(),
      bootMark: _bootClock(),
    );
    _memory = fresh;
    try {
      await _localDataSource.write(fresh);
    } catch (e) {
      logger.w('App-lock throttle could not be repaired: ${e.runtimeType}');
    }
    return fresh;
  }

  /// [data] with its wait as it stands on the boot clock now.
  Future<AppLockThrottleData> _measured(AppLockThrottleData data) async {
    _known = true;
    final wait = AppLockThrottleData.waitAfter(data.failedAttempts);
    if (data.failedAttempts == 0 ||
        data.lockedUntil == null ||
        wait == Duration.zero) {
      _bootEnd = null;
      return data;
    }
    final boot = _bootClock();
    var mark = data.bootMark;
    if (mark == null || boot < mark) {
      // An older build's record, or the device restarted: nothing but
      // `served` counts, and the rest is measured from now.
      final own = _ownMark;
      if (own != null &&
          own.lockedUntil == data.lockedUntil &&
          own.failedAttempts == data.failedAttempts &&
          boot >= own.mark) {
        mark = own.mark;
      } else {
        mark = boot;
        _ownMark = (
          lockedUntil: data.lockedUntil,
          failedAttempts: data.failedAttempts,
          mark: boot,
        );
        await _record(data.withProgress(data.served, boot));
      }
    }
    final credit = boot - mark;
    final served = data.served + credit;
    if (served >= wait) {
      _bootEnd = null;
      _ownMark = null;
      // The count stays; its wait is over, whatever the wall clock says.
      // That is recorded once: left as it was, the record still said
      // "nothing served", and after a restart of the device (the boot
      // clock reads less than the mark) the whole wait was imposed again,
      // at every restart until a password was tried (security analysis
      // round 3, 2026-12-22). A write that fails is tried at the next read.
      final over = AppLockThrottleData(failedAttempts: data.failedAttempts);
      await _record(over);
      return over;
    }
    if (credit >= _recordEvery) {
      await _record(data.withProgress(served, boot));
    }
    final left = wait - served;
    _bootEnd = boot + left;
    return AppLockThrottleData(
      failedAttempts: data.failedAttempts,
      lockedUntil: _now().add(left),
      served: served,
      bootMark: boot,
    );
  }

  Future<void> _record(AppLockThrottleData data) async {
    if (_memory != null) _memory = data;
    try {
      await _localDataSource.write(data);
    } catch (e) {
      logger.w('App-lock throttle progress could not be saved: $e');
    }
  }

  /// Keeps [data]; a wait in it starts on the boot clock now. A wait given
  /// as shorter than its step (its end on the wall clock is nearer) keeps
  /// that length.
  Future<void> save(AppLockThrottleData data) async {
    _known = true;
    _ownMark = null;
    final boot = _bootClock();
    final wait = AppLockThrottleData.waitAfter(data.failedAttempts);
    final left = data.remainingAt(_now());
    final kept = left > Duration.zero
        ? data.withProgress(wait - left, boot)
        : data.withProgress(Duration.zero, null);
    _bootEnd = left > Duration.zero ? boot + left : null;
    if (_memory != null) _memory = kept;
    try {
      await _localDataSource.write(kept);
    } catch (e) {
      logger.w('App-lock throttle could not be saved: $e');
    }
  }

  Future<void> clear() async {
    _known = true;
    _bootEnd = null;
    _ownMark = null;
    _memory = null;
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
    super.bootClock,
  });
}
