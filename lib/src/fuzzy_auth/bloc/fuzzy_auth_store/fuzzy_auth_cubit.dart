import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fuzzzy_ink/lib.dart';

part 'fuzzy_auth_state.dart';

class FuzzyAuthStore extends Cubit<FuzzyAuthState> {
  FuzzyAuthStore({
    required this.chatAuthRepository,
    required this.biometricAuthRepository,
    required this.cryptoCoreService,
    required this.appLockThrottleRepository,
    required this.appResetRepository,
    DateTime Function()? now,
  })  : _now = now ?? DateTime.now,
        super(
          const FuzzyAuthState.initial(),
        );

  final ChatAuthRepository chatAuthRepository;
  final BiometricAuthRepository biometricAuthRepository;
  final CryptoCoreService cryptoCoreService;
  final AppLockThrottleRepository appLockThrottleRepository;
  final AppResetRepository appResetRepository;
  final DateTime Function() _now;

  /// When the current wait ends, measured on [_now]; null when none runs.
  DateTime? _waitEndsAt;
  Timer? _waitTicker;

  /// Set while a password or biometric attempt runs: a second submit (a
  /// double tap, Enter pressed twice) is ignored instead of racing the first
  /// for the wrong-password count.
  bool _attemptRunning = false;

  /// Reads where the master password stands. The store opens only on an
  /// unlock: there is no state without a password. A secure storage that
  /// cannot be read fails closed (`storageUnavailable`), never open.
  Future<void> checkAuthStatus() async {
    final biometricKind = await biometricAuthRepository.biometricKind();
    final statusRes = await chatAuthRepository.status();
    if (statusRes is CryptoCoreFailure<MasterKeyStatus>) {
      logger.e('Secure storage unreadable at launch: ${statusRes.type}');
      await cryptoCoreService.close();
      emit(
        state.copyWith(
          status: AuthStateStatus.storageUnavailable,
          biometricKind: biometricKind,
        ),
      );
      return;
    }
    switch ((statusRes as CryptoCoreSuccess<MasterKeyStatus>).data) {
      case MasterKeyStatus.notSetUp:
        final legacyRes = await chatAuthRepository.hasLegacyData();
        emit(
          state.copyWith(
            status: AuthStateStatus.setupRequired,
            biometricEnabled: false,
            biometricKind: biometricKind,
            previousDataFound:
                legacyRes is CryptoCoreSuccess<bool> && legacyRes.data,
          ),
        );
      case MasterKeyStatus.keysMissing:
        await cryptoCoreService.close();
        final recoveryRes = await chatAuthRepository.hasRecoveryKey();
        emit(
          state.copyWith(
            status: AuthStateStatus.keysMissing,
            biometricKind: biometricKind,
            recoveryPossible:
                recoveryRes is CryptoCoreSuccess<bool> && recoveryRes.data,
          ),
        );
      case MasterKeyStatus.ready:
        final outdated = await biometricAuthRepository
            .checkOutdatedCopy(BiometricScope.chat);
        final biometricEnabled =
            await biometricAuthRepository.isEnabled(BiometricScope.chat);
        final throttle = await appLockThrottleRepository.read();
        emit(
          state.copyWith(
            status: AuthStateStatus.locked,
            biometricEnabled: biometricEnabled,
            biometricReset: outdated == OutdatedBiometricCopy.dropped,
            biometricLegacy: outdated == OutdatedBiometricCopy.kept,
            biometricKind: biometricKind,
            lockoutRemaining: _startWait(throttle.remainingAt(_now())),
          ),
        );
    }
  }

