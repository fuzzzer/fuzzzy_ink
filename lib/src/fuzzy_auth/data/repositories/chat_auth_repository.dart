import 'package:flutter/services.dart';
import 'package:fuzzzy_ink/lib.dart';

/// The master password: one password above every key on the device. It
/// opens the master key, the master key opens the store key (chats) and, by
/// default, the vault key. All key work runs in the core; this repository
/// keeps the wrapped blobs in the secure storage and turns every storage
/// error into a [CryptoCoreFailure] (`io`), so a caller can fail closed.
class ChatAuthRepository {
  ChatAuthRepository({
    required MasterKeyLocalDataSource localDataSource,
    required CryptoCoreService cryptoCoreService,
    Future<bool> Function()? storeExists,
    Future<bool> Function()? storeHasData,
  })  : _localDataSource = localDataSource,
        _cryptoCoreService = cryptoCoreService,
        _storeExists = storeExists,
        _storeHasData = storeHasData;

  final MasterKeyLocalDataSource _localDataSource;
  final CryptoCoreService _cryptoCoreService;

  /// Whether the store's folder is on this device. The keychain outlives
  /// the app on iPhone and Mac: after the app was deleted and installed
  /// again, its key blobs are still there while everything they guarded is
  /// gone. Such blobs are leftovers, so the device reads as not set up and
  /// the first run (which erases before it makes keys) starts again, instead
  /// of a lock screen for an empty app. Null: not checked (tests).
  final Future<bool> Function()? _storeExists;

  /// Whether this device holds what a master key guards: a chat's state
  /// file or a vault. Null: not checked (tests).
  final Future<bool> Function()? _storeHasData;

  /// `notSetUp` until the first run has written its blobs; an unreadable
  /// secure storage is `io`, never "not set up". Missing blobs beside chats
  /// or a vault are `keysMissing`, never "not set up" either: the first run
  /// erases, so it starts only on a device with nothing to lose (security
  /// analysis round 1, 2026-12-21), or where an earlier build's own key
  /// explains the leftovers.
  Future<CryptoCoreResponse<MasterKeyStatus>> status() async {
    final readRes = await _read();
    if (readRes is CryptoCoreFailure<MasterKeyBlobs?>) {
      return CryptoCoreFailure(readRes.type);
    }
    final blobs = (readRes as CryptoCoreSuccess<MasterKeyBlobs?>).data;
    if (blobs == null) {
      final storeHasData = _storeHasData;
      if (storeHasData != null && await _holdsData(storeHasData)) {
        // A set of wraps that lost a part is this build's own: the data
        // beside it is the person's, whatever an earlier build left too
        // (security analysis round 2, 2026-12-22).
        final partRes = await _guard(_localDataSource.hasAnyWrap);
        if (partRes is CryptoCoreFailure<bool>) {
          return CryptoCoreFailure(partRes.type);
        }
        if ((partRes as CryptoCoreSuccess<bool>).data) {
          logger.e('A key wrap is missing beside chats or a vault.');
          return const CryptoCoreSuccess(MasterKeyStatus.keysMissing);
        }
        final legacyRes = await hasLegacyData();
        if (legacyRes is CryptoCoreFailure<bool>) {
          return CryptoCoreFailure(legacyRes.type);
        }
        if (!(legacyRes as CryptoCoreSuccess<bool>).data) {
          logger.e('Key blobs missing beside chats or a vault: no first run.');
          return const CryptoCoreSuccess(MasterKeyStatus.keysMissing);
        }
      }
      return const CryptoCoreSuccess(MasterKeyStatus.notSetUp);
    }
    final storeExists = _storeExists;
    if (storeExists != null && !await _isThere(storeExists)) {
      logger.w('Master key found without its store: a reinstall; first run.');
      return const CryptoCoreSuccess(MasterKeyStatus.notSetUp);
    }
    return const CryptoCoreSuccess(MasterKeyStatus.ready);
  }

  /// Data that cannot be checked counts as there: never a first run (which
  /// erases) on a doubt.
  static Future<bool> _holdsData(Future<bool> Function() storeHasData) async {
    try {
      return await storeHasData();
    } catch (_) {
      return true;
    }
  }

  /// A folder that cannot be checked counts as there: never a first run
  /// (which erases) on a doubt.
  static Future<bool> _isThere(Future<bool> Function() storeExists) async {
    try {
      return await storeExists();
    } catch (_) {
      return true;
    }
  }

