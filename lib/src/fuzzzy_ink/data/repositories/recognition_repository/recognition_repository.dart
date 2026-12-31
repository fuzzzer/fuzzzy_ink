import 'dart:io';

import 'package:fuzzzy_ink/src/src.dart';

/// Says what a text or a file is before anything is spent
/// (`PROTOCOL.md` §7.4): the core's peek, then what this phone knows about
/// its people. Open, Lock and the page for several files all ask here, so
/// one thing is never judged by two sets of rules.
class RecognitionRepository {
  const RecognitionRepository({
    required this.cryptoCoreService,
    required this.chatRepository,
    required this.messageDataRepository,
    required this.userFileStore,
  });

  final CryptoCoreService cryptoCoreService;
  final ChatGeneralDataListRepository chatRepository;
  final MessageDataRepository messageDataRepository;
  final UserFileStore userFileStore;

  /// The longest pasted text that can be a locked message: the core opens
  /// a message blob of at most 1 MiB of text plus 16 KiB
  /// (`MAX_MESSAGE_BLOB_LEN`), which is a third longer as pasted text; the
  /// rest is room for the prefix and for line breaks a messenger added.
  /// 1 485 482: also the largest text file the core reads as a message
  /// (its `MAX_TEXT_FILE_LEN`), so a paste and a shared text file have one
  /// limit.
  static const maxPastedLength = ((1 << 20) + (16 << 10)) * 4 ~/ 3 + (64 << 10);

  /// Several files, in the order of their names ([UserFileNames.compare]).
  /// Files already in [known] (their [IncomingFile.key]) or named twice are
  /// left out and counted in `repeated`.
  Future<({List<IncomingFile> files, List<String> repeated})> recogniseFiles(
    List<String> filePaths, {
    Set<String> known = const {},
  }) async {
    final seen = {...known};
    final files = <IncomingFile>[];
    final repeated = <String>[];
    for (final filePath in filePaths) {
      if (!seen.add(await keyOf(filePath))) {
        repeated.add(filePath);
        continue;
      }
      files.add(await recogniseIncoming(filePath));
    }
    files.sort((a, b) => UserFileNames.compare(a.name, b.name));
    return (files: files, repeated: repeated);
  }

  /// One picked or dropped file. Its content decides; its name only when the
  /// core could not look at it: then a `.fuzz` is never offered for locking,
  /// and anything else is an ordinary file.
  Future<IncomingFile> recogniseIncoming(String filePath) async {
    final key = await keyOf(filePath);
    IncomingFile setBack(FileSetback setback) =>
        IncomingFile(filePath: filePath, key: key, setback: setback);

    final int size;
    try {
      // An Android drop names content the app has no file for.
      if (filePath.startsWith('content:')) {
        return setBack(FileSetback.unreadable);
      }
      final type = await FileSystemEntity.type(filePath);
      if (type != FileSystemEntityType.file) {
        return setBack(
          switch (type) {
            FileSystemEntityType.directory => FileSetback.folder,
            FileSystemEntityType.notFound => FileSetback.missing,
            _ => FileSetback.unreadable,
          },
        );
      }
      final file = await File(filePath).open();
      try {
        size = await file.length();
        await file.read(1);
      } finally {
        await file.close();
      }
    } on FileSystemException {
      return setBack(FileSetback.unreadable);
    }

    final (:found, isTextFile: _) = await recogniseFile(filePath);
    final isOrdinary = switch (found) {
      RecognisedProblem(problem: OpenProblem.notFuzzzy) => true,
      RecognisedProblem(problem: OpenProblem.failed) =>
        !IncomingFile.isNamedLocked(filePath),
      _ => false,
    };
    return IncomingFile(
      filePath: filePath,
      key: key,
      size: size,
      recognition: isOrdinary ? null : found,
    );
  }