  /// A cancelled prompt or a locked-out sensor leaves biometric unlock on;
  /// only a copy that is gone, or that no longer opens the store, turns it
  /// off. No password is involved: the device releases a random secret that
  /// opens the store's quick-unlock wrap, so nothing here ever counts as a
  /// wrong master password.
  Future<void> unlockWithBiometrics() async {
    if (_attemptRunning) return;
    _attemptRunning = true;
    try {
      emit(state.copyWith(status: AuthStateStatus.unlocking));
      final read = state.biometricLegacy
          ? await biometricAuthRepository
              .readLegacyPassword(BiometricScope.chat)
          : await biometricAuthRepository.readSecret(BiometricScope.chat);
      switch (read) {
        case BiometricSecret(:final secret, :final wrap):
          await _openWithQuickUnlock(secret: secret, wrap: wrap);
        case BiometricLegacyPassword(:final password):
          await _openWithLegacyCopy(password);
        case BiometricCopyGone():
          logger.w('Biometric copy is gone (new enrolment or never stored)');
          await _handleBiometricInvalidation();
        case BiometricNotRead():
          emit(state.copyWith(status: AuthStateStatus.locked));
      }
    } finally {
      _attemptRunning = false;
    }
  }

  Future<void> _openWithQuickUnlock({
    required String secret,
    required Uint8List wrap,
  }) async {
    final unlockRes = await chatAuthRepository.unlockWithQuickUnlock(
      wrap: wrap,
      secret: secret,
    );
    if (unlockRes is CryptoCoreSuccess<void>) {
      // The fingerprint or face is its own way in and may open the app
      // during a wait. It proves nothing about the master password, so the
      // wrong-password count and its wait stay as they are (security
      // analysis round 2, 2026-12-22): the safe, a password change and a
      // new recovery key ask for that password and share the count, and
      // "five tries, lock, fingerprint, five more" must not work. Only the
      // lock screen's countdown stops; [lock] reads the wait again.
      emit(
        state.copyWith(
          status: AuthStateStatus.authenticated,
          lockoutRemaining: _startWait(Duration.zero),
          lockedByUser: false,
        ),
      );
      return;
    }
    final type = (unlockRes as CryptoCoreFailure<void>).type;
    if (type == CryptoCoreFailureType.wrongPassword ||
        type == CryptoCoreFailureType.corrupt ||
        type == CryptoCoreFailureType.unsupportedFormat) {
      // The copy does not open this store any more. It is dropped; the
      // person typed nothing, so no wrong password is counted.
      logger.w('Biometric copy no longer opens the store');
      await _handleBiometricInvalidation();
    } else if (type == CryptoCoreFailureType.io) {
      emit(state.copyWith(status: AuthStateStatus.storageUnavailable));
    } else {
      emit(state.copyWith(status: AuthStateStatus.locked));
    }
  }

  /// The one unlock with the copy an older version made (it held the
  /// master password). The store opens the way a typed password opens it;
  /// then the new copy is made, and only when it is complete does the old
  /// one go ([BiometricAuthRepository.enable]). A new copy that could not
  /// be made (the second prompt Android shows was cancelled) leaves the old
  /// one for the next unlock, so the update never locks out a person who
  /// forgot the password. Nothing was typed, so nothing is counted and no
  /// wait is ended.
  Future<void> _openWithLegacyCopy(String password) async {
    final unlockRes = await chatAuthRepository.unlock(password);
    if (unlockRes is CryptoCoreSuccess<void>) {
      final converted = await _convertLegacyCopy();
      emit(
        state.copyWith(
          status: AuthStateStatus.authenticated,
          biometricLegacy: !converted,
          lockedByUser: false,
        ),
      );
      return;
    }
    final type = (unlockRes as CryptoCoreFailure<void>).type;
    if (type == CryptoCoreFailureType.io) {
      emit(state.copyWith(status: AuthStateStatus.storageUnavailable));
    } else if (type == CryptoCoreFailureType.wrongPassword) {
      // The old copy holds a password that no longer opens the store.
      logger.w('The copy an older version kept no longer opens the store');
      await biometricAuthRepository.dropLegacyCopy(BiometricScope.chat);
      emit(
        state.copyWith(
          status: AuthStateStatus.locked,
          biometricEnabled: false,
          biometricLegacy: false,
          biometricReset: true,
        ),
      );
    } else {
      emit(state.copyWith(status: AuthStateStatus.locked));
    }
  }