  /// Whether an earlier build left its own key here (the app-lock store key
  /// that the master password replaces). Its chats and vault cannot be
  /// opened by this build.
  Future<CryptoCoreResponse<bool>> hasLegacyData() =>
      _guard(_localDataSource.hasLegacyKey);

  /// Whether a recovery key is set (the user confirmed saving one).
  Future<CryptoCoreResponse<bool>> hasRecoveryKey() async {
    final readRes = await _read();
    if (readRes is CryptoCoreFailure<MasterKeyBlobs?>) {
      return CryptoCoreFailure(readRes.type);
    }
    final blobs = (readRes as CryptoCoreSuccess<MasterKeyBlobs?>).data;
    if (blobs != null) return CryptoCoreSuccess(blobs.recoveryWrap != null);
    // The password wrap may be the part that went missing: the recovery
    // key still works then.
    final pairRes = await _guard(
      () async => await _localDataSource.readRecoveryPair() != null,
    );
    return pairRes;
  }

  /// First run in one go, without a recovery key: the core draws every key
  /// and opens the store, and the password and store wraps are written. The
  /// recovery wrap and lock come back unsaved with the recovery key:
  /// [saveRecovery] keeps them. A failed write closes the store again.
  Future<CryptoCoreResponse<CryptoCoreMasterKeySetup>> setUp(
    String password,
  ) async {
    final createRes = await prepareSetUp(password);
    if (createRes is CryptoCoreFailure<CryptoCoreMasterKeySetup>) {
      return createRes;
    }
    final setup =
        (createRes as CryptoCoreSuccess<CryptoCoreMasterKeySetup>).data;
    final writeRes = await completeSetUp(setup, keepRecovery: false);
    if (writeRes is CryptoCoreFailure<void>) {
      await _cryptoCoreService.close();
      return CryptoCoreFailure(writeRes.type);
    }
    return CryptoCoreSuccess(setup);
  }

  /// The first run's first half: the core draws every key and opens the
  /// store, and nothing is written yet. Until [completeSetUp] the device
  /// still reads as "not set up", so a first run closed on the recovery-key
  /// step starts again from the beginning instead of leaving a password
  /// whose shown recovery key never works (QA 2026-10-26).
  Future<CryptoCoreResponse<CryptoCoreMasterKeySetup>> prepareSetUp(
    String password,
  ) async {
    final createRes = await _cryptoCoreService.createMasterKey(password);
    if (createRes is CryptoCoreFailure<CryptoCoreMasterKeySetup>) {
      return CryptoCoreFailure(createRes.type);
    }
    return createRes;
  }

  /// The first run's second half, once the recovery key was kept
  /// ([keepRecovery]) or skipped: the recovery wrap and lock (when kept),
  /// then the store wrap, then the password wrap — the mark that the first
  /// run is complete. A failed write leaves the store open, so it can be
  /// tried again.
  Future<CryptoCoreResponse<void>> completeSetUp(
    CryptoCoreMasterKeySetup setup, {
    required bool keepRecovery,
  }) =>
      _guard(() async {
        if (keepRecovery) {
          await _localDataSource.writeRecovery(
            recoveryWrap: setup.recoveryWrap,
            recoveryLock: setup.recoveryLock,
          );
        }
        await _localDataSource.writeSetup(
          MasterKeyBlobs(
            passwordWrap: setup.passwordWrap,
            storeWrap: setup.storeWrap,
          ),
        );
      });

  /// Opens the store with the master password and leaves it open — the
  /// wrapped master key is the only verifier.
  Future<CryptoCoreResponse<void>> unlock(String password) async {
    final blobsRes = await _readReady();
    if (blobsRes is CryptoCoreFailure<MasterKeyBlobs>) {
      return CryptoCoreFailure(blobsRes.type);
    }
    final blobs = (blobsRes as CryptoCoreSuccess<MasterKeyBlobs>).data;
    return _cryptoCoreService.openStore(
      passwordWrap: blobs.passwordWrap,
      storeWrap: blobs.storeWrap,
      password: password,
    );
  }

  /// Makes a quick-unlock copy of the open store's key under a new random
  /// secret (`PROTOCOL.md` §10.2a): what the biometric shortcut keeps in
  /// place of the password. The store must be open.
  Future<CryptoCoreResponse<CryptoCoreQuickUnlock>> createQuickUnlock() =>
      _cryptoCoreService.createQuickUnlock();