  /// [IncomingFile.key] of [filePath].
  Future<String> keyOf(String filePath) async {
    try {
      return await File(filePath).resolveSymbolicLinks();
    } on FileSystemException {
      return filePath;
    }
  }

  /// A chosen file. `isTextFile`: it holds locked text, which [Recognition]
  /// carries, so the file itself is not needed any more.
  Future<({Recognition found, bool isTextFile})> recogniseFile(
    String filePath,
  ) async {
    final res = await cryptoCoreService.peekFile(
      inputPath: filePath,
      chatIds: await connectedChatIds(),
    );
    if (res is CryptoCoreFailure<CryptoCorePeek>) {
      return (
        found: const RecognisedProblem(OpenProblem.failed),
        isTextFile: false,
      );
    }
    final peek = (res as CryptoCoreSuccess<CryptoCorePeek>).data;
    // A locked text saved as a file that is longer than any message: the
    // same words as for a paste, not "this isn't from Fuzzzy Ink".
    if (peek.kind == CryptoCorePeekKind.notFuzzzy &&
        await _isOverLongTextFile(filePath)) {
      return (
        found: const RecognisedProblem(OpenProblem.tooLong),
        isTextFile: false,
      );
    }
    if (!peek.isTextFile) {
      return (found: await _place(peek, filePath: filePath), isTextFile: false);
    }
    final String text;
    try {
      text = (await File(filePath).readAsString()).trim();
    } on FileSystemException {
      return (
        found: const RecognisedProblem(OpenProblem.failed),
        isTextFile: false,
      );
    }
    return (found: await _place(peek, text: text), isTextFile: true);
  }

  /// Whether the file the core did not recognise is a locked text that is
  /// simply too long: it starts as one and is larger than the largest text
  /// file the core reads as a message, which is [maxPastedLength] bytes
  /// (the core's text-file limit is the same figure, 1 485 482).
  static Future<bool> _isOverLongTextFile(String filePath) async {
    try {
      final file = File(filePath);
      if (await file.length() <= maxPastedLength) return false;
      final start = await file.openRead(0, 64).expand((part) => part).toList();
      return String.fromCharCodes(start)
          .trimLeft()
          .startsWith(fuzzIdentificator);
    } on FileSystemException {
      return false;
    }
  }

  /// Pasted text, already trimmed; a pasted link counts as its blob.
  Future<Recognition> recogniseText(String pasted) async {
    if (pasted.isEmpty) return const RecognisedProblem(OpenProblem.notFuzzzy);
    var text = pasted;

    // A pasted link: its blob is what the peek reads. The paste is the
    // person's own action, so a message opens straight away.
    final link = FuzzyLinkParser.parseText(pasted);
    switch (link) {
      case FuzzMessageLinkPayload(:final encryptedMessage):
        text = '$fuzzIdentificator$encryptedMessage';
      case InvitationLinkPayload(:final rawInvitationContent):
        text = rawInvitationContent;
      case AcceptanceLinkPayload(:final rawAcceptanceContent):
        text = rawAcceptanceContent;
      case null:
        break;
    }

    // Longer than any locked message: said in its own words, and nothing
    // is handed to the core (which refuses it too, before anything is
    // spent).
    if (text.length > maxPastedLength) {
      return const RecognisedProblem(OpenProblem.tooLong);
    }

    final res = await cryptoCoreService.peekPasted(
      text: text,
      chatIds: await connectedChatIds(),
    );
    if (res is CryptoCoreFailure<CryptoCorePeek>) {
      return const RecognisedProblem(OpenProblem.failed);
    }
    return _place(
      (res as CryptoCoreSuccess<CryptoCorePeek>).data,
      text: text,
    );
  }

