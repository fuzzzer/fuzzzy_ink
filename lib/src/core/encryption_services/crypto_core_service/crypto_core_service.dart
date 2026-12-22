import 'dart:io';
import 'dart:math';
import 'dart:typed_data';
import 'package:fuzzzy_ink/lib.dart';
import 'package:fuzzzy_ink/rust_bridge/api/core.dart' as rust_core;
import 'package:fuzzzy_ink/rust_bridge/api/files.dart' as rust_files;
import 'package:fuzzzy_ink/rust_bridge/api/formats.dart' as rust_formats;
import 'package:fuzzzy_ink/rust_bridge/api/pairing.dart' as rust_pairing;
import 'package:fuzzzy_ink/rust_bridge/api/passwords.dart' as rust_passwords;
import 'package:fuzzzy_ink/rust_bridge/api/pending.dart' as rust_pending;
import 'package:fuzzzy_ink/rust_bridge/api/pq.dart' as rust_pq;
import 'package:fuzzzy_ink/rust_bridge/api/quick_unlock.dart' as rust_quick;
import 'package:fuzzzy_ink/rust_bridge/api/safety.dart' as rust_safety;
import 'package:fuzzzy_ink/rust_bridge/api/vault.dart' as rust_vault;
import 'package:fuzzzy_ink/rust_bridge/error.dart';
import 'package:path/path.dart' as path;

export 'components/components.dart';

/// The vault master key as Dart ever holds it: an opaque handle whose bytes
/// stay in the core. `close()` zeroises it (later seal/open calls answer
/// `storeLocked`), `dispose()` frees the handle.
typedef VaultKey = rust_vault.VaultKey;

/// A chat's safety number with the version of the computation that produced
/// it (`version`, `digits`). The app shows both, so two builds that compute it
/// differently show different versions instead of silently different digits.
typedef SafetyNumber = rust_safety.SafetyNumber;

/// A chat's safety pictures (safety check version 2): `status` says whether
/// they are ready, and only then `indices` holds 4 numbers, each 0..255,
/// naming pictures in the set of 256 that both people say aloud on a call.
/// Widget-agnostic: the drawings and their names live elsewhere. The
/// generated `==` compares `indices` by identity; compare the lists.
typedef SafetyPictures = rust_safety.SafetyPictures;

/// Why a chat has no pictures yet, or that it has them: `ready`,
/// `waitingForFirstMessage` (this phone accepted the invite and has not
/// opened the inviter's first message), `oldInvite` (paired with an older
/// invite: only the 60-digit number can be checked) or `commitMismatch`
/// (someone may be in the middle: never show pictures, warn).
typedef SafetyPicturesStatus = rust_safety.SafetyPicturesStatus;

/// Where a chat stands with the post-quantum layer (`PQ_LAYER.md` §16):
/// `state` ([PqChatState]), `fromStart` (created protected), `epoch`, and
/// `checked` (the safety check was made on version 3 digits or version 4
/// pictures). No key material.
typedef PqStatus = rust_pq.PqStatus;

/// `partnerNotReady` ("not quantum-protected yet"), `upgrading` (the offer
/// is going out), `sendingProtected` (this phone's messages are protected,
/// the partner's not yet) or `protected` (unprotected messages are refused).
/// The app says "quantum-protected" only for `protected`.
typedef PqChatState = rust_pq.PqChatState;

/// The only importer of `package:fuzzzy_ink/rust_bridge/...` besides
/// `initializer.dart`. Owns the single `CryptoCore` handle of the process and
/// maps every `CoreError` onto a [CryptoCoreResponse].
class CryptoCoreService {
  CryptoCoreService({
    required String storeDirectoryPath,
  }) : _storeDirectoryPath = storeDirectoryPath;

  /// uuid-v4 shape, as `store::validate_chat_id` demands — a blob's chat id
  /// is a path component on the Rust side and must never be trusted before
  /// this check.
  static final _chatIdShape =
      RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$');

  /// The benchmark's file is written and checked in 1 MiB blocks — one
  /// container chunk each — under a password that protects nothing.
  static const _benchmarkBlockSize = 1024 * 1024;
  static const _benchmarkPassword = 'fuzzy-bench';

  final String _storeDirectoryPath;

  rust_core.CryptoCore? _core;

  /// Argon2id needs 64 MiB per run; the store-key calls queue behind each other
  /// so only one derivation is in flight at a time.
  Future<void> _argon2Queue = Future<void>.value();

  bool get isOpen => _core != null;

  /// First run: draws the master key, the store key and a recovery key in
  /// the core and opens the store. The answer carries the four blobs the app
  /// keeps and the recovery key to show once. An empty
  /// password is `wrongPassword`. Two Argon2id runs, queued.
  Future<CryptoCoreResponse<CryptoCoreMasterKeySetup>> createMasterKey(
    String password,
  ) {
    return _serialized(() async {
      final setup = await rust_core.createMasterKey(
        storeDir: _storeDirectoryPath,
        password: password,
      );
      await _closeNow();
      _core = setup.core;
      return CryptoCoreMasterKeySetup(
        passwordWrap: setup.passwordWrap,
        recoveryWrap: setup.recoveryWrap,
        storeWrap: setup.storeWrap,
        recoveryLock: setup.recoveryLock,
        recoveryKey: setup.recoveryKey,
      );
    });
  }

  /// Opens the store with the master [password]: the master key from
  /// [passwordWrap], the store key from [storeWrap]. A handle that is
  /// already open stays in place until the new one exists, then is closed —
  /// a wrong password never closes an open store, and callers only ever see
  /// one handle.
  Future<CryptoCoreResponse<void>> openStore({
    required Uint8List passwordWrap,
    required Uint8List storeWrap,
    required String password,
  }) {
    return _serialized(() async {
      final core = await rust_core.openStore(
        storeDir: _storeDirectoryPath,
        passwordWrap: passwordWrap,
        storeWrap: storeWrap,
        password: password,
      );
      await _closeNow();
      _core = core;
    });
  }

  /// Opens the store from a quick-unlock copy: the [wrap] the app keeps and
  /// the [secret] the device released after its fingerprint or face check.
  /// One Argon2id run, queued; the handle is swapped as in [openStore]. A
  /// copy that does not open is `wrongPassword` (also `corrupt` /
  /// `unsupportedFormat` for a broken wrap): the copy is unusable, never a
  /// wrong password of the person's.
  Future<CryptoCoreResponse<void>> openStoreWithQuickUnlock({
    required Uint8List wrap,
    required String secret,
  }) {
    return _serialized(() async {
      final core = await rust_quick.openStoreWithQuickUnlock(
        storeDir: _storeDirectoryPath,
        wrap: wrap,
        secret: secret,
      );
      await _closeNow();
      _core = core;
    });
  }

