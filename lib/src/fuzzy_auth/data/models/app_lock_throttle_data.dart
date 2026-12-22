/// Wrong app-lock passwords in a row and the wait they impose (security
/// review 2026-10-22, item 6). Persisted, so a restart does not end a wait.
class AppLockThrottleData {
  const AppLockThrottleData({
    this.failedAttempts = 0,
    this.lockedUntil,
    this.served = Duration.zero,
    this.bootMark,
  });

  static const none = AppLockThrottleData();

  /// What a count that cannot be read becomes: a wait, never "none" (fail
  /// closed, security analysis round 1, 2026-12-21). The first wait's
  /// length, so a storage fault costs half a minute. The repository writes
  /// it over the damaged entry, so the count heals instead of refusing
  /// every password for good (round 2, 2026-12-22).
  factory AppLockThrottleData.unreadable(DateTime now, {Duration? bootMark}) =>
      AppLockThrottleData(
        failedAttempts: freeAttempts,
        lockedUntil: now.add(waitAfter(freeAttempts)),
        bootMark: bootMark,
      );

  /// Wrong passwords allowed before the first wait.
  static const freeAttempts = 5;

  /// The wait after the 5th, 6th, … wrong password; the last one repeats.
  static const waits = <Duration>[
    Duration(seconds: 30),
    Duration(minutes: 1),
    Duration(minutes: 2),
    Duration(minutes: 5),
    Duration(minutes: 10),
    Duration(minutes: 15),
  ];

  final int failedAttempts;
  final DateTime? lockedUntil;

  /// How much of the current wait had passed when [bootMark] was taken.
  final Duration served;

  /// The device's boot clock (time since it started, sleep included) at the
  /// moment [served] was recorded. Whatever that clock has moved on since
  /// counts toward the wait, with the app open, closed or the phone asleep;
  /// a clock that reads less than the mark means the device restarted, and
  /// only [served] counts. `null` in what older builds wrote.
  final Duration? bootMark;

  static Duration waitAfter(int failedAttempts) {
    if (failedAttempts < freeAttempts) return Duration.zero;
    final index = failedAttempts - freeAttempts;
    return index < waits.length ? waits[index] : waits.last;
  }

  AppLockThrottleData afterFailure(DateTime now) {
    final attempts = failedAttempts + 1;
    final wait = waitAfter(attempts);
    return AppLockThrottleData(
      failedAttempts: attempts,
      lockedUntil: wait == Duration.zero ? null : now.add(wait),
    );
  }

  /// The same count and wait, [served] of it passed at [bootMark].
  AppLockThrottleData withProgress(Duration served, Duration? bootMark) {
    return AppLockThrottleData(
      failedAttempts: failedAttempts,
      lockedUntil: lockedUntil,
      served: served,
      bootMark: bootMark,
    );
  }

  /// Never longer than the wait this attempt count earns, so a clock moved
  /// backwards cannot lock the user out for longer than that.
  Duration remainingAt(DateTime now) {
    final until = lockedUntil;
    if (until == null) return Duration.zero;
    final left = until.difference(now);
    if (left <= Duration.zero) return Duration.zero;
    final cap = waitAfter(failedAttempts);
    return left > cap ? cap : left;
  }

  @override
  bool operator ==(Object other) =>
      other is AppLockThrottleData &&
      other.failedAttempts == failedAttempts &&
      other.lockedUntil == lockedUntil &&
      other.served == served &&
      other.bootMark == bootMark;

  @override
  int get hashCode =>
      Object.hash(failedAttempts, lockedUntil, served, bootMark);

  @override
  String toString() =>
      'AppLockThrottleData(failedAttempts: $failedAttempts, lockedUntil: $lockedUntil, served: $served, bootMark: $bootMark)';
}