  /// Opens the store from a quick-unlock copy and leaves it open. A copy
  /// that no longer opens answers `wrongPassword`, `corrupt` or
  /// `unsupportedFormat`: the copy is unusable, never a wrong password.
  Future<CryptoCoreResponse<void>> unlockWithQuickUnlock({
    required Uint8List wrap,
    required String secret,
  }) =>
      _cryptoCoreService.openStoreWithQuickUnlock(wrap: wrap, secret: secret);

  /// Re-wraps the master key under [newPassword]: one blob, one write;
  /// every key below the master key stays as it is.
  Future<CryptoCoreResponse<void>> changePassword({
    required String oldPassword,
    required String newPassword,
  }) async {
    final blobsRes = await _readReady();
    if (blobsRes is CryptoCoreFailure<MasterKeyBlobs>) {
      return CryptoCoreFailure(blobsRes.type);
    }
    final blobs = (blobsRes as CryptoCoreSuccess<MasterKeyBlobs>).data;
    final rewrapRes = await _cryptoCoreService.changeMasterPassword(
      passwordWrap: blobs.passwordWrap,
      oldPassword: oldPassword,
      newPassword: newPassword,
    );
    if (rewrapRes is CryptoCoreFailure<Uint8List>) {
      return CryptoCoreFailure(rewrapRes.type);
    }
    return _guard(
      () => _localDataSource.writePasswordWrap(
        (rewrapRes as CryptoCoreSuccess<Uint8List>).data,
      ),
    );
  }

  /// The forgotten-password path: the recovery key sets [newPassword] and
  /// opens the store. Without a saved recovery key nothing opens
  /// (`wrongPassword`); a typo is `corrupt`.
  Future<CryptoCoreResponse<void>> recover({
    required String recoveryKey,
    required String newPassword,
  }) async {
    // Only the store wrap and the recovery wrap are needed, so a device
    // that lost its password wrap alone is still recovered: the new
    // password's wrap is written below and the set is whole again.
    final pairRes = await _guard(_localDataSource.readRecoveryPair);
    if (pairRes is CryptoCoreFailure<
        ({Uint8List storeWrap, Uint8List recoveryWrap})?>) {
      return CryptoCoreFailure(pairRes.type);
    }
    final pair = (pairRes as CryptoCoreSuccess<
            ({Uint8List storeWrap, Uint8List recoveryWrap})?>)
        .data;
    if (pair == null) {
      return const CryptoCoreFailure(CryptoCoreFailureType.wrongPassword);
    }
    final recoverRes = await _cryptoCoreService.recoverMasterPassword(
      recoveryWrap: pair.recoveryWrap,
      storeWrap: pair.storeWrap,
      recoveryKey: recoveryKey,
      newPassword: newPassword,
    );
    if (recoverRes is CryptoCoreFailure<Uint8List>) {
      return CryptoCoreFailure(recoverRes.type);
    }
    final writeRes = await _guard(
      () => _localDataSource.writePasswordWrap(
        (recoverRes as CryptoCoreSuccess<Uint8List>).data,
      ),
    );
    if (writeRes is CryptoCoreFailure<void>) {
      await _cryptoCoreService.close();
    }
    return writeRes;
  }

  /// Whether a typed [recoveryKey] has a recovery key's form, check byte
  /// included: `corrupt` for a typo. Says nothing about this device.
  Future<CryptoCoreResponse<void>> checkRecoveryKey(String recoveryKey) =>
      _cryptoCoreService.checkRecoveryKey(recoveryKey);