  /// Makes a quick-unlock copy of the open store's key under a new random
  /// secret (one Argon2id run, queued). A closed store is `storeLocked`.
  Future<CryptoCoreResponse<CryptoCoreQuickUnlock>> createQuickUnlock() {
    return _serializedWithCore((core) async {
      final copy = await core.createQuickUnlock();
      return CryptoCoreQuickUnlock(secret: copy.secret, wrap: copy.wrap);
    });
  }

  /// Re-wraps the master key under [newPassword]; the answer replaces
  /// [passwordWrap] and nothing else changes.
  Future<CryptoCoreResponse<Uint8List>> changeMasterPassword({
    required Uint8List passwordWrap,
    required String oldPassword,
    required String newPassword,
  }) {
    return _serialized(
      () => rust_core.changeMasterPassword(
        passwordWrap: passwordWrap,
        oldPassword: oldPassword,
        newPassword: newPassword,
      ),
    );
  }

  /// Whether a typed [recoveryKey] has a recovery key's form (32 base32
  /// characters with a matching check byte; case, spaces and dashes
  /// ignored): `corrupt` for a typo. No key work: whether it opens this
  /// device shows only when it is used.
  Future<CryptoCoreResponse<void>> checkRecoveryKey(String recoveryKey) =>
      _guarded(() => rust_core.checkRecoveryKey(recoveryKey: recoveryKey));

  /// The forgotten-password path: [recoveryKey] opens [recoveryWrap], the
  /// master key is wrapped under [newPassword] (the answer, which replaces
  /// the password wrap) and the store opens. A typo in the key is `corrupt`,
  /// another device's key `wrongPassword`.
  Future<CryptoCoreResponse<Uint8List>> recoverMasterPassword({
    required Uint8List recoveryWrap,
    required Uint8List storeWrap,
    required String recoveryKey,
    required String newPassword,
  }) {
    return _serialized(() async {
      final recovered = await rust_core.recoverMasterPassword(
        storeDir: _storeDirectoryPath,
        recoveryWrap: recoveryWrap,
        storeWrap: storeWrap,
        recoveryKey: recoveryKey,
        newPassword: newPassword,
      );
      await _closeNow();
      _core = recovered.core;
      return recovered.passwordWrap;
    });
  }

  /// A new recovery key, the master key's wrap under it and its lock
  /// (sealed under the open store's key), once [password] opens
  /// [passwordWrap]; storing the new wrap ends the old key. A closed store
  /// is `storeLocked`.
  Future<CryptoCoreResponse<CryptoCoreRecoveryKey>> newRecoveryKey({
    required Uint8List passwordWrap,
    required String password,
  }) {
    return _serializedWithCore((core) async {
      final created = await rust_core.newRecoveryKey(
        core: core,
        passwordWrap: passwordWrap,
        password: password,
      );
      return CryptoCoreRecoveryKey(
        recoveryKey: created.recoveryKey,
        recoveryWrap: created.recoveryWrap,
        recoveryLock: created.recoveryLock,
      );
    });
  }

  /// Zeroises the store key and every cached state; later calls on the core
  /// fail with [CryptoCoreFailureType.storeLocked]. Queued behind any
  /// in-flight store-key call so a lock never races an open.
  Future<CryptoCoreResponse<void>> close() {
    return _serialized(_closeNow);
  }

  Future<void> _closeNow() async {
    final core = _core;
    if (core == null) return;
    _core = null;
    await core.close();
    core.dispose();
  }

  /// The chat id a pasted invitation or acceptance names — a routing hint
  /// only: nothing is authenticated until [acceptInvitation] /
  /// [completeHandshake] verify the signature against it.
  CryptoCoreResponse<String> peekChatId(String text) {
    final chatIdRes = _guardedSync(() => rust_formats.peekChatId(text: text));
    if (chatIdRes is CryptoCoreSuccess<String> &&
        !_chatIdShape.hasMatch(chatIdRes.data)) {
      return const CryptoCoreFailure(CryptoCoreFailureType.corrupt);
    }
    return chatIdRes;
  }

  /// Whether a pasted invitation carries the safety pictures' commitment.
  /// `false` means an older Fuzzzy Ink made it (or someone changed it on the
  /// way): that chat gets no pictures, only the full number can check it.
  /// Not authenticated; for the accept screen's note only.
  CryptoCoreResponse<bool> invitationCarriesPictures(String text) {
    return _guardedSync(
      () => rust_formats.invitationCarriesPictures(text: text),
    );
  }

  /// Whether a pasted invitation is the post-quantum kind (`0x08`). `false`
  /// means an older Fuzzzy Ink made it: the chat starts classical and
  /// upgrades itself once both apps have the layer. Not authenticated; for
  /// the accept screen's note only.
  CryptoCoreResponse<bool> invitationIsProtected(String text) {
    return _guardedSync(
      () => rust_formats.invitationIsProtected(text: text),
    );
  }

  /// Whether a message blob ([text], with or without `Fuzz/`) was locked
  /// with the post-quantum layer (`0x07`), or without it (`0x03`). Reads the
  /// type byte only.
  CryptoCoreResponse<bool> blobIsProtected(String text) {
    final blob =
        text.startsWith(fuzzIdentificator) ? text : '$fuzzIdentificator$text';
    return _guardedSync(() => rust_formats.blobIsProtected(text: blob));
  }

  /// Whether the chat file at [inputPath] was locked with the post-quantum
  /// layer (`0x0A`) or without it (`0x04`). Reads the first bytes only.
  Future<CryptoCoreResponse<bool>> fileIsProtected(String inputPath) {
    return _guarded(() => rust_formats.fileIsProtected(input: inputPath));
  }

  /// Forces the kept container at [path] (absolute) and its folder's entry
  /// for it to disk (`PROTOCOL.md` §10.3a). Asked after the container has
  /// its final name and before its receipt is acknowledged, so the name the
  /// history row points at survives a power loss. `io` when the file is
  /// not there or cannot be synced; nothing else is touched.
  Future<CryptoCoreResponse<void>> syncKeptFile(String path) {
    return _guarded(() => rust_files.syncKeptFile(path: path));
  }

  /// The chat's post-quantum status; a chat the store does not know is
  /// `unknownChat`.
  Future<CryptoCoreResponse<PqStatus>> pqStatus(String chatId) {
    return _withCore((core) => core.pqStatus(chatId: chatId));
  }

  /// Recognises a pasted [text] for Open without spending anything — no
  /// message key, no one-time key, no state write (`PROTOCOL.md` §7.4). A
  /// message is matched read-only against [chatIds] (the connected people);
  /// an invitation or acceptance answers its clear chat id, shape-checked.
  Future<CryptoCoreResponse<CryptoCorePeek>> peekPasted({
    required String text,
    required List<String> chatIds,
  }) {
    return _withCore(
      (core) async =>
          _peekOf(await core.peekPasted(text: text, chatIds: chatIds)),
    );
  }