  Future<bool> _convertLegacyCopy() async {
    final copyRes = await chatAuthRepository.createQuickUnlock();
    if (copyRes is! CryptoCoreSuccess<CryptoCoreQuickUnlock>) return false;
    final result = await biometricAuthRepository.enable(
      BiometricScope.chat,
      copyRes.data,
    );
    return result == BiometricEnableResult.enabled;
  }

  Future<void> _handleBiometricInvalidation() async {
    await biometricAuthRepository.disable(BiometricScope.chat);
    emit(
      state.copyWith(
        status: AuthStateStatus.locked,
        biometricEnabled: false,
        biometricLegacy: false,
        biometricInvalidated: true,
      ),
    );
  }

  /// Refused without trying the password while a wait runs (security review
  /// 2026-10-22, item 6): after [AppLockThrottleData.freeAttempts] wrong
  /// passwords in a row each further one starts a growing wait, kept across
  /// restarts. Ignored while another attempt runs.
  Future<void> unlock(String password) async {
    if (_attemptRunning) return;
    _attemptRunning = true;
    try {
      final throttle = await appLockThrottleRepository.read();
      final remaining = throttle.remainingAt(_now());
      if (remaining > Duration.zero) {
        emit(
          state.copyWith(
            status: AuthStateStatus.locked,
            lockoutRemaining: _startWait(remaining),
          ),
        );
        return;
      }
      await _verify(password);
    } finally {
      _attemptRunning = false;
    }
  }

  /// The password itself is never kept: on success only the open store
  /// handle in the core remains.
  Future<void> _verify(String password) async {
    emit(state.copyWith(status: AuthStateStatus.unlocking));

    final unlockRes = await chatAuthRepository.unlock(password);

    if (unlockRes is CryptoCoreSuccess<void>) {
      await appLockThrottleRepository.clear();
      // The person knows the password: a copy an older version kept for
      // its one converting unlock is not needed and goes now.
      final droppedLegacy = state.biometricLegacy &&
          await biometricAuthRepository.dropLegacyCopy(BiometricScope.chat);
      emit(
        state.copyWith(
          status: AuthStateStatus.authenticated,
          lockoutRemaining: _startWait(Duration.zero),
          lockedByUser: false,
          biometricEnabled: droppedLegacy ? false : null,
          biometricLegacy: false,
          biometricReset: droppedLegacy,
        ),
      );
    } else if ((unlockRes as CryptoCoreFailure<void>).type ==
        CryptoCoreFailureType.io) {
      emit(state.copyWith(status: AuthStateStatus.storageUnavailable));
    } else {
      // The count as saved now, not as read before the check: anything
      // recorded meanwhile is kept, and this failure is added on top.
      final before = await appLockThrottleRepository.read();
      final after = before.afterFailure(_now());
      // Saved before the result is shown, so closing the app on a wrong
      // password still counts it.
      await appLockThrottleRepository.save(after);
      emit(
        state.copyWith(
          status: AuthStateStatus.locked,
          verificationFailed: true,
          lockoutRemaining: _startWait(after.remainingAt(_now())),
        ),
      );
    }
  }

  /// How often the running countdown asks the repository itself, which
  /// also records the wait's progress.
  static const _waitCheckEvery = 5;

  int _waitTicks = 0;

  /// Starts (or with [remaining] zero, stops) the one-second countdown that
  /// keeps [FuzzyAuthState.lockoutRemaining] current; returns [remaining].
  ///
  /// The countdown shows the clock the check uses (security analysis round
  /// 2, 2026-12-22): every second it asks the repository for the wait left
  /// on the device's boot clock, every few seconds and at the end it reads
  /// the stored record again, so the button never enables before a
  /// password would be tried, nor stays disabled after.
  Duration _startWait(Duration remaining) {
    _waitTicker?.cancel();
    _waitTicker = null;
    if (remaining <= Duration.zero) {
      _waitEndsAt = null;
      return Duration.zero;
    }
    _waitEndsAt = _now().add(remaining);
    _waitTicks = 0;
    _waitTicker = Timer.periodic(const Duration(seconds: 1), (_) {
      unawaited(_onWaitTick());
    });
    return remaining;
  }