  /// A new recovery key, once [password] is right. [sealVault] — given when
  /// the vault has its own password — seals that vault to the new key's lock
  /// and answers the copy; if it fails, nothing changes. Nothing is written
  /// here: the old recovery key keeps working until the user confirms saving
  /// the new one ([saveRecovery], which replaces it) or skips it
  /// ([dropRecovery]). A page closed in between (a lock during the system
  /// save dialog) leaves the old key, never none (security analysis round
  /// 1, 2026-12-21).
  Future<CryptoCoreResponse<PendingRecoveryKey>> newRecoveryKey(
    String password, {
    Future<CryptoCoreResponse<Uint8List>> Function(Uint8List recoveryLock)?
        sealVault,
  }) async {
    final blobsRes = await _readReady();
    if (blobsRes is CryptoCoreFailure<MasterKeyBlobs>) {
      return CryptoCoreFailure(blobsRes.type);
    }
    final blobs = (blobsRes as CryptoCoreSuccess<MasterKeyBlobs>).data;
    final createRes = await _cryptoCoreService.newRecoveryKey(
      passwordWrap: blobs.passwordWrap,
      password: password,
    );
    if (createRes is CryptoCoreFailure<CryptoCoreRecoveryKey>) {
      return CryptoCoreFailure(createRes.type);
    }
    final created =
        (createRes as CryptoCoreSuccess<CryptoCoreRecoveryKey>).data;
    Uint8List? vaultRecovery;
    if (sealVault != null) {
      final sealRes = await sealVault(created.recoveryLock);
      if (sealRes is CryptoCoreFailure<Uint8List>) {
        return CryptoCoreFailure(sealRes.type);
      }
      vaultRecovery = (sealRes as CryptoCoreSuccess<Uint8List>).data;
    }
    return CryptoCoreSuccess(
      PendingRecoveryKey(
        recoveryKey: created.recoveryKey,
        recoveryWrap: created.recoveryWrap,
        recoveryLock: created.recoveryLock,
        vaultRecovery: vaultRecovery,
      ),
    );
  }

  /// Keeps a recovery key the user saved: its wrap, its lock and, for a
  /// vault with its own password, the vault's copy. It replaces any key kept
  /// so far, written beside it first, so a crash leaves one of the two.
  Future<CryptoCoreResponse<void>> saveRecovery(PendingRecoveryKey pending) =>
      _guard(
        () => _localDataSource.writeRecovery(
          recoveryWrap: pending.recoveryWrap,
          recoveryLock: pending.recoveryLock,
          vaultRecovery: pending.vaultRecovery,
        ),
      );

  /// Ends the recovery key kept so far: its wrap, its vault copy and its
  /// lock. The old key opens nothing from here on.
  Future<CryptoCoreResponse<void>> dropRecovery() =>
      _guard(_localDataSource.deleteRecovery);

  /// The recovery key's blobs the vault needs: the lock to seal a vault with
  /// its own password to, the vault's copy and the master key's recovery
  /// wrap (all `null` without a recovery key).
  Future<CryptoCoreResponse<MasterKeyBlobs>> keyBlobs() => _readReady();

  /// Keeps (or, with `null`, removes) the vault key sealed to the recovery
  /// lock.
  Future<CryptoCoreResponse<void>> saveVaultRecovery(Uint8List? recovery) =>
      _guard(
        () => recovery == null
            ? _localDataSource.deleteVaultRecovery()
            : _localDataSource.writeVaultRecovery(recovery),
      );

  /// The master key's password wrap, for the vault calls that need the
  /// master password.
  Future<CryptoCoreResponse<Uint8List>> passwordWrap() async {
    final blobsRes = await _readReady();
    if (blobsRes is CryptoCoreFailure<MasterKeyBlobs>) {
      return CryptoCoreFailure(blobsRes.type);
    }
    return CryptoCoreSuccess(
      (blobsRes as CryptoCoreSuccess<MasterKeyBlobs>).data.passwordWrap,
    );
  }

  /// The blobs of a finished first run; none is `internal` (the app gates
  /// every caller behind the first run).
  Future<CryptoCoreResponse<MasterKeyBlobs>> _readReady() async {
    final readRes = await _read();
    if (readRes is CryptoCoreFailure<MasterKeyBlobs?>) {
      return CryptoCoreFailure(readRes.type);
    }
    final blobs = (readRes as CryptoCoreSuccess<MasterKeyBlobs?>).data;
    if (blobs == null) {
      return const CryptoCoreFailure(CryptoCoreFailureType.internal);
    }
    return CryptoCoreSuccess(blobs);
  }

  Future<CryptoCoreResponse<MasterKeyBlobs?>> _read() =>
      _guard(_localDataSource.read);

  Future<CryptoCoreResponse<T>> _guard<T>(Future<T> Function() call) async {
    try {
      return CryptoCoreSuccess(await call());
    } catch (ex) {
      logger.e(
        ex is PlatformException
            ? 'Secure storage failed: PlatformException(${ex.code}, '
                '${ex.message})'
            : 'Secure storage failed: ${ex.runtimeType}',
      );
      return const CryptoCoreFailure(CryptoCoreFailureType.io);
    }
  }
}