  /// [peekPasted] for a chosen file at [inputPath]: a chat file is matched
  /// to its chat, a password file or a `.fuzz` file of locked text is told
  /// apart. A missing or unreadable file is `io`.
  Future<CryptoCoreResponse<CryptoCorePeek>> peekFile({
    required String inputPath,
    required List<String> chatIds,
  }) {
    return _withCore(
      (core) async =>
          _peekOf(await core.peekFile(input: inputPath, chatIds: chatIds)),
    );
  }

  static CryptoCorePeek _peekOf(rust_formats.Peek peek) {
    final chatId = peek.chatId;
    return CryptoCorePeek(
      kind: switch (peek.kind) {
        rust_formats.PeekKind.invitation => CryptoCorePeekKind.invitation,
        rust_formats.PeekKind.acceptance => CryptoCorePeekKind.acceptance,
        rust_formats.PeekKind.message => CryptoCorePeekKind.message,
        rust_formats.PeekKind.chatFile => CryptoCorePeekKind.chatFile,
        rust_formats.PeekKind.passwordText => CryptoCorePeekKind.passwordText,
        rust_formats.PeekKind.passwordFile => CryptoCorePeekKind.passwordFile,
        rust_formats.PeekKind.newerVersion => CryptoCorePeekKind.newerVersion,
        rust_formats.PeekKind.notFuzzzy => CryptoCorePeekKind.notFuzzzy,
        rust_formats.PeekKind.damaged => CryptoCorePeekKind.damaged,
      },
      chatId: chatId != null && _chatIdShape.hasMatch(chatId) ? chatId : null,
      isTextFile: peek.isTextFile,
      // `replay` or `tooOld` read from the clear header when no chat could
      // place the blob: unauthenticated, so only "not damaged" is taken.
      isUnplaced: peek.unplaced != null,
    );
  }

  /// A (inviter): the chat's Olm account and its signed invitation. A
  /// pending chat regenerates; a connected one is `internal`.
  Future<CryptoCoreResponse<CryptoCoreInvitation>> createInvitation(
    String chatId,
  ) {
    return _withCore((core) async {
      final content = await core.createInvitation(chatId: chatId);
      return CryptoCoreInvitation(chatId: chatId, content: content);
    });
  }

  Future<CryptoCoreResponse<CryptoCoreInvitation>> currentInvitation(
    String chatId,
  ) {
    return _withCore((core) async {
      final content = await core.currentInvitation(chatId: chatId);
      return CryptoCoreInvitation(chatId: chatId, content: content);
    });
  }

  /// B (accepter): verifies [invitation], establishes the session and
  /// returns the signed acceptance. [chatId] must be the id the invitation
  /// names (`wrongChat` otherwise); a chat that already has state is
  /// `internal`.
  Future<CryptoCoreResponse<CryptoCoreAcceptance>> acceptInvitation({
    required String chatId,
    required String invitation,
  }) {
    return _withCore((core) async {
      final content = await core.acceptInvitation(
        chatId: chatId,
        invitation: invitation,
      );
      return CryptoCoreAcceptance(chatId: chatId, content: content);
    });
  }

  Future<CryptoCoreResponse<CryptoCoreAcceptance>> currentAcceptance(
    String chatId,
  ) {
    return _withCore((core) async {
      final content = await core.currentAcceptance(chatId: chatId);
      return CryptoCoreAcceptance(chatId: chatId, content: content);
    });
  }

  /// A (inviter): verifies [acceptance] and completes the handshake. The
  /// one-time key is consumed exactly once, so a second acceptance of the
  /// same invitation is `invitationAlreadyUsed`.
  Future<CryptoCoreResponse<void>> completeHandshake({
    required String chatId,
    required String acceptance,
  }) {
    return _withCore(
      (core) => core.completeHandshake(chatId: chatId, acceptance: acceptance),
    );
  }

  /// [completeHandshake] that also keeps the reply in the chat's state, in
  /// the same core write, until [acknowledge]: an app killed before it
  /// marked the chat connected finishes that at the next unlock
  /// (`PROTOCOL.md` §10.3a). The answer is the receipt.
  Future<CryptoCoreResponse<String>> completeHandshakeKept({
    required String chatId,
    required String acceptance,
  }) {
    return _withCore(
      (core) =>
          core.completeHandshakeKept(chatId: chatId, acceptance: acceptance),
    );
  }

  /// Read-only: success when [acceptance] really answers the invitation the
  /// chat [chatId] made (signed for this chat, built on its one-time key).
  /// Asked before the "someone else answered" warning; any failure means
  /// "not a valid reply". Nothing is consumed or written.
  Future<CryptoCoreResponse<void>> checkAcceptance({
    required String chatId,
    required String acceptance,
  }) {
    return _withCore(
      (core) => core.checkAcceptance(chatId: chatId, acceptance: acceptance),
    );
  }

  /// Zeroises and unlinks the chat's state; a chat the store never had is
  /// not an error.
  Future<CryptoCoreResponse<void>> deleteChat(String chatId) {
    return _withCore((core) => core.deleteChat(chatId: chatId));
  }

  /// Fuzzes [text] on the chat's live Olm session; the ratcheted session is
  /// on disk before the `Fuzz/` blob comes back. A chat that is not
  /// connected is `internal`.
  Future<CryptoCoreResponse<String>> encryptText({
    required String chatId,
    required String text,
  }) {
    return _withCore((core) => core.encryptText(chatId: chatId, text: text));
  }

  /// Unfuzzes a pasted `Fuzz/` message [blob] against the chat's session. A
  /// blob decrypts once: a second paste is `replay`, one for another chat
  /// `wrongChat`, one behind the window `tooOld`, garbage `corrupt` /
  /// `unsupportedFormat`. Nothing is persisted on failure.
  Future<CryptoCoreResponse<String>> decryptText({
    required String chatId,
    required String blob,
  }) {
    return _withCore((core) => core.decryptText(chatId: chatId, blob: blob));
  }

  /// [encryptText] that also keeps the result until the app has saved it:
  /// in the same core write that spends the counter and the keys, the text
  /// is sealed for its history row and kept with the blob
  /// (`PROTOCOL.md` §10.3a). The app writes the row from the answer, then
  /// calls [acknowledge]. A chat with too many unsaved results is `io`,
  /// with nothing spent.
  Future<CryptoCoreResponse<CryptoCoreSentText>> encryptTextKept({
    required String chatId,
    required String text,
  }) {
    return _withCore((core) async {
      final sent = await core.encryptTextKept(chatId: chatId, text: text);
      return CryptoCoreSentText(
        blob: sent.blob,
        encryptedMessage: _blobTextOf(sent.row),
        seal: sent.seal,
        receipt: sent.receipt,
      );
    });
  }