  /// A tapped message link. A link that holds anything but a message for
  /// one of the person's people is a [RecognisedProblem].
  Future<Recognition> recogniseLinkedMessage(String blob) async {
    if (blob.length > maxPastedLength) {
      return const RecognisedProblem(OpenProblem.tooLong);
    }
    final res = await cryptoCoreService.peekPasted(
      text: blob,
      chatIds: await connectedChatIds(),
    );
    if (res is CryptoCoreFailure<CryptoCorePeek>) {
      return const RecognisedProblem(OpenProblem.failed);
    }
    final peek = (res as CryptoCoreSuccess<CryptoCorePeek>).data;
    if (peek.kind == CryptoCorePeekKind.newerVersion) {
      return const RecognisedProblem(OpenProblem.newerApp);
    }
    if (peek.kind != CryptoCorePeekKind.message) {
      return const RecognisedProblem(OpenProblem.damaged);
    }
    final chatId = peek.chatId;
    if (chatId == null) {
      return _alreadyOpenedOr(
        blob,
        peek.isUnplaced ? OpenProblem.unplaced : OpenProblem.notFromYourPeople,
      );
    }
    return _messageFrom(chatId, blob);
  }

  Future<Recognition> _place(
    CryptoCorePeek peek, {
    String? text,
    String? filePath,
  }) async {
    const damaged = RecognisedProblem(OpenProblem.damaged);
    final chatId = peek.chatId;
    switch (peek.kind) {
      case CryptoCorePeekKind.invitation:
        if (chatId == null || text == null) return damaged;
        final chat = await chatRepository.getChatById(chatId);
        if (chat == null) return RecognisedInvite(text);
        // This phone made it, or already answered it.
        return chat.setupStatus == ChatSetupStatus.invited
            ? const RecognisedProblem(OpenProblem.ownInvite)
            : RecognisedProblem(OpenProblem.alreadyConnected, chat: chat);
      case CryptoCorePeekKind.acceptance:
        if (chatId == null || text == null) return damaged;
        final chat = await chatRepository.getChatById(chatId);
        if (chat == null) {
          return const RecognisedProblem(OpenProblem.notFromYourPeople);
        }
        if (chat.setupStatus != ChatSetupStatus.connected) {
          return RecognisedReply(chat: chat, acceptance: text);
        }
        // The same reply again is harmless. Another one means someone else
        // answered the invite too — but only if the core finds it really
        // answers this chat's invite; anything else is just damaged
        // (security review 2026-10-26).
        final isSame = await chatRepository.isPairedAcceptance(chatId, text);
        if (isSame) {
          return RecognisedProblem(OpenProblem.alreadyConnected, chat: chat);
        }
        final checkRes = await cryptoCoreService.checkAcceptance(
          chatId: chatId,
          acceptance: text,
        );
        if (checkRes is CryptoCoreSuccess<void>) {
          // A valid reply to this chat's invite that is not the remembered
          // one: warn. Also when no reply was remembered (a pairing made
          // before 1.1.5, or one repaired from an older build's half-done
          // handshake): the core's check proves the reply answers the
          // invite, not that it comes from the person this chat is
          // connected to, so "already connected" there would also be said
          // to a real second answer. Round two said it; that is taken
          // back (security analysis round 3, 2026-12-22). The genuine
          // reply of such a pairing, pasted again, gets the warning too:
          // the app cannot tell the two apart, and checking the pictures
          // settles it.
          return RecognisedSecondReply(chat);
        }
        return (checkRes as CryptoCoreFailure<void>).type ==
                CryptoCoreFailureType.unprotected
            ? RecognisedProblem(OpenProblem.downgradedReply, chat: chat)
            : damaged;
      case CryptoCorePeekKind.message:
        if (text == null) return damaged;
        if (chatId == null) return _alreadyOpenedOr(text, _unplacedOr(peek));
        return _messageFrom(chatId, text);
      case CryptoCorePeekKind.chatFile:
        if (filePath == null) return damaged;
        if (chatId == null) {
          return _alreadyReceivedFileOr(filePath, _unplacedOr(peek));
        }
        final chat = await chatRepository.getChatById(chatId);
        return chat == null
            ? const RecognisedProblem(OpenProblem.notFromYourPeople)
            : RecognisedChatFile(
                chat: chat,
                filePath: filePath,
                order: await CryptoCoreLockOrder.ofFile(filePath),
              );
      case CryptoCorePeekKind.passwordText:
        return text == null
            ? damaged
            : RecognisedPasswordItem(PendingPasswordItem.text(text));
      case CryptoCorePeekKind.passwordFile:
        return filePath == null
            ? damaged
            : RecognisedPasswordItem(PendingPasswordItem.file(filePath));
      case CryptoCorePeekKind.newerVersion:
        return const RecognisedProblem(OpenProblem.newerApp);
      case CryptoCorePeekKind.notFuzzzy:
        return const RecognisedProblem(OpenProblem.notFuzzzy);
      case CryptoCorePeekKind.damaged:
        return damaged;
    }
  }

