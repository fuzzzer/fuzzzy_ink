import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fuzzzy_ink/lib.dart';

part 'vault_auth_state.dart';

class VaultAuthCubit extends Cubit<VaultAuthState> {
  VaultAuthCubit({
    required this.cryptoRepository,
    required this.vaultRepository,
    required this.biometricAuthRepository,
    required this.appLockThrottleRepository,
    this.vaultPasswordThrottleRepository,
    bool Function()? appHasAccess,
    DateTime Function()? now,
  })  : _now = now ?? DateTime.now,
        _appHasAccess = appHasAccess,
        super(const VaultAuthState());

  /// Whether the whole app is unlocked; a vault key that arrives while it
  /// is not is closed at once. Null: not checked (tests).
  final bool Function()? _appHasAccess;

  /// Moves on at every [lock]: a key whose unlock started before the last
  /// lock is closed when it arrives instead of opening the vault (security
  /// analysis round 1, 2026-12-21).
  int _lockEpoch = 0;

  /// Whether a key an unlock started at [epoch] may still open the vault.
  bool _stillWanted(int epoch) =>
      !isClosed && epoch == _lockEpoch && (_appHasAccess?.call() ?? true);

  /// [key] opens the vault, unless a lock came while it was being made:
  /// then it is closed and the vault stays locked. Any key held before is
  /// closed first. Answers whether the vault is open.
  Future<bool> _open(
    VaultKey key,
    int epoch,
    VaultAuthState Function(VaultAuthState state) unlocked,
  ) async {
    if (!_stillWanted(epoch)) {
      await _closeKey(key);
      if (!isClosed) {
        emit(
          state.copyWith(
            status: StateStatus.success,
            authState: VaultAuthEnum.locked,
            clearMasterKey: true,
          ),
        );
      }
      return false;
    }
    final previous = state.masterKey;
    if (previous != null && !identical(previous, key)) {
      await _closeKey(previous);
    }
    _startAutoLockTimer();
    emit(unlocked(state));
    return true;
  }

  /// The vault locks itself this long after it was opened. A constant of the
  /// app, not a value in `vault.meta`, so editing a file cannot change it
  /// (security review 2026-10-22); the whole app's auto-lock comes on top.
  static const autoLockAfter = Duration(minutes: 5);

  final VaultCryptoRepository cryptoRepository;
  final VaultRepository vaultRepository;
  final BiometricAuthRepository biometricAuthRepository;

  /// The app lock's wrong-password count: a vault under the master key is a
  /// second door to the master password and shares its wait.
  final AppLockThrottleRepository appLockThrottleRepository;

  /// My safe's own password: its own wrong-password count and wait
  /// (security review 2026-10-26). Without it (tests), no wait.
  final VaultPasswordThrottleRepository? vaultPasswordThrottleRepository;
  final DateTime Function() _now;

  /// The count a password for the vault in its current mode goes to: the
  /// master password's, or My safe's own.
  AppLockThrottleRepository? get _countForCurrentMode => state.usesOwnPassword
      ? vaultPasswordThrottleRepository
      : appLockThrottleRepository;

  static Future<Duration> _remaining(
    AppLockThrottleRepository? throttle,
    DateTime now,
  ) async {
    if (throttle == null) return Duration.zero;
    return (await throttle.read()).remainingAt(now);
  }

  static Future<void> _countWrong(
    AppLockThrottleRepository? throttle,
    DateTime now,
  ) async {
    if (throttle == null) return;
    final before = await throttle.read();
    await throttle.save(before.afterFailure(now));
  }

  Timer? _autoLockTimer;

