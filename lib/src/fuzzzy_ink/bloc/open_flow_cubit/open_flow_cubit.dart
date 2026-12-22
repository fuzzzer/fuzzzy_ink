import 'dart:async';
import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:path/path.dart' as path;

part 'open_flow_state.dart';

/// Open (DESIGN.md section 4.8): whatever arrives — a paste, a chosen file,
/// a tapped message link — is first recognised by the core's peek, which
/// spends nothing (`PROTOCOL.md` §7.4), then goes where it belongs. A message
/// that came by link waits for the person's Open before anything is spent
/// (security review 2026-10-26):
///
/// - an invite or a reply leaves for the adding-a-person flow ([OpenRoute]);
/// - a message is opened on its person's session and sealed into their
///   history, as the chat did; a chat file joins the app's one receive queue
///   ([FileProcessingCubit] for receiving), which keeps the locked container
///   and its key and never the plain file;
/// - a password item asks for its password (Basics);
/// - everything else is one "can't open" problem with one fact and one way on.
class OpenFlowCubit extends Cubit<OpenFlowState> {
  OpenFlowCubit({
    required this.cryptoCoreService,
    required this.chatRepository,
    required this.messageDataRepository,
    required this.userFileStore,
    required this.receiveQueue,
    required this.pendingWork,
  }) : super(const OpenFlowState());

  final CryptoCoreService cryptoCoreService;
  final ChatGeneralDataListRepository chatRepository;
  final MessageDataRepository messageDataRepository;
  final UserFileStore userFileStore;

  /// Opens messages so that none is lost before its history row exists.
  final PendingWorkRepository pendingWork;

  /// The app's file queue for receiving from people (provided app-wide).
  final FileProcessingCubit<FileDecryptionOption> receiveQueue;

  StreamSubscription<FileProcessingState>? _queueSubscription;
  StreamSubscription<NewMessageAdded>? _rowSubscription;
  StreamSubscription<FileProcessingProgress>? _passwordFileSubscription;
  FileProcessingHandler? _passwordFileHandler;
  String? _plainCopy;

  /// A `.fuzz` text file another app handed over, already read: kept until
  /// Open used or left it, so a lock in between keeps it for the unlock
  /// ([FuzzyLinkHandler.keepWaitingFileAtLock]).
  String? _arrivedCopy;

  /// Opens [request]. Anything already shown is left first.
  Future<void> open(OpenRequest request) async {
    if (state.phase.isBusy) return;
    await _dropPlainCopy();
    await _dropArrivedCopy();
    emit(const OpenFlowState(phase: OpenPhase.reading));

    switch (request) {
      case OpenPastedText(:final text):
        await _openText(text.trim());
      case OpenChosenFile(:final filePath):
        await _openFile(filePath);
      case OpenArrivedFile(:final filePath):
        await _openFile(filePath, arrived: true);
      case OpenMessageLink(:final encryptedMessage):
        await _recogniseLinkedMessage('$fuzzIdentificator$encryptedMessage');
    }
  }

  /// A message link: recognised by the peek (nothing spent, nothing kept),
  /// then "Open the message from {name}?" — the message is opened only by
  /// [confirmOpen]. A link that holds anything but a message for one of the
  /// person's people opens nothing.
  Future<void> _recogniseLinkedMessage(String blob) async {
    if (blob.length > maxPastedLength) return _problem(OpenProblem.tooLong);
    final res = await cryptoCoreService.peekPasted(
      text: blob,
      chatIds: await _connectedChatIds(),
    );
    if (res is CryptoCoreFailure<CryptoCorePeek>) {
      return _problem(OpenProblem.failed);
    }
    final peek = (res as CryptoCoreSuccess<CryptoCorePeek>).data;
    final chatId = peek.chatId;
    if (peek.kind == CryptoCorePeekKind.newerVersion) {
      return _problem(OpenProblem.newerApp);
    }
    if (peek.kind != CryptoCorePeekKind.message) {
      return _problem(OpenProblem.damaged);
    }
    if (chatId == null) {
      return _alreadyOpenedOr(
        blob,
        peek.isUnplaced ? OpenProblem.unplaced : OpenProblem.notFromYourPeople,
      );
    }
    final chat = await chatRepository.getChatById(chatId);
    if (chat == null || chat.setupStatus != ChatSetupStatus.connected) {
      return _problem(OpenProblem.notFromYourPeople);
    }
    if (isClosed) return;
    emit(
      OpenFlowState(
        phase: OpenPhase.confirmMessage,
        chat: chat,
        pendingMessage: blob,
      ),
    );
  }