  Future<Recognition> _messageFrom(String chatId, String text) async {
    final chat = await chatRepository.getChatById(chatId);
    return chat == null || chat.setupStatus != ChatSetupStatus.connected
        ? const RecognisedProblem(OpenProblem.notFromYourPeople)
        : RecognisedMessage(
            chat: chat,
            text: text,
            order: CryptoCoreLockOrder.ofText(text),
          );
  }

  /// What to say about a message or chat file no chat could place. The
  /// core tells a well-formed protected one it has no key for (too old,
  /// already opened here, or meant for someone else) from a broken one;
  /// that is read from the clear header, never authenticated, so the words
  /// stay neutral and name nobody. Only what does not even decode is
  /// "damaged".
  static OpenProblem _unplacedOr(CryptoCorePeek peek) =>
      peek.isUnplaced ? OpenProblem.unplaced : OpenProblem.damaged;

  /// A message the core could not place: a protected message that was
  /// already opened names no chat any more (its key is gone, `PQ_LAYER.md`
  /// §9.6), so this phone's own history says whether it was opened here.
  /// Anything else is [otherwise].
  Future<Recognition> _alreadyOpenedOr(
    String blob,
    OpenProblem otherwise,
  ) async {
    final chatId = await messageDataRepository.chatIdOfOpenedMessage(blob);
    final chat =
        chatId == null ? null : await chatRepository.getChatById(chatId);
    return chat == null
        ? RecognisedProblem(otherwise)
        : RecognisedProblem(OpenProblem.alreadyOpened, chat: chat);
  }

  /// A chat file the core could not place: a protected file (`0x0A`)
  /// already received names no chat any more (its outer key is spent), so
  /// the containers this phone kept say whether it was received here — the
  /// same bytes as one of them (security analysis round 1, 2026-12-21).
  /// Anything else is [otherwise].
  Future<Recognition> _alreadyReceivedFileOr(
    String filePath,
    OpenProblem otherwise,
  ) async {
    try {
      for (final chatId in await connectedChatIds()) {
        final kept =
            await messageDataRepository.getReceivedFilePathsForChat(chatId);
        for (final storedPath in kept) {
          if (await _sameFile(filePath, userFileStore.resolve(storedPath))) {
            final chat = await chatRepository.getChatById(chatId);
            if (chat == null) continue;
            return RecognisedProblem(OpenProblem.alreadyOpened, chat: chat);
          }
        }
      }
    } catch (error) {
      logger.w('OPEN: kept files could not be compared: $error');
    }
    return RecognisedProblem(otherwise);
  }

  /// Bytes compared to tell a re-chosen container: its start (header,
  /// random nonce prefix, first chunk) and its end. Containers are
  /// ciphertext, so equal length and equal ends mean the same file.
  static const _compareSpan = 64 * 1024;

