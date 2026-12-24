import 'dart:async';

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
    required this.recognition,
  }) : super(const OpenFlowState());

  final CryptoCoreService cryptoCoreService;
  final ChatGeneralDataListRepository chatRepository;
  final MessageDataRepository messageDataRepository;
  final UserFileStore userFileStore;

  /// Says what arrived, and spends nothing.
  final RecognitionRepository recognition;

  /// Opens messages so that none is lost before its history row exists.
  final PendingWorkRepository pendingWork;

  /// The app's file queue for receiving from people (provided app-wide).
  final FileProcessingCubit<FileDecryptionOption> receiveQueue;

  StreamSubscription<FileProcessingState>? _queueSubscription;
  StreamSubscription<NewMessageAdded>? _rowSubscription;
  StreamSubscription<FileProcessingProgress>? _passwordFileSubscription;
  FileProcessingHandler? _passwordFileHandler;

  /// This flow's entry in [receiveQueue].
  int? _queuedId;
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
        await _follow(await recognition.recogniseText(text.trim()));
      case OpenChosenFile(:final filePath):
        await _openFile(filePath);
      case OpenArrivedFile(:final filePath):
        await _openFile(filePath, arrived: true);
      case OpenMessageLink(:final encryptedMessage):
        // "Open the message from {name}?" first; opened by [confirmOpen].
        await _follow(
          await recognition.recogniseLinkedMessage(
            '$fuzzIdentificator$encryptedMessage',
          ),
          arrived: true,
        );
    }
  }

  /// What the person chose or dropped on Open. One locked thing opens at
  /// once, as [open] does. Several files, or one Open cannot open (an
  /// ordinary file, a folder, one that is gone), are listed first
  /// ([OpenPhase.files]): what can be opened, what can be locked instead, and
  /// what cannot be used and why.
  Future<void> openFiles(List<String> filePaths) async {
    if (state.phase.isBusy || filePaths.isEmpty) return;
    if (filePaths.length > 1) return _listFiles(filePaths);
    await _dropPlainCopy();
    await _dropArrivedCopy();
    emit(const OpenFlowState(phase: OpenPhase.reading));
    final file = await recognition.recogniseIncoming(filePaths.single);
    if (isClosed) return userFileStore.discardPickedCopy(file.filePath);
    if (file.recognition == null) return _listFiles(filePaths);
    await _openFile(file.filePath);
  }

  void _listFiles(List<String> filePaths) =>
      emit(OpenFlowState(phase: OpenPhase.files, filePaths: filePaths));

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
  void _askToOpen(
    ChatGeneralData chat, {
    required bool isOlderMissing,
    String? text,
    String? filePath,
  }) {
    if (isClosed) return;
    emit(
      OpenFlowState(
        phase: OpenPhase.confirmMessage,
        chat: chat,
        pendingMessage: text,
        pendingFilePath: filePath,
        isOlderMissing: isOlderMissing,
      ),
    );
  }

  /// [RecognitionRepository.maxPastedLength].
  static const maxPastedLength = RecognitionRepository.maxPastedLength;

  /// The pasted length of a message that holds exactly the longest text
  /// the core locks ([LockFlowCubit.maxTextBytes]), without its envelope:
  /// anything the core calls unreadable that is longer than this is a
  /// message over the limit, not a damaged one. The published 1.1.7 had no
  /// limit, so a partner who has not updated can send one (security
  /// analysis round 3, 2026-12-22).
  static const longestTextAsPasted = LockFlowCubit.maxTextBytes * 4 ~/ 3;

  static bool _isOverLong(String blob) =>
      blob.replaceAll(RegExp(r'\s'), '').length > longestTextAsPasted;

  Future<void> _openFile(String filePath, {bool arrived = false}) async {
    final (:found, :isTextFile) = await recognition.recogniseFile(filePath);
    if (isTextFile) {
      if (arrived) {
        _arrivedCopy = filePath;
      } else {
        await userFileStore.discardPickedCopy(filePath);
      }
    }
    await _follow(found, arrived: arrived);
  }

  /// Takes what was recognised where it belongs. [arrived]: nobody here chose
  /// it, so nothing is spent before the person's Open or Connect. The same
  /// question comes first when something older is missing that would be lost
  /// ([RecognitionRepository.losesOlder]).
  Future<void> _follow(Recognition found, {bool arrived = false}) async {
    switch (found) {
      case RecognisedMessage(:final chat, :final text, :final order):
        final isOlderMissing = await recognition.losesOlder(chat, [order]);
        if (arrived || isOlderMissing) {
          return _askToOpen(chat, text: text, isOlderMissing: isOlderMissing);
        }
        return _openMessage(chatId: chat.chatId, blob: text, isFromLink: false);
      case RecognisedChatFile(:final chat, :final filePath, :final order):
        final isOlderMissing = await recognition.losesOlder(chat, [order]);
        if (arrived || isOlderMissing) {
          return _askToOpen(
            chat,
            filePath: filePath,
            isOlderMissing: isOlderMissing,
          );
        }
        return _openChatFile(chat, filePath);
      case RecognisedPasswordItem(:final item):
        return _askPassword(item);
      case RecognisedInvite(:final invitation):
        return _leave(OpenRouteInvite(invitation));
      case RecognisedReply(:final chat, :final acceptance):
        return _leave(
          OpenRouteReply(chat: chat, acceptance: acceptance, arrived: arrived),
        );
      case RecognisedSecondReply(:final chat):
        return _leave(OpenRouteSecondReply(chat));
      case RecognisedProblem(:final problem, :final chat):
        return _problem(problem, chat: chat);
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
      return _problem(problemOfMessage(failure, blob), chat: chat);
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

  /// What to say when the core refused the message [blob].
  static OpenProblem problemOfMessage(
    CryptoCoreFailureType failure,
    String blob,
  ) {
    return switch (failure) {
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
    };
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
      if (queue.currentProcessingFile?.id == _queuedId &&
          state.phase == OpenPhase.working) {
        emit(state.copyWith(progress: queue.progress));
      }
      final finished = queue.processedFiles
          .where((done) => done.id == _queuedId)
          .firstOrNull;
      if (finished == null) return;

      unawaited(_queueSubscription?.cancel());
      final opened = openedFileOf(finished);
      if (opened != null) {
        storedPath = finished.outputFilePath;
        emit(
          OpenFlowState(
            phase: OpenPhase.openedFile,
            chat: chat,
            historyRowId: finished.historyRowId ?? state.historyRowId,
            openedFile: opened,
          ),
        );
        return;
      }
      // Stopped before its key was spent: nothing to say, back to the choice.
      if (finished.failure?.type ==
          FileProcessingFailureType.stoppedBeforeStart) {
        emit(const OpenFlowState());
        return;
      }
      _problem(problemOfFile(finished), chat: chat);
    });

    _queuedId = receiveQueue.addFilesToProcess(
      chatId: chat.chatId,
      chatName: chat.chatName,
      filePaths: [filePath],
    ).first;
  }

  /// The opened file of a completed receive, null when it did not complete.
  /// The queue wrote its row itself before it reported the file; when it
  /// could not, the row comes with the next unlock.
  static OpenedFile? openedFileOf(FileProcessingData finished) {
    final storedPath = finished.outputFilePath;
    if (finished.status != FileProcessingStatus.completed ||
        storedPath == null) {
      return null;
    }
    final row = MessageData(
      id: finished.historyRowId ?? 0,
      chatId: finished.chatId,
      type: MessageType.file,
      encryptedMessage: storedPath,
      decryptedMessage: '',
      sentAt: DateTime.now(),
      isSent: false,
      keptFileKey: finished.keptFileKey,
    );
    return OpenedFile(name: ChatFileCubit.fileNameOf(row), keptRow: row);
  }

  /// What to say about a receive that did not complete.
  static OpenProblem problemOfFile(FileProcessingData finished) {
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
    final name = UserFileNames.withoutFuzz(path.basename(filePath));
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
      final id = _queuedId;
      if (id == null) return;
      // Still waiting behind others: it left the queue, nothing was spent.
      if (receiveQueue.cancelFiles([id]).contains(id)) {
        unawaited(_queueSubscription?.cancel());
        emit(const OpenFlowState());
      }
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
    if (_passwordFileHandler != null) UnfinishedFiles.addAtLock(1);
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