  /// The person tapped Open on a message (or a person's file) that came by
  /// link or from another app: only now is it opened (its key spent).
  Future<void> confirmOpen() async {
    final chat = state.chat;
    final blob = state.pendingMessage;
    final filePath = state.pendingFilePath;
    if (state.phase != OpenPhase.confirmMessage || chat == null) return;
    if (blob != null) {
      emit(const OpenFlowState(phase: OpenPhase.reading));
      await _dropArrivedCopy();
      await _openMessage(chatId: chat.chatId, blob: blob, isFromLink: true);
    } else if (filePath != null) {
      emit(const OpenFlowState(phase: OpenPhase.reading));
      _openChatFile(chat, filePath);
    }
  }

  /// Something that arrived from outside and belongs to [chat]: "Open the
  /// message (or file) from {name}?" first.
  void _askToOpen(ChatGeneralData chat, {String? text, String? filePath}) {
    if (isClosed) return;
    emit(
      OpenFlowState(
        phase: OpenPhase.confirmMessage,
        chat: chat,
        pendingMessage: text,
        pendingFilePath: filePath,
      ),
    );
  }

  /// The longest pasted text that can be a locked message: the core opens
  /// a message blob of at most 1 MiB of text plus 16 KiB
  /// (`MAX_MESSAGE_BLOB_LEN`), which is a third longer as pasted text; the
  /// rest is room for the prefix and for line breaks a messenger added.
  /// 1 485 482: also the largest text file the core reads as a message
  /// (its `MAX_TEXT_FILE_LEN`), so a paste and a shared text file have one
  /// limit.
  static const maxPastedLength = ((1 << 20) + (16 << 10)) * 4 ~/ 3 + (64 << 10);

  /// The pasted length of a message that holds exactly the longest text
  /// the core locks ([LockFlowCubit.maxTextBytes]), without its envelope:
  /// anything the core calls unreadable that is longer than this is a
  /// message over the limit, not a damaged one. The published 1.1.7 had no
  /// limit, so a partner who has not updated can send one (security
  /// analysis round 3, 2026-12-22).
  static const longestTextAsPasted = LockFlowCubit.maxTextBytes * 4 ~/ 3;

  static bool _isOverLong(String blob) =>
      blob.replaceAll(RegExp(r'\s'), '').length > longestTextAsPasted;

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

  Future<void> _openText(String pasted) async {
    if (pasted.isEmpty) return _problem(OpenProblem.notFuzzzy);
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
    if (text.length > maxPastedLength) return _problem(OpenProblem.tooLong);

    final res = await cryptoCoreService.peekPasted(
      text: text,
      chatIds: await _connectedChatIds(),
    );
    if (res is CryptoCoreFailure<CryptoCorePeek>) {
      return _problem(OpenProblem.failed);
    }
    await _route((res as CryptoCoreSuccess<CryptoCorePeek>).data, text: text);
  }

  Future<void> _openFile(String filePath, {bool arrived = false}) async {
    final res = await cryptoCoreService.peekFile(
      inputPath: filePath,
      chatIds: await _connectedChatIds(),
    );
    if (res is CryptoCoreFailure<CryptoCorePeek>) {
      return _problem(OpenProblem.failed);
    }
    final peek = (res as CryptoCoreSuccess<CryptoCorePeek>).data;
    // A locked text saved as a file that is longer than any message: the
    // same words as for a paste, not "this isn't from Fuzzzy Ink".
    if (peek.kind == CryptoCorePeekKind.notFuzzzy &&
        await _isOverLongTextFile(filePath)) {
      return _problem(OpenProblem.tooLong);
    }
    if (peek.isTextFile) {
      String text;
      try {
        text = (await File(filePath).readAsString()).trim();
      } on FileSystemException {
        return _problem(OpenProblem.failed);
      }
      if (arrived) {
        _arrivedCopy = filePath;
      } else {
        await userFileStore.discardPickedCopy(filePath);
      }
      return _route(peek, text: text, arrived: arrived);
    }
    await _route(peek, filePath: filePath, arrived: arrived);
  }