  /// [decryptText] that also keeps the result until the app has saved it:
  /// the text comes back with its history seal, made in the same core write
  /// that spent the message's key, so no kill, lock or database error after
  /// it can lose the message. Failures are those of [decryptText], plus
  /// `io` for a chat with too many unsaved results (nothing spent).
  Future<CryptoCoreResponse<CryptoCoreOpenedText>> decryptTextKept({
    required String chatId,
    required String blob,
  }) {
    return _withCore((core) async {
      final opened = await core.decryptTextKept(chatId: chatId, blob: blob);
      return CryptoCoreOpenedText(
        text: opened.text,
        encryptedMessage: _blobTextOf(opened.row),
        seal: opened.seal,
        receipt: opened.receipt,
      );
    });
  }

  /// A history row without its direction byte: the blob text.
  static String _blobTextOf(Uint8List row) =>
      String.fromCharCodes(row.sublist(1));

  /// The results the core still keeps for [chatId], oldest first; nothing is
  /// written. A chat the store does not know is `unknownChat`.
  Future<CryptoCoreResponse<List<CryptoCorePendingItem>>> pendingItems(
    String chatId,
  ) {
    return _withCore((core) async {
      final items = await core.pendingItems(chatId: chatId);
      return [
        for (final item in items)
          CryptoCorePendingItem(
            receipt: item.receipt,
            kind: switch (item.kind) {
              rust_pending.PendingKind.receivedText =>
                CryptoCorePendingKind.receivedText,
              rust_pending.PendingKind.sentText =>
                CryptoCorePendingKind.sentText,
              rust_pending.PendingKind.receivedFile =>
                CryptoCorePendingKind.receivedFile,
              rust_pending.PendingKind.paired => CryptoCorePendingKind.paired,
            },
            row: item.row,
            seal: item.seal,
            name: item.name,
          ),
      ];
    });
  }

  /// The app has saved the result of [receipt]: the core drops its copy. A
  /// receipt already acknowledged and a deleted chat are success, so this
  /// may be called any number of times.
  Future<CryptoCoreResponse<void>> acknowledge({
    required String chatId,
    required String receipt,
  }) {
    return _withCore(
      (core) => core.acknowledge(chatId: chatId, receipt: receipt),
    );
  }

  /// Every chat the store holds a state file for, with its handshake status
  /// and its number of unsaved results. A state that does not open is left
  /// out.
  Future<CryptoCoreResponse<List<CryptoCoreStoredChat>>> storedChats() {
    return _withCore((core) async {
      final chats = await core.storedChats();
      return [
        for (final chat in chats)
          CryptoCoreStoredChat(
            chatId: chat.chatId,
            isConnected: chat.status == rust_pairing.ChatStatus.connected,
            pending: chat.pending,
          ),
      ];
    });
  }

  /// Fuzzes the file at [inputPath] for [chatId] into the chat-mode container
  /// at [outputPath]. The file key rides in one Olm message — one ratchet
  /// step, taken under the core lock and persisted before this returns — and
  /// the chunks then stream without the core, so a running (or paused) file
  /// never blocks a text message or a lock. Progress, pause/resume/cancel and
  /// the `.part` rules arrive through the handler; a run failure is the
  /// terminal event's `errorMessage` (a [CryptoCoreFailureType] name) with
  /// `isComplete` set — check `errorMessage` first.
  Future<CryptoCoreResponse<FileProcessingHandler>> encryptFileForChat({
    required String chatId,
    required String inputPath,
    required String outputPath,
  }) {
    return _withCore((core) async {
      final ticket =
          await core.prepareFileSend(chatId: chatId, input: inputPath);
      return _startFileJob(
        (job) =>
            rust_files.runFileJob(ticket: ticket, output: outputPath, job: job),
      );
    });
  }

  /// Unfuzzes the chat-mode container at [inputPath] for [chatId] into
  /// [outputDirectoryPath] under the sender's original file name, or
  /// `name (1).ext`, `name (2).ext`, … when that name is taken — an existing
  /// file is never replaced (`UserFileNames.uniqueOutputPath`). The
  /// container's key message is consumed here (a second attempt is `replay`;
  /// `wrongChat`, `tooOld`, and `corrupt` for a truncated or tampered header
  /// leave nothing consumed). Never call this on a file that is still being
  /// written.
  ///
  /// In the same core write that spends the key, the file key is sealed
  /// under the chat's history key and kept with [keptTag] — the app's stored
  /// path of the container — until [acknowledge] (`PROTOCOL.md` §9.6,
  /// §10.3a). The answer carries that seal
  /// ([CryptoCoreReceivedFile.keptKey]), with which [openKeptFileForChat]
  /// opens the same container again, and the receipt. Once the key is
  /// spent this always succeeds: when the first run cannot start, the
  /// answer has no handler and the container is kept for history.
  Future<CryptoCoreResponse<CryptoCoreReceivedFile>> decryptFileForChat({
    required String chatId,
    required String inputPath,
    required String outputDirectoryPath,
    required String keptTag,
  }) {
    return _withCore((core) async {
      final ticket = await core.prepareFileReceiveKept(
        chatId: chatId,
        input: inputPath,
        tag: keptTag,
      );
      final keptKey = await ticket.keptKey();
      final receipt = await ticket.receipt();
      if (keptKey == null || receipt == null) {
        return Future<CryptoCoreReceivedFile>.error(CoreError.internal);
      }
      final originalName = await ticket.originalName();
      String? outputPath;
      FileProcessingHandler? handler;
      try {
        final output = await UserFileNames.uniqueOutputPath(
          path.join(outputDirectoryPath, originalName),
        );
        handler = await _startFileJob(
          (job) =>
              rust_files.runFileJob(ticket: ticket, output: output, job: job),
        );
        outputPath = output;
      } catch (error) {
        logger.w('The first opening of a received file did not start: $error');
      }
      return CryptoCoreReceivedFile(
        outputPath: outputPath,
        handler: handler,
        keptKey: keptKey,
        receipt: receipt,
        originalName: originalName,
      );
    });
  }

  /// Unfuzzes a container the app kept after [decryptFileForChat] again, to
  /// [outputPath], from its [keptKey]. No message is spent and no state is
  /// written, so this can run any number of times while the chat exists;
  /// another chat's key is `corrupt`, a deleted chat `unknownChat`, a key
  /// that is not this container's ends the run with `corrupt`.
  Future<CryptoCoreResponse<FileProcessingHandler>> openKeptFileForChat({
    required String chatId,
    required String inputPath,
    required Uint8List keptKey,
    required String outputPath,
  }) {
    return _withCore((core) async {
      final ticket = await core.reopenKeptFile(
        chatId: chatId,
        input: inputPath,
        keptKey: keptKey,
      );
      return _startFileJob(
        (job) =>
            rust_files.runFileJob(ticket: ticket, output: outputPath, job: job),
      );
    });
  }