  /// Reads the vault's state again; the vault is locked afterwards, so a
  /// key still held (one that arrived after a lock) is closed and dropped.
  Future<void> checkVaultStatus() async {
    final held = state.masterKey;
    if (held != null) {
      _lockEpoch++;
      _autoLockTimer?.cancel();
      await _closeKey(held);
      emit(state.copyWith(clearMasterKey: true));
    }
    emit(state.copyWith(status: StateStatus.loading));
    final metaRes = await vaultRepository.getMetadata();
    if (metaRes is VaultSuccess) {
      final metadata = (metaRes as VaultSuccess<VaultMetadata>).data;
      final ownRes = cryptoRepository.usesOwnPassword(metadata);
      final usesOwn = ownRes is VaultSuccess<bool> && ownRes.data;
      final outdated =
          await biometricAuthRepository.checkOutdatedCopy(BiometricScope.vault);
      final biometricEnabled =
          await biometricAuthRepository.isEnabled(BiometricScope.vault);
      emit(
        state.copyWith(
          status: StateStatus.success,
          authState: VaultAuthEnum.locked,
          biometricEnabled: biometricEnabled,
          biometricReset: outdated == OutdatedBiometricCopy.dropped,
          biometricLegacy: outdated == OutdatedBiometricCopy.kept,
          usesOwnPassword: usesOwn,
          recoverable: usesOwn && await cryptoRepository.hasRecoveryCopy(),
          recoveryKeyKept: await cryptoRepository.hasRecoveryKey(),
        ),
      );
    } else if (metaRes is VaultFailure<VaultMetadata> &&
        metaRes.type == VaultFailureType.vaultMoveUnfinished) {
      // Offering "create" here would leave the real vault behind for good.
      emit(
        state.copyWith(
          status: StateStatus.success,
          authState: VaultAuthEnum.moveUnfinished,
          biometricEnabled: false,
        ),
      );
    } else {
      emit(
        state.copyWith(
          status: StateStatus.success,
          authState: VaultAuthEnum.noVault,
          biometricEnabled: false,
          usesOwnPassword: false,
          recoverable: false,
          recoveryKeyKept: await cryptoRepository.hasRecoveryKey(),
        ),
      );
    }
  }

  /// No password is involved: the device releases a random secret that
  /// opens the safe's quick-unlock wrap. A copy that no longer opens is
  /// dropped and never counts as a wrong password; the lock rules are those
  /// of [unlock] (a key that arrives after a lock is closed).
  Future<void> unlockWithBiometrics() async {
    final epoch = _lockEpoch;
    emit(
      state.copyWith(
        status: StateStatus.loading,
        authState: VaultAuthEnum.unlocking,
      ),
    );
    try {
      // A cancel or a locked-out sensor keeps biometric unlock on; only a
      // copy that is gone, or that no longer opens, turns it off.
      final read = state.biometricLegacy
          ? await biometricAuthRepository
              .readLegacyPassword(BiometricScope.vault)
          : await biometricAuthRepository.readSecret(BiometricScope.vault);
      switch (read) {
        case BiometricSecret(:final secret, :final wrap):
          await _openWithQuickUnlock(secret: secret, wrap: wrap, epoch: epoch);
        case BiometricLegacyPassword(:final password):
          await _openWithLegacyCopy(password, epoch);
        case BiometricCopyGone():
          logger.w('Vault biometric copy is gone');
          await _handleBiometricInvalidation();
        case BiometricNotRead():
          emit(
            state.copyWith(
              status: StateStatus.success,
              authState: VaultAuthEnum.locked,
            ),
          );
      }
    } catch (e, stack) {
      logger.e('Vault biometric unlock failed', error: e, stackTrace: stack);
      await _handleBiometricInvalidation();
    }
  }

  Future<void> _openWithQuickUnlock({
    required String secret,
    required Uint8List wrap,
    required int epoch,
  }) async {
    // Read fresh, right before the copy is tried: the copy opens only the
    // wrapped key the safe has now (security analysis round 2, 2026-12-22).
    final metaRes = await vaultRepository.getMetadata();
    if (metaRes is! VaultSuccess<VaultMetadata>) {
      emit(
        state.copyWith(
          status: StateStatus.failed,
          failureType: (metaRes as VaultFailure<VaultMetadata>).type,
          authState: VaultAuthEnum.locked,
        ),
      );
      return;
    }
    final keyRes = await cryptoRepository.unlockWithQuickUnlock(
      wrap: wrap,
      secret: secret,
      metadata: metaRes.data,
    );
    if (keyRes is VaultFailure<VaultKey?>) {
      emit(
        state.copyWith(
          status: StateStatus.failed,
          failureType: keyRes.type,
          authState: VaultAuthEnum.locked,
        ),
      );
      return;
    }
    final masterKey = (keyRes as VaultSuccess<VaultKey?>).data;
    if (masterKey == null) {
      logger.w('Vault biometric copy no longer opens the vault');
      await _handleBiometricInvalidation();
      return;
    }

    await vaultRepository.saveMetadata(
      metaRes.data.copyWith(lastUnlockedAt: DateTime.now()),
    );

    await _open(
      masterKey,
      epoch,
      (state) => state.copyWith(
        status: StateStatus.success,
        authState: VaultAuthEnum.unlocked,
        masterKey: masterKey,
      ),
    );
  }

