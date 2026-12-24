/// How many files the app did not lock or open because it was locked in
/// between. Their names are never shown while it is locked; after the unlock
/// the number is said once (`GlobalBlocListeners`). Nothing was spent for
/// them, so they can simply be chosen again.
abstract final class UnfinishedFiles {
  static int _count = 0;
  static bool _isAppLocked = false;

  /// The app is locking, before its screens close.
  static void appLocked() => _isAppLocked = true;

  static void add(int count) => _count += count;

  /// A closing screen reports what it had left: only a lock is worth saying.
  static void addAtLock(int count) {
    if (_isAppLocked) add(count);
  }

  /// The number to say, once.
  static int takeAtUnlock() {
    final count = _count;
    forget();
    return count;
  }

  /// The app starts over (erase everything).
  static void forget() {
    _count = 0;
    _isAppLocked = false;
  }
}