  /// Fuzzes the file at [inputPath] under [password] (Argon2id, fresh salt)
  /// into the password-mode container at [outputPath]; the store is not
  /// involved, so this works with a locked store and never queues a chat call.
  Future<CryptoCoreResponse<FileProcessingHandler>> encryptFileWithPassword({
    required String password,
    required String inputPath,
    required String outputPath,
  }) {
    return _guarded(
      () => _startFileJob(
        (job) => rust_files.encryptFile(
          password: password,
          input: inputPath,
          output: outputPath,
          job: job,
        ),
      ),
    );
  }

  /// Inverse of [encryptFileWithPassword]. A wrong password (or a corrupt
  /// first chunk) ends the stream with `wrongPassword`, any later damage
  /// with `corrupt`; no output and no `.part` exist after a failure.
  Future<CryptoCoreResponse<FileProcessingHandler>> decryptFileWithPassword({
    required String password,
    required String inputPath,
    required String outputPath,
  }) {
    return _guarded(
      () => _startFileJob(
        (job) => rust_files.decryptFile(
          password: password,
          input: inputPath,
          output: outputPath,
          job: job,
        ),
      ),
    );
  }

  /// Fuzzes [text] under [password] (Argon2id, fresh salt and nonce) as a
  /// paste-able `Fuzz/` 0x05 blob; like the password-mode file calls the
  /// store is not involved, so this works with a locked store.
  Future<CryptoCoreResponse<String>> passwordSealText({
    required String password,
    required String text,
  }) {
    return _guarded(
      () => rust_passwords.passwordSealText(password: password, text: text),
    );
  }

  /// Inverse of [passwordSealText]. A wrong password and a tampered blob are
  /// both `wrongPassword` (the AEAD cannot tell them apart); a pasted string
  /// that is not a 0x05 blob is `unsupportedFormat`, a malformed one
  /// `corrupt`.
  Future<CryptoCoreResponse<String>> passwordOpenText({
    required String password,
    required String blob,
  }) {
    return _guarded(
      () => rust_passwords.passwordOpenText(password: password, blob: blob),
    );
  }

  /// One `FileJob` per file — a cancelled job is spent. Rust events map 1:1
  /// onto [FileProcessingProgress]; the terminal event's error text becomes
  /// the matching [CryptoCoreFailureType] name so no Rust string leaves here.
  Future<FileProcessingHandler> _startFileJob(
    Stream<rust_files.FileProgress> Function(rust_files.FileJob job) start,
  ) async {
    final job = await rust_files.newFileJob();
    return FileProcessingHandler(
      progressStream: start(job).map(
        (event) => FileProcessingProgress(
          progress: event.progress,
          isComplete: event.isComplete,
          isCancelled: event.isCancelled,
          errorMessage: switch (event.errorMessage) {
            null => null,
            final text => _failureTypeOfText(text).name,
          },
        ),
      ),
      pause: job.pause,
      resume: job.resume,
      cancel: job.cancel,
    );
  }

  /// Development-flavor benchmark behind the settings tile: [sizeMiB] (≥ 2)
  /// of random bytes under [directoryPath] go through the password-mode
  /// container and back under a throwaway password, the round trip is
  /// checked byte for byte and the three files are deleted. Each rate counts
  /// the chunk stream only — first chunk event to terminal event, over the
  /// bytes those chunks carry — so the Argon2id run before the first chunk is
  /// reported on its own (one chunk's share taken off). Any failure, the
  /// core's or the disk's, is `internal`: nothing here is a user error.
  Future<CryptoCoreResponse<FileBenchmarkResult>> benchmarkFiles({
    required String directoryPath,
    int sizeMiB = 64,
  }) {
    return _guarded(() async {
      final inputPath = path.join(directoryPath, 'fuzzy_bench.bin');
      final fuzzedPath = '$inputPath.$fuzzedFileIdentificator';
      final restoredPath = '$inputPath.unfuzzed';
      final random = Random();
      final block = Uint8List.fromList(
        List<int>.generate(_benchmarkBlockSize, (_) => random.nextInt(256)),
      );
      final sizeBytes = sizeMiB * _benchmarkBlockSize;
      try {
        // Flushed to disk before the clock starts, so the input's writeback
        // never competes with the encrypt job it feeds.
        final input = await File(inputPath).open(mode: FileMode.write);
        for (var i = 0; i < sizeMiB; i++) {
          await input.writeFrom(block);
        }
        await input.flush();
        await input.close();

        final encrypt = await _timeFileJob(
          sizeBytes,
          (job) => rust_files.encryptFile(
            password: _benchmarkPassword,
            input: inputPath,
            output: fuzzedPath,
            job: job,
          ),
        );
        final decrypt = await _timeFileJob(
          sizeBytes,
          (job) => rust_files.decryptFile(
            password: _benchmarkPassword,
            input: fuzzedPath,
            output: restoredPath,
            job: job,
          ),
        );
        if (!await _isRepetitionOf(block, restoredPath, sizeMiB)) {
          throw StateError('benchmark round trip mismatch');
        }

        return FileBenchmarkResult(
          sizeBytes: sizeBytes,
          encryptMbPerSecond: encrypt.mbPerSecond,
          decryptMbPerSecond: decrypt.mbPerSecond,
          encryptKeyDerivation: encrypt.keyDerivation,
          decryptKeyDerivation: decrypt.keyDerivation,
        );
      } finally {
        for (final filePath in [inputPath, fuzzedPath, restoredPath]) {
          final file = File(filePath);
          if (file.existsSync()) file.deleteSync();
        }
      }
    });
  }

  /// Runs one file job to its terminal event and splits the wall time at
  /// the first chunk event: what follows it is chunks (and the commit)
  /// only; what precedes it is Argon2id plus one chunk. MB/s is bytes per
  /// microsecond.
  Future<({double mbPerSecond, Duration keyDerivation})> _timeFileJob(
    int sizeBytes,
    Stream<rust_files.FileProgress> Function(rust_files.FileJob job) start,
  ) async {
    final handler = await _startFileJob(start);
    final stopwatch = Stopwatch()..start();
    Duration? firstChunkAt;
    var firstChunkProgress = 0.0;
    await for (final event in handler.progressStream) {
      if (event.errorMessage != null) {
        throw StateError('benchmark job failed: ${event.errorMessage}');
      }
      if (firstChunkAt == null && event.progress > 0) {
        firstChunkAt = stopwatch.elapsed;
        firstChunkProgress = event.progress;
      }
      if (event.isComplete) break;
    }
    if (firstChunkAt == null || firstChunkProgress >= 1) {
      throw StateError('benchmark needs at least two chunks');
    }
    final streamed = stopwatch.elapsed - firstChunkAt;
    final streamedBytes = sizeBytes * (1 - firstChunkProgress);
    final chunkShare =
        streamed * (firstChunkProgress / (1 - firstChunkProgress));
    return (
      mbPerSecond: streamedBytes / streamed.inMicroseconds,
      keyDerivation: firstChunkAt - chunkShare,
    );
  }