  /// The one unlock with the copy an older version made (it held the
  /// safe's password). The safe opens the way a typed password opens it;
  /// the new copy is made from the opened key, and only when it is complete
  /// does the old one go. A new copy that could not be made leaves the old
  /// one for the next unlock. Nothing was typed, so no count changes.
  Future<void> _openWithLegacyCopy(String password, int epoch) async {
    final metaRes = await vaultRepository.getMetadata();
    if (metaRes is! VaultSuccess<VaultMetadata>) {
      emit(
        state.copyWith(
          status: StateStatus.failed,
          failureType: (metaRes as VaultFailure<VaultMetadata>).type,
          authState: VaultAuthEnum.locked,
        ),
      );
      return;
    }
    final keyRes = await cryptoRepository.unlock(password, metaRes.data);
    if (keyRes is VaultFailure<VaultKey>) {
      if (keyRes.type == VaultFailureType.incorrectMasterPassword) {
        logger.w('The copy an older version kept no longer opens the vault');
        await biometricAuthRepository.dropLegacyCopy(BiometricScope.vault);
        emit(
          state.copyWith(
            status: StateStatus.success,
            authState: VaultAuthEnum.locked,
            biometricEnabled: false,
            biometricLegacy: false,
            biometricReset: true,
          ),
        );
        return;
      }
      emit(
        state.copyWith(
          status: StateStatus.failed,
          failureType: keyRes.type,
          authState: VaultAuthEnum.locked,
        ),
      );
      return;
    }
    final masterKey = (keyRes as VaultSuccess<VaultKey>).data;
    var converted = false;
    final copyRes =
        await cryptoRepository.createQuickUnlock(masterKey, metaRes.data);
    if (copyRes is VaultSuccess<CryptoCoreQuickUnlock>) {
      converted = await biometricAuthRepository.enable(
            BiometricScope.vault,
            copyRes.data,
          ) ==
          BiometricEnableResult.enabled;
    }
    await vaultRepository.saveMetadata(
      metaRes.data.copyWith(lastUnlockedAt: DateTime.now()),
    );
    await _open(
      masterKey,
      epoch,
      (state) => state.copyWith(
        status: StateStatus.success,
        authState: VaultAuthEnum.unlocked,
        masterKey: masterKey,
        biometricLegacy: !converted,
      ),
    );
  }

  Future<void> _handleBiometricInvalidation() async {
    await biometricAuthRepository.disable(BiometricScope.vault);
    emit(
      state.copyWith(
        status: StateStatus.success,
        authState: VaultAuthEnum.locked,
        biometricEnabled: false,
        biometricLegacy: false,
        biometricInvalidated: true,
      ),
    );
  }

  Future<BiometricEnableResult> enableBiometric(String currentPassword) async {
    final throttle = _countForCurrentMode;
    if (await _remaining(throttle, _now()) > Duration.zero) {
      return BiometricEnableResult.wrongPassword;
    }
    final metaRes = await vaultRepository.getMetadata();
    if (metaRes is! VaultSuccess) return BiometricEnableResult.wrongPassword;

    final metadata = (metaRes as VaultSuccess<VaultMetadata>).data;
    final keyRes = await cryptoRepository.unlock(currentPassword, metadata);
    if (keyRes is VaultFailure) {
      if ((keyRes as VaultFailure).type ==
          VaultFailureType.incorrectMasterPassword) {
        await _countWrong(throttle, _now());
      }
      return BiometricEnableResult.wrongPassword;
    }
    await throttle?.clear();
    // The copy is the vault key under a new random secret: the password
    // that just proved the request is never stored.
    final key = (keyRes as VaultSuccess<VaultKey>).data;
    final copyRes = await cryptoRepository.createQuickUnlock(key, metadata);
    await _closeKey(key);
    if (copyRes is! VaultSuccess<CryptoCoreQuickUnlock>) {
      return BiometricEnableResult.failed;
    }

    final result = await biometricAuthRepository.enable(
      BiometricScope.vault,
      copyRes.data,
    );
    if (result == BiometricEnableResult.enabled) {
      emit(state.copyWith(biometricEnabled: true, biometricLegacy: false));
    }
    return result;
  }