  Future<void> _onWaitTick() async {
    final ticker = _waitTicker;
    _waitTicks++;
    var left = _waitLeft();
    if (left <= Duration.zero || _waitTicks % _waitCheckEvery == 0) {
      // The stored record decides, and its progress is saved by the read.
      final throttle = await appLockThrottleRepository.read();
      if (isClosed || !identical(ticker, _waitTicker)) return;
      left = throttle.remainingAt(_now());
      _waitEndsAt = _now().add(left);
    }
    if (left <= Duration.zero) {
      left = Duration.zero;
      _waitTicker?.cancel();
      _waitTicker = null;
      _waitEndsAt = null;
    }
    if (!isClosed) emit(state.copyWith(lockoutRemaining: left));
  }

  /// The wait left as the repository measures it; before it measured
  /// anything, as this countdown started it.
  Duration _waitLeft() {
    final measured = appLockThrottleRepository.remainingNow();
    if (measured != null) return measured;
    final endsAt = _waitEndsAt;
    return endsAt == null ? Duration.zero : endsAt.difference(_now());
  }

  @override
  Future<void> close() {
    _waitTicker?.cancel();
    return super.close();
  }

  /// Closes the store (its key is wiped in the core) and asks for the
  /// master password again. Only an unlocked app locks; the first run and a
  /// failed storage keep their own state. [byUser] is Lock now: the lock
  /// screen then waits for the person instead of prompting for a
  /// fingerprint or face by itself.
  Future<void> lock({bool byUser = false}) async {
    await cryptoCoreService.close();
    if (!state.status.isAuthenticated) return;
    emit(state.copyWith(status: AuthStateStatus.locked, lockedByUser: byUser));
    // A wait a fingerprint or face unlock passed by is still running.
    final throttle = await appLockThrottleRepository.read();
    if (isClosed || !state.status.isLocked) return;
    final remaining = throttle.remainingAt(_now());
    if (remaining > Duration.zero) {
      emit(state.copyWith(lockoutRemaining: _startWait(remaining)));
    }
  }

  /// The first run finished (master password set, recovery key saved or
  /// skipped): the store it opened is the session's.
  void onSetUpComplete() {
    emit(
      state.copyWith(
        status: AuthStateStatus.authenticated,
        biometricEnabled: false,
        previousDataFound: false,
      ),
    );
  }

  /// A recovery key set a new master password and opened the store. Every
  /// quick-unlock copy is dropped (its wrap first), so the new password is
  /// the only way in until the person turns biometrics on again, and the
  /// wrong-password count starts again.
  Future<void> onRecovered() async {
    for (final scope in BiometricScope.values) {
      await biometricAuthRepository.disable(scope);
    }
    await appLockThrottleRepository.clear();
    emit(
      state.copyWith(
        status: AuthStateStatus.authenticated,
        biometricEnabled: false,
        biometricLegacy: false,
        lockoutRemaining: _startWait(Duration.zero),
      ),
    );
  }

  /// "Erase everything and start over": keys, chats, history, vault and
  /// settings go; the app then asks for a new master password.
  Future<CryptoCoreResponse<void>> eraseEverything() async {
    final eraseRes = await appResetRepository.eraseEverything();
    _startWait(Duration.zero);
    await checkAuthStatus();
    return eraseRes;
  }

  Future<void> setBiometricEnabled({required bool enabled}) async {
    emit(state.copyWith(biometricEnabled: enabled, biometricLegacy: false));
  }
}