  /// Whether the file at [filePath] is exactly [count] copies of [block].
  Future<bool> _isRepetitionOf(
    Uint8List block,
    String filePath,
    int count,
  ) async {
    final file = await File(filePath).open();
    try {
      if (await file.length() != block.length * count) return false;
      for (var i = 0; i < count; i++) {
        final read = await file.read(block.length);
        for (var j = 0; j < block.length; j++) {
          if (read[j] != block[j]) return false;
        }
      }
      return true;
    } finally {
      await file.close();
    }
  }

  /// Seals [bytes] of one [row] of [chatId]'s message history under that
  /// chat's own history key (0x20 blob) for at-rest storage on this device
  /// only. [row] binds the seal to its row (the row's direction byte and
  /// blob text), so it opens nowhere else; a chat the store does not know is
  /// `unknownChat`.
  Future<CryptoCoreResponse<Uint8List>> sealLocal({
    required String chatId,
    required Uint8List row,
    required Uint8List bytes,
  }) {
    return _withCore(
      (core) => core.sealLocal(chatId: chatId, row: row, bytes: bytes),
    );
  }

  /// Inverse of [sealLocal] for the same chat and row; a tampered blob, or
  /// one made for another chat or row, is `corrupt`, a deleted chat's is
  /// `unknownChat`.
  Future<CryptoCoreResponse<Uint8List>> openLocal({
    required String chatId,
    required Uint8List row,
    required Uint8List blob,
  }) {
    return _withCore(
      (core) => core.openLocal(chatId: chatId, row: row, blob: blob),
    );
  }

  /// Seals the app setting [name] under the store key, so a setting that
  /// guards the app (the auto-lock times) cannot be changed by editing a
  /// file. Needs the open store.
  Future<CryptoCoreResponse<Uint8List>> sealSetting({
    required String name,
    required Uint8List bytes,
  }) {
    return _withCore((core) => core.sealSetting(name: name, bytes: bytes));
  }

  /// Inverse of [sealSetting]; a tampered blob or another store's is
  /// `corrupt`.
  Future<CryptoCoreResponse<Uint8List>> openSetting({
    required String name,
    required Uint8List blob,
  }) {
    return _withCore((core) => core.openSetting(name: name, blob: blob));
  }

  /// The chat's 60-digit safety number (12 groups of 5, space-separated)
  /// and the version of its computation — identical on both sides once the
  /// peer's key is known; a chat without a peer yet is `unknownChat`.
  Future<CryptoCoreResponse<SafetyNumber>> safetyNumber(String chatId) {
    return _withCore((core) => core.safetyNumber(chatId: chatId));
  }

  /// The chat's safety pictures and the version of their computation —
  /// identical on both sides of an honest pairing once both have them; a
  /// chat without a peer yet is `unknownChat`. Fast (one hash in the core).
  Future<CryptoCoreResponse<SafetyPictures>> safetyPictures(String chatId) {
    return _withCore((core) => core.safetyPictures(chatId: chatId));
  }

  /// "Same pictures": marks the chat checked by the pictures. The core
  /// refuses it (`internal`) unless this phone's pictures are ready.
  Future<CryptoCoreResponse<void>> markVerifiedByPictures(String chatId) {
    return _withCore((core) => core.markVerifiedByPictures(chatId: chatId));
  }

  /// Records whether the user compared the safety number with the peer. The
  /// flag lives in the chat's core state, so it resets with the keys on a
  /// re-pair; a chat without a peer is `unknownChat`. [version] is the
  /// `SafetyNumber.version` the screen was built from when the user tapped
  /// (1 or 3), never a freshly read one: only version 3 sets the quantum
  /// check, and a version the chat does not have is `internal`.
  Future<CryptoCoreResponse<void>> markVerified({
    required String chatId,
    required bool verified,
    required int version,
  }) {
    return _withCore(
      (core) => core.markVerified(
        chatId: chatId,
        verified: verified,
        version: version,
      ),
    );
  }

  /// The flag [markVerified] set; `false` for a chat that was never marked.
  Future<CryptoCoreResponse<bool>> isVerified(String chatId) {
    return _withCore((core) => core.isVerified(chatId: chatId));
  }

  /// Draws a fresh vault key and wraps it under the master key: the master
  /// [masterPassword] opens [passwordWrap] (one Argon2id run). The default
  /// vault — the master password opens it. Queued with the store-key calls.
  Future<CryptoCoreResponse<CryptoCoreVaultInit>> vaultInitWithMaster({
    required Uint8List passwordWrap,
    required String masterPassword,
  }) {
    return _serialized(() async {
      final created = await rust_vault.vaultInitWithMaster(
        passwordWrap: passwordWrap,
        masterPassword: masterPassword,
      );
      return CryptoCoreVaultInit(key: created.key, wrapped: created.wrapped);
    });
  }

  /// Whether the vault whose key is [wrapped] has its own password (`true`)
  /// or opens with the master password (`false`). Reads the blob's type
  /// only.
  CryptoCoreResponse<bool> vaultUsesOwnPassword(Uint8List wrapped) {
    return _guardedSync(
      () => rust_vault.vaultUsesOwnPassword(wrapped: wrapped),
    );
  }

  /// Unwraps a vault key wrapped under its own password; a wrong password
  /// (or a tampered blob) is `wrongPassword`.
  Future<CryptoCoreResponse<VaultKey>> vaultUnlock({
    required Uint8List wrapped,
    required String password,
  }) {
    return _serialized(
      () => rust_vault.vaultUnlock(password: password, wrapped: wrapped),
    );
  }

  /// Unlocks a vault from its quick-unlock copy ([openStoreWithQuickUnlock]
  /// for a vault key); failures mean the copy is unusable. [wrapped] is the
  /// vault's wrapped key as `vault.meta` holds it now: a copy made for an
  /// earlier wrapped key (before a password switch or a recovery) is
  /// `wrongPassword`, so it never opens the vault with a key that is no
  /// longer the vault's (security analysis round 2, 2026-12-22).
  Future<CryptoCoreResponse<VaultKey>> vaultUnlockWithQuickUnlock({
    required Uint8List wrap,
    required String secret,
    required Uint8List wrapped,
  }) {
    return _serialized(
      () => rust_quick.vaultUnlockWithQuickUnlock(
        wrap: wrap,
        secret: secret,
        wrapped: wrapped,
      ),
    );
  }