  Future<void> _route(
    CryptoCorePeek peek, {
    String? text,
    String? filePath,
    bool arrived = false,
  }) async {
    final chatId = peek.chatId;
    switch (peek.kind) {
      case CryptoCorePeekKind.invitation:
        if (chatId == null || text == null) {
          return _problem(OpenProblem.damaged);
        }
        final chat = await chatRepository.getChatById(chatId);
        if (chat == null) return _leave(OpenRouteInvite(text));
        // This phone made it, or already answered it.
        return chat.setupStatus == ChatSetupStatus.invited
            ? _problem(OpenProblem.ownInvite)
            : _problem(OpenProblem.alreadyConnected, chat: chat);
      case CryptoCorePeekKind.acceptance:
        if (chatId == null || text == null) {
          return _problem(OpenProblem.damaged);
        }
        final chat = await chatRepository.getChatById(chatId);
        if (chat == null) return _problem(OpenProblem.notFromYourPeople);
        if (chat.setupStatus != ChatSetupStatus.connected) {
          return _leave(
            OpenRouteReply(chat: chat, acceptance: text, arrived: arrived),
          );
        }
        // The same reply again is harmless. Another one means someone else
        // answered the invite too — but only if the core finds it really
        // answers this chat's invite; anything else is just damaged
        // (security review 2026-10-26).
        final isSame = await chatRepository.isPairedAcceptance(chatId, text);
        if (isSame) return _problem(OpenProblem.alreadyConnected, chat: chat);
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
          return _leave(OpenRouteSecondReply(chat));
        }
        return (checkRes as CryptoCoreFailure<void>).type ==
                CryptoCoreFailureType.unprotected
            ? _problem(OpenProblem.downgradedReply, chat: chat)
            : _problem(OpenProblem.damaged);
      case CryptoCorePeekKind.message:
        if (text == null) return _problem(OpenProblem.damaged);
        if (chatId == null) {
          return _alreadyOpenedOr(text, _unplacedOr(peek));
        }
        if (arrived) {
          final chat = await chatRepository.getChatById(chatId);
          if (chat == null || chat.setupStatus != ChatSetupStatus.connected) {
            return _problem(OpenProblem.notFromYourPeople);
          }
          return _askToOpen(chat, text: text);
        }
        return _openMessage(chatId: chatId, blob: text, isFromLink: false);
      case CryptoCorePeekKind.chatFile:
        if (filePath == null) return _problem(OpenProblem.damaged);
        if (chatId == null) {
          return _alreadyReceivedFileOr(filePath, _unplacedOr(peek));
        }
        final chat = await chatRepository.getChatById(chatId);
        if (chat == null) return _problem(OpenProblem.notFromYourPeople);
        if (arrived) return _askToOpen(chat, filePath: filePath);
        return _openChatFile(chat, filePath);
      case CryptoCorePeekKind.passwordText:
        if (text == null) return _problem(OpenProblem.damaged);
        return _askPassword(PendingPasswordItem.text(text));
      case CryptoCorePeekKind.passwordFile:
        if (filePath == null) return _problem(OpenProblem.damaged);
        return _askPassword(PendingPasswordItem.file(filePath));
      case CryptoCorePeekKind.newerVersion:
        return _problem(OpenProblem.newerApp);
      case CryptoCorePeekKind.notFuzzzy:
        return _problem(OpenProblem.notFuzzzy);
      case CryptoCorePeekKind.damaged:
        return _problem(OpenProblem.damaged);
    }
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
  Future<void> _alreadyOpenedOr(String blob, OpenProblem otherwise) async {
    final chatId = await messageDataRepository.chatIdOfOpenedMessage(blob);
    final chat =
        chatId == null ? null : await chatRepository.getChatById(chatId);
    if (chat == null) return _problem(otherwise);
    return _problem(OpenProblem.alreadyOpened, chat: chat);
  }