  Future<void> disableBiometric() async {
    await biometricAuthRepository.disable(BiometricScope.vault);
    emit(state.copyWith(biometricEnabled: false, biometricLegacy: false));
  }

  /// The master password changed: a vault it opens loses its quick-unlock
  /// copy, so only the new password opens it until biometrics are turned
  /// on again. Awaited by the password change itself.
  Future<void> onMasterPasswordChanged() async {
    if (state.usesOwnPassword) return;
    await disableBiometric();
  }

  /// [password] is the master password: a new vault is always under the
  /// master key (it gets its own password only through [useOwnPassword]).
  /// The typed master password counts toward the app lock's wait, the same
  /// as [unlock].
  Future<void> createVault(String password) async {
    final epoch = _lockEpoch;
    if (await lockoutRemaining() > Duration.zero) {
      emit(
        state.copyWith(
          status: StateStatus.failed,
          failureType: VaultFailureType.tooManyAttempts,
        ),
      );
      return;
    }
    emit(state.copyWith(status: StateStatus.loading));

    final initRes = await cryptoRepository.initializeVault(password);
    if (initRes is VaultFailure) {
      final type = (initRes as VaultFailure).type;
      if (type == VaultFailureType.incorrectMasterPassword) {
        final before = await appLockThrottleRepository.read();
        await appLockThrottleRepository.save(before.afterFailure(_now()));
      }
      emit(
        state.copyWith(
          status: StateStatus.failed,
          failureType: type,
        ),
      );
      return;
    }
    await appLockThrottleRepository.clear();

    final metadata = (initRes as VaultSuccess<VaultMetadata>).data;
    final saveRes = await vaultRepository.saveMetadata(metadata);

    if (saveRes is VaultFailure) {
      emit(
        state.copyWith(
          status: StateStatus.failed,
          failureType: saveRes.type,
        ),
      );
      return;
    }

    final keyRes = await cryptoRepository.unlock(password, metadata);
    if (keyRes is VaultFailure) {
      emit(
        state.copyWith(
          status: StateStatus.failed,
          failureType: (keyRes as VaultFailure).type,
        ),
      );
      return;
    }

    final masterKey = (keyRes as VaultSuccess<VaultKey>).data;
    await _open(
      masterKey,
      epoch,
      (state) => state.copyWith(
        status: StateStatus.success,
        authState: VaultAuthEnum.unlocked,
        masterKey: masterKey,
        usesOwnPassword: false,
        recoverable: false,
      ),
    );
  }

  /// The wait left before the vault's password may be tried again: the
  /// master password's (shared with the app lock), or for a vault with its
  /// own password, that password's own count.
  Future<Duration> lockoutRemaining() =>
      _remaining(_countForCurrentMode, _now());

