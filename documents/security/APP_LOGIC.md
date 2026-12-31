# Fuzzzy Ink — what the app actually does (pseudocode distilled from the code)

**Status:** descriptive, written from the code on branch `feat/ink-post-quantum` (base `origin/main` 3752940 =
published iPhone 1.1.7, plus the uncommitted library update vodozemac 0.10.0 → 0.11.2; app behaviour unchanged by
it). Written 2026-12-21 for two readers: independent security reviewers, who check the code and the design against
this text, and the post-quantum layer, which will be added on top of exactly what is described here.

**Rule of this document:** the code is the truth. Where `PROTOCOL.md` or `THREAT_MODEL.md` says something else, the
difference is listed in §15 "Discrepancies", never silently merged. Items marked **OBS** are observations (possible
bug, unchecked path, race, inconsistency) for reviewers to confirm or dismiss — they are not fixes and nothing here
changes code.

**Citations:** `file:line` relative to the repository root, shortened:

| Prefix | Means |
|---|---|
| `R/` | `rust/fuzzy_crypto_core/src/` |
| `L/` | `lib/src/` |
| `FI/` | `lib/src/fuzzzy_ink/` |
| `CCS` | `lib/src/core/encryption_services/crypto_core_service/crypto_core_service.dart` |
| `UFS` | `lib/src/core/services/user_file_store/user_file_store.dart` |
| `FLH` | `lib/src/core/services/fuzzy_link/fuzzy_link_handler.dart` |

Error names are the 14 payload-free `CoreError` variants (`R/error.rs:11-57`): `UnsupportedFormat`, `NewerVersion`,
`InvalidSignature`, `InvitationAlreadyUsed`, `WrongChat`, `Replay`, `TooOld`, `Corrupt`, `WrongPassword`,
`StoreLocked`, `UnknownChat`, `Io`, `Cancelled`, `Internal`. Dart mirrors them one to one as
`CryptoCoreFailureType` (`CCS:1137-1155`).

---

## Contents

1. Key hierarchy and where every secret lives
2. Local storage map (what is sealed with which key)
3. Launch, first run, master password, recovery key, unlock, waits, auto-lock, lock, erase
4. Vault (My safe)
5. Crypto core mechanics (primitives, envelopes, handles, state files)
6. Pairing (invitation `0x01` / `0x06`, accept, complete, already-used cases, deletion)
7. Safety number and safety pictures
8. Text messages (send, open, ordering, replay, history, results kept until saved)
9. Files (chat mode, password mode, kept files, limits)
10. Password-sealed text, Basics, archive export
11. Share, copy, clipboard, screen guard, deep links, files from other apps
12. Dart ↔ Rust boundary (every API function, handles, error → UI)
13. Concurrency model
14. Invariants and the code that enforces them
15. Discrepancies and observations

---

## 1. Key hierarchy and where every secret lives

```
master password ──Argon2id(m=64MiB,t=4,p=1)──▶ 0x10 "master-key"            ┐
recovery key (20 B) ──Argon2id────────────────▶ 0x10 "master-key-recovery"  ┴─▶ master key (32 B, only inside one call)
                                                                                 │
                    ┌────────────────────────────────────────────────────────────┴──────────────┐
         0x20 "store-key-wrap"                                                  0x20 "vault-key-wrap" (default)
                    ▼                                                                            ▼
               store key (32 B) ─▶ <chat>.state (0x20 "chat-state"‖id) ─▶ history key (32 B)    vault key (32 B) ─▶ items, labels
                    ├─▶ 0x20 "app-setting"‖name (auto-lock times)       ├─▶ 0x20 "local-seal"‖id‖row  (text history)
                    └─▶ 0x20 "recovery-lock" (X25519 public key)        └─▶ 0x20 "kept-file-key"‖id  (received file keys)
   or: vault password ─Argon2id─▶ 0x10 "vault-key";  and: recovery lock ─X25519─▶ 0x11 "vault-key-recovery" (vault key)
```

| Secret | Generated | Lives | Wiped |
|---|---|---|---|
| master password | user | Dart `String` in text controllers (not wipeable); moved into `Zeroizing` on the first Rust line (`R/api/core.rs:66,97,113`); never stored by this build (since 2026-12-22 biometrics keep a random quick-unlock secret instead, §2.1). One exception, inherited: a fingerprint or face copy an OLDER build made holds the password behind strong every-use biometrics; on an updated phone it stays, unread, until the first unlock of its scope or 90 days, whichever comes first (§2.1) | Rust buffer on drop; Dart never |
| master key | `R/api/core.rs:68` | only on the Rust stack inside one call (`create_master_key`, `open_store`, `change_master_password`, `recover_master_password`, `new_recovery_key`, vault calls) | explicit `drop(master_key)` / `Zeroizing` (`R/api/core.rs:74,100,150,175`) |
| store key | `R/api/core.rs:69` | `OpenStore.store_key` inside the opaque `CryptoCore` (`R/store.rs:488-497`) | `CryptoCore::close` → `inner = None` → `ZeroizeOnDrop` (`R/api/core.rs:203-205`) |
| recovery key | `R/master.rs:118-122` (19 random + 1 check byte) | returned once as a Rust `String` → Dart state for display / print / save | Rust `Zeroizing`; Dart copy never |
| recovery lock secret | derived on use from the recovery key (`R/master.rs:209-212`) | never stored | on drop |
| KEK | `R/store.rs:101-135` | Argon2 block buffer and output, both `Zeroizing` | after each run |
| Olm account / session / message keys | vodozemac | inside `<chat>.state` and the cached `ChatState` | vodozemac pickles zeroise; `ChatState` is `ZeroizeOnDrop` (`R/state.rs:56-64`) |
| history key | `R/pairing.rs:101` (A), `:188` (B) | field of `ChatState` | with the state; per call copies are `Zeroizing` (`R/store.rs:615-621`) |
| pictures secret `r` | `R/pairing.rs:82` (A) | `ChatState.pictures_secret`; also on the wire inside every A→B Olm plaintext | with the state |
| file key (chat mode) | `R/files.rs:208` | `FileTicket` (`Key32`); received ones also as a kept key seal in Isar | ticket drop |
| vault key | `R/vault.rs:63-74` | opaque `VaultKey` held by `VaultAuthCubit` | `VaultKey::close` (`R/api/vault.rs:340-342`) at lock / auto-lock |

---

## 2. Local storage map

### 2.1 Platform secure storage (`flutter_secure_storage`)

Options (`L/core/constants/default_constants.dart:17-46`): iOS `accountName com.fuzzzycore.ink.keys`,
`unlocked_this_device`; macOS the same plus `usesDataProtectionKeychain: appFlavor != 'development'`; Android
`secureStorageAndroidOptions` = `resetOnError: false`, `migrateOnAlgorithmChange: true`, `migrateWithBackup: false` in
every construction (security analysis round 1, 2026-12-21: the plugin default deleted entries on a Keystore error and
answered "nothing stored"; now the error reaches the app as a `PlatformException` → `io` → `storageUnavailable`).
`migrateWithBackup` is off on purpose (round 2, 2026-12-22): in the pinned plugin (10.3.4) that path deletes every
entry and the wrapped storage key when the start-up unwrap fails once and then works (no backup is made when the key
algorithm did not change), and on an install without algorithm markers whenever its probe fails. The plain
migration decrypts every entry first and stops with an error before it deletes anything.