  /// Makes a quick-unlock copy of the unlocked vault [key] under a new
  /// random secret (one Argon2id run, queued), bound to the vault's current
  /// [wrapped] key. A closed key is `storeLocked`.
  Future<CryptoCoreResponse<CryptoCoreQuickUnlock>> vaultCreateQuickUnlock(
    VaultKey key, {
    required Uint8List wrapped,
  }) {
    return _serialized(() async {
      final copy = await key.createQuickUnlock(wrapped: wrapped);
      return CryptoCoreQuickUnlock(secret: copy.secret, wrap: copy.wrap);
    });
  }

  /// Unwraps a vault key wrapped under the master key with the master
  /// password; a wrong one is `wrongPassword`.
  Future<CryptoCoreResponse<VaultKey>> vaultUnlockWithMaster({
    required Uint8List passwordWrap,
    required String masterPassword,
    required Uint8List wrapped,
  }) {
    return _serialized(
      () => rust_vault.vaultUnlockWithMaster(
        passwordWrap: passwordWrap,
        masterPassword: masterPassword,
        wrapped: wrapped,
      ),
    );
  }

  /// Re-wraps a vault key under its own password from [oldPassword] to
  /// [newPassword] (fresh salt and nonce). The key does not change, so no
  /// vault item is re-encrypted; the caller stores the returned blob in
  /// place of [wrapped].
  Future<CryptoCoreResponse<Uint8List>> vaultRewrap({
    required Uint8List wrapped,
    required String oldPassword,
    required String newPassword,
  }) {
    return _serialized(
      () => rust_vault.vaultRewrap(
        oldPassword: oldPassword,
        newPassword: newPassword,
        wrapped: wrapped,
      ),
    );
  }

  /// Gives a vault the master password opens its own [newPassword]: a new
  /// vault key under it and a new recovery key, the new vault key sealed to
  /// its lock (three Argon2id runs). The caller re-seals every item from the
  /// answer's `previous` to its `key` ([vaultReseal]) before it stores the
  /// new wrapping. Needs the open store.
  Future<CryptoCoreResponse<CryptoCoreVaultOwnPassword>> vaultUseOwnPassword({
    required Uint8List passwordWrap,
    required String masterPassword,
    required Uint8List wrapped,
    required String newPassword,
  }) {
    return _serializedWithCore((core) async {
      final changed = await rust_vault.vaultUseOwnPassword(
        core: core,
        passwordWrap: passwordWrap,
        masterPassword: masterPassword,
        wrapped: wrapped,
        newPassword: newPassword,
      );
      return CryptoCoreVaultOwnPassword(
        previous: changed.previous,
        key: changed.key,
        wrapped: changed.wrapped,
        recovery: CryptoCoreRecoveryKey(
          recoveryKey: changed.recoveryKey,
          recoveryWrap: changed.recoveryWrap,
          recoveryLock: changed.recoveryLock,
        ),
        vaultRecovery: changed.recovery,
      );
    });
  }

  /// Moves version [version] of the item [itemId] from the vault key [from]
  /// to [to]; the plaintext never leaves the core. A blob that does not open
  /// under [from] for that item and version is `corrupt`.
  Future<CryptoCoreResponse<Uint8List>> vaultReseal({
    required VaultKey from,
    required VaultKey to,
    required String itemId,
    required int version,
    required Uint8List blob,
  }) {
    return _guarded(
      () => rust_vault.vaultReseal(
        from: from,
        to: to,
        itemId: itemId,
        version: version,
        blob: blob,
      ),
    );
  }

  /// Seals the key of a vault with its own password to [recoveryLock] (a new
  /// recovery key's lock): [vaultPassword] opens [wrapped]. A wrong password
  /// is `wrongPassword`; a vault under the master key `unsupportedFormat`.
  Future<CryptoCoreResponse<Uint8List>> vaultSealForRecovery({
    required Uint8List recoveryLock,
    required Uint8List wrapped,
    required String vaultPassword,
  }) {
    return _serializedWithCore(
      (core) => rust_vault.vaultSealForRecovery(
        core: core,
        recoveryLock: recoveryLock,
        wrapped: wrapped,
        vaultPassword: vaultPassword,
      ),
    );
  }

  /// The recovery key opens the vault's [recovery] copy and gives the vault
  /// [newPassword]; the answer's `wrapped` replaces the stored wrapping. A
  /// typo is `corrupt`, another device's key `wrongPassword`.
  Future<CryptoCoreResponse<CryptoCoreVaultInit>> vaultRecover({
    required Uint8List recovery,
    required String recoveryKey,
    required String newPassword,
  }) {
    return _serialized(() async {
      final recovered = await rust_vault.vaultRecover(
        recovery: recovery,
        recoveryKey: recoveryKey,
        newPassword: newPassword,
      );
      return CryptoCoreVaultInit(
        key: recovered.key,
        wrapped: recovered.wrapped,
      );
    });
  }

  /// The recovery key opens the vault's [recovery] copy and the master key
  /// ([recoveryWrap]), and puts the vault back under the master key.
  Future<CryptoCoreResponse<CryptoCoreVaultInit>> vaultRecoverToMaster({
    required Uint8List recoveryWrap,
    required Uint8List recovery,
    required String recoveryKey,
  }) {
    return _serialized(() async {
      final recovered = await rust_vault.vaultRecoverToMaster(
        recoveryWrap: recoveryWrap,
        recovery: recovery,
        recoveryKey: recoveryKey,
      );
      return CryptoCoreVaultInit(
        key: recovered.key,
        wrapped: recovered.wrapped,
      );
    });
  }

  /// Puts a vault with its own password back under the master key; the
  /// answer replaces [wrapped].
  Future<CryptoCoreResponse<Uint8List>> vaultUseMasterPassword({
    required Uint8List wrapped,
    required String vaultPassword,
    required Uint8List passwordWrap,
    required String masterPassword,
  }) {
    return _serialized(
      () => rust_vault.vaultUseMasterPassword(
        wrapped: wrapped,
        vaultPassword: vaultPassword,
        passwordWrap: passwordWrap,
        masterPassword: masterPassword,
      ),
    );
  }

  /// Seals version [version] of the item [itemId] under [key] (0x20 blob,
  /// AAD `vault-item` ‖ version ‖ id); a closed handle answers `storeLocked`.
  Future<CryptoCoreResponse<Uint8List>> vaultSeal({
    required VaultKey key,
    required String itemId,
    required int version,
    required Uint8List bytes,
  }) {
    return _guarded(
      () => rust_vault.vaultSeal(
        key: key,
        itemId: itemId,
        version: version,
        bytes: bytes,
      ),
    );
  }