  /// [password] is the vault's own password, or the master password for a
  /// vault under the master key — which then counts toward the app lock's
  /// wait like any other master-password attempt.
  Future<void> unlock(String password) async {
    final epoch = _lockEpoch;
    final throttle = _countForCurrentMode;
    if (await _remaining(throttle, _now()) > Duration.zero) {
      emit(
        state.copyWith(
          status: StateStatus.failed,
          failureType: VaultFailureType.tooManyAttempts,
          authState: VaultAuthEnum.locked,
        ),
      );
      return;
    }
    emit(
      state.copyWith(
        status: StateStatus.loading,
        authState: VaultAuthEnum.unlocking,
      ),
    );

    final metaRes = await vaultRepository.getMetadata();
    if (metaRes is VaultFailure) {
      emit(
        state.copyWith(
          status: StateStatus.failed,
          failureType: (metaRes as VaultFailure).type,
          authState: VaultAuthEnum.locked,
        ),
      );
      return;
    }

    final metadata = (metaRes as VaultSuccess<VaultMetadata>).data;
    final keyRes = await cryptoRepository.unlock(password, metadata);

    if (keyRes is VaultFailure) {
      final type = (keyRes as VaultFailure).type;
      if (type == VaultFailureType.incorrectMasterPassword) {
        await _countWrong(throttle, _now());
      }
      emit(
        state.copyWith(
          status: StateStatus.failed,
          failureType: type,
          authState: VaultAuthEnum.locked,
        ),
      );
      return;
    }
    await throttle?.clear();

    final masterKey = (keyRes as VaultSuccess<VaultKey>).data;

    final updatedMetadata = metadata.copyWith(lastUnlockedAt: DateTime.now());
    await vaultRepository.saveMetadata(updatedMetadata);

    // The person knows the password: a copy an older version kept for its
    // one converting unlock is not needed and goes now.
    final droppedLegacy = state.biometricLegacy &&
        await biometricAuthRepository.dropLegacyCopy(BiometricScope.vault);

    await _open(
      masterKey,
      epoch,
      (state) => state.copyWith(
        status: StateStatus.success,
        authState: VaultAuthEnum.unlocked,
        masterKey: masterKey,
        biometricEnabled: droppedLegacy ? false : null,
        biometricLegacy: false,
        biometricReset: droppedLegacy,
      ),
    );
  }

  /// Gives the vault its own password; [masterPassword] proves the change.
  ///
  /// The vault gets a new key and a new recovery key in the same step
  /// (security review 2026-10-26): every item is re-sealed to the new key and
  /// the new wrapping replaces the old in one atomic step, so an old copy of
  /// `vault.meta` and the master password open nothing kept here; the
  /// recovery key kept so far ends, so one somebody else made earlier with
  /// the master password opens nothing either. The vault is left locked. The
  /// answer carries the new recovery key, which the caller shows and keeps
  /// only once the user has saved it ([keepRecoveryKey]). The biometric copy
  /// held the master password and is dropped.
  Future<({VaultFailureType? failure, PendingRecoveryKey? recovery})>
      useOwnPassword({
    required String masterPassword,
    required String newPassword,
  }) async {
    ({VaultFailureType? failure, PendingRecoveryKey? recovery}) failed(
      VaultFailureType type,
    ) =>
        (failure: type, recovery: null);

    // The master password typed here counts like any other (security
    // review 2026-10-26).
    if (await _remaining(appLockThrottleRepository, _now()) > Duration.zero) {
      return failed(VaultFailureType.tooManyAttempts);
    }
    final metaRes = await vaultRepository.getMetadata();
    if (metaRes is VaultFailure) return failed((metaRes as VaultFailure).type);
    final metadata = (metaRes as VaultSuccess<VaultMetadata>).data;
    final switchRes = await cryptoRepository.useOwnPassword(
      masterPassword: masterPassword,
      newPassword: newPassword,
      metadata: metadata,
    );
    if (switchRes is VaultFailure) {
      final type = (switchRes as VaultFailure).type;
      if (type == VaultFailureType.incorrectMasterPassword) {
        await _countWrong(appLockThrottleRepository, _now());
      }
      return failed(type);
    }
    await appLockThrottleRepository.clear();
    final changed =
        (switchRes as VaultSuccess<CryptoCoreVaultOwnPassword>).data;

    // Nothing may write an item under the old key from here on.
    await lock();
    var droppedQuickUnlock = false;
    final rekeyRes = await vaultRepository.rekey(
      previous: changed.previous,
      key: changed.key,
      metadata: metadata.copyWith(
        verificationToken: base64Encode(changed.wrapped),
      ),
      // A copy of the old key sealed to the old recovery lock must not
      // outlive the move: it would put the old key back.
      // The same for the quick-unlock copy: it goes before the switch
      // commits, so a switch that committed and then failed, or was killed,
      // can never leave a copy of the old key behind; a copy that cannot be
      // dropped stops the switch before anything changed (security
      // analysis round 2, 2026-12-22).
      beforeCommit: () async {
        final dropRes = await cryptoRepository.dropRecoveryCopy();
        if (dropRes is VaultFailure) return dropRes.type;
        try {
          await biometricAuthRepository.disable(BiometricScope.vault);
        } catch (e) {
          logger.w('Safe quick unlock not turned off: ${e.runtimeType}');
          return VaultFailureType.storageWriteError;
        }
        droppedQuickUnlock = true;
        return null;
      },
    );
    await _closeKey(changed.previous);
    await _closeKey(changed.key);
    if (rekeyRes is VaultFailure) {
      if (droppedQuickUnlock) {
        emit(state.copyWith(biometricEnabled: false, biometricLegacy: false));
      }
      return failed(rekeyRes.type);
    }

    // The recovery key kept so far stays until the new one is saved (it
    // then replaces it) or skipped ([skipRecoveryKey]); its vault copy went
    // in beforeCommit, so it no longer opens this vault (security analysis
    // round 1, 2026-12-21).
    // The copy went in beforeCommit. Nothing here may throw: the new
    // recovery key below must reach the person.
    emit(
      state.copyWith(
        usesOwnPassword: true,
        biometricEnabled: false,
        biometricLegacy: false,
        recoverable: false,
      ),
    );
    return (
      failure: null,
      recovery: PendingRecoveryKey(
        recoveryKey: changed.recovery.recoveryKey,
        recoveryWrap: changed.recovery.recoveryWrap,
        recoveryLock: changed.recovery.recoveryLock,
        vaultRecovery: changed.vaultRecovery,
      ),
    );
  }