| Key | Content | Written by |
|---|---|---|
| `master_key_password_v2` | `0x10` master key under master password (base64) | `L/fuzzy_auth/storage/local_data_sources/master_key_local_data_source.dart:28` |
| `master_key_recovery_v2` | `0x10` master key under recovery key; absent without a kept key | `:29` |
| `store_key_wrap_v2` | `0x20` store key under master key | `:30` |
| `recovery_lock_v2` | `0x20` recovery lock under store key | `:31` |
| `vault_key_recovery_v2` | `0x11` vault key sealed to the lock (own-password vault only) | `:32` |
| `crypto_store_key_v1` | legacy (pre-master-password) store key — only detected, never used | `:36` |
| `auto_lock_settings_v1` | `0x20` `app-setting`‖`auto-lock` under store key | `L/.../auto_lock_settings_local_data_source.dart:17` |
| `app_lock_throttle_v1`, `vault_password_throttle_v1` | `"<failures>;<untilMs or empty>;<servedMs>;<boot-clock ms or empty>"` plaintext (older builds: two or three parts); a value that does not parse is an error, never "no failures" | `L/.../app_lock_throttle_local_data_source.dart:19-22,44-50` |
| `biometric_enabled_{chat,vault}`, `biometric_key_version_{chat,vault}` (now `3`), `biometric_legacy_cleanup_{chat,vault}`, `biometric_legacy_convert_{chat,vault}`, `biometric_legacy_convert_until_{chat,vault}` (the end of an old copy's wait, ms since the epoch) | flags | `L/fuzzy_auth/data/repositories/biometric_auth_repository.dart` |
| `quick_unlock_wrap_{chat,vault}` | base64 `0x10`: the store key (chat) or the vault key (vault) under the quick-unlock secret, AAD `store-key-quick-unlock` / `vault-key-quick-unlock` ‖ `0x00` ‖ SHA-256(the safe's wrapped key in `vault.meta`), so a safe's copy opens only while `vault.meta` still holds that wrapped key (`PROTOCOL.md` §10.2a) | same file |

`biometric_storage` items `fuzzy_quick_unlock_secret_{chat,vault}` hold the **random quick-unlock secret** the
core drew (32 base32 characters, the recovery key's form), released only after a biometric prompt
(`authenticationValidityDurationSeconds: -1`, biometric-only). It opens one wrap on this device and is no
password. The older items `fuzzy_biometric_password_{chat,vault}` (Android `…_v2_…`), which held the plaintext
password, are replaced, not left: `checkOutdatedCopy` keeps a copy that sat behind strong, every-use biometrics
(Android version 2, every Apple copy) **unread for exactly one unlock** (`biometric_legacy_convert_{chat,vault}`
marks it). That unlock reads the old item behind the system prompt, opens the store or the safe the way a typed
password does, makes the new quick-unlock copy and only when that copy is complete deletes the old item (clean-up
noted first, finished at the next start if interrupted; a new copy that could not be made leaves the old one for the
next unlock). A typed password, a recovery, turning quick unlock off or erase deletes it unread. Copies under the old,
weaker Android key (no version) are still deleted unread, with the one-time notice. Before (round 1) every old copy
was deleted at launch, which locked out for good whoever only used the fingerprint and had forgotten the password
(security analysis round 2, 2026-12-22).

So the statement "no password is stored" is true of what this build writes, and has this bounded exception on an
updated phone (security analysis round 3, 2026-12-22):

- **What stays:** one old item per scope (chats, My safe) that an older build wrote. It holds the master password
  (for a safe with its own password: that password) behind strong, every-use biometrics, exactly as in 1.1.7.
- **Until when:** the first unlock of that scope. A fingerprint or face unlock reads it once and replaces it; a
  typed password, a recovery, turning quick unlock off or erase deletes it unread. The chats' copy therefore ends
  at the first app unlock. The safe's copy ends only when the safe itself is unlocked, which some people never do
  again, so every kept copy also has an **end date: 90 days** (`legacyCopyKeptFor`) after this build first found
  it (`biometric_legacy_convert_until_…`, the device's date). After that `checkOutdatedCopy` deletes it unread,
  quick unlock is off for that scope and the one-time notice says so. A mark an earlier build of this version
  wrote without an end date gets one at the next start. Setting the device's date back can stretch the wait; the
  item is no easier to read for that (it is still behind the biometric prompt).
- **The 1.1.7 clean-up note.** 1.1.7 on Android could leave `biometric_legacy_cleanup_…` set (its delete of the
  first, weak copy failed) while the person had turned quick unlock on again, which made a version-2 copy. The
  clean-up runs before the copy is marked as kept, so it now recognises such a copy by the old flag and version
  and deletes only the other old item; the note stays and the full clean-up runs when the kept copy ends. Before,
  the update deleted the version-2 copy unread and the lock screen offered a fingerprint unlock that found
  nothing.

`MasterKeyLocalDataSource.read()` returns blobs only if **both** the password wrap and the store wrap exist
(`master_key_local_data_source.dart:74-85`).

### 2.2 Isar database (`<app support>/`, **not encrypted**)

Opened in `L/core/dependency_injection.dart:51-62` with 5 collections; `compactOnLaunch` when the marker
`<support>/.compact_database` exists (set by erase), marker deleted after (`:48-63`).

| Collection.field | Plain / sealed |
|---|---|
| `StoredChatGeneralData`: `chatId` (uuid v4), `chatName`, `setupStatus` (connected/invited), `createdAt`, `didAcceptInvitation` | all plain (`FI/storage/storage_models/stored_chat_general_data.dart:7-22`) |
| `StoredMessageData`: `chatId`, `messageType`, `sentAt` (for a received row: the time it was **opened**), `isSent` | plain |
| `StoredMessageData.encryptedMessage` | text row: the `Fuzz/` blob **without** the `Fuzz/` prefix (ciphertext); file row: container path relative to `sealed_files/` (plain, contains file name and chat folder name) |
| `StoredMessageData.sealedPlaintext` | text row: base64 `0x20` history seal; received file row: base64 kept-key seal; sent file row: `null` (`FI/storage/storage_models/stored_message_data.dart:6-22`) |
| `StoredVaultItem`: `itemId`, title, tags, groupId, type, isFavorite, hasCustomPassword, timestamps, `contentVersion` | plain (`stored_vault_item.dart:7-31`) |
| `StoredVaultGroup`: name, emoji | plain |
| `StoredVaultMetadata` | declared, never written |

### 2.3 Files

| Path under `<app support>` | Content | Key |
|---|---|---|
| `fuzzy_crypto_store/<chat_id>.state` (+ transient `.state.tmp`) | `0x20` sealed `ChatState` JSON, mode `0o600` | store key, AAD `chat-state`‖id |
| `fuzzy_crypto_store.lock` | empty; exclusive OS lock while a store is open | — (survives erase) |
| `vault/vault.meta` | JSON `{vaultId, verificationToken = base64 wrapped vault key, createdAt, lastUnlockedAt, customDirectoryPath}` | the wrapped key only |
| `vault/items/<id>.vault`, `<id>.label`, `*.rekey`, `.tmp/`, `.tmp_export/` | `0x20` items / 302-byte labels | vault key |
| `sealed_files/chats/<safe chat name> (<8 id chars>)/<name>.fuzz` | sent containers, kept received containers | chat mode `0x04` |
| `sealed_files/basics/<name>.fuzz` | password-mode containers from Lock-with-password / Basics | Argon2id(password) |
| `handoff/<µs counter>/<name>` | **plaintext** copies for one use (viewer, save, share) | none |
| `incoming/<id>/<name>` | sealed `.fuzz` handed over by another app | — |
| `chat_archive_<chat_id>.jsonl` | **plaintext** JSON lines during an archive export | none |

### 2.4 SharedPreferences (plain)

`has_seen_onboarding`, `has_completed_tutorial`, `first_run_pending`, `last_selected_tab`, `fuzzzy_cast_enabled`,
`fuzzzy_cast_soft_sounds`, `vault_last_selected_tab_index`, `vault_password_copy`
(`L/core/services/preferences_service/preferences_service.dart:40-99`), `brightness`, `language_code`, and
**`paired_acceptance_<chat_id>`** = the whole acceptance text that completed pairing on A, whitespace removed
(`FI/storage/local_data_sources/paired_acceptance_local_data_source.dart:11-20`).

### 2.5 Backups

- Android: `allowBackup="false"`, `fullBackupContent=@xml/backup_rules`, `dataExtractionRules=@xml/data_extraction_rules`
  excluding root, file, database, sharedpref, external for cloud and device transfer (`android/app/src/main/AndroidManifest.xml:13-15`).
  FileProvider serves only `files/handoff/` (`res/xml/user_file_paths.xml`).
- iOS: `AppDelegate.excludeAppFoldersFromBackup()` sets `isExcludedFromBackup` on Application Support, Documents (and
  each child) and Caches at launch (`ios/Runner/AppDelegate.swift:31-67`); Dart `BackupExclusion.exclude(path)` marks
  every folder `UserFileStore._ensureFolder` and `VaultFileDataSource.initDirectories` create
  (`L/core/services/backup_exclusion/backup_exclusion.dart:28-41`, `UFS:191-198`).
- Keychain items `…ThisDeviceOnly`. No `NSFileProtectionComplete` entitlement (default data protection class).
- Linux: `linux/runner/main.cc` sets `umask(077)` before Flutter starts and `chmod 0700` on
  `$XDG_DATA_HOME/com.fuzzzycore.ink` (and the legacy `fuzzzy_ink`) when present (security analysis round 1). No backup
  exclusion on Linux or Windows; Windows support data stays under Roaming AppData (not changed: moving data).

---

## 3. Launch, master password, recovery, unlock, auto-lock, lock, erase

### 3.1 Launch (`L/app/initializer.dart:6-11`, `L/core/dependency_injection.dart`)

```
1  WidgetsFlutterBinding.ensureInitialized(); FuzzyCryptoCoreLib.init()              (loads the Rust library)
2  DependencyInjection.inject():
   2.1 documents/support/temp dirs, SharedPreferences, PackageInfo                     DI:18-25
   2.2 Isar.open(<support>, 5 schemas, compactOnLaunch if marker); delete marker       DI:48-63
   2.3 UserFileStore.wipeTemporaryPlainCopies()  BEFORE anything else                  DI:71-77, UFS:323-354
       deletes handoff/, incoming/, chat_archive_*.jsonl, picker caches, Android cache/user_files, cache/share_plus,
       phone Documents/Working Folder
   2.4 CryptoCoreService(storeDir=<support>)  — _core = null (no handle yet)          DI:79-83
   2.5 ChatAuthRepository(storeExists: Directory(<support>/fuzzy_crypto_store).exists,
                          storeHasData: any <store>/*.state or <support>/vault/vault.meta) DI:85-101
   2.6 VaultLocationMigration(legacy=<documents>) then VaultFileDataSource(moveFailed) DI:191-204
3  App: GlobalBlocProviders → FuzzyAuthStore.checkAuthStatus(); FuzzyLinkHandler.initialize()
4  Router (L/app/app_router.dart ~150-190): link paths → "/"; onboarding gate; setupRequired → /setup;
   any route outside {onboarding, chatUnlock, setup, recover, aboutEncryption} without authenticated → /chat-unlock.
   initial, storageUnavailable and keysMissing fail closed.
```

`checkAuthStatus` (`L/fuzzy_auth/bloc/fuzzy_auth_store/fuzzy_auth_cubit.dart:40-82`):

```
1 status = ChatAuthRepository.status()                                     chat_auth_repository.dart:31-54
    read blobs (secure-storage exception -> io; a staged recovery key with its ready mark is finished first, 3.6)
    blobs == null, chats or a vault on disk, any own wrap present (password, store, recovery, recovery lock)
                                          -> keysMissing (a set that lost a part; round 2)
    blobs == null, chats or a vault on disk, no legacy key -> keysMissing (check throwing counts as data)
    legacy key = crypto_store_key_v1, or on iPhone and Mac only a wrap under the old shared service (elsewhere the
                 "old" storage is the current one, so a wrap there is this build's own; round 2)
    blobs == null                         -> notSetUp
    blobs present but store folder absent -> notSetUp   (reinstall; folder check throwing counts as present)
    else                                  -> ready
2 io       -> cryptoCoreService.close(); emit storageUnavailable  (fail closed, retry offered)
2b keysMissing -> close(); emit keysMissing: lock screen says nothing was erased, Try again, Erase only after the
              confirm dialog; "Use recovery key" only when the store wrap and the recovery wrap are both still
              there (recover() needs only those two and writes a new password wrap; round 2)
3 notSetUp -> hasLegacyData() ; emit setupRequired(previousDataFound); with previousDataFound the first run asks
              "Erase everything?" and erases only on an explicit yes (round 2)
4 ready    -> biometric.checkOutdatedCopy(chat) (kept -> biometricLegacy, dropped -> one-time notice);
              isEnabled(chat); throttle.read(); emit locked(lockoutRemaining); start 1 s ticker
```

### 3.2 First run (`L/fuzzy_auth/bloc/master_password_setup_cubit/master_password_setup_cubit.dart`)

```
create(password):                                                           :64-107
  1 if loading: return
  2 if !PasswordStrengthService.isAccepted(password) -> emptyPassword      (anything but empty is taken, see 3.3)
  3 emit loading
  3b ChatAuthRepository.status() must answer notSetUp again, else failed, STOP (never erase keysMissing/ready/io)
  4 AppResetRepository.eraseEverything(keepFirstRunChoices: true)  (3.9)    failure -> failed, STOP
  5 ChatAuthRepository.prepareSetUp(password)
      -> CCS.createMasterKey (Argon2 queue)                                 CCS:73-91
         -> Rust create_master_key(store_dir, password)                    R/api/core.rs:65-85
              password -> Zeroizing; empty -> WrongPassword (before Argon2)
              master = 32 random; store = 32 random; recovery = RecoveryKey::generate()
              password_wrap = 0x10(master, Argon2id(password), "master-key")          [Argon2 #1]
              recovery_wrap = 0x10(master, Argon2id(recovery 20 B), "master-key-recovery") [Argon2 #2]
              store_wrap    = 0x20(store, master, "store-key-wrap")
              drop(master)                                    (wiped)
              core = OpenStore::open(store_dir, store)        (creates dir, takes OS lock)
              recovery_lock = 0x20(lock(recovery), store, "recovery-lock")
              return {core, 4 blobs, recovery_key text}
      -> CCS closes any old handle; _core = setup.core          — STORE IS OPEN, NOTHING PERSISTED YET
  6 prefs.first_run_pending = true
  7 emit step recoveryKey (state holds recovery key String, the wraps, pendingSetup)
recovery key step (L/fuzzy_auth/ui/widgets/recovery_key_step.dart:52-96):
  "I've kept it safe" enabled only after Print or Save succeeded (no clipboard path, 11.1)
confirmRecoveryKeySaved / skipRecoveryKey -> _keep(keepRecovery) -> completeSetUp      :110-139, chat_auth_repository.dart:113-130
  a if keepRecovery: writeRecovery: delete vault_key_recovery_v2; write recovery_lock_v2; write master_key_recovery_v2
  b writeSetup: write store_key_wrap_v2; write master_key_password_v2 LAST  (its presence = "set up")
  c write failure -> emit failed, stay on step, store stays open (retry possible)
  d prefs.first_run_pending = false; drop recovery key, wraps, pendingSetup from state
optional quick unlock: CCS.createQuickUnlock() on the open store -> {secret, wrap}; biometric.enable(chat, copy):
  wrap -> quick_unlock_wrap_chat, secret -> biometric storage, then version '3', then flag 'true'
  (no password is stored)
finish(): FuzzyAuthStore.onSetUpComplete() -> emit authenticated                     fuzzy_auth_cubit.dart:224-232
```

An interrupted first run leaves no `master_key_password_v2` → `notSetUp` → setup again; its step 4 erases the
half-made store. `ChatAuthRepository.setUp` (`chat_auth_repository.dart:76-91`, one-shot, no recovery key) is unused.

### 3.3 Password strength (`L/core/services/password_strength_service/password_strength_service.dart`)

The level comes from an estimate of the guesses a password takes, in bits (`password_guess_estimate.dart`,
security analysis round 2, 2026-12-22; the earlier score counted length and character classes, so twelve digits or
two plain words reached "good"). The password is cut into pieces in the cheapest way (every cut tried, costs
added): a run of letters (about 2 bits a letter when it reads like words, 4.2 when it does not, 4.7 for one or two
letters between other things, 2.0 for other scripts; +1 for a leading capital or all capitals, 1.5 per other
capital), a run of digits (3.32 a digit, less for a run in order, a year, a date, doubled digits, two-digit steps),
a symbol (4.5; 1.5 for space, `-`, `_`, `.`, `,`), a common password (5), a keyboard row, a run in order, or a
piece said earlier in the same password, forwards or backwards (4).

Round 3 (2026-12-22) added the patterns that sit between the characters, since `1q2w3e4r5t6y`, `P@ssw0rd2024!`,
`p.a.s.s.w.o.r.d`, `Aa1!Bb2@Cc3#`, a phone number and plain Georgian words still reached "good":

- **woven strands:** the password is also read as two, three or four strands (every second, third, fourth
  character), each priced by the same search, plus log2 of the number of strands; the cheapest reading counts. In
  a strand letters are never priced as a word and digits never as a year or a date (only as a common password, a
  keyboard row, a run in order or a repeat), so a random password is not marked down for the look of its strands;
- **the usual swaps:** a piece of letters with `@ 4` (a), `0` (o), `3` (e), `1` (i or l), `!` (i), `5 $` (s) is
  read with the swaps undone: a common password costs 5 bits plus 1 per swap; a word that is not on the list costs
  its word price plus 1 per swap, but only when it stands as a word: five characters or more, at most a third
  swaps and no two side by side, capitals at the front at most, a whole stretch of letters (it begins the password,
  follows something that is not a small letter or begins with a capital, and no small letter follows it), and
  every letter followed by one that follows it in words (a table of letter pairs, `_wordPairs`: an English
  dictionary's pairs without the rare ones, plus those of Georgian names written in Latin letters);
- **a written date** (`15.05.1990`, `1990-05-15`, `5/5/90`) is 16 bits; **a plus sign and ten to thirteen digits**
  (a phone number), written together or with spaces, dashes, dots or brackets between them, is 30;
- **a keyboard walk in steps** of two or three keys (`qw12er34ty56`, four steps of two or three of three at least,
  not digits alone) is 4 bits plus 3 per step;
- **keyboard rows** now include the shifted number row, the rows' last keys and the three Georgian letter rows;
  letters of scripts with no word model here cost 2.0 a letter (2.5 before), never more than word letters;
- **a bundled list** of about 540 common passwords, names and words (`common_passwords.dart`, in the app, no
  network), matched on the lower-cased text, on the text without digits and symbols at its edges, and on the text
  with its swaps undone.

The final check (2026-12-22) found that these readings also refused noticeably more passwords that are truly
random (of 1000 with twelve small letters and digits 176 were taken, 436 before round 3), because any five
characters of a random mix read as a disguised word and any strand as words or dates. The limits above (a
disguised word must stand as a word, strands hold no words, years or dates) are from that check, and one more:
**in a passphrase of four words or more** (a run of three letters or more is a word; twelve letters and more
written together count one word per five letters) **a word of the common list costs 8.5 bits**, one of the few
hundred on the list, not 5, so four random words are not refused because one of them is on the list; four list
words alone stay under the bar. With the same 1000 random passwords per kind: twelve characters of every kind
807 taken (816 before round 3, 712 in round 3), twelve small letters and digits 399 (436, 176), four random
words with spaces 977 (989, 884). Everything round 3 refused is still refused, and the tests hold both
directions (`password_strength_service_test.dart`). Still taken, known: two zeros for the plus sign of a phone
number, a common password dotted every two letters, well-known phrases of very short words.

Levels: under 25 bits weak, under 40 fair, under 60 good, else strong. A password on the common list, one repeated
piece or fewer than 5 different characters is weak outright. The level is also capped by length: under 8
characters weak, under 12 (`minNewPasswordLength`) at most fair. `isStrongEnough` ⇔ good or strong, so ≥ 12
characters **and** ≥ 40 bits (round 1 set the length; round 2 the estimate; round 3 the patterns). No dictionary
is shipped: an unusual long single word can still pass, and a random but pronounceable string can be refused.
The core accepts any non-empty password for every wrap, `0x05` blob and password-mode file (`PROTOCOL.md` §6.7,
`master::refuse_empty`); everything above that is the app's rule, and since 2026-12-23 the app has two.

**A rule where the locked thing leaves the device.** `isStrongEnough` is a condition for every NEW password that
locks something sent or stored elsewhere: a password-locked text (`basic_encryption_cubit.dart`,
`lock_flow_cubit.dart`), a password-locked file (`custom_file_processing_cubit.dart`, `lock_flow_cubit.dart`) and
the saved history file (`history_export_sheet.dart`). A weaker password locks nothing: "It needs to reach Good."
under the Lock field, "Password is too weak. Use a longer one with letters, numbers and symbols." in Basics, and
the history sheet's Save stays off. Opening is never measured: the open paths call no strength check, so an item
locked earlier, by any build, opens with whatever password it has.

**Advice for the two passwords that stay on the device (owner decision, 2026-12-23).** The app's master password
(first run, change, recovery) and the safe's own password (set, change, recovery) are accepted whatever the
person types: `isAccepted(password) ⇔ password is not empty`. The meter is the same, shown as a suggestion.

```
new password typed:
  meter: four bars + level (Weak, Fair, Good, Strong) + one line
                          locks something that leaves the device     master password, safe password
                          (Lock field, history-file sheet)           (NewPasswordFields, isAdvice)
    empty                 "Tip: a few random words."                 the same
    under 12 characters   "Use at least 12 characters. A few         "Stronger with 12 or more characters. A few
                           random words work well."                   random words work well. You can still use it."
    weak                  "Make it longer."                          "Easy to guess. A few random words are
                                                                      stronger. You can still use it."
    fair                  "Add a few more words."                    "Could be stronger. Add a few more words.
                                                                      You can still use it."
    good / strong         "Hard to guess." / "Very hard to guess."   the same
  button                  on from Good (history sheet); Lock and     on as soon as something is typed, and typed
                          Basics refuse below Good with a line       the same twice: one tap, no dialog
  empty                   refused                                    "Type a password first."
```

Why the split is the owner's rule: he asked for the advice for the app password ("I ment app password not
password u use to encrypt stuff"). The master password and the safe's own password guard keys that live only on
this device, in the OS secure storage; whoever guesses at them must first hold the device, and the device is the
person's own. A password-locked text or file and a history file leave the device, and whoever holds a copy
guesses with nothing but Argon2id in the way, so there the bar stays. What the advice leaves open is stated in
`THREAT_MODEL.md` (R48). Which file calls which function, and that only `NewPasswordFields` shows the meter as
advice, is pinned from the source by `password_strength_service_test.dart`. Existing passwords were never
re-checked and are not now (unlock and open paths call neither function, pinned by a test).

### 3.4 Unlock (`fuzzy_auth_cubit.dart:123-179`)

```
UI guard: ignore empty field, running wait, unlocking, initial            L/fuzzy_auth/ui/pages/chat_unlock_page/chat_unlock_page.dart:105-112
unlock(password):
  1 if _attemptRunning: return; set it
  2 t = throttle.read()      read error or damaged value -> a 30 s wait, written over the entry once per process
                             so it heals; if no write is taken either, the count lives in memory (fail closed)
    remaining = waitAfter(n) - served - (bootClock now - bootMark); bootClock = time since the device started,
    sleep included (BootClock); a clock below the mark = the device restarted: only `served` counts
    if remaining > 0: emit locked(wait); return  (no Argon2 run)
  3 emit unlocking
  4 ChatAuthRepository.unlock(password)                                    chat_auth_repository.dart:134-145
      blobs = read (null -> internal)
      CCS.openStore(passwordWrap, storeWrap, password)  (Argon2 queue)       CCS:98-113
        Rust open_store:                                                    R/api/core.rs:91-102
          master = unwrap 0x10 "master-key"    tag fail -> WrongPassword   [one Argon2 run]
          store  = unwrap 0x20 "store-key-wrap" tag fail -> Corrupt
          drop(master); OpenStore::open (dir, canonicalise, OS lock; other process -> Io after ~1 s)
        new handle first, then old handle closed; _core = new
  5 ok   -> throttle.clear(); emit authenticated(lockedByUser=false)
    io   -> emit storageUnavailable
    else -> n = read()+1; save(afterFailure(now)) BEFORE emit; emit locked(verificationFailed, wait)
            (wrongPassword, corrupt, internal all count as a wrong password)
```

Waits (`L/.../app_lock_throttle_data.dart:12-51`): 5 free attempts; failure #5 → 30 s, #6 → 1 min, #7 → 2 min,
#8 → 5 min, #9 → 10 min, ≥ #10 → 15 min. Reset only by success or recovery. The count is shared by every form that
takes the master password (unlock, change password, enable biometrics, new recovery key, vault create / unlock with
master / own-password switch). The wait runs on one clock that cannot be set, the device's boot clock (round 2,
2026-12-22): the record keeps how much had passed (`served`) and the clock's reading then (`bootMark`); whatever
the clock moved on since counts, with the app open, closed or the phone asleep. Moving the date changes nothing;
a phone that slept through the wait has served it; a new process waits only the rest; after a restart of the device
only `served` counts (recorded every 5 s while the countdown runs) and the rest is waited again; a read that
finds the wait fully served records it as over (the same count, no wait), so a wait served with the app closed is
not imposed again at each restart of the device (round 3). The lock screen's
countdown asks the same clock every second and re-reads the record every 5 s and at zero. Before, the wait ran on
a process stopwatch that stands still in sleep and restarts with the process, and the countdown on the wall clock.

Biometric unlock (`fuzzy_auth_cubit.dart` `unlockWithBiometrics`): `readSecret(chat)` → secret and wrap →
`CCS.openStoreWithQuickUnlock(wrap, secret)` (one Argon2id run): opened ⇒ authenticated, **the wrong-password
count and its wait stay** (round 2: the fingerprint proves nothing about the password, and the safe, a password
change and a new recovery key share that count; `lock()` reads the wait again); a copy
that is gone (no item, no wrap) or does not open (`wrongPassword` / `corrupt` / `unsupportedFormat`) ⇒ disable,
emit `biometricInvalidated`, **nothing counted as a wrong password**; `io` ⇒ storage unavailable; a cancelled
prompt or any other error ⇒ stay locked. No password is read, tried or counted on this path, and there is no
wait check on it (the biometric prompt is the gate).

### 3.5 Change master password (`L/fuzzy_auth/bloc/fuzzy_user_auth_preferences_cubit/fuzzy_user_auth_preferences_cubit.dart:107-140`)

```
1 weak new -> fail; running wait -> refuse
2 Rust change_master_password(passwordWrap, old, new)   R/api/core.rs:108-118
    new empty -> WrongPassword; master = unwrap(old) [Argon2]; return wrap(master, new) [Argon2]
3 write master_key_password_v2 only (one write = atomic switch)        chat_auth_repository.dart:149-171
4 wrongPassword -> count; ok -> clear count, disable chat biometrics (its wrap deleted first), then, awaited
  inside the change and before success is said, VaultAuthCubit.onMasterPasswordChanged(): disables vault
  biometrics if the vault follows the master password. A copy that could not be dropped is reported as a
  failure although the password did change (security analysis round 1)
```
Nothing below the master key changes (store key, recovery wrap, vault wrap, state files).

### 3.6 Recovery key

Format (`R/master.rs:114-219`): 19 CSPRNG bytes ‖ `SHA-256("fuzzy-recovery-check-v1" ‖ 19 B)[0]`; base32 (RFC 4648,
no padding) 32 chars, `XXXX-` groups of 4. Parse: skip Unicode whitespace and `-`, upper-case, read `0→O 1→I 8→B`;
non-alphabet char, ≠ 32 chars, or wrong check byte → `Corrupt` (before any Argon2). KDF input is the 20 bytes.
Lock = X25519 public of `SHA-256(20 B ‖ 00000001 ‖ "fuzzy-recovery-lock-v1")`.

```
check_recovery_key(text): parse only, no key work                                 R/api/core.rs:126-129
recover (forgot password)  MasterPasswordRecoveryCubit.recover  (no wait/throttle)  master_password_recovery_cubit.dart:25-55
  1 weak new password -> fail; no recovery wrap stored -> wrongPassword
  2 Rust recover_master_password(store_dir, recovery_wrap, store_wrap, key, new_pw) R/api/core.rs:136-156
      new empty -> WrongPassword; parse -> Corrupt; master = unwrap recovery wrap [Argon2] (fail WrongPassword)
      store = unwrap store wrap (Corrupt); password_wrap = wrap(master, new_pw) [Argon2]; open store
  3 write master_key_password_v2 (write failure -> close store)
  4 onRecovered(): disable both biometric scopes, clear master count, emit authenticated
new recovery key  (preferences cubit :197-267)
  1 refuse if master or vault wait running
  2 vault own password? (metadata unreadable -> fail unknown, keep old key); if yes vaultPassword required
  3 Rust new_recovery_key(core, password_wrap, password)                             R/api/core.rs:165-182
      store must be open (StoreLocked); master = unwrap [Argon2]; new key; recovery_wrap [Argon2];
      recovery_lock = 0x20 under the open store's key
  4 if own-password vault: Rust vault_seal_for_recovery(core, lock, wrapped, vault_pw)   R/api/vault.rs:201-211
      opens the lock under the store key; vault key = unwrap own-password wrap [Argon2]; 0x11 to the lock
  5 nothing written: the OLD key keeps working (security analysis round 1; was: deleted before the new key was shown)
  6 pending key in cubit state; confirm -> writeRecovery; skip -> dropRecovery (old key ends); page closed -> old stays
writeRecovery (master_key_local_data_source.dart), crash-safe:
  stage master_key_recovery_next_v2, recovery_lock_next_v2, vault_key_recovery_next_v2 (or delete it), then
  recovery_next_ready_v2 = vault|none; then apply: vault copy (or delete), lock, wrap last; then delete the mark and the
  staged entries. read() finishes a staged key that has its mark; without the mark the staged entries stay unused.
export (L/fuzzy_auth/ui/widgets/recovery_key_export.dart): Save -> handoff/<id>/fuzzzy-ink-recovery-key.txt -> iOS
  exportFile / system save dialog -> wipe; Print -> PNG in handoff -> print / share -> wipe(WhenBack)
```

### 3.7 Auto-lock (`L/fuzzy_auth/ui/widgets/app_auto_lock.dart`)

```
settings: before unlock AutoLockSettings.standard (idle 5 min, background 1 min);
          after access: Rust open_setting("auto-lock", blob) under store key; missing / Corrupt / not an offered value
          -> standard. Offered: idle {1,5,15,30,60 min}, background {0,1,5 min}.          auto_lock_settings.dart:69-81
          write: seal_setting then secure-storage write; state emitted only on success
idle timer: restarted on pointer down/move/signal and hardware keys (:68-77,149-155) — NOT on soft-keyboard typing
            fires -> authStore.lock()
lifecycle: hidden/paused (whatever the lock state) -> _leftAt = wall clock, start Stopwatch; if unlocked:
           background 0 or used up -> lock now, else timer(background - away)
           access gained while _leftAt is set (an unlock that ended away) -> the same rule at once
           settings loaded or changed while away and unlocked -> the same rule again, with the person's own times
           (round 2: the first unlock after a start kept the standard minute, whatever was chosen)
           resumed -> cancel; if wall<0 || wall>=bg || mono>=bg -> lock, else restart idle
           (security analysis round 1: before, an unlock still running when the app left skipped the rule)
vault: own fixed 5-minute timer from unlock, never extended                  vault_auth_cubit.dart:22,574-577
```

### 3.8 Lock (button, idle, background)

```
FuzzyAuthStore.lock(byUser)                                                   fuzzy_auth_cubit.dart:216-220
  1 await CCS.close()   (Argon2 queue): Rust core.close() -> inner = None (store key + every cached ChatState
                         zeroised; OS lock released with the last handle); core.dispose()     CCS:187-197
  2 if not authenticated: return (no emit)
  3 emit locked
GlobalBlocListeners on hasAccess true -> false                               L/app/globals/global_bloc_listeners.dart:124-167
  VaultAuthCubit.lock() (VaultKey.close + dispose); FuzzyLinkHandler.keepWaitingFileAtLock();
  CopyGuard.clearOnLock() (clear clipboard if still ours); UserFileStore.wipeAtLock() (handoff + picker copies,
  .fuzz kept); remember return place (private routes dropped); go /chat-unlock
not wiped: Dart Strings / Uint8Lists (passwords in controllers, recovery key in state, decrypted texts in cubit
  states, CopyGuard._lastWritten, vault contents) — Dart has no zeroisation
```

### 3.9 Erase everything (`L/fuzzy_auth/data/repositories/app_reset_repository.dart:32-69`)

```
 1 CCS.close()
 2 secureStorage.deleteAll()  (PlatformException -> delete each named key); legacy-service keys deleted, errors ignored
 3 biometric.disable(chat), disable(vault): delete the quick-unlock wrap, then the flag, then storage.delete()
   (errors of the last ignored: without its wrap the secret opens nothing)
 4 isar.writeTxn(clear); create .compact_database (compaction at next launch)
 5 rm -r <support>/fuzzy_crypto_store            (plain unlink; fuzzy_crypto_store.lock remains)
 6 VaultFileDataSource.clearAll()               (refuses a folder not named "vault")
 7 rm -r sealed_files, handoff
 8 wipeIncoming; wipeTemporaryPlainCopies
 9 prefs.clear() except {has_seen_onboarding, language_code, brightness} when keepFirstRunChoices
10 discardPendingLink()
any exception -> io ; signal AppDataErased REGARDLESS of outcome
callers: FuzzyAuthStore.eraseEverything (then checkAuthStatus), first-run create(); offered on the lock screen
  and the recovery page with a confirmation and NO password
```
Interruption: keys go first, so after step 2 the next launch sees `notSetUp` and setup erases again. Files are
unlinked, not overwritten (only the core zero-fills deleted chat states, §6.7).

---

## 4. Vault (My safe)

Opened separately from the app; needs the app unlocked plus the master password (default) or its own password.

```
checkVaultStatus (after every unlock)                                         vault_auth_cubit.dart:62-103
  readMeta: VaultMoveUnfinished if migration failed or marker exists; finishInterruptedRekey(); JSON parse
  -> locked(usesOwnPassword = vault_uses_own_password(token): 0x10 -> own, 0x20 -> master)  R/api/vault.rs:90-93
     | moveUnfinished | noVault
createVault(master_pw)                                                        :195-260
  wait check (master count); Rust vault_init_with_master(password_wrap, pw): master = unwrap [Argon2];
  key = 32 random; wrapped = 0x20(key, master, "vault-key-wrap")              R/api/vault.rs:74-85
  close returned handle; delete vault_key_recovery_v2; write vault.meta (.tmp -> flush -> rename);
  unlock again (second Argon2); emit unlocked; start 5-min timer
unlock(pw)                                                                    :271-335
  wait per mode (own: vault count; master: app count); Rust vault_unlock(pw, wrapped) [0x10 "vault-key"] or
  vault_unlock_with_master(password_wrap, pw, wrapped); WrongPassword -> incorrectMasterPassword; count / clear;
  save lastUnlockedAt (plain); then _open: if a lock() came since the unlock started (_lockEpoch moved) or the app is
  not unlocked -> close the new key, stay locked; else close any previous key, emit unlocked(VaultKey), 5-min timer.
  Same for createVault and recover. checkVaultStatus closes and drops a held key (security analysis round 1)
items (vault_crypto_repository.dart:489-624, vault_repository.dart:287-492):
  content JSON (file item = {"fileName","fileBytes":[int...]}, no size cap)
  seal: 0x20(bytes, vault key, "vault-item"‖u32 BE version‖item_id); optional extra 0x05 under a per-item password
        (no screen creates one any more)
  create: item file (tmp, flush, rename) -> label (password/file items: 0x20 "vault-label"‖ver‖id over 256 B
          padded label) -> Isar row
  update: version+1; file -> label -> row.  open: try row version, on Corrupt try version+1 (adopt it)
  delete: file, label, row.  Title/tags/group/type are plain Isar, not in the AAD.
own password (useOwnPassword)                                                 :348-425; R/api/vault.rs:142-173
  Rust: master = unwrap [Argon2]; previous = unwrap vault-key-wrap; new recovery key; recovery_wrap [Argon2];
        lock sealed under store key; new vault key wrapped under new pw [Argon2]; box 0x11 to the lock
  app: lock vault; rekey(): refuse if any custom-password item; beginRekey (vault.meta.rekey);
       per item vault_reseal(old->new) -> items/<id>.vault.rekey; restage label; deleteUnmovedLabels;
       beforeCommit: delete vault_key_recovery_v2; committed=true; commitRekey (rename meta.rekey -> meta, roll
       staged files); close both handles; disable vault biometrics; show new key: keepRecoveryKey saves it over
       the old one (3.6), skipRecoveryKey -> endRecoveryKey() ends the old one; a closed page keeps the old key,
       which no longer opens the vault (its copy went in beforeCommit) (security analysis round 1)
  crash: readMeta -> finishInterruptedRekey: staged meta present -> abandon (old vault), absent -> roll forward
back to master (useMasterPassword): Rust vault_use_master_password(wrapped, vault_pw, password_wrap, master_pw);
  save meta; drop recovery copy; disable vault biometrics; wrong master pw counted on the vault count only
recover: no throttle; needs vault_key_recovery_v2 + recovery wrap; vault_recover (new own pw) or
  vault_recover_to_master; key unchanged, no item re-sealed
```
`VaultRepository.changeMasterPassword`/`rewrap` has no caller (own password cannot be changed in place); vault export
is a stub (`vault_export_repository.dart:16-43`).

---

## 5. Crypto core mechanics

### 5.1 Primitives

```
fill_random(buf)             getrandom::fill; failure -> Internal                          R/store.rs:61
seal(k32, n24, aad, m)       XChaCha20-Poly1305 encrypt; failure -> Internal               R/store.rs:75
open(k32, n24, aad, c)       decrypt; tag failure -> Corrupt (callers may remap)           R/store.rs:88
derive_kek(pw, salt16, P)                                                                  R/store.rs:101-135
  P.m > 262144 KiB or P.t > 16 -> Corrupt (before allocation)
  argon2::Params::new rejects (p=0, m<8p) -> Corrupt
  take process-wide ARGON_LOCK, THEN allocate the block buffer (Zeroizing, wiped after)
  Argon2id v0x13, 32-byte output in Zeroizing
written params everywhere: m=65536 KiB, t=4, p=1                                           R/store.rs:32
```

| Construction | Blob | Key | AAD | Plaintext | Code |
|---|---|---|---|---|---|
| password wrap | `0x10` 103 B | Argon2id(password) | `master-key` | master key | `R/master.rs:70-94`, `R/store.rs:145-181` |
| recovery wrap | `0x10` | Argon2id(20 recovery bytes) | `master-key-recovery` | master key | `R/master.rs:245-274` |
| store wrap | `0x20` 78 B | master key | `store-key-wrap` | store key | `R/master.rs:356-383` |
| vault wrap | `0x20` | master key | `vault-key-wrap` | vault key | `R/vault.rs:70-92` |
| vault own wrap | `0x10` | Argon2id(vault pw) | `vault-key` | vault key | `R/vault.rs:96-126` |
| recovery lock | `0x20` | store key | `recovery-lock` | X25519 public | `R/store.rs:654-671` |
| recovery box | `0x11` 110 B | SHA-256(X25519(eph,lock) ‖ 00000001 ‖ `fuzzy-recovery-box-v1` ‖ eph ‖ lock) | `vault-key-recovery` | vault key | `R/master.rs:283-348` |
| chat state | `0x20` | store key | `chat-state` ‖ chat_id | JSON `ChatState` | `R/store.rs:316-356` |
| history seal | `0x20` | history key | `local-seal` ‖ chat_id ‖ row | text | `R/store.rs:201-246` |
| kept file key | `0x20` | history key | `kept-file-key` ‖ chat_id | file key | `R/store.rs:706-741` |
| app setting | `0x20` | store key | `app-setting` ‖ name (1..=64 B) | bytes | `R/store.rs:253-289` |
| vault item | `0x20` | vault key | `vault-item` ‖ u32 BE ver ‖ item_id | bytes | `R/vault.rs:145-204` |
| vault label | `0x20` 302 B | vault key | `vault-label` ‖ u32 BE ver ‖ item_id | 1 len byte ‖ ≤255 B UTF-8 ‖ zeros = 256 B | `R/vault.rs:208-301` |
| password blob | `0x05` | Argon2id(pw, header salt/params) | blob bytes 0..31 as received | bytes / text | `R/passwords.rs:18-83` |

Unwrap failure mapping: `0x10` tag → `WrongPassword`; `0x20` key unwrap tag → `Corrupt`; key plaintext ≠ 32 B →
`Corrupt`; `0x11` tag or low-order ephemeral → `WrongPassword`; sealing to a low-order lock → `Corrupt`;
`0x05` tag → `WrongPassword`, non-UTF-8 text → `Corrupt`.

### 5.2 Envelopes (`R/formats.rs`)

```
encode_text(blob)  = "Fuzz/" + base64url_nopad(blob)                                       :131
decode_text(t)     : drop ASCII whitespace (space \t \n \x0c \r) anywhere; must start "Fuzz/" and be canonical
                     base64url no-pad, else UnsupportedFormat                                :141-152
decode_envelope(b) : <6 bytes or magic != FUZZ -> UnsupportedFormat; version > 1 -> NewerVersion;
                     version != 1 -> UnsupportedFormat; type 01|06 Invitation, 02 Acceptance, 03 Message,
                     04 FileContainer, 05 PasswordSealed, 10, 11, 20 storage; unknown -> NewerVersion    :59-73,177-191
decode_pasted(t)   : decode_text + decode_envelope; types 10/11/20 -> UnsupportedFormat       :204-211
Reader             : every read bounds-checked -> Corrupt; finish() with leftovers -> Corrupt  :782-872
```

Layouts (all verified byte by byte against PROTOCOL §6): invitation `R/formats.rs:221-281` (type 06 adds the 32-byte
commitment before the signature; the type byte decides the layout and is inside the signed range); acceptance
`:289-331`; message `0x03` = `olm_type (00 prekey / 01 normal, else Corrupt) ‖ olm_body (≥ 1 B, rest of blob)`
`:339-363`; `0x05` `:371-400`; `0x10` `:409-441` (ct exactly 48); `0x11` `:451-478`; `0x20` `:486-507`; file
header `0x04` `:534-595` (chunk size 65 536..=16 777 216, key mode 01/02, `header_len = 6 + consumed`).

Inner header — the Olm plaintext of every handshake, text and file key (`R/formats.rs:653-716`):

```
u8  inner_version   0x01, or 0x02 iff pictures_secret present (other -> UnsupportedFormat, callers map to Corrupt)
u8  chat_id_len (1..255) ; chat_id UTF-8
32  sender_ed25519 ; 32 recipient_ed25519
u8  direction       0x00 A->B , 0x01 B->A        else Corrupt
u64 counter BE
u8  content_type    0x00 handshake, 0x01 text, 0x02 file key   else Corrupt
[32 pictures_secret]    only for inner_version 0x02
u32 body_len BE (0 allowed) ; body ; no trailing bytes
file-key body (content 0x02): file_key 32 ‖ u16 name_len (≥1) ‖ name UTF-8 ; finish     :727-751
```

### 5.3 Handles

```
CryptoCore  { store_dir, inner: Option<OpenStore> }      #[frb(opaque)]                     R/api/core.rs:16-20
OpenStore   { store_key: Zeroizing[32], root (canonical), cache: HashMap<chat_id, ChatState>, _lock: Arc<StoreLock> }
                                                         ZeroizeOnDrop                       R/store.rs:488-497
VaultKey    { inner: Option<Zeroizing[32]> }             #[frb(opaque)]                     R/api/vault.rs:15-18
FileTicket  { original_name, inner: Option<PreparedJob{key, header, input, kind Send|Receive}> }   R/api/files.rs:180-197
FileJob     { Arc<AtomicU8>: 0 running, 1 paused, 2 cancelled }                              R/api/files.rs:71-112
```

Store lock: `OpenStore::open` = `create_dir_all(<dir>/fuzzy_crypto_store)`, canonicalise, then exclusive OS lock on
`<dir>/fuzzy_crypto_store.lock` (20 × 50 ms tries, then `Io`); a second handle in the same process **shares** the
lock through a weak list (`R/store.rs:410-453,503-514`).

### 5.4 State-file mechanics

```
validate_chat_id: len 36, '-' at 8/13/18/23, other bytes [0-9a-f]; else Corrupt (version/variant nibbles unchecked) R/store.rs:299
state_path(id) = validate; root/<id>.state; must start_with(root) else Corrupt                                  :517
load_state(id): read (NotFound -> UnknownChat, else Io); open 0x20 "chat-state"‖id (Corrupt); serde JSON (Corrupt);
                format_version != 1 -> UnsupportedFormat; body chat_id != id -> Corrupt                       :340-356,535
write_atomically(path, bytes): <id>.state.tmp (0o600, truncate) -> write_all -> fsync -> close -> rename over
                <id>.state -> fsync parent dir (unix); any failure: remove tmp, Io                            :375-395
put_state(s): seal (fresh nonce) + write_atomically, THEN cache[s.id] = s                                     :547
with_state_mut(id, f):                                                                                        :556-576
  1 load into cache if absent
  2 r = f(&mut cache[id])                    (mutates the cached copy in place)
  3 ok -> file = seal(serialize_exact(cache[id]))
  4 write_atomically(file)
  5 error in 2..4 -> evict cache[id]; return error           (disk unchanged, cache never ahead of disk)
  6 return r only after the rename
with_state(id, f): load into cache if absent; read only                                                        :581
delete_chat(id): validate; evict; zero-fill in place + unlink .state.tmp; missing state -> Ok;
                 zero-fill in place (no truncate) + fsync + unlink .state                                     :595-610
serialize_exact: count with a null writer, allocate once in a Zeroizing Vec (no reallocation residue)        R/state.rs:27
```

`ChatState` (`R/state.rs:57-101`): `format_version`=1, `role` Inviter|Accepter, `chat_id`, `account` (vodozemac
`AccountPickle`, plain serde), `session` (`SessionPickle` | null), `our_ed25519`, `peer_curve25519?`,
`peer_ed25519?`, `send_counter`, `recv_highest`, `recv_seen_bitmap`, `verified`, `last_invitation?`,
`last_acceptance?`, `history_key`, and omitted-when-absent `pictures_secret`, `pictures_commit`,
`pictures_mismatch`, `verified_by_pictures`. `account()` / `session()` rebuild live objects through a
residue-free serde copy (`R/state.rs:144-166`).

---

## 6. Pairing

### 6.1 Create invitation (A) — Dart then Rust

```
ChatCreationCubit.createChat(name)                                          FI/bloc/chat_creation_cubit/chat_creation_cubit.dart:15-79
  1 name trimmed, empty -> no-op; existing chat with exactly that name -> failed(existingName)
  2 chatId = uuid v4 (L/core/utils/id_generator.dart:3-5)
  3 CCS.createInvitation(chatId) -> Rust CryptoCore::create_invitation       R/api/pairing.rs:32-41
      validate_chat_id (Corrupt); store open (StoreLocked)
      existing state with a session -> Internal  (connected chat)
      pairing::create_invitation(chatId)                                     R/pairing.rs:81-106
        account = Account::new(); generate_one_time_keys(1) (exactly 1 else Internal); mark_keys_as_published
        r = 32 CSPRNG; c = SHA-256("FUZZZYINK_PICTURES_COMMIT_V2" ‖ 00 ‖ chat_id ‖ 00 ‖ A_ed25519 ‖ r)   R/safety.rs:71-80
        blob = 0x06 { chat_id, A_curve, A_ed, otk, c } + Ed25519(A) over every byte before sig (envelope incl.)
        state = {Inviter, session None, counters 0, bitmap 0, history_key = 32 CSPRNG,
                 last_invitation = blob, pictures_secret = r}
      put_state (on disk, then cached); return "Fuzz/..." text
      (an existing pending state is REPLACED: new account, new otk, new r, new history key = "regenerate")
     any failure -> failed(unknown); nothing written in Isar
  4 THEN Isar addChat({chatId, name, invited, didAcceptInvitation: false}); signal list updated
     addChat throws -> CCS.deleteChat(chatId) (the state just made), failed(unknown): no orphan stays
     (steps 3-4 run in PendingWorkRepository.createInvitation; a kill between them is cleaned at the next
     unlock, 8.5)
  5 success -> ChatInvitationPage (re-display via current_invitation, read only, R/api/pairing.rs:100-107)
```

"Regenerate" in the core exists but **no Dart code calls `createInvitation` for an existing chat**; the UI's
"invite again" is Remove + new chat id (`FI/ui/pages/answered_twice_page/answered_twice_page.dart:15-24`).
Type `0x01` invitations are created only by test code (`R/pairing.rs:110-124`, `#[cfg(test)]`).

### 6.2 Accept invitation (B)

```
pre-checks (no write, no signature check)                                  FI/bloc/invitation_acceptance_cubit/invitation_acceptance_cubit.dart:125-145
  text = link fragment or "Fuzz/..." (else damaged); file pick <= 64 KiB
  peekChatId(text): Rust peek_chat_id (sync, unauthenticated) + Dart uuid regex (else corrupt)    CCS:202-209
     newerVersion -> newerApp ; other failure -> damaged
  record exists -> didAcceptInvitation ? alreadyConnected : ownInvitation
  invitationCarriesPictures(text) (sync, unauthenticated): false -> "from an older app" notice; error -> treated good
acceptInvitation(invitation, name)                                          :19-119
  1 name taken -> existingName
  2 peekChatId again (fail -> invalidInvitation); record exists -> ownInvitation
  3 await CCS.deleteChat(chatId)  RESULT IGNORED  (removes an orphan core state from an earlier interrupted accept)
  4 CCS.acceptInvitation(chatId, text) -> Rust CryptoCore::accept_invitation                       R/api/pairing.rs:47-62
      validate_chat_id; store open; decode_pasted (UnsupportedFormat / NewerVersion);
      verify_invitation: decode (Corrupt) -> Ed25519 verify_strict over received bytes before sig
        under the blob's own A_ed (InvalidSignature) -> invitation.chat_id == chatId (WrongChat)  R/pairing.rs:128-139
      existing state for chatId -> Internal
      pairing::accept_invitation                                                                   R/pairing.rs:145-199
        account = Account::new()
        session = create_outbound_session(v1, A_curve, A_otk)   (non-contributory -> Corrupt)
        hs = InnerHeader{chat_id, sender=B_ed, recipient=A_ed, B->A, counter 0, Handshake, no secret, empty}
        prekey = session.encrypt(hs) must be PreKey (else Internal)
        blob = 0x02 {chat_id, B_curve, B_ed, u16 len, prekey} + Ed25519(B) over all before sig
        state = {Accepter, session Some, peer = A keys, send_counter 1, recv (0,0), history_key random,
                 last_acceptance = blob, pictures_commit = invitation.commit (None for 0x01)}
      put_state; return acceptance text
     failure map: newerVersion -> newerApp; unsupportedFormat/invalidSignature/corrupt -> invalidInvitation; else unknown
  5 THEN Isar addChat({chatId, name, CONNECTED, didAcceptInvitation: true})  — B is connected from here
  6 AcceptanceExportPage shows current_acceptance (read only)
```

### 6.3 Complete handshake (A)

```
entry: paste/file on the invite or person page (connects at once), Open route (OpenRouteReply), or link
  (FLH:258-312: never connects without the Connect tap)
HandshakeCubit.completeHandshake(acceptance, chatId) -> PendingWorkRepository.completeHandshake   (8.5)
  1 CCS.completeHandshakeKept -> Rust CryptoCore::complete_handshake_kept  R/api/pending.rs
      (complete_handshake as below, and in the same state write the reply is kept until acknowledged)
      validate; store open; decode_pasted; verify_acceptance (decode Corrupt, sig InvalidSignature,
      chat id WrongChat)                                                     R/pairing.rs:202-213
      with_state_mut(chatId, complete_handshake):                            R/pairing.rs:253-291
        role != Inviter or session exists -> InvitationAlreadyUsed
        prekey = PreKeyMessage::from_bytes (Corrupt)
        account = state.account() (copy)
        inbound = account.create_inbound_session(v1, B_curve, prekey)
           vodozemac order: identity key matches, config, otk held, 3DH contributory, decrypt, THEN remove otk
           MissingOneTimeKey | MismatchedIdentityKey -> InvitationAlreadyUsed ; other -> Corrupt
        header = InnerHeader::decode(plaintext) (Corrupt)
        require chat_id == state.chat_id, sender==B_ed & recipient==our_ed (ct_eq, combined),
                direction B->A, counter 0, content Handshake         else Corrupt
           (NOT checked: pictures_secret absent, body empty — OBS-R5)
        commit: account (otk gone), session, peer keys, send 0, recv_highest 0, bitmap 1
      -> written before return; any failure: file byte-identical, otk survives
     failure map: invitationAlreadyUsed, wrongChat, newerVersion -> newerApp,
                  unprotected (0x02 reply to a pending 0x08) -> downgradedReply ("not the protected kind your
                  invite asked for; someone may be in between"),
                  unsupportedFormat/invalidSignature/corrupt -> invalidAcceptance, else unknown
     invitationAlreadyUsed -> replay (8.5), then: the row is connected and the remembered reply is this one
        -> success (an interrupted earlier try is finished, not refused); else the failure as before
  2 THEN the Isar record must exist (missing -> failure, the core keeps the reply);
     prefs paired_acceptance_<id> = acceptance (whitespace removed)
  3 THEN Isar updateChat(status connected)
  4 THEN CCS.acknowledge(chatId, receipt)
  a kill or a failure after step 1 is finished at the next unlock from the kept reply (8.5)
```

`check_acceptance` (read only, `R/api/pairing.rs:90-97`, `R/pairing.rs:223-248`): decode + signature + chat id; state
must be Inviter with `last_invitation`; the prekey's one-time key equals the invitation's and its identity key equals
the acceptance's `b_curve25519` (ct_eq) — else `WrongChat`. Nothing decrypted or written.

### 6.4 Already-used and wrong cases (UI)

| Case | Core | UI |
|---|---|---|
| same acceptance again, chat connected | (not called) | prefs match → "already connected" |
| different acceptance that answers this invitation, or any such acceptance when none was remembered (a pairing made before 1.1.5, or one repaired from an older build's half-done handshake) | `check_acceptance` Ok | "Someone else may have answered" (AnsweredTwicePage). The core proves that the reply answers the invite, not that it comes from the person the chat is connected to, so the app cannot tell the genuine reply of such a pairing from a second person's: it warns for both (round 3; round 2 said "already connected" there, which also silenced a real second answer). Comparing the pictures or numbers settles it |
| different acceptance that does not | `check_acceptance` err | "damaged" / toast; `Unprotected` → downgradedReply problem |
| acceptance for an unknown chat | — | notFromYourPeople / toast |
| second completion while Isar still says invited (core done) | `InvitationAlreadyUsed` | finished from the reply the core kept: marked connected, success (8.5); normally already done by the unlock replay |
| acceptance built on a regenerated (replaced) invitation | `InvitationAlreadyUsed` (MissingOneTimeKey) | toast |
| acceptance re-signed by a third party over B's prekey | `InvitationAlreadyUsed` (MismatchedIdentityKey); otk survives | toast |
| own invitation pasted on A | — (Dart: record invited) | ownInvite |
| invitation already accepted here | — (record connected) | Open: alreadyConnected; accept page: ownInvitation (OBS-D10b) |
| invitation for a chat that has core state but no Isar record | Dart deletes the core state first, then accepts | accepted fresh |
| newer format | `NewerVersion` | newerApp |

### 6.5 Peek / routing without spending (`R/api/formats.rs:161-278`)

```
peek_pasted(text, chat_ids):
  compact = text without ASCII whitespace; no "Fuzz/" -> NotFuzzzy; bad base64 -> Damaged
  envelope: newer -> NewerVersion; older version or storage type -> Damaged
  Invitation/Acceptance -> decode ok ? kind + chat_id if uuid-shaped : Damaged      (no signature check)
  PasswordSealed -> decode ok ? PasswordText : Damaged
  Message -> decode ok ? Message + chat_of(...) : Damaged ; FileContainer as text -> Damaged
peek_file(path, chat_ids): not a regular file -> Io; starts "FUZZ": <6 B Damaged; newer -> NewerVersion;
  not 0x04 -> Damaged; peek_header (structure check) fail -> Damaged; Password -> PasswordFile;
  Chat -> ChatFile + chat_of; else if <= 1 485 482 bytes of UTF-8 (the longest message as pasted text, the
  same figure as OpenFlowCubit.maxPastedLength) -> peek_pasted(text) with is_text_file; else NotFuzzzy
chat_of(olm, chat_ids): for each uuid-shaped id (others skipped): with_state (loads into cache!) ->
  messages::is_for_chat: decrypt on a COPY of the session:                                R/messages.rs:140-171
     Ok -> inner header binds (chat id, both keys ct_eq, peer direction) ; plaintext wiped
     MissingMessageKey -> true ("already opened") ; anything else -> false
  first match wins; nothing written, no counter window
```

### 6.6 Dart chat deletion (`FI/bloc/chat_general_data_list_cubit/chat_general_data_list_cubit.dart:113-174`)

```
1 CCS.deleteChat -> Rust delete_chat (zero-fill + unlink state; history key gone)  failure -> stop, nothing else deleted
2 Isar delete chat record; prefs paired_acceptance delete; signal list updated
3 chatName from state.chatList (may already be '' after the signal's refetch, OBS-D7)
4 UserFileStore.deleteChatFiles(name, id, stored file paths): folders inside sealed_files/chats only; errors swallowed
5 Isar delete every message row of the chat
```

### 6.7 What the pairing does not do

No timeout, no expiry, no second one-time key, no fallback key, no identity binding to a person (that is §7).

---

## 7. Safety number and safety pictures

```
safety_number(state)                                                       R/safety.rs:174-208
  peer_ed25519 absent -> UnknownChat
  low, high = byte-wise sort(our_ed, peer_ed)
  d = SHA-512("FUZZZYINK_SAFETY_NUMBER_V1" ‖ 00 ‖ chat_id ‖ 00 ‖ low ‖ high)
  12 groups: u40 BE of d[5i..5i+5] mod 100000, 5 digits, single spaces; API adds version 1     R/api/safety.rs:63-69
pictures_commit(chat_id, A_ed, r) = SHA-256("FUZZZYINK_PICTURES_COMMIT_V2" ‖ 00 ‖ chat_id ‖ 00 ‖ A_ed ‖ r)
safety_pictures(state)                                                     R/safety.rs:140-168
  no peer -> UnknownChat
  Inviter: r present -> Ready(pictures) else OldInvite
  Accepter: pictures_mismatch -> CommitMismatch ; no commit -> OldInvite ;
            r stored -> Ready ; else WaitingForFirstMessage
  pictures = first 4 bytes of SHA-512("FUZZZYINK_SAFETY_PICTURES_V2" ‖ 00 ‖ chat_id ‖ 00 ‖ low ‖ high ‖ r)
mark_verified(v)            peer required (UnknownChat); verified = v; verified_by_pictures = false   :216-223
mark_verified_by_pictures   only when safety_pictures == Ready, else Internal; verified = by_pictures = true  :241-252
checked_by                  Nobody | Pictures | FullNumber                                             :255-261
reveal on receive (8.3 step 9a): Accepter with commit and a revealed r:
   opens(c) ? store r (if none yet) : pictures_mismatch = true (sticky); if verified_by_pictures -> verified = false
```

App (`FI/bloc/safety_number_cubit/safety_number_cubit.dart`, `FI/ui/pages/safety_pictures_page/safety_pictures_page.dart`):

```
load: safety_number; is_verified; safety_pictures (failure -> number only)
Ready    -> 4 pictures (index 0..255 into a 256-entry set; Georgian names when present, else English)
            "Same"      -> if already verified: return true WITHOUT a core call; else mark_verified_by_pictures
            "Different" -> in-memory flag only, mismatch sheet with Remove; a checked chat stays checked
OldInvite / pictures read failed -> full number page with a notice
Waiting  -> full number; "{name} already sent a message?" -> warning, full number main button
CommitMismatch -> danger screen, "Compare full number" + Remove; existing verified flag neither shown nor reset
Number page: "Same" -> setVerified(true, shown version) ; "Different" -> if verified: mark_verified(false) first
            (both checks), then the red sheet with Remove ; version line from pq_status
quantum re-check (needsQuantumCheck): verified, version 3, upgraded (not fromStart), not checked, AND state ==
            protected -> warning + Same/Different. Same but state != protected -> "compare after {name} opens one
            of your new messages", only "Mark as not checked" (the partner still shows version 1)
pq_status unreadable on version 3 -> strict from-start wording, warning "couldn't read how this chat is
            protected", no "checked before", no Same (Different / unmark only)        (security analysis round 1)
Unmark available whenever verified.  After every mark: list cubit refreshVerification()
```

"Checked" = `is_verified(chat)` true in the core state. Home list trust (`FI/ui/pages/home_page/home_page.dart:123-131`):
invited → waiting; id in `verifiedChatIds` (filled only from `is_verified == true`) → checked; otherwise not checked
(fail closed). A trust read started on an older list is dropped when a newer one started (security analysis round 1;
was fail-open, OBS-D6).

---

## 8. Text messages

### 8.1 Send (Lock → person) — `FI/bloc/lock_flow_cubit/lock_flow_cubit.dart:81-140`

```
1 text.trim().isEmpty -> writeSomethingFirst  (no length limit in Dart)
2 PendingWorkRepository.lockText -> CCS.encryptTextKept(chatId, text) -> Rust CryptoCore::encrypt_text_kept
    (R/api/pending.rs: encrypt_text as below and, in the same state write, the text sealed for its sent row and
     kept with the blob until acknowledged; a chat with 32 unsaved results -> Io, nothing spent -> one replay,
     one retry)
    validate; store open; with_state_mut(chatId, messages::encrypt_text):
    encrypt_payload(state, Text, utf8(text))                               R/messages.rs:79-123
      session = state.session() (copy) ; None -> Internal ; peer_ed None -> Internal
      header = {chat_id, sender=our_ed, recipient=peer_ed, our direction, counter=send_counter, Text,
                pictures_secret = (Inviter ? state.pictures_secret : None), body}
      pt = Zeroizing(header.encode()); header.body zeroised
      olm = session.encrypt(pt)  (PreKey until B has received from A; then Normal)  failure -> Internal
      send_counter = counter + 1 (overflow -> Internal)       [committed only after the message exists]
      state.session = session.pickle()
    -> state sealed + renamed BEFORE the "Fuzz/" + base64url(0x03 ‖ olm_type ‖ body) is returned
   failure (incl. not connected -> Internal) -> LockFailure.failed
3 THEN MessageDataRepository.addMessage(row{encryptedMessage = blob minus "Fuzz/", decrypted = text, isSent},
   seal = the core's seal) (8.4), THEN CCS.acknowledge(chatId, receipt)
   Isar throws -> nothing acknowledged; the blob is handed over all the same (its keys are spent), with
   "couldn't add it to the history now"; the next unlock writes the row (8.5)
4 emit locked(full blob, row id or none); share/copy (11)
```

### 8.2 Open (Open screen) — `FI/bloc/open_flow_cubit/open_flow_cubit.dart`

```
every rule that says what something is lives in FI/data/repositories/recognition_repository (peek + this phone's
  people; spends nothing); Open, Lock and the page for several files (9.6) all ask it, so there is one set of rules
openFiles(paths): one path that Fuzzzy Ink locked -> as open(OpenChosenFile) below; several, or one that is
  ordinary, a folder, gone or unreadable -> the list of 9.6, nothing opened
open(request): busy -> ignore; drop previous plain/arrived copies; emit reading            :52-68
one message or file that would put something older out of reach (9.6) -> the confirm screen, also when pasted or chosen
pasted text: full link -> its blob; CCS.peekPasted(text, connected chat ids) (6.5); route:   :136-265
  Message with chat -> pasted/chosen: _openMessage now ; arrived/link: confirm screen ("Open the message from X?")
  Message without chat -> this phone's history has it -> alreadyOpened with its person; else, when the core says
      it is a well-formed protected blob it has no key for (Peek.unplaced -> CryptoCorePeek.isUnplaced) ->
      unplaced: "it may be too old, already opened on this phone, or meant for someone else" (neutral: nothing
      is authenticated, no person is named); else damaged (link path: notFromYourPeople)
  ChatFile without chat -> compared with this phone's kept received containers (length, first and last 64 KiB);
      a match -> alreadyOpened with its person; else unplaced when the core says so; else damaged
      (security analysis round 1)
  Acceptance for a connected chat, different reply: check_acceptance ok -> second reply; Unprotected ->
      downgradedReply problem; else damaged
_openMessage(chat, blob)                                                                     :270-326
  1 Isar record must be connected (check-then-act, no per-chat lock)
  2 in its turn in the person's opening run (9.6): PendingWorkRepository.openText -> CCS.decryptTextKept(chatId, blob) -> Rust decrypt_text_kept   R/api/pending.rs
      (decrypt_text as below and, in the same state write, the text sealed for its history row — which the
       core forms: 00 ‖ blob text without "Fuzz/" and whitespace — and kept until acknowledged)
      validate; decode_pasted (UnsupportedFormat / NewerVersion; any wire kind passes here);
      store open; with_state_mut(chatId, messages::decrypt_text) (8.3)
     map: replay -> alreadyOpened; tooOld; newerVersion -> newerApp; storeLocked/io/internal -> failed;
          unsupportedFormat for a blob longer than 1 MiB of text would be as pasted -> tooLong (the core's
          length limit; 1.1.7 and older had none, so a partner who has not updated can send one);
          everything else (wrongChat, corrupt, unsupportedFormat, invalidSignature) -> damaged
  tooLong is also the answer, before the core is asked, to pasted text over 1 485 482 characters, and to a
  chosen or arrived text file the core calls NotFuzzzy that starts with "Fuzz/" and is larger than that. Its
  words name both causes (too much copied, or a genuinely long text: ask the sender to save the text as a file and lock that file, which is not the share button "Send as a file")
  3 addMessage(row{encryptedMessage = the core's row text, decrypted = text, sentAt = now, isSent = false},
               seal = the core's seal) (8.4), THEN CCS.acknowledge(chatId, receipt)
  4 emit openedText (non-selectable, SensitiveScreen), with the row id or none. Isar throws -> nothing
    acknowledged, the text is shown all the same, and the next unlock writes the row (8.5)
```

### 8.3 The receive check list (`R/messages.rs:64-73,178-265`) — one implementation for text and file keys

```
decrypt_payload(state, olm_type, olm_body, expected_content, parse_body):
 1 Message::decode(blob) : type 0x03 else UnsupportedFormat; olm_type/empty body -> Corrupt
 2 olm = PreKeyMessage | Message ::from_bytes   (Corrupt)
 3 session = state.session() (a COPY) ; None -> Internal
   pt = session.decrypt(olm): MissingMessageKey -> Replay ; TooBigMessageGap (>2000) -> TooOld ; other -> Corrupt
        (another chat's blob dies here: MAC under another session)
 4 header = InnerHeader::decode(pt)                     -> Corrupt
 5 header.chat_id != state.chat_id                      -> WrongChat
 6 sender != peer_ed  OR  recipient != our_ed (ct_eq, & combined)   -> WrongChat     (peer_ed None -> Internal)
 7 direction != peer direction                          -> Corrupt
 8 content_type != expected                             -> Corrupt
 9a reveal = match (role, state.pictures_commit, header.pictures_secret):
        (Accepter, Some c, Some r) -> Some(opens(c, chat_id, peer_ed, r) ? Some r : None)
        (Accepter, Some _, None) or (any, any, Some _) -> Corrupt   (missing or stray reveal)
        else -> None
 9 value = parse_body(body)  (text: UTF-8 else Corrupt; file key: FileKeyBody::decode else Corrupt)
10 (hi, bm) = counters::accept(recv_highest, recv_seen_bitmap, header.counter)               R/counters.rs:28-49
        counter > hi: shift = counter-hi; bm = shift>=64 ? 1 : (bm<<shift)|1; hi = counter
        else off = hi-counter; off>=64 -> TooOld; bit set -> Replay; set bit
11 commit into state: session = ratcheted copy; recv_highest, bitmap;
        reveal Some(Some r) and no r yet -> pictures_secret = r
        reveal Some(None) -> pictures_mismatch = true; if verified_by_pictures: verified = false, by_pictures = false
   caller (with_state_mut) seals and renames BEFORE returning value; any error: nothing written
initial windows: Inviter (0, 1) [B->A counter 0 = handshake]; Accepter (0, 0)
```

vodozemac 0.11.2 limits (unchanged from 0.10.0, checked in the registry source): 40 skipped keys per chain, gap 2000,
5 receiving chains (`receiver_chain.rs:31,50`, `session/mod.rs:55`).

### 8.4 History seals — `FI/data/repositories/message_data_repository/message_data_repository.dart`

```
addMessage(m):                                                                :23-48
  sealedPlaintext =
     file row  -> m.keptFileKey (received: base64 kept-key seal; sent: null)
     text row  -> the seal passed in: made by the core in the same write that spent the message's key
                  (8.1, 8.2), so no lock or failure after it can leave the row without one
                  no seal passed (no app flow does that any more) -> CCS.sealLocal(chatId, row, utf8(text)) with
                  row = [isSent ? 0x01 : 0x00] ‖ utf8(encryptedMessage); FAILURE -> MessageNotSealed is thrown
                  and NOTHING is written: a text row never exists without a seal
  Isar writeTxn(put); signal NewMessageAdded (plaintext in memory)
open: text row -> null / bad base64 / open_local error (Corrupt, UnknownChat, StoreLocked) -> isUnreadable;
      ok -> utf8.decode (no allowMalformed: invalid UTF-8 THROWS, OBS-D17)     :144-175
history list: pages of 30, every row's seal opened on load (plaintext held in cubit state)
```

Note the row binding uses the blob **without** the `Fuzz/` prefix; PROTOCOL §10.4 says "the row's `Fuzz/` blob text"
(§15 D-11).

### 8.5 Nothing spent is lost before it is saved — `FI/data/repositories/pending_work_repository/`

The core spends one-time keys; the app's own record is a second write. Between the two the result used to exist
only in memory. Now the core keeps it in the chat's sealed state, in the write that spends the key
(`PROTOCOL.md` §10.3a), and `PendingWorkRepository` is the only way the app spends:

```
spend (openText, lockText, completeHandshake, receiveFile):
  in turn on one queue with every replay:
    res = core call (…Kept); Io (the chat keeps 32 unsaved results, or 8 MiB of them) -> replay now, call once more
                             UnsupportedFormat for a text over 1 MiB or an over-long pasted blob: nothing spent
    success -> the receipt is CLAIMED (a replay skips claimed receipts)
save: write the app's record from the result            (history row with the core's seal / chat row connected /
                                                          file row, then the container's rename)
      file -> CCS.syncKeptFile(absolute final path)      (the core syncs the container and its folder entry; on
                                                          failure NOTHING is acknowledged and the next replay
                                                          tries again: round 3)
      ok   -> CCS.acknowledge(chatId, receipt)           (the core drops its copy; failure is only logged: the
                                                          next replay finds the record and acknowledges)
      fail -> nothing acknowledged
  release the claim; after a failed save, one replay at once
replay() — right after every unlock (GlobalBlocListeners, before the verified flags are read), after a failed
           save, and inside a spend that met Io; single flight:
  CCS.storedChats() -> every state file that opens {chatId, connected?, pending}
  for each chat with pending > 0 and a chat row: CCS.pendingItems(chatId), oldest first, unclaimed only:
    text   row exists (chat, direction, blob text) -> acknowledge
           else open the kept seal (text for the list), write the row with that seal, acknowledge
    file   row with this kept key exists -> if its container is still under the old name, finish the rename
             (or point the row back at it) -> syncKeptFile(final path) -> acknowledge (a failed sync: not
             acknowledged, tried again at the next replay); the container gone under both names -> acknowledge
           else container exists -> write the row under its inner name, rename, syncKeptFile, acknowledge
           else (deleted as damaged) -> acknowledge
    paired chat row -> remember the reply, mark connected, acknowledge
  then, per stored chat: row "invited" (this phone invited) while the core says connected -> mark connected
        (repairs handshakes interrupted on older builds too);
        no row at all and the core says "invited" -> CCS.deleteChat (an invite whose creation was killed) —
        never one made in this process run, never a connected state, and only if the row read did not throw
```

When each copy is deleted: with the acknowledgement, i.e. right after the app's database write returned
(normally milliseconds after the spend), or with the chat. A replay of a replay writes nothing twice. Rows
written by a replay carry the time of the replay, not of the original open or send. What is still not covered:
a failed file send spends its message (9.2), and a connected state whose chat row is missing (an accept killed
before its row) is left alone until the same invitation is accepted again (6.2 step 3).

---

## 9. Files

### 9.1 Container (`R/files.rs`)

```
encrypt_chunks(key, header, in, out, job, progress)                         :379-423
  header_bytes = header.encode(); n = max(1, ceil(len/chunk)); last_len = len-(n-1)*chunk   (len read once from metadata)
  stream = EncryptorBE32(XChaCha20Poly1305(key), header.nonce_prefix)      nonce = prefix19 ‖ u32 BE i ‖ last flag
  part = <out>.part (0o600, truncate); write header
  for i: check job (cancelled -> Cancelled; paused -> sleep 50 ms loop); read chunk;
         aad_i = header_bytes ‖ u32 BE i (i > u32 -> Corrupt); seal (last: encrypt_last); write; progress
  part.commit: fsync, close, rename over out  (silently replaces); any other exit: drop guard unlinks .part
decrypt_chunks(in, out, job, progress, key_for, first_chunk_failure)        :432-486
  read min(file_len, 65568) bytes; FileHeader::decode; keep exact header bytes
  key = key_for(header)            (password: derive_kek with header params; chat: ticket key)
  layout: body = file_len-header_len >= 16; n = ceil(body/(chunk+16)); last >= 16   else Corrupt   :507-523
  part = <out>.part; for i: read; decrypt (last: decrypt_last); tag failure: i==0 -> first_chunk_failure else Corrupt;
         write plaintext AFTER the tag; progress
  commit (fsync, rename) ; else drop guard unlinks .part
```

### 9.2 Chat mode send

```
Rust prepare_file_send(chatId, input)                                       R/api/files.rs:207-236
  validate; basename must be UTF-8 (Io); open input, must be a regular file (Io) — before anything is spent
  setup = {chunk 1 MiB, random 19-byte prefix}
  with_state_mut: wrap_file_key -> name = safe_file_name(basename); body = {random 32-byte key, name};
     encrypt_payload(state, FileKeyEnvelope, body)  (8.1: counter+1, ratchet, reveal for A)    R/files.rs:191-223
     -> persisted BEFORE the ticket is returned
  ticket {Send, key, header(chat mode, olm message), input}
run_file_job(ticket, output, job, sink): ticket.inner.take() (second run -> Internal); encrypt_chunks   :350-395
Dart FileProcessingCubit<FileEncryptionOption>                              FI/bloc/file_processing_cubit/file_processing_cubit.dart:121-151
  output = unique <chat folder>/<cleaned picked name>.fuzz (never an existing name or one with .part)
  CCS.encryptFileForChat: prepareFileSend (core lock) then runFileJob (no core lock)       CCS:373-386
  cancel/error after prepare: the ratchet step is spent (OBS-D2); complete -> row {file, path, isSent, keptKey null}
  written by GlobalBlocListeners -> ChatFileInjectorCubit
the core queues: one for sending, one for receiving, serial. Every entry has its own id (never matched by path);
  pauseFiles / resumeFiles / cancelFiles(ids) touch only the ids a run was given for what it added
  pauseFiles: a started send pauses where it is, a started receive steps aside (9.6); either makes room, the next entry
    nobody holds gets the turn; a waiting one does not start. resumeFiles: it goes on when it is its turn again (one
    file runs at a time)
  cancelFiles: waiting entries leave (their picked copies deleted, except a received file its screen still lists;
    nothing was spent); the running one is
    cancelled, also while it is still being prepared: then it ends before prepareFileSend / before the key
    message is spent (stoppedBeforeStart: nothing spent, written or kept)
  FileQueueCubit (9.6) is the only one that adds entries, one per run at a time, and follows each to its end, so how a
    file ended is said on the queue's screens. unfollowFiles and the app-wide message stay for an entry nobody follows
```

### 9.3 Chat mode receive

```
Dart:  _isInputStable (two sizes at least 500 ms apart must match, else stillArriving; the first is taken when
       the file is queued, so one that waited its turn is not held again unless it changed)       :37,215-220
       kept = unique <chat folder>/<cleaned outside name>; COPY input there first
PendingWorkRepository.receiveFile -> CCS.decryptFileForChat(chatId, kept, handoff folder, keptTag = stored path)
  1 Rust prepare_file_receive_kept(chatId, kept, tag)                       R/api/files.rs
      validate; peek_header: open, regular file (Io), read header (Corrupt / UnsupportedFormat / NewerVersion),
        structure check (Corrupt)  — BEFORE the message is spent
      with_state_mut: unwrap_file_key: password mode -> UnsupportedFormat; decrypt_payload(..., FileKeyEnvelope,
        FileKeyBody::decode) (8.3 in full); name = safe_file_name(name);
        kept key = 0x20 "kept-file-key"‖id under the history key; item {ReceivedFile, tag, kept key, name}
        -> state persisted ONCE: the message SPENT and its key KEPT in the same write (PROTOCOL §10.3a)
      a failure here spends nothing: the kept copy is deleted, the person can try again from their own file
  2 output = unique <handoff>/<sender's cleaned name>; run_file_job: decrypt_chunks with
      key_for = (header on disk == ticket header ? key : Corrupt), chunk-0 failure Corrupt
      (cannot start -> the answer still carries the kept key and the receipt)
from here the container is never thrown away unless the run proves it damaged:
  complete -> wipe the plain handoff copy; PendingWorkRepository.saveReceivedFile: row {file, stored path of
              <inner name>.fuzz (unique), isSent false, sealedPlaintext = base64(kept key)} FIRST, THEN rename
              the container to that name (a failed rename points the row back), THEN CCS.syncKeptFile(the
              absolute path the row points at): the core syncs the file and its folder entry, THEN acknowledge;
              a failed sync acknowledges nothing and the next unlock's replay finishes it (round 3: the
              durability rule now reaches the kept container's name, not only the row). The copy made at the
              start needs no flush of its own: the core syncs the container before it spends the key message.
              The queue reports the file only after that, with the row id
  run error "corrupt" (a chunk did not open) -> wipe, delete the container, acknowledge -> cannotOpenAskResend
  cancel, any other run error (io, store locked, …), a run that could not start -> the same row and rename,
              acknowledge -> keptInHistory: "It's kept safe. Open it from the person's history."
  row write fails -> nothing acknowledged, the container stays where the core knows it; kill at any point ->
              the next unlock finishes it (8.5)
reopen (ChatFileCubit.unfuzz -> CCS.openKeptFileForChat)                   FI/bloc/chat_file_cubit/chat_file_cubit.dart:45-103
  Rust reopen_kept_file: open kept seal (Corrupt / UnknownChat); peek_header; password mode -> UnsupportedFormat;
  Receive ticket; run -> handoff copy; viewer (images png/jpg/jpeg/gif/webp/bmp; text ≤ 1 MiB) or Save; wiped after
```

`safe_file_name` (`R/files.rs:305-370`): replace `< > : " / \ | ? *`, Unicode `Cc`, U+061C, U+200B–200F, U+202A–202E,
U+2066–2069, U+FEFF by `_`; > 120 bytes → cut at a char boundary keeping an extension ≤ 16 bytes; trim trailing dots
and spaces; Windows device names (`CON`, `COM0-9`, `LPT0-9`, `¹²³` forms, …) get `_` prefix; empty → `file`.

### 9.4 Password mode

```
Rust encrypt_file(password, in, out, job, sink): FileSetup::random (salt, prefix, 1 MiB, Argon2 64 MiB/4/1);
  key = derive_kek (no empty-password refusal); encrypt_chunks                R/api/files.rs:123-142, R/files.rs:100-110
Rust decrypt_file: header must be password mode (chat -> UnsupportedFormat); key = derive_kek(header params, capped);
  chunk-0 tag failure -> WrongPassword                                       R/files.rs:116-135
progress stream: one event per chunk; terminal {is_complete, is_cancelled, error_message = CoreError display text}
Dart maps the text back: only "wrong password", "corrupt", "unsupported format", "newer version", "io",
  "store locked"; anything else -> internal                                  CCS:1125-1135 (OBS-D20)
```

### 9.5 Limits

Chunk size written 1 MiB, accepted 64 KiB..16 MiB; header ≤ 65 568 bytes; file-key name ≤ 65 535 bytes on the wire,
cleaned to ≤ 120; **no file-size limit** in Rust or Dart (chunk index must fit u32); peeked text file ≤ 1 485 482 bytes (the longest message as pasted text);
pasted pairing file ≤ 64 KiB (Dart); vault file items unbounded and held in memory.

### 9.6 Many files at once (`FI/bloc/file_queue_cubit`, `FI/bloc/files_flow_cubit`, `FI/ui/pages/files_page`)

```
WHO OWNS A RUN: FileQueueCubit, one for the app (GlobalBlocProviders). Pages give it files and show it (FilesFlowCubit:
  the list; LockFlowCubit and OpenFlowCubit: one file to its own result screen); closing a page stops nothing
  run = all files being locked for one person | all being opened from one person | one batch with its password
  a run takes one file at a time; runs go side by side and take turns in the core queues (9.2); password jobs go one
    at a time over all runs
  Pause and Cancel work on one whole run, and a page's list shows a run whole: its person's runs and every run a file
    dropped on that page is in (FileQueueState.on); Home shows all. Cancel: running file stopped (a received one whose
    key is spent is kept, 9.3), waiting ones stay ready; a phone's plain copies of files to lock go at once instead
PAUSE, and the core's threads: a paused job sleeps on one of the core's threads (one per processor core), so
  a file being opened steps aside: its job is cancelled, its unfinished plain copy goes, no thread waits. A person's
    file is opened again from the kept container with its kept key (no key is spent), one with a password from the start
  a file being locked stands still, at most two at once in the whole app (one with fewer than 6 processor cores,
    FileQueueCubit.heldAtOnce). Beyond that a file for a person is finished first (a new start would spend another
    key) and one with a password starts over. Where nothing else waits that is not called "Paused"
new files (FileQueueCubit.add): recognised by the queue, one page's files in the order they were given; the page may close.
  Given while something the page shows went on: kept. A locked file joins its sender's opening run, an ordinary one the
    locking run of the person whose page this is, also when that run ended while they were read, but not when it was
    cancelled. The waiting ones are put in lock order again before each turn; the running one is not disturbed. Whatever
    needs a button or an answer stays on the list and is counted on the bar ("2 files to open") until it is used, removed
    or the app locks: files without a run to join, an ordinary file named ".fuzz", password files, invites and replies
  Given without a run: as before, they go with their page
THE QUESTION BEFORE A LOSS (OlderQuestion: whom it is about, and exactly which files the answer is for)
  before Open; before new files join; before a pasted message or one file joins from the Open screen. What the run is
    opening or will open counts as received (ordersGoingFrom), so it is never called missing
  before a waiting file is taken off an opening run: losesOlder for the rest of the run, with that file missing. While
    the question stands the run opens nothing that comes after it; "Keep it", or closing the page, leaves it in its place
    (it has words of its own, "Take it off the list?": what is lost is that file, or an older one that is off already)
  questions of one page come one after another; a yes acts on the files of its own question only
  THE LAST LOOK, right before a key is spent (FileQueueCubit._wouldLoseOlder, at every turn of an opening run): losesOlder
    for that one item against what has really been received by then. An answer may be minutes old: a link stood at
    "Open the message from {name}?", a run stopped at a file it could not open. If something would be lost the run stops
    before the key, and the screen that shows the file asks (a link or one file: the same confirm screen, now with the
    warning). Skipped only for items the person has said yes for. Everything people send is opened by this one loop, also
    a pasted message, a link and a file from another app, and one person's items never run side by side, so nothing can
    come between the look and the key
WHO A FILE IS LOCKED FOR (ListedFile.lockFor): the person whose page it was given on, or who was chosen for it. A stopped or
  failed one keeps that person, on Home too, with a "Lock for {name}" of its own. Home's Lock ("Who's it for?", or a
  password) takes only files that are for nobody yet
one name, one writer: UserFileNames.reserveOutputPath keeps a chosen name until the file is there or the job is over, for
  sending, receiving, the received file's inner name, password locks and Basics; an existing file is never replaced
shared: remembered for each locked file (FileWasLocked.isShared). Share takes what has not gone out yet
bar (FileQueueBar, person's page and Home): counts, progress and what waits for a button, never a name; only what is that
  person's, or nobody's and was given on that page (FileQueueState.of); Home counts all. A tap opens the list. The cross
  clears how files ended, never what waits for a button and never what had a password and was opened
HOW LONG THINGS STAY. Nothing here is written down: a launch starts empty, and the app lock ends every line
  result                                  until the person leaves the list that showed it with nothing going on there, clears it
                                          on the bar, removes the person
  plain copy of an opened password file   handoff/, as long as its result, also with no page open: it is kept nowhere else.
                                          Not cleared by the cross. Goes when its list is closed after everything ended. One that
                                          is finished just after the lock is wiped when it comes back
  text of an opened password message      in memory, exactly as long
  text of a message from a person         in memory while a page shows the queue; without one it is dropped, once its history row
                                          is written (the history has it, sealed)
  unfinished plain copy (handoff/ .part)  while its file is running; a pause, Cancel, a failure or the lock removes it
  plain proof of a received file          while it is being opened; wiped at the end, at a pause and at Cancel
  a phone's plain picker copy             until its file is locked, failed, stopped or removed, also with no page open; so as long
    of a file to lock                     as it waits in a run, also a paused one, or for its button when it was kept
  password                                in its run until the run ends, also while it is paused; never in a state
person removed: ChatGeneralDataListCubit.deleteChat first waits for FileQueueCubit.forgetChat (runs cancelled, the
  running file has let go of the chat's folder, files waiting for that person dropped), then deletes the chat. Files of
  theirs still being read are dropped as soon as they are read, with their plain copies, and start nothing
dropped on a person's page -> /files (private route, dropped at lock); a covered page takes no drop
recogniseIncoming(path) for each, nothing spent:
  content://, folder, missing, unreadable -> said, not used ; same file twice (links resolved) -> once, said
  peek -> as 8.2 ; NotFuzzzy -> ordinary, whatever its name ; peek failed -> name decides: ".fuzz" is never
  offered for locking, anything else is ordinary
the list: ordinary -> "Lock for {name}" (from Home: who is it for) ; locked files, messages, password items ->
  "Open" ; the rest with its reason. Nothing is locked or opened before the button.
  a locked file belongs to the chat the core named, never to the page it was dropped on; the row says who
Lock (also Lock's own screen, person or password): names in order (UserFileNames.compare), one after another, files
  that join later at the end; one failure does not stop the rest; something locked already is set apart: Open, or Lock anyway
Open: people side by side; one person's files and messages together, in the order they were locked:
  CryptoCoreLockOrder = (epoch, n) from the clear slot header (PQ_LAYER §5.3 bytes 7..15, §5.4 bytes 30..38,
  big-endian; messages and files share the count, n restarts at 0 in every epoch, epochs only grow).
  AN ORDERING HINT ONLY: read without a key, never used to say who something is from, whether it is valid, or to
  refuse it; the core has placed the item in the chat before (peek) and checks everything again
  items without quantum protection (0x03, 0x04 with a chat key) show the Olm message (PROTOCOL §6.5, §6.6), whose
  own header names a ratchet key and a chain index; an Olm pre-key message holds such a message inside. The same
  kind of hint: the order inside one ratchet key is known. Between two ratchet keys nothing says which is older
  (they go one after the other, by name), and all of them come before the protected ones, because a chat never goes
  back. Index 0 of the first run of whoever accepted the invite is the acceptance, never a missing item
  anything whose header says nothing comes first, by name
  file -> receive queue, one entry at a time (9.3 unchanged: spent once, kept container never thrown away);
  message -> PendingWorkRepository.openText (8.2)
  an item that fails for a passing reason (still arriving, unreadable, disk, store locked: key not spent) stays
    ready and holds back that person's later ones, keys unspent; other people's go on. Any other failure (already
    opened, damaged, too old, kept in history ...) holds nobody back
  Pause holds between items too; Cancel leaves everything whose turn had not come ready
  one password for the password items, asked while the others go on, and again for those it does not fit
invites and replies are never opened with the others: one button each, looked at again on the tap, pushed to the
  screens of 6.x ; a reply always as "arrived" -> "Connect with {name}?" ; second reply -> the warning page.
  Two different replies to one waiting invite in the same list that both pass checkAcceptance -> warning, and
  neither can be used until one is removed. While files are ready to lock or open they wait (they leave the page).
picked copies go when used, failed, removed from the list, dismissed, or when the page closes before the queue got
  them; ownership moves with the file (page -> queue)
what opening would put out of reach (RecognitionRepository.losesOlder), looked at before anything is spent:
  known = the headers of the last 128 received rows (kept containers, message blobs) + the listed items
  the core keeps 40 skipped keys of one run of messages and takes nothing more than 63 behind the newest
  (measured on the real core: 40 skipped open, 41 lose the oldest; 63 behind opens, 64 does not)
  -> if an item that is neither received nor listed would open now and would not afterwards: the list says so,
     and Open asks ("Open anyway" / "Not now"); the same question before a single file, a paste, a link (8.2)
  WHAT IS LOST WITHOUT A QUESTION, because the numbers cannot show it:
  - the core keeps only the last five receiving chains (PROTOCOL §8.1), and every answer lets the other side start
    a new one. Items left unopened while both keep writing are lost after about five turns, however few they are,
    also when they are still on the list after Cancel or held back. Measured on the real core: 40 files, 5 opened,
    then 5 turns of writing -> the other 35 are lost; 3 and 4 turns lose nothing
  - what is missing at the end of an older epoch or ratchet key, or a whole missing one: nothing says how long it
    was. Measured: 20 of 40 opened, one answer, then 50 new files opened first -> 6 of the old ones are lost
  - between two ratchet keys without quantum protection nothing says which is older, so distance over 63 across
    them is not seen
  They have to be locked again: the same .fuzz sent again stays "already opened" or "too old". Not to be mixed up with
  a copy that proved damaged while opening (cannotOpenAskResend, "Ask them to send it again."): there the core keeps
  the key for an intact copy of the same file, at most 4 per chat, for 7 days or 64 further items (PROTOCOL §10.3a)
  it can warn when nothing would be lost: the sender got answers inside an epoch (each gives the core fresh room),
     or the missing item was locked and never sent
the sender is told after more than 40 files for one person (LockedFilesView): the other end may be an older app, or
  open them one by one
the app locks meanwhile: waiting entries leave both queues, items without a turn are not started, messages that name
  files go and none is shown while locked; after the unlock the number of files not done is said once
  (UnfinishedFiles). The running file ends, also a paused one; its key was out of the store already. The queue
  empties at the lock itself (UnfinishedFiles.onAppLocked): names, results, plain copies and passwords go, password
  jobs are cancelled, and everything Lock or Open was pressed for that has no outcome is counted, each once: also what
  was held back or could not be opened yet, a message that comes back unopened, and files still waiting for their
  password, and files given while something went on, read already or not. A file kept in the history is done; one the
  person stopped is not counted, nor is one that only waited on a page
an item held back names the one it waits for; it is free again when that one is removed, done, or
  found to be unusable (gone, unreadable)
Lock on the list gives the files to the queue at once; only a password is asked on Lock's screen first, and Back
  there locks nothing and spends nothing
a phone's picked copies are moved into a folder each (UserFileStore.adoptPickedCopy, inside the folders wiped at lock
  and launch): the iPhone's picker replaces a file of the same name. Two of one name in a single pick are lost
  before the app sees them, and that is said
```

---

## 10. Password-sealed text, Basics, archive export

```
password_seal_text(pw, text) = "Fuzz/" + base64url(0x05{salt16, m,t,p, nonce24, AEAD(Argon2id(pw,salt), nonce,
                                aad = blob[0..31], text)})                   R/passwords.rs:22-76  (empty pw accepted)
password_open_text(pw, text): decode_text (no storage-kind check needed: type must be 0x05 else UnsupportedFormat);
  aad = received bytes 0..31; derive_kek (caps); tag -> WrongPassword; non-UTF-8 -> Corrupt     :62-83
```

- Lock with a password (`lock_flow_cubit.dart:142-156,220-275`): strength bar ("good" or better, §3.3); text →
  `passwordSealText`, shown and
  shared, **not stored**; file → `sealed_files/basics/<clean name>.fuzz` via `encryptFileWithPassword`.
- Open → `PasswordText` / `PasswordFile` (`open_flow_cubit.dart:423-543`): empty password refused in Dart; text opened
  and shown, no history row; file opened into handoff, wiped on start-over / new open / close.
- Basics (`L/fuzzy_basics/`): same calls; text results stay in cubit state; files encrypt to `sealed_files/basics/`,
  decrypt to handoff, one at a time, `customKey` String kept for the whole queue.

Archive export (`FI/data/repositories/chat_archive_repository/chat_archive_repository.dart:32-105`):

```
0 sheet: SensitiveScreen, GuardedTextField; Save only when isStrongEnough
1 output: phone -> handoff/<n>/fuzzzy_ink_archive_<YYYY-MM-DD>.fuzz ; desktop -> user-chosen path
2 !CCS.isOpen -> storeLocked (checked once)
3 rows = all messages ascending, every seal opened; none -> nothingToExport
4 write <support>/chat_archive_<chatId>.jsonl (flush): {chatId, chatName, direction, sentAt UTC, type,
     text | fileName (basename of stored path) | "unreadable": true}  — file contents never included
5 encryptFileWithPassword(password, jsonl, output)  (0x04 password mode)
6 finally: unlink jsonl (plain unlink); a kill leaves it until the launch sweep
7 phone: system save dialog, then wipe the handoff copy
```

---

## 11. Share, copy, clipboard, screen, links, files from other apps

### 11.1 Share and copy

`SealedShareContent` (`FI/ui/widgets/share_sheet/sealed_share_content.dart:35-104`): invitation / acceptance /
message (`Fuzz/` text + link) / password text (no link) / locked file (path only). Link =
`https://ink.fuzzzycore.com/<invite|accept|message>#<base64url payload>` (payload in the fragment; message links carry
no chat id); QR only when ≤ 1200 chars. Sheet: link → share; QR page; as file (`XFile.fromData`, Android stages in
`cache/share_plus`, swept at launch); copy → `CopyGuard.copyQuietly`. Several locked files go out in one share
(Android: one `ACTION_SEND_MULTIPLE`, copies in `handoff/` only, wiped when the app is back in front).

CopyGuard (`L/core/utils/copy_guard.dart`):

```
policy (:80-114): sealed kinds + benchmark report -> allowed, clear after 2 min; vault password -> allowed only if
   setting vault_password_copy, sensitive, clear after 30 s; plaintext -> always refused
copy (:221-237): cancel old timer; native SecureClipboard.write{text, sensitive, expiresInMs} (fallback Flutter
   Clipboard); _lastWritten = text; Dart timer; on-resume retry
clearNow / clearOnLock (:240-253,319): clear only if still ours (Android label check; without focus a sensitive
   copy is cleared blind, a sealed one waits for resume; iOS/macOS changeCount; fallback text compare)
native expiry: Android only for sensitive copies; iOS expirationDate for every copy, localOnly only for sensitive;
   macOS concealed/transient types for sensitive, cleared at quit
plaintext fields: context menu = paste, selectAll, delete, liveTextInput; copy shortcut blocked; Android
   PROCESS_TEXT actions return empty; keyboard asked for no suggestions/learning (GuardedTextField)
```

Clipboard is read only on a user tap (Open paste, invite/reply paste, iOS paste button).

### 11.2 Screen guard (`L/core/services/screen_guard/screen_guard.dart`)

`SensitiveScreen` counts visible instances; first → `setSecure(true)`, last → `false`; also wraps in
`NoPlaintextCopy` and draws an in-app cover when not resumed (phones). Native: Android `FLAG_SECURE`, and
`setRecentsScreenshotEnabled(false)` for every screen on API 33+; iOS secure text-field layer, brand cover while
inactive, blur while recorded; macOS `sharingType = .none`; Windows `WDA_EXCLUDEFROMCAPTURE`; Linux none.

### 11.3 Deep links (`L/core/services/fuzzy_link/`)

```
accepted only: https://ink.fuzzzycore.com/{invite|accept|message}#<frag>, canonical string exact (no port, user,
   query, trailing slash); frag 1..8192 of [A-Za-z0-9_-]                    fuzzy_link_parser.dart:31-67
invite/accept -> "Fuzz/"+frag ; message -> raw frag ; Android verified App Links (autoVerify), iOS applinks, no custom
   scheme, flutter_deeplinking_enabled=false; router sends any link path to "/"
FLH._handleUri: file:/content: URI -> IncomingFiles ; parse error -> snackbar
   locked or held -> keep ONE pending payload (replaces a pending file and vice versa); processed after unlock
   invite  : peekChatId; local record with that id -> "can't accept own invitation"; else push /chat/accept
   accept  : see 6.3/6.4 (confirm screen, never auto-connect)
   message : push /open OpenMessageLink -> peek -> "Open the message from X?" -> only the tap spends the key
IncomingFiles: file:// (regular file, no symlink follow) or content:// copied whole into incoming/<id>/<safe name>
   (no size limit); iOS Inbox copy deleted; opens as OpenArrivedFile (tap required); kept across a lock
```

---

## 12. Dart ↔ Rust boundary

Only `CCS` and `L/app/initializer.dart` import the bridge (LOCAL-4). Execution classes in `CCS`: `_serialized`
(Dart FIFO "Argon2 queue", `:1095-1099`), `_serializedWithCore` (queued, reads `_core` on its turn, `:1085-1093`),
`_withCore` (reads `_core` now, null → `storeLocked` without calling Rust, `:1070-1080`), `_guarded` (CoreError →
same-named failure; any other exception → `internal`, logged, `:1101-1110`). Rust itself serialises every Argon2 run
behind `ARGON_LOCK` (`R/store.rs:55,123`) whatever the Dart queue does.

| Rust API (R/api/…) | Sync? | Handles in / out | Dart wrapper (CCS) | Errors that reach UI |
|---|---|---|---|---|
| `create_master_key(store_dir, password)` core.rs:65 | async | → `MasterKeySetup{CryptoCore, 4 blobs, recovery_key}` | createMasterKey :73 (queue) | WrongPassword(empty), Io |
| `open_store(dir, pw_wrap, store_wrap, pw)` :91 | async | → `CryptoCore` | openStore :98 (queue) | WrongPassword, Corrupt, Io(lock) |
| `change_master_password(pw_wrap, old, new)` :108 | async | → `0x10` | changeMasterPassword :117 (queue) | WrongPassword |
| `check_recovery_key(text)` :126 | async | — | checkRecoveryKey :135 | Corrupt |
| `recover_master_password(dir, rec_wrap, store_wrap, key, new)` :136 | async | → `RecoveredStore{CryptoCore, pw_wrap}` | :142 (queue) | Corrupt (typo), WrongPassword |
| `new_recovery_key(&core, pw_wrap, pw)` :165 | async | → `NewRecoveryKey` | :166 (queue+core) | StoreLocked, WrongPassword |
| `CryptoCore::close` / `delete_chat` / `seal_setting` / `open_setting` / `store_dir` core.rs:203-229 | async | | close :187, deleteChat :340, sealSetting :699, openSetting :708 | Corrupt, Io |
| `create_invitation`, `accept_invitation`, `complete_handshake`, `check_acceptance`, `current_invitation`, `current_acceptance`, `chat_status` pairing.rs:32-127 | async | | :269-336 (`chat_status` unused) | see §6 |
| `encrypt_text`, `decrypt_text` messages.rs:13-30 | async | | encryptText, decryptText (tests and tools only) | Replay, TooOld, WrongChat, Corrupt, Internal |
| `encrypt_text_kept`, `decrypt_text_kept`, `complete_handshake_kept` pending.rs | async | → text / blob, history seal, receipt | encryptTextKept, decryptTextKept, completeHandshakeKept (the app's flows, through `PendingWorkRepository`) | as the plain calls, plus Io (too many unsaved results) |
| `pending_items`, `acknowledge`, `stored_chats` pending.rs | async | | pendingItems, acknowledge, storedChats | UnknownChat, StoreLocked |
| `prepare_file_receive_kept` files.rs | async | → `FileTicket` with `kept_key()`, `receipt()` | decryptFileForChat | as `prepare_file_receive`, plus Io |
| `create_quick_unlock` (store; vault key, with the safe's wrapped key), `open_store_with_quick_unlock`, `vault_unlock_with_quick_unlock` (wrap, secret, the safe's wrapped key read now) quick_unlock.rs | async | → `QuickUnlock{secret, wrap}` / `CryptoCore` / `VaultKey` | createQuickUnlock, openStoreWithQuickUnlock, vaultCreateQuickUnlock, vaultUnlockWithQuickUnlock (queue) | WrongPassword (copy unusable), StoreLocked, Io |
| `seal_local`, `open_local` local.rs:11-30 | async | | :673, :686 | UnknownChat, Corrupt, StoreLocked |
| `safety_number`, `safety_pictures`, `mark_verified`, `mark_verified_by_pictures`, `checked_by`, `is_verified` safety.rs:63-131 | async | | :718-752 (`checked_by` unused) | UnknownChat, Internal |
| `new_file_job`; `FileJob::pause/resume/cancel` files.rs:76-112 | pause/resume/cancel **sync** | `FileJob` | _startFileJob :521 | — |
| `encrypt_file`, `decrypt_file` files.rs:123-167 | async stream | `&FileJob` | :456, :476 (not queued) | via error text (OBS-D20) |
| `prepare_file_send`, `prepare_file_receive`, `keep_received_file`, `reopen_kept_file` files.rs:207-331 | async | → `FileTicket` | :373, :402, :434 | as §9 |
| `run_file_job(&mut ticket, out, &job, sink)` :350; `FileTicket::original_name` :339 | async stream | | | via error text |
| `blob_type_of` formats.rs:34 | **sync** | | unused | — |
| `peek_chat_id` :53 | **sync** | | :202 (+ uuid regex) | UnsupportedFormat, Corrupt, NewerVersion |
| `invitation_carries_pictures` :69 | **sync** | | :215 | — |
| `peek_pasted`, `peek_file` :161, :215 | async | | :225, :238 (non-uuid chat id dropped) | Io, StoreLocked |
| `password_seal_text/open_text/seal_bytes/open_bytes` passwords.rs:9-33 | async | | :496-516, :1048-1066 (not queued) | WrongPassword, Corrupt |
| `vault_init_with_master` vault.rs:74; `vault_unlock` :97; `vault_unlock_with_master` :106; `vault_rewrap` :120; `vault_use_own_password` :142; `vault_seal_for_recovery` :201; `vault_recover` :219; `vault_recover_to_master` :241; `vault_use_master_password` :260 | async | `VaultKey` out | :755-937 (queue; own/seal-for-recovery with core) | WrongPassword, Corrupt, StoreLocked |
| `vault_uses_own_password` :91 | **sync** | | :771 | UnsupportedFormat |
| `vault_reseal`, `vault_seal`, `vault_open`, `vault_seal_label`, `vault_open_label`, `vault_reseal_label` :180-331; `VaultKey::close` :340 | async | `&VaultKey` | :858-1028 | StoreLocked (closed key), Corrupt |
| `core_version`, `round_trip` health.rs | async | | unused | — |

What crosses (verified): Dart → Rust passwords and recovery keys as `String`, blobs, chat ids, row bindings
(direction byte ‖ blob text), item ids and versions, setting names, plaintext to encrypt, file paths, the verified
flag. Rust → Dart: blobs (ciphertext), the recovery key text once, requested plaintexts (decrypted text, opened seal,
vault item, label), safety strings and enums, progress events with error **text**, file names, the 14 errors.
Never: master, store, KEK, history, vault, file keys, Olm state, recovery-lock secret.

---

## 13. Concurrency model

- frb wraps each opaque handle in a read/write lock: `&mut self` methods (`encrypt_text`, `decrypt_text`, pairing,
  `mark_verified*`, `prepare_file_*`, `delete_chat`, `peek_*`, `close`) take it exclusively and **block** a thread
  until free (`lockable_decode_sync_ref_mut`, e.g. `R/frb_generated.rs:530-583`); `&self` methods share it.
- Ratchet state is therefore serialised per `CryptoCore` handle, not per chat; two handles (possible briefly during
  re-open, OBS-D8) each have their own cache.
- `run_file_job` holds only the ticket and the job, never the core.
- Dart's Argon2 queue covers store/vault key calls; password blobs and password-mode files bypass it, but Rust's
  `ARGON_LOCK` still allows one Argon2 buffer at a time.
- No per-chat lock in Dart: checks of the Isar record and the core call are separate awaits.
- `PendingWorkRepository` runs every spending core call and every replay in turn on one Dart queue, and a
  spend's receipt is claimed in the same turn; the save that follows runs outside the queue. So a replay never
  sees a result before its flow claimed it and never writes a record a flow is still writing (8.5).
- The two core queues (send, receive) run one file at a time each, app-wide; a paused file is parked and keeps its
  job. `FileQueueCubit` has at most one entry per run in them and follows, holds and stops it by id (9.2, 9.6).

---

## 14. Invariants (each with the code that enforces it)

| # | Invariant | Enforced by |
|---|---|---|
| I1 | Ratchet state (session, counters, reveal outcome) is on disk before any encrypt/decrypt/file-key result is returned | `with_state_mut` writes then returns (`R/store.rs:556-576`); used by `encrypt_text`, `decrypt_text`, `complete_handshake`, `prepare_file_*`, `mark_verified*` |
| I1a | The result of a spent key is on disk in the same write that spends it, and stays until the app acknowledged its own durable save (durable = synced to disk: the database must be opened with `relaxedDurability: false`, `PROTOCOL.md` §10.3a). No kept result is too large to save (a text is at most 1 MiB, refused before the spend otherwise), and one waiting result never stops the next. A received file whose copy proved damaged keeps its key, bounded, for the intact copy | `keep_pending` inside `with_state_mut` (`R/api/pending.rs`, `R/api/files.rs` `prepare_file_receive_kept`); `acknowledge` only after the database write (`PendingWorkRepository`); replay after every unlock (`global_bloc_listeners.dart`) |
| I1b | A text history row is never written without a seal | the seal comes with the message from the core; `MessageDataRepository.addMessage` throws `MessageNotSealed` rather than write a null seal |
| I2 | A rejected operation leaves the state file byte-identical and the cache consistent with disk | Olm decrypt on a copy (`R/messages.rs:197`); commit only at the end (`:245-263`); cache evicted on any error (`R/store.rs:572-574`) |
| I3 | A send counter is never reused | counter incremented and persisted before the blob exists outside Rust (`R/messages.rs:120-121`), `checked_add` (`:120`) |
| I4 | One-time key consumed at most once and only by a fully valid acceptance | `complete_handshake` writes account back only after header checks (`R/pairing.rs:253-291`); session-exists check first (`:254`) |
| I5 | Nothing from a pairing blob is used before its signature verifies | decode → `verify` → chat id compare (`R/pairing.rs:128-139,202-213`) |
| I6 | Every chat id used as a path is uuid-shaped and the path stays in the store dir | `validate_chat_id` + `starts_with(root)` (`R/store.rs:299-314,517-525`); API entries validate first |
| I7 | Inner header binds chat, both identities and direction; content type matches the call | `R/messages.rs:208-223`; handshake `R/pairing.rs:271-281` |
| I8 | A reveal is required exactly on A→B messages of a committed chat; a wrong one marks the chat sticky and withdraws a pictures-based check | `R/messages.rs:230-236,248-263` |
| I9 | The pictures can mark a chat checked only when Ready | `R/safety.rs:241-252` |
| I10 | No key bytes cross the bridge | opaque handles (`R/api/core.rs:16`, `R/api/vault.rs:15`, `R/api/files.rs:71,180`); no API returns a key. The recovery key and the quick-unlock secret cross as text: both are random secrets used as a password into Argon2id, never a key of the hierarchy |
| I11 | No Argon2 run on attacker parameters beyond 256 MiB / 16 passes, and one Argon2 buffer per process at a time | `R/store.rs:106-125` |
| I12 | Empty passwords never wrap a key | `refuse_empty` (`R/master.rs:98-104`) in master/vault wraps (not in `0x05` / password files) |
| I13 | Decrypted file plaintext reaches disk only per verified chunk and only under `<out>.part`, removed on any failure | `R/files.rs:474-485,588-633` |
| I14 | A file-key message is not spent for a truncated or header-only container | `peek_header` structure check before `with_state_mut` (`R/api/files.rs:255-258`, `R/files.rs:261-270`) |
| I15 | Keys of different roles never open as each other | distinct AAD strings (`R/master.rs:31-43`, `R/store.rs:46-48,698`, `R/vault.rs:31-35`) |
| I16 | History seals open only on their own row and chat | AAD `local-seal`‖id‖row (`R/store.rs:201-205`) |
| I17 | Only one process opens a store | OS file lock (`R/store.rs:422-453`) |
| I18 | The app never decrypts something that merely arrived | Open requires a tap for links and arrived files (`open_flow_cubit.dart:107-120`, `FLH:320-327`) |
| I19 | Plaintext is never copied to the clipboard | `CopyPolicy` (`copy_guard.dart:80-114`) |
| I20 | Plaintext files live only in `handoff/` and are wiped after use, at lock and at launch | `UFS:206-354`, `global_bloc_listeners.dart:124-142`, `DI:71-77` |
| I21 | The first-run marker (`master_key_password_v2`) is written last | `master_key_local_data_source.dart:100-107` |
| I22 | Locking zeroises the store key and every cached chat state | `CryptoCore::close` (`R/api/core.rs:203-205`) + `ZeroizeOnDrop` (`R/store.rs:488`, `R/state.rs:56`) |

---

## 15. Discrepancies and observations

### 15.1 Code vs PROTOCOL.md / THREAT_MODEL.md (documentation disagrees with the code)

| # | Document says | Code does |
|---|---|---|
| D-1 | PROTOCOL §15, §8.1, §10.3, Appendix C: vodozemac **0.10.0**, pickles "vodozemac 0.10.0's serde form"; zeroize 1.9.0, sha2 0.11.0, serde_json 1.0.151 | worktree pins vodozemac **=0.11.2** (uncommitted `Cargo.toml`), sha2 0.11.3, zeroize 1.9.2, serde_json 1.0.157, curve25519-dalek 5.1.0; the window constants are unchanged (checked) but the state-file pickle shape claim must be re-verified by the `state_file` vector |
| D-2 | PROTOCOL §13: "the **13** `CoreError` variants"; §0 and THREAT_MODEL §2.2 say 14 | 14 (`R/error.rs:11-57`) |
| D-3 | PROTOCOL §13 / THREAT_MODEL §2.2: the only sync functions are `blob_type_of`, `vault_uses_own_password` (PROTOCOL only), `peek_chat_id`, `FileJob` controls | also `invitation_carries_pictures` is `#[frb(sync)]` (`R/api/formats.rs:68`); THREAT_MODEL omits `vault_uses_own_password` too |
| D-4 | THREAT_MODEL §2.5: peer file name "≤ 255 bytes", "no `.`/`..`" | cleaned to ≤ 120 bytes with extension kept (`R/files.rs:277,333-344`); PROTOCOL §7.3 is right |
| D-5 | PROTOCOL §7.2 step 4: the plaintext decodes "including `inner_version == 1`" | inner version `0x02` is also accepted (reveal); PROTOCOL §7.1 says so — §7.2's row is stale |
| D-6 | PROTOCOL §6.5 / formats doc comment: commitment = `SHA-256("FUZZZYINK_PICTURES_COMMIT" ‖ 0x00 ‖ r)` (`R/formats.rs:226-227` comment) | real commitment hashes `…_V2` ‖ 00 ‖ chat id ‖ 00 ‖ A_ed ‖ r (`R/safety.rs:71-80`); the code comment is stale, PROTOCOL §5.2 is right |
| D-7 | PROTOCOL §4.1 order: chat-id shape check "before the store is touched" | `accept_invitation`/`complete_handshake` call `opened_mut()` before decoding, so a locked store answers `StoreLocked` before a malformed blob answers anything (`R/api/pairing.rs:52-55,73-76`); harmless ordering difference |
| D-8 | PROTOCOL §4.4 step 4: the handshake header must be the version-1 shape with empty body | `complete_handshake` does not check `pictures_secret == None` or `body.is_empty()` (`R/pairing.rs:271-281`) |
| D-9 | PROTOCOL §4.2: "Calling it again while the chat is still pending **regenerates**" (implied product path) | no Dart caller; re-invite = Remove + new chat id |
| D-10 | PROTOCOL §9.5: archive export "the export dialog refuses weak and fair passwords" | same bar as everywhere (score ≥ 55 "good"); consistent, but the gate is a Dart heuristic, not core-enforced. Since 2026-12-23 the bar applies only to passwords that lock something leaving the device, the archive among them (§3.3) |
| D-11 | PROTOCOL §10.4: row binding = direction ‖ "the UTF-8 of the row's `Fuzz/` blob text" | Dart passes the blob text **without** the `Fuzz/` prefix (`message_data_repository.dart:87-95`); consistent within the app, but a reimplementation from the spec would not open existing seals |
| D-13 | THREAT_MODEL §2.3 / §2.8: Android secure storage described with explicit options | no `AndroidOptions` are passed (`default_constants.dart`); plugin defaults of `flutter_secure_storage` 10.3.4 apply |
| D-14 | THREAT_MODEL §4.3: "wrong master passwords start growing waits **after five**" | the **5th** failure already sets a 30 s wait (`app_lock_throttle_data.dart:12-31`); biometric unlock and both recovery paths are not throttled |
| D-15 | THREAT_MODEL §7.3: "Every copy clears itself — sealed output after 2 minutes" | on Android a sealed copy has no native expiry: a killed or long-backgrounded app leaves it; on iOS sealed copies are not `localOnly` (Universal Clipboard) |
| D-16 | architecture_state.md (`.agents/`): paths `fuzzzy_seal`, store key wrapped under app-lock password in `crypto_store_key_v1`, "lock off", 161/240 tests | obsolete since the master password; PROTOCOL §10.1 is current |
| D-17 | PROTOCOL §7.3 / §9.6: files are named after the cleaned name | true for receive tickets; but `FileTicket::original_name` returns the sender's **raw** basename on a send ticket and the **container's** basename on a reopened ticket (`R/api/files.rs:214-218,317-321`); the app reads it on the receive path only (`CCS:402-427`); not checked for other uses |
| D-18 | PROTOCOL §11 / §13: passwords "moved into wiped buffers on the first line of every function" | true for every API; `0x05` and password-file APIs do **not** refuse an empty password (`R/passwords.rs:22-55`, `R/files.rs:100-110`) while §6.8 says "an empty password is refused" only for `0x10` — consistent but worth stating |
| D-19 | PROTOCOL §9.6 / THREAT_MODEL R18: seal failure stores the row with a null seal | confirmed and extended: the row is then permanently unreadable; and an Isar failure after a successful decrypt loses the message entirely (OBS-D1) |

### 15.2 Observations — Rust core

- **OBS-R1 Empty password accepted for `0x05` blobs and password-mode files.** `seal_bytes` and
  `encrypt_with_password` never call `refuse_empty` (`R/passwords.rs:22-55`, `R/files.rs:100-110`). The app's
  strength bar blocks it today; the core does not. **Fixed**: both refuse an empty password in the core
  (`R/passwords.rs:45`, `R/files.rs:115`); the app's strength bar still applies to both on top (§3.3).
- **OBS-R2 Counter jump by a peer.** The counter is peer-chosen inside the authenticated header; a malicious peer can
  send `counter = u64::MAX`, after which every later honest message is `TooOld` (`R/counters.rs:28-49`). Only a peer
  can do it (Olm authenticates), so it is a self-inflicted denial, but it is unbounded.
- **OBS-R3 `is_for_chat` relies on vodozemac's `MissingMessageKey` semantics** ("only after finding a receiving
  chain") (`R/messages.rs:168`). Must be re-verified for 0.11.2 together with the vector check.
- **OBS-R4 Peek loads every connected chat's state into the cache** (`with_state`, `R/api/formats.rs:270`) and
  decrypts the attacker blob on a copy of each session: cost grows with the number of chats; states stay cached
  until lock.
- **OBS-R5 Handshake header checks** omit `pictures_secret == None` and `body.is_empty()` (`R/pairing.rs:274-279`).
- **OBS-R6 Plaintext copies not wiped in Rust**: `InnerHeader::decode` copies the body into a plain `Vec`
  (`R/formats.rs:711`); `decrypt_text` returns a plain `String`; `open_local`, `vault_open`, `password_open_*` return
  plain `Vec`s; `encrypt_text`'s `text` argument is a plain `String`. These leave the process to Dart anyway.
- **OBS-R7 `FileKeyBody::decode`** reads the key through a stack array before wrapping it (`R/formats.rs:742`);
  `kdf_x963` / SHA-256 outputs pass through un-zeroised `GenericArray`s (`R/master.rs:224-234`).
- **OBS-R8 `encrypt_chunks` takes the input length once** from metadata; a file that changes during encryption
  fails with `Io` or silently truncates appended bytes (`R/files.rs:390-405`). Sender-only.
- **OBS-R9 Output rename replaces silently** and `.part` is predictable; the app avoids collisions by naming, the
  core does not (`R/files.rs:616-623`).
- **OBS-R10 Two handles in one process share the OS lock** (`R/store.rs:422-431`) but have separate caches. If both
  handle the same chat concurrently, each writes its own view: a counter or message key could be reused. The app
  opens a second handle on unlock / biometric enable while the old one may still serve a call (OBS-D8).
  *Fixed 2026-12-21:* handles of one directory and store key share one cache under a mutex (`store::StoreLock`).
- **OBS-R11 `new_recovery_key` does not check that `password_wrap` belongs to the open store's master key**
  (`R/api/core.rs:165-182`); the app always passes its own blob, so this is a consistency assumption.
- **OBS-R12 `decrypt_text` uses `decode_pasted`**, so an invitation pasted as a message passes the first decode and
  fails later as `UnsupportedFormat` inside `Message::decode` — fine, but the error class depends on that order.

### 15.3 Observations — app (Dart)

- **OBS-D1 An opened message can be lost.** `_openMessage` decrypts (ratchet persisted) and only then writes Isar;
  a kill or an Isar exception in between loses the single-use message (`open_flow_cubit.dart:280-325`); the
  comment at `:267-269` overstates the guarantee. **Fixed** (security analysis round 1): the core keeps the
  sealed text with the spend, the row is written from it and acknowledged, the next unlock replays (§8.5).
- **OBS-D2 A sent message or file spends a ratchet step even when the app fails afterwards** (history write throws,
  file job cancelled or failing) — the blob is discarded; the peer sees a gap (`lock_flow_cubit.dart:106-139`,
  `file_processing_cubit.dart:222-266`). **Fixed for texts** (the blob is always handed over, the sent row
  replayed, §8.1, §8.5); a failed or cancelled file *send* still spends its message.
- **OBS-D3 Pairing half-commit.** Core → prefs → Isar on A; a kill after the core leaves "invited" forever, every
  retry `InvitationAlreadyUsed`, only Remove helps; `HandshakeCubit` reports success when the record is missing
  (`handshake_cubit.dart:40-57`). **Fixed**: the core keeps the reply, the unlock replay or the same reply
  pasted again finishes the pairing, a missing record is a failure (§6.3, §8.5).
- **OBS-D4 Orphan core states.** `createChat` writes core state before Isar with a fresh uuid: an interrupted create
  leaves a state file nobody deletes. `acceptInvitation` cleans its orphan with an unconditional `deleteChat` whose
  result is ignored (`invitation_acceptance_cubit.dart:68-71`). **Fixed for invites**: a failed row write deletes
  the new state, the unlock replay deletes an invite state without a row (§6.1, §8.5).
- **OBS-D5 Lock during open/send → unreadable row.** If the store closes between `decryptText`/`encryptText` and
  `sealLocal`, the row is stored with a null seal, unreadable forever; the archive export checks `isOpen` once and
  then silently exports such rows as `"unreadable": true` (`message_data_repository.dart:101-119`,
  `chat_archive_repository.dart:38-60`). **Fixed**: the seal leaves the core with the message, and a text row
  is never written without one (§8.4). Rows an older build already stored without a seal stay unreadable.
- **OBS-D6 "Checked" is fail-open in the home list** (`home_page.dart:123-131`): a connected chat absent from
  `unverifiedChatIds` (initially empty; not recomputed on `updateChat`/`deleteChat`) shows as checked. **Fixed**
  (security analysis round 1): `verifiedChatIds`, fail closed, stale reads dropped (§7).
- **OBS-D7 Remove person can leave a chat folder** (name read after the list refetch) and a crash mid-delete leaves
  invisible rows and files (`chat_general_data_list_cubit.dart:135-174`).
- **OBS-D8 Re-opening the store while it is open.** Enabling biometrics verifies the password with a full
  `openStore`, which creates a new handle and closes the old one (`fuzzy_user_auth_preferences_cubit.dart:153`,
  `CCS:110-111`); calls already captured on the old handle get `storeLocked` or, if in flight, run with a separate
  cache (OBS-R10).
- **OBS-D9 Mismatch never unmarks.** `CommitMismatch` and "Different pictures" leave an existing check in place
  (except the core's own withdrawal of a pictures-based check); the full-number page can still mark a
  `CommitMismatch` chat checked; `markSamePictures` returns true without a core call when the cubit already says
  verified (`safety_number_cubit.dart:58-74`).
- **OBS-D10 Mislabelled outcomes:** (a) a pasted message for no known chat says "damaged", the link path says
  "not from your people"; (b) accepting an invitation already accepted here says `ownInvitation`; (c) the chat-file
  route does not check `setupStatus == connected` (`open_flow_cubit.dart:233-251`).
- **OBS-D11 False "someone else answered".** Second-reply detection uses the plaintext prefs copy; if missing (OBS-D3
  or erased prefs) the same reply re-pasted passes `check_acceptance` and raises the alarm.
- **OBS-D12 History page accepts other people's new rows** (`connected_chat_cubit.dart:40-49`, no chat id filter)
  and opens every row's seal into memory on load.
- **OBS-D13 Throttle fails open and has gaps:** read errors → no wait, write errors swallowed
  (`app_lock_throttle_repository.dart:28-61`); biometric path unchecked; recovery paths unthrottled (fine at 152
  bits); `useMasterPassword` counts a wrong master password only on the vault count; corrupt/internal unlock
  failures count as wrong passwords. **Read errors and the restart-after-clock-change gap fixed** (security analysis
  round 1, §3.4); the rest stands.
- **OBS-D14 Old recovery key deleted before the new one is saved** (`chat_auth_repository.dart:247-250`,
  `vault_auth_cubit.dart:403`): abandoning the screen or a kill leaves the device with no recovery key at all.
  **Fixed** (security analysis round 1, §3.6): nothing is written until saved or skipped; the save is crash-safe.
- **OBS-D15 Vault rekey commit flag.** `committed = true` is set before `commitRekey()`
  (`vault_repository.dart:129-130`); with no mutex around rekey, a concurrent `getMetadata()` →
  `finishInterruptedRekey()` could abandon or roll the staging mid-run. Needs a reviewer to confirm reachability.
- **OBS-D16 `VaultAuthCubit.unlock`/`createVault` have no in-flight guard** and do not close a previous `VaultKey`
  before replacing it: a double unlock leaves an open key handle until GC. **Fixed** (security analysis round 1, §4):
  a key arriving after a lock is closed, a replaced key is closed, checkVaultStatus drops a held key.
- **OBS-D17 `utf8.decode` without `allowMalformed`** on an opened seal throws and aborts the whole history load or
  export instead of marking one row (`message_data_repository.dart:174`).
- **OBS-D18 Biometric storage holds the plaintext master password** (and vault password); anyone passing the
  biometric gate with code in the app obtains the password itself, not a session key. **Fixed** (2026-12-22):
  it holds a random quick-unlock secret that opens one key wrap on this device (§2.1, §3.4, `PROTOCOL.md`
  §10.2a); older copies are deleted unread.
- **OBS-D19 Idle auto-lock ignores soft-keyboard typing** — the timer is reset by pointer and hardware keys only
  (`app_auto_lock.dart:68-77`): a user typing a long message without touching the screen can be locked mid-text;
  conversely a mounted app without touch locks as designed.
- **OBS-D20 File-job error text mapping loses codes.** `'replay'`, `'wrong chat'`, `'too old'`, `'unknown chat'`,
  `'invalid signature'` become `internal` (`CCS:1125-1135`); chat-file preparation errors are mapped directly, so this
  matters mostly for the run phase.
- **OBS-D21 Argon2 calls outside the Dart queue** (password blobs, password files, `checkRecoveryKey`) contradict the
  queue comment (`CCS:63-65`); Rust's `ARGON_LOCK` still bounds memory to one buffer, so this is latency, not memory.
- **OBS-D22 `lock()` while `unlocking`** closes the store without emitting; an in-flight `_verify` then emits
  `authenticated` with `_core == null` (`fuzzy_auth_cubit.dart:146-159,216-220`); currently unreachable from the UI.
- **OBS-D23 Erase everything:** no password (by design), `AppDataErased` signalled even on failure,
  `fuzzy_crypto_store.lock` and Android Keystore aliases remain; files unlinked, not overwritten.
- **OBS-D24 Leftover plaintext:** picked copies from the invite/reply file chooser are never discarded
  (`person_sheets.dart:274-307`); an ordinary file chosen in Open goes with its list (9.6); the archive
  working file is unlinked, not overwritten; images in the viewer stay in Flutter's ImageCache.
- **OBS-D25 Logs:** `FileProcessingCubit` logs whole `FileProcessingData` (person name, paths) at info level;
  `ChatGeneralDataListState.toString` includes names; whether `Logger()` prints in release was not verified.
- **OBS-D26 Metadata at rest** beyond PROTOCOL §10.5: chat folder names contain the person's name; kept file names
  are the sender's inner names; `paired_acceptance_<id>` is in plain prefs; `sentAt` of a received row is the open
  time; iOS files use the default data-protection class.
- **OBS-D27 Vault file items have no size cap** and are held whole in memory as a JSON int array; vault export is a
  stub that creates an unclosed file; `rewrap` (change own vault password) is dead code.
- **OBS-D28 Incoming `file://` URIs from any sender** are copied (regular files only, no symlink follow, no size
  limit); low risk because nothing is opened without a tap.
- **OBS-D29 Unused API surface:** `chat_status`, `checked_by`, `store_dir`, `blob_type_of`, `core_version`,
  `round_trip` are exported but unused by the app.

### 15.4 What a post-quantum layer must preserve (from the invariants above)

I1–I5 and I7–I8 are the ones a hybrid layer touches: the extra KEM state must be inside the same sealed `ChatState`,
committed in the same `with_state_mut` write, checked before the Olm commit, and bound into the same inner header /
signature domains; `0x01` and `0x06` chats and existing state files (all optional fields absent) must keep loading.

### 15.5 Security analysis round 2, app side (2026-12-22): what changed, in one place

The sections above carry the detail; this is the list.

- **Erase** (§3.9): keys first, as before. When Android's secure-storage plugin cannot start, its delete-all and
  the entry-by-entry delete both fail; the runner's `clearSecureStorage` (device channel) then clears the plugin's
  preference files and its two Keystore keys by name, and the erase goes on. A biometric copy that cannot be
  deleted no longer stops it (the wraps are gone). A failed erase names the way out (clear the app's storage, or
  reinstall). Nothing that holds a person's data is erased without an explicit yes, the first run included.
- **Safe quick unlock** (§4): the copy is bound to the safe's wrapped key. `vault.meta` is read fresh right before
  the copy is tried and its wrapped key goes to the core, which answers `wrongPassword` for a copy made for another
  one; the copy is then dropped and the safe stays locked. The own-password switch drops the copy inside its
  before-commit step; recovery and a change of wrapping drop it after, never throwing.
- **Trust on screen** (§7): a list fetch a newer trust read overtook no longer shows its older answer; every
  history row (any screen, the unlock replay included), Open ending in a problem, and landing on a person re-read
  the chips. (Round 2 also added a "withdrawn check" note kept in SharedPreferences; round 3 removed it, §15.6.)
  While the partner's phone still shows the old number, neither Same nor Different is offered,
  checked before or not.
- **Replies** (§6.4): (round 2 said "already connected" for a pairing with no remembered reply; taken back in
  round 3, §15.6.) An unprotected reply to a protected invite tapped as a link for
  a connected chat goes to Open, which has the words for it.
- **Text size** (§8): Lock refuses a text over 1 MiB of UTF-8 in its own words before anything is spent; Open
  refuses pasted text longer than any message can be without asking the core. A kept result the database can never
  store (over 8 MiB, only from an earlier build) gets a short placeholder row and is acknowledged, so a chat is
  never blocked by it.
- **Database** (§2.2): opened with `relaxedDurability: false`: a row is on disk before the app acknowledges the
  kept result it came from.

### 15.6 Security analysis round 3, app side (2026-12-22): what changed, in one place

- **Pictures mismatch on the person's page** (§7): round 2's "withdrawn check" note is gone with its bookkeeping
  (`followQuantumCheck`, `forgetQuantumCheck`, the `quantum_check_seen_` and `quantum_check_withdrawn_` marks,
  `unmarkedByPerson`). The core takes a check back in three places only. Answering a partner who set the
  protection up again happens only while this phone's answer for the first protected key period is still out, a
  state in which the app offers no "Same", so no check the app allowed can be withdrawn that way: that path was
  dead. The person's own unmark needs no telling; the old note could fire for it when the app was closed between
  the core write and the bookkeeping write. What is left is a wrong pictures reveal, for which the note gave a
  wrong, calming reason ("set up again on the other phone"). Now `_trustOf` asks the core for the pictures of every
  connected chat that is not checked; `commitMismatch` puts the chat in `picturesMismatchIds`, and the person's
  page shows the danger notice of the pictures screen ("Don't send {name} anything. Someone may be in between…"),
  which opens the check, in place of the one-time offer. Nothing is kept in preferences for it: it is read from
  the core each time.
- **Replies** (§6.4): any valid reply that is not the remembered one is warned about, also when nothing was
  remembered. That covers every pairing made on the inviting phone before 1.1.5 (replies are remembered since
  then) and pairings repaired from an interrupted handshake. The price is a false warning on the genuine reply of
  such a pairing when it is pasted or tapped again; a core check that compares the reply's keys with the connected
  partner's would remove it and is not built.
- **Too long** (§8.2): one neutral sentence for a paste, a text file and the core's own refusal.
- **Limits** (§6.5, §8): a text is at most 1 048 576 bytes of UTF-8; as pasted text or as a text file a message is
  at most 1 485 482 characters or bytes, one figure in the app and the core.
- **Kept files** (§8.5, §9.3): the container is synced under its final name before the acknowledgement.
- **Passwords** (§3.3: since 2026-12-23 strength is a suggestion for the master password and the safe's own
  password, where only an empty one is refused; a password that locks a text, a file or a history file must
  still reach "good"), **the wrong-password wait** (§3.4), **old fingerprint copies** (§1, §2.1): as described there.
- **Release**: release signing is managed outside this repository's code work; `RELEASE.md` and the signing
  steps of the workflow are as published.