  static Future<bool> _sameFile(String a, String b) async {
    final fileA = File(a);
    final fileB = File(b);
    if (!await fileB.exists()) return false;
    final length = await fileA.length();
    if (length != await fileB.length()) return false;
    final readA = await fileA.open();
    final readB = await fileB.open();
    try {
      final starts = [
        0,
        if (length > _compareSpan) length - _compareSpan,
      ];
      for (final start in starts) {
        final count = (length - start).clamp(0, _compareSpan);
        await readA.setPosition(start);
        await readB.setPosition(start);
        final bytesA = await readA.read(count);
        final bytesB = await readB.read(count);
        if (bytesA.length != bytesB.length) return false;
        for (var i = 0; i < bytesA.length; i++) {
          if (bytesA[i] != bytesB[i]) return false;
        }
      }
      return true;
    } finally {
      await readA.close();
      await readB.close();
    }
  }

  Future<List<String>> connectedChatIds() async {
    try {
      final chats = await chatRepository.getAllChats();
      return [
        for (final chat in chats)
          if (chat.setupStatus == ChatSetupStatus.connected) chat.chatId,
      ];
    } catch (error) {
      logger.w('OPEN: could not read the people: $error');
      return const [];
    }
  }

  /// Received rows that can hold every item still inside the core's window: an
  /// item is refused once more than [CryptoCoreLockOrder.maxBehind] newer
  /// ones were accepted, so whatever was accepted after the oldest one in
  /// the window fits twice into it.
  static const _receivedRowsInWindow = 2 * (CryptoCoreLockOrder.maxBehind + 1);

  /// Whether opening the items at [opening] now would put something older
  /// from [chat], which is neither among them nor received yet, out of reach
  /// for good ([CryptoCoreLockOrder.losesSkipped], with what it cannot see).
  /// [alreadyOpening]: what a run that goes on will have opened by then.
  Future<bool> losesOlder(
    ChatGeneralData chat,
    Iterable<CryptoCoreLockOrder?> opening, {
    Iterable<CryptoCoreLockOrder?> alreadyOpening = const [],
  }) async {
    final orders = opening.whereType<CryptoCoreLockOrder>().toList();
    if (orders.isEmpty) return false;
    final received = alreadyOpening.whereType<CryptoCoreLockOrder>().toList();
    try {
      final rows = await messageDataRepository.newestReceived(
        chat.chatId,
        limit: _receivedRowsInWindow,
      );
      for (final (:isFile, :stored) in rows) {
        final order = isFile
            ? await CryptoCoreLockOrder.ofFile(userFileStore.resolve(stored))
            : CryptoCoreLockOrder.ofText(stored);
        if (order != null) received.add(order);
      }
    } catch (error) {
      // Without the history the warning is the careful one: everything
      // before these files counts as missing.
      logger.w('OPEN: the last received items could not be read: $error');
    }
    return CryptoCoreLockOrder.losesSkipped(
      received: received,
      opening: orders,
    );
  }

  /// Which of [replies] to one waiting invite rival each other: two or more
  /// different ones that really answer it (the core's read-only check), so
  /// someone else may have answered it too. A forged or broken one rivals
  /// nothing.
  Future<List<RecognisedReply>> rivalReplies(
    List<RecognisedReply> replies,
  ) async {
    String compact(RecognisedReply reply) =>
        reply.acceptance.replaceAll(RegExp(r'\s'), '');
    final rivals = <RecognisedReply>[];
    final chatIds = {for (final reply in replies) reply.chat.chatId};
    for (final chatId in chatIds) {
      final ofChat = [
        for (final reply in replies)
          if (reply.chat.chatId == chatId) reply,
      ];
      if (ofChat.map(compact).toSet().length < 2) continue;
      final valid = <RecognisedReply>[];
      for (final reply in ofChat) {
        final res = await cryptoCoreService.checkAcceptance(
          chatId: chatId,
          acceptance: reply.acceptance,
        );
        if (res is CryptoCoreSuccess<void>) valid.add(reply);
      }
      if (valid.map(compact).toSet().length > 1) rivals.addAll(valid);
    }
    return rivals;
  }
}