  /// Inverse of [vaultSeal] for the same item and version; a tampered or
  /// foreign blob — another item's or another version's — is `corrupt`.
  Future<CryptoCoreResponse<Uint8List>> vaultOpen({
    required VaultKey key,
    required String itemId,
    required int version,
    required Uint8List blob,
  }) {
    return _guarded(
      () => rust_vault.vaultOpen(
        key: key,
        itemId: itemId,
        version: version,
        blob: blob,
      ),
    );
  }

  /// Seals the list label of version [version] of the item [itemId] under
  /// [key] in its own domain (AAD `vault-label` ‖ version ‖ id), padded in
  /// the core to one fixed size; an empty [label] is sealed too.
  Future<CryptoCoreResponse<Uint8List>> vaultSealLabel({
    required VaultKey key,
    required String itemId,
    required int version,
    required String label,
  }) {
    return _guarded(
      () => rust_vault.vaultSealLabel(
        key: key,
        itemId: itemId,
        version: version,
        label: label,
      ),
    );
  }

  /// Inverse of [vaultSealLabel] for the same item and version; an item
  /// blob, another item's or version's label is `corrupt`.
  Future<CryptoCoreResponse<String>> vaultOpenLabel({
    required VaultKey key,
    required String itemId,
    required int version,
    required Uint8List blob,
  }) {
    return _guarded(
      () => rust_vault.vaultOpenLabel(
        key: key,
        itemId: itemId,
        version: version,
        blob: blob,
      ),
    );
  }

  /// [vaultReseal] for a list label: from [from] to [to], same item and
  /// version; the label never leaves the core.
  Future<CryptoCoreResponse<Uint8List>> vaultResealLabel({
    required VaultKey from,
    required VaultKey to,
    required String itemId,
    required int version,
    required Uint8List blob,
  }) {
    return _guarded(
      () => rust_vault.vaultResealLabel(
        from: from,
        to: to,
        itemId: itemId,
        version: version,
        blob: blob,
      ),
    );
  }

  /// [passwordSealText] for arbitrary bytes, as the binary 0x05 blob — the
  /// vault's optional custom-password layer over a sealed item.
  Future<CryptoCoreResponse<Uint8List>> passwordSealBytes({
    required String password,
    required Uint8List bytes,
  }) {
    return _guarded(
      () => rust_passwords.passwordSealBytes(password: password, bytes: bytes),
    );
  }

  /// Inverse of [passwordSealBytes]; the same error rules as
  /// [passwordOpenText].
  Future<CryptoCoreResponse<Uint8List>> passwordOpenBytes({
    required String password,
    required Uint8List blob,
  }) {
    return _guarded(
      () => rust_passwords.passwordOpenBytes(password: password, blob: blob),
    );
  }

  /// Every chat call: no Argon2, so nothing to queue; a closed store answers
  /// `storeLocked` instead of reaching a null handle.
  Future<CryptoCoreResponse<T>> _withCore<T>(
    Future<T> Function(rust_core.CryptoCore core) call,
  ) {
    final core = _core;
    if (core == null) {
      return Future.value(
        const CryptoCoreFailure(CryptoCoreFailureType.storeLocked),
      );
    }
    return _guarded(() => call(core));
  }

  /// An Argon2id call that also needs the open store: queued like
  /// [_serialized]; the handle is read when the call's turn comes, and a
  /// closed store answers `storeLocked`.
  Future<CryptoCoreResponse<T>> _serializedWithCore<T>(
    Future<T> Function(rust_core.CryptoCore core) call,
  ) {
    return _serialized(() {
      final core = _core;
      if (core == null) return Future<T>.error(CoreError.storeLocked);
      return call(core);
    });
  }

  Future<CryptoCoreResponse<T>> _serialized<T>(Future<T> Function() call) {
    final result = _argon2Queue.then((_) => _guarded(call));
    _argon2Queue = result.then((_) {});
    return result;
  }

  Future<CryptoCoreResponse<T>> _guarded<T>(Future<T> Function() call) async {
    try {
      return CryptoCoreSuccess(await call());
    } on CoreError catch (error) {
      return CryptoCoreFailure(_failureTypeOf(error));
    } catch (ex) {
      logger.e('ERROR: $ex');
      return const CryptoCoreFailure(CryptoCoreFailureType.internal);
    }
  }

  CryptoCoreResponse<T> _guardedSync<T>(T Function() call) {
    try {
      return CryptoCoreSuccess(call());
    } on CoreError catch (error) {
      return CryptoCoreFailure(_failureTypeOf(error));
    } catch (ex) {
      logger.e('ERROR: $ex');
      return const CryptoCoreFailure(CryptoCoreFailureType.internal);
    }
  }

  /// The `CoreError` display text a file job's terminal event carries (frb
  /// runs stream functions unawaited, so an error cannot be thrown to Dart).
  static CryptoCoreFailureType _failureTypeOfText(String text) {
    return switch (text) {
      'wrong password' => CryptoCoreFailureType.wrongPassword,
      'corrupt' => CryptoCoreFailureType.corrupt,
      'unsupported format' => CryptoCoreFailureType.unsupportedFormat,
      'newer version' => CryptoCoreFailureType.newerVersion,
      'io' => CryptoCoreFailureType.io,
      'store locked' => CryptoCoreFailureType.storeLocked,
      'unprotected' => CryptoCoreFailureType.unprotected,
      _ => CryptoCoreFailureType.internal,
    };
  }

  static CryptoCoreFailureType _failureTypeOf(CoreError error) {
    return switch (error) {
      CoreError.unsupportedFormat => CryptoCoreFailureType.unsupportedFormat,
      CoreError.newerVersion => CryptoCoreFailureType.newerVersion,
      CoreError.invalidSignature => CryptoCoreFailureType.invalidSignature,
      CoreError.invitationAlreadyUsed =>
        CryptoCoreFailureType.invitationAlreadyUsed,
      CoreError.wrongChat => CryptoCoreFailureType.wrongChat,
      CoreError.replay => CryptoCoreFailureType.replay,
      CoreError.tooOld => CryptoCoreFailureType.tooOld,
      CoreError.corrupt => CryptoCoreFailureType.corrupt,
      CoreError.wrongPassword => CryptoCoreFailureType.wrongPassword,
      CoreError.storeLocked => CryptoCoreFailureType.storeLocked,
      CoreError.unknownChat => CryptoCoreFailureType.unknownChat,
      CoreError.io => CryptoCoreFailureType.io,
      CoreError.cancelled => CryptoCoreFailureType.cancelled,
      CoreError.unprotected => CryptoCoreFailureType.unprotected,
      CoreError.internal => CryptoCoreFailureType.internal,
    };
  }
}