  /// The user skipped the recovery key [useOwnPassword] made: the key kept
  /// so far ends too, so one made earlier with the master password opens
  /// nothing kept here. `null` on success.
  Future<VaultFailureType?> skipRecoveryKey() async {
    final endRes = await cryptoRepository.endRecoveryKey();
    await refreshRecovery();
    return endRes is VaultFailure ? endRes.type : null;
  }

  /// Keeps the recovery key [useOwnPassword] made, once the user has saved
  /// it (it replaces the one kept so far). `null` on success.
  Future<VaultFailureType?> keepRecoveryKey(PendingRecoveryKey pending) async {
    final keepRes = await cryptoRepository.keepRecoveryKey(pending);
    await refreshRecovery();
    return keepRes is VaultFailure ? keepRes.type : null;
  }

  /// Opens the vault with the master password again. Both passwords are
  /// typed here; My safe's password is checked first, so a wrong answer
  /// counts toward its own wait (security review 2026-10-26), and the master
  /// password's wait applies too.
  Future<VaultFailureType?> useMasterPassword({
    required String vaultPassword,
    required String masterPassword,
  }) async {
    final vaultCount = vaultPasswordThrottleRepository;
    if (await _remaining(vaultCount, _now()) > Duration.zero ||
        await _remaining(appLockThrottleRepository, _now()) > Duration.zero) {
      return VaultFailureType.tooManyAttempts;
    }
    final failure = await _changeWrapping(
      (metadata) => cryptoRepository.useMasterPassword(
        vaultPassword: vaultPassword,
        masterPassword: masterPassword,
        metadata: metadata,
      ),
      usesOwnPassword: false,
    );
    if (failure == VaultFailureType.incorrectMasterPassword) {
      await _countWrong(vaultCount, _now());
    } else if (failure == null) {
      await vaultCount?.clear();
    }
    return failure;
  }

  /// Re-reads whether a recovery key is kept and whether it opens the vault
  /// — after a new recovery key was saved or skipped in the settings.
  Future<void> refreshRecovery() async {
    final kept = await cryptoRepository.hasRecoveryKey();
    final copy =
        state.usesOwnPassword && await cryptoRepository.hasRecoveryCopy();
    emit(state.copyWith(recoveryKeyKept: kept, recoverable: copy));
  }