  /// A chat file the core could not place: a protected file (`0x0A`)
  /// already received names no chat any more (its outer key is spent), so
  /// the containers this phone kept say whether it was received here — the
  /// same bytes as one of them (security analysis round 1, 2026-12-21).
  /// Anything else is [otherwise].
  Future<void> _alreadyReceivedFileOr(
    String filePath,
    OpenProblem otherwise,
  ) async {
    try {
      for (final chatId in await _connectedChatIds()) {
        final kept =
            await messageDataRepository.getReceivedFilePathsForChat(chatId);
        for (final storedPath in kept) {
          if (await _sameFile(filePath, userFileStore.resolve(storedPath))) {
            final chat = await chatRepository.getChatById(chatId);
            if (chat == null) continue;
            return _problem(OpenProblem.alreadyOpened, chat: chat);
          }
        }
      }
    } catch (error) {
      logger.w('OPEN: kept files could not be compared: $error');
    }
    return _problem(otherwise);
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

  /// A message for a known chat: the core opens it on its session and, in
  /// the same write that spends its key, keeps the text sealed for this
  /// phone's history; the row is written from that seal and then
  /// acknowledged ([PendingWorkRepository]). The text is shown even when
  /// the row could not be written now: the core keeps it, and the next
  /// unlock writes the row.
  Future<void> _openMessage({
    required String chatId,
    required String blob,
    required bool isFromLink,
  }) async {
    final chat = await chatRepository.getChatById(chatId);
    if (chat == null || chat.setupStatus != ChatSetupStatus.connected) {
      return _problem(OpenProblem.notFromYourPeople);
    }

    final opened = await pendingWork.openText(chatId: chatId, blob: blob);
    final failure = opened.failure;
    if (failure != null) {
      return _problem(
        switch (failure) {
          CryptoCoreFailureType.replay => OpenProblem.alreadyOpened,
          CryptoCoreFailureType.tooOld => OpenProblem.tooOld,
          CryptoCoreFailureType.newerVersion => OpenProblem.newerApp,
          CryptoCoreFailureType.unprotected => OpenProblem.unprotected,
          CryptoCoreFailureType.storeLocked ||
          CryptoCoreFailureType.io ||
          CryptoCoreFailureType.internal =>
            OpenProblem.failed,
          // The core refuses a message over its length limit this way,
          // before anything is spent: said as "too long", never as "cut
          // off, ask them to send it again" (the same message would come).
          CryptoCoreFailureType.unsupportedFormat when _isOverLong(blob) =>
            OpenProblem.tooLong,
          _ => OpenProblem.damaged,
        },
        chat: chat,
      );
    }
    if (isClosed) return;
    emit(
      OpenFlowState(
        phase: OpenPhase.openedText,
        chat: chat,
        openedText: opened.text,
        historyRowId: opened.historyRowId,
      ),
    );
  }

  /// Joins the receive queue and follows this one file through it. The
  /// queue copies the container into the person's sealed folder, opens it
  /// once to prove every chunk, wipes that plain proof and writes the row
  /// with the container's sealed key; Open and Save here open it again.
  void _openChatFile(ChatGeneralData chat, String filePath) {
    emit(
      OpenFlowState(
        phase: OpenPhase.working,
        chat: chat,
        workingName: path.basename(filePath),
      ),
    );

    String? storedPath;
    _rowSubscription = messageDataRepository.newMessageUpdates.listen((added) {
      final row = added.message;
      if (row.chatId != chat.chatId || row.isSent) return;
      if (row.type != MessageType.file) return;
      if (storedPath == null || row.encryptedMessage != storedPath) return;
      if (isClosed || state.openedFile == null) return;
      emit(
        state.copyWith(
          historyRowId: row.id,
          openedFile: state.openedFile!.withKeptRow(row),
        ),
      );
    });

    _queueSubscription = receiveQueue.stream.listen((queue) {
      if (isClosed) return;
      if (queue.currentProcessingFile?.inputFilePath == filePath &&
          state.phase == OpenPhase.working) {
        emit(state.copyWith(progress: queue.progress));
      }
      final finished = queue.processedFiles
          .where((done) => done.inputFilePath == filePath)
          .firstOrNull;
      if (finished == null) return;

      unawaited(_queueSubscription?.cancel());
      if (finished.status == FileProcessingStatus.completed &&
          finished.outputFilePath != null) {
        storedPath = finished.outputFilePath;
        // The queue wrote the row itself before it reported the file; when
        // it could not, the row comes with the next unlock.
        final row = MessageData(
          id: finished.historyRowId ?? 0,
          chatId: chat.chatId,
          type: MessageType.file,
          encryptedMessage: finished.outputFilePath!,
          decryptedMessage: '',
          sentAt: DateTime.now(),
          isSent: false,
          keptFileKey: finished.keptFileKey,
        );
        emit(
          OpenFlowState(
            phase: OpenPhase.openedFile,
            chat: chat,
            historyRowId: finished.historyRowId ?? state.historyRowId,
            openedFile: OpenedFile(
              name: ChatFileCubit.fileNameOf(row),
              keptRow: row,
            ),
          ),
        );
        return;
      }
      _problem(_problemOfFile(finished), chat: chat);
    });

    receiveQueue.addFilesToProcess(
      chatId: chat.chatId,
      chatName: chat.chatName,
      filePaths: [filePath],
    );
  }

  static OpenProblem _problemOfFile(FileProcessingData finished) {
    // Its key is spent but the container is kept with its sealed key: it
    // opens from the person's history.
    if (finished.keptFileKey != null) return OpenProblem.keptInHistory;
    if (finished.status == FileProcessingStatus.canceled) {
      return OpenProblem.askResend;
    }
    return switch (finished.failure?.type) {
      FileProcessingFailureType.keptInHistory => OpenProblem.keptInHistory,
      FileProcessingFailureType.alreadyUnfuzzed => OpenProblem.alreadyOpened,
      FileProcessingFailureType.tooOld => OpenProblem.tooOld,
      FileProcessingFailureType.stillArriving => OpenProblem.stillArriving,
      FileProcessingFailureType.newerApp => OpenProblem.newerApp,
      FileProcessingFailureType.unprotected => OpenProblem.unprotected,
      FileProcessingFailureType.cannotOpenAskResend ||
      FileProcessingFailureType.cancelled =>
        OpenProblem.askResend,
      FileProcessingFailureType.corrupt ||
      FileProcessingFailureType.wrongChat =>
        OpenProblem.damaged,
      _ => OpenProblem.failed,
    };
  }

  void _askPassword(PendingPasswordItem item) {
    emit(OpenFlowState(phase: OpenPhase.password, pendingPassword: item));
  }

  /// Opens the waiting password item with [password]. A wrong one keeps the
  /// screen and says so; nothing is kept in any history.
  Future<void> openWithPassword(String password) async {
    final item = state.pendingPassword;
    if (state.phase != OpenPhase.password || item == null || state.isBusy) {
      return;
    }
    if (password.isEmpty) {
      emit(state.copyWith(isPasswordWrong: true));
      return;
    }
    emit(state.copyWith(isBusy: true, isPasswordWrong: false));

    final text = item.text;
    if (text != null) {
      final res = await cryptoCoreService.passwordOpenText(
        password: password,
        blob: text,
      );
      if (isClosed) return;
      if (res is CryptoCoreFailure<String>) {
        if (res.type == CryptoCoreFailureType.wrongPassword) {
          emit(state.copyWith(isBusy: false, isPasswordWrong: true));
          return;
        }
        return _problem(
          res.type == CryptoCoreFailureType.newerVersion
              ? OpenProblem.newerApp
              : OpenProblem.damaged,
        );
      }
      emit(
        OpenFlowState(
          phase: OpenPhase.openedText,
          openedText: (res as CryptoCoreSuccess<String>).data,
        ),
      );
      return;
    }

    await _openPasswordFile(item.filePath!, password);
  }

  /// A password file opens into one hand-off copy, kept only while it is on
  /// screen (wiped when Open is left or closed, and at every launch).
  Future<void> _openPasswordFile(String filePath, String password) async {
    final base = path.basename(filePath);
    const suffix = '.$fuzzedFileIdentificator';
    final name = base.endsWith(suffix) && base.length > suffix.length
        ? base.substring(0, base.length - suffix.length)
        : base;
    final outputPath = await userFileStore.newHandoffPath(name);
    final res = await cryptoCoreService.decryptFileWithPassword(
      password: password,
      inputPath: filePath,
      outputPath: outputPath,
    );
    if (isClosed) return;
    if (res is CryptoCoreFailure<FileProcessingHandler>) {
      await userFileStore.wipe(outputPath);
      return _problem(OpenProblem.failed);
    }
    final pending = state.pendingPassword;
    emit(
      OpenFlowState(
        phase: OpenPhase.working,
        workingName: name,
        pendingPassword: pending,
      ),
    );
    final handler = (res as CryptoCoreSuccess<FileProcessingHandler>).data;
    _passwordFileHandler = handler;
    _passwordFileSubscription = handler.progressStream.listen((event) async {
      if (isClosed) return;
      if (event.isCancelled) {
        _passwordFileHandler = null;
        await userFileStore.wipe(outputPath);
        _askPassword(pending!);
        return;
      }
      final error = event.errorMessage;
      if (error != null) {
        _passwordFileHandler = null;
        await userFileStore.wipe(outputPath);
        if (isClosed) return;
        if (error == CryptoCoreFailureType.wrongPassword.name) {
          emit(
            OpenFlowState(
              phase: OpenPhase.password,
              pendingPassword: pending,
              isPasswordWrong: true,
            ),
          );
          return;
        }
        return _problem(
          error == CryptoCoreFailureType.newerVersion.name
              ? OpenProblem.newerApp
              : OpenProblem.damaged,
        );
      }
      if (event.isComplete) {
        _passwordFileHandler = null;
        _plainCopy = outputPath;
        await userFileStore.discardPickedCopy(filePath);
        if (isClosed) return;
        emit(
          OpenFlowState(
            phase: OpenPhase.openedFile,
            openedFile: OpenedFile(name: name, plainPath: outputPath),
          ),
        );
        return;
      }
      emit(state.copyWith(progress: event.progress));
    });
  }

  /// Stops a file that is opening.
  void cancel() {
    if (state.phase != OpenPhase.working) return;
    final handler = _passwordFileHandler;
    if (handler != null) {
      handler.cancel();
    } else {
      receiveQueue.cancelFile();
    }
  }

  /// Back to "Open what you got".
  Future<void> startOver() async {
    if (state.phase == OpenPhase.working) return;
    await _dropPlainCopy();
    await _dropArrivedCopy();
    await _queueSubscription?.cancel();
    await _rowSubscription?.cancel();
    if (!isClosed) emit(const OpenFlowState());
  }

  /// The page has followed [OpenFlowState.route].
  void routeTaken() {
    if (state.route != null) emit(const OpenFlowState());
  }

  Future<List<String>> _connectedChatIds() async {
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

  void _leave(OpenRoute route) {
    if (isClosed) return;
    emit(OpenFlowState(route: route));
  }

  void _problem(OpenProblem problem, {ChatGeneralData? chat}) {
    if (isClosed) return;
    emit(OpenFlowState(phase: OpenPhase.problem, problem: problem, chat: chat));
  }

  Future<void> _dropPlainCopy() async {
    final copy = _plainCopy;
    _plainCopy = null;
    if (copy != null) await userFileStore.wipe(copy);
  }

  Future<void> _dropArrivedCopy() async {
    final copy = _arrivedCopy;
    _arrivedCopy = null;
    if (copy != null) await userFileStore.discardPickedCopy(copy);
  }

  @override
  Future<void> close() async {
    _passwordFileHandler?.cancel();
    await _queueSubscription?.cancel();
    await _rowSubscription?.cancel();
    await _passwordFileSubscription?.cancel();
    await _dropPlainCopy();
    await _dropArrivedCopy();
    // A person's file another app handed over and still waiting for Open
    // ("Not now", or Open closed): its hand-off copy goes.
    final waitingFile =
        state.phase == OpenPhase.confirmMessage ? state.pendingFilePath : null;
    if (waitingFile != null) {
      await userFileStore.discardPickedCopy(waitingFile);
    }
    return super.close();
  }
}