  /// The recovery key opens a vault with its own password ("forgot the
  /// vault password", or after a new master password from the recovery
  /// key): with [newPassword] the vault keeps its own password, now that one;
  /// without it the master password opens the vault from now on. The vault
  /// is then open. `null` on success.
  Future<VaultFailureType?> recover({
    required String recoveryKey,
    String? newPassword,
  }) async {
    final epoch = _lockEpoch;
    final metaRes = await vaultRepository.getMetadata();
    if (metaRes is VaultFailure) return (metaRes as VaultFailure).type;
    final recoverRes = await cryptoRepository.recover(
      recoveryKey: recoveryKey,
      newPassword: newPassword,
      metadata: (metaRes as VaultSuccess<VaultMetadata>).data,
    );
    if (recoverRes is VaultFailure) return (recoverRes as VaultFailure).type;
    final recovered =
        (recoverRes as VaultSuccess<({VaultKey key, VaultMetadata metadata})>)
            .data;
    final saveRes = await vaultRepository.saveMetadata(
      recovered.metadata.copyWith(lastUnlockedAt: _now()),
    );
    if (saveRes is VaultFailure) {
      await _closeKey(recovered.key);
      return saveRes.type;
    }
    final ownPassword = newPassword != null;
    if (!ownPassword) await cryptoRepository.dropRecoveryCopy();
    // The wrapped key changed: the quick-unlock copy opens nothing now
    // and goes; the person turns it on again.
    await _dropQuickUnlock();
    await _open(
      recovered.key,
      epoch,
      (state) => state.copyWith(
        status: StateStatus.success,
        authState: VaultAuthEnum.unlocked,
        masterKey: recovered.key,
        biometricEnabled: false,
        usesOwnPassword: ownPassword,
        recoverable: ownPassword,
      ),
    );
    return null;
  }

  /// `null` on success.
  Future<VaultFailureType?> _changeWrapping(
    Future<VaultResponse<VaultMetadata>> Function(VaultMetadata) rewrap, {
    required bool usesOwnPassword,
  }) async {
    final metaRes = await vaultRepository.getMetadata();
    if (metaRes is VaultFailure) return (metaRes as VaultFailure).type;
    final rewrapRes =
        await rewrap((metaRes as VaultSuccess<VaultMetadata>).data);
    if (rewrapRes is VaultFailure) return (rewrapRes as VaultFailure).type;
    final saveRes = await vaultRepository
        .saveMetadata((rewrapRes as VaultSuccess<VaultMetadata>).data);
    if (saveRes is VaultFailure) return saveRes.type;
    if (!usesOwnPassword) await cryptoRepository.dropRecoveryCopy();
    // The wrapped key changed: the quick-unlock copy opens nothing now and
    // goes; the person turns it on again.
    await _dropQuickUnlock();
    emit(
      state.copyWith(
        usesOwnPassword: usesOwnPassword,
        biometricEnabled: false,
        biometricLegacy: false,
        recoverable:
            usesOwnPassword && await cryptoRepository.hasRecoveryCopy(),
      ),
    );
    return null;
  }

  /// Turns the safe's quick unlock off after its wrapped key changed. Never
  /// throws: the change already took effect, and a copy left behind opens
  /// nothing (the core checks it against the current wrapped key).
  Future<void> _dropQuickUnlock() async {
    try {
      await biometricAuthRepository.disable(BiometricScope.vault);
    } catch (e) {
      logger.w('Safe quick unlock not turned off: ${e.runtimeType}');
    }
  }

  Future<void> lock() async {
    _lockEpoch++;
    _autoLockTimer?.cancel();
    final keyToWipe = state.masterKey;
    if (keyToWipe != null) {
      await _closeKey(keyToWipe);
    }
    emit(
      VaultAuthState(
        status: StateStatus.success,
        authState: state.authState == VaultAuthEnum.noVault ||
                state.authState == VaultAuthEnum.moveUnfinished ||
                state.authState == VaultAuthEnum.initial
            ? state.authState
            : VaultAuthEnum.locked,
        biometricEnabled: state.biometricEnabled,
        biometricLegacy: state.biometricLegacy,
        usesOwnPassword: state.usesOwnPassword,
        recoverable: state.recoverable,
        recoveryKeyKept: state.recoveryKeyKept,
      ),
    );
  }

  /// Zeroises the vault key in the core and frees the handle.
  Future<void> _closeKey(VaultKey key) async {
    await key.close();
    key.dispose();
  }

  void _startAutoLockTimer() {
    _autoLockTimer?.cancel();
    _autoLockTimer = Timer(autoLockAfter, lock);
  }

  @override
  Future<void> close() {
    _autoLockTimer?.cancel();
    return super.close();
  }
}
