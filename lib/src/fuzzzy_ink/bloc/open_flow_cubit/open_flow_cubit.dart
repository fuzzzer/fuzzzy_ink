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
///   history, as the chat did; a file from a person, or with a password
///   (Basics, asked first), is opened by the app's queue ([FileQueueCubit]),
///   which goes on when this page closes. It is followed here to its result
///   screen; one that joins others from the same person is left to the queue's
///   screen ([OpenPhase.files]);
/// - everything else is one "can't open" problem with one fact and one way on.
class OpenFlowCubit extends Cubit<OpenFlowState> {
  OpenFlowCubit({
    required this.cryptoCoreService,
    required this.chatRepository,
    required this.userFileStore,
    required this.queue,
    required this.recognition,
    this.pageChatId,
  }) : super(const OpenFlowState()) {
    // It shows the text of a message the queue opened.
    queue.watch();
  }

  final CryptoCoreService cryptoCoreService;
  final ChatGeneralDataListRepository chatRepository;
  final UserFileStore userFileStore;

  /// Says what arrived, and spends nothing.
  final RecognitionRepository recognition;

  /// Opens the files (provided app-wide).
  final FileQueueCubit queue;

  /// Whose page Open was opened from; null for Home.
  final String? pageChatId;

  /// The one file followed here, by its [ListedFile.id].
  String? _followedId;
  FileRun? _run;
  StreamSubscription<FileQueueState>? _queueStates;

  /// A `.fuzz` text file another app handed over, already read: kept until
  /// Open used or left it, so a lock in between keeps it for the unlock
  /// ([FuzzyLinkHandler.keepWaitingFileAtLock]).
  String? _arrivedCopy;

  /// Opens [request]. Anything already shown is left first.
  Future<void> open(OpenRequest request) async {
    if (state.phase.isBusy) return;
    await _dismissFollowed();
    await _dropArrivedCopy();
    emit(const OpenFlowState(phase: OpenPhase.reading));

    switch (request) {
      case OpenPastedText(:final text):
        await _place(await recognition.recogniseText(text.trim()));
      case OpenChosenFile(:final filePath):
        await _openFile(filePath);
      case OpenArrivedFile(:final filePath):
        await _openFile(filePath, arrived: true);
      case OpenMessageLink(:final encryptedMessage):
        // "Open the message from {name}?" first; opened by [confirmOpen].
        await _place(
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
    await _dismissFollowed();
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
    final hasAsked = state.isOlderMissing;
    emit(const OpenFlowState(phase: OpenPhase.reading));
    if (blob != null) {
      await _openMessage(chat, blob, evenIfOlderIsMissing: hasAsked);
      // Asked once more: it still waits.
      if (state.phase != OpenPhase.confirmMessage) await _dropArrivedCopy();
    } else if (filePath != null) {
      await _openChatFile(chat, filePath, evenIfOlderIsMissing: hasAsked);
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
    await _place(found, arrived: arrived);
  }

  /// Takes what was recognised where it belongs. [arrived]: nobody here chose
  /// it, so nothing is spent before the person's Open or Connect. The same
  /// question comes first when something older is missing that would be lost
  /// ([RecognitionRepository.losesOlder]). What the queue is opening from that
  /// person, or will, is not missing: this one joins it, in its place.
  Future<void> _place(Recognition found, {bool arrived = false}) async {
    switch (found) {
      case RecognisedMessage(:final chat, :final text, :final order):
        final isOlderMissing = await _losesOlder(chat, order);
        if (arrived || isOlderMissing) {
          return _askToOpen(chat, text: text, isOlderMissing: isOlderMissing);
        }
        return _openMessage(chat, text);
      case RecognisedChatFile(:final chat, :final filePath, :final order):
        final isOlderMissing = await _losesOlder(chat, order);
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

  Future<bool> _losesOlder(ChatGeneralData chat, CryptoCoreLockOrder? order) =>
      recognition.losesOlder(
        chat,
        [order],
        alreadyOpening: queue.ordersGoingFrom(chat.chatId),
      );

  /// A message from [chat]. The core opens it on its session and, in the same
  /// write that spends its key, keeps the text sealed for this phone's history;
  /// the row is written from that seal and then acknowledged
  /// ([PendingWorkRepository]). The text is shown even when the row could not
  /// be written now: the core keeps it, and the next unlock writes the row.
  Future<void> _openMessage(
    ChatGeneralData chat,
    String blob, {
    bool evenIfOlderIsMissing = false,
  }) =>
      _openFromPerson(
        chat,
        IncomingFile(
          filePath: '',
          key: 'message:$blob',
          recognition: RecognisedMessage(
            chat: chat,
            text: blob,
            order: CryptoCoreLockOrder.ofText(blob),
          ),
        ),
        evenIfOlderIsMissing: evenIfOlderIsMissing,
      );

  /// A file from [chat]. The queue keeps the container in the person's sealed
  /// folder with its sealed key, wipes the plain proof and writes the row; Open
  /// and Save here open it again.
  Future<void> _openChatFile(
    ChatGeneralData chat,
    String filePath, {
    bool evenIfOlderIsMissing = false,
  }) async =>
      _openFromPerson(
        chat,
        IncomingFile(
          filePath: filePath,
          key: await recognition.keyOf(filePath),
          recognition: RecognisedChatFile(
            chat: chat,
            filePath: filePath,
            order: await CryptoCoreLockOrder.ofFile(filePath),
          ),
        ),
        evenIfOlderIsMissing: evenIfOlderIsMissing,
      );

  /// The queue opens everything people sent, because it looks for older things
  /// that would be lost right before it spends a key. While it is opening
  /// others from [chat], this one joins them in its place and the queue's
  /// screen shows it; otherwise it is followed here. Answers once a message has
  /// ended; a file takes longer.
  Future<void> _openFromPerson(
    ChatGeneralData chat,
    IncomingFile item, {
    required bool evenIfOlderIsMissing,
  }) async {
    final known = await chatRepository.getChatById(chat.chatId);
    if (isClosed) return userFileStore.discardPickedCopy(item.filePath);
    if (known == null || known.setupStatus != ChatSetupStatus.connected) {
      return _problem(OpenProblem.notFromYourPeople);
    }
    // One that was stopped to ask is in the queue already.
    final file = _followed() ?? ListedFile(item);
    final isJoining = queue.isGoing(FileRunKind.opening, chat.chatId);
    final isMessage = item.recognition is RecognisedMessage;
    if (!isMessage && !isJoining) {
      emit(
        OpenFlowState(
          phase: OpenPhase.working,
          chat: chat,
          workingName: path.basename(item.filePath),
        ),
      );
    }
    final given = queue.open(
      [file],
      placedOn: pageChatId,
      isFollowed: !isJoining,
      evenIfOlderIsMissing: {if (evenIfOlderIsMissing) chat.chatId},
    );
    if (isJoining) {
      _followedId = null;
      return _listFiles(const []);
    }
    _follow(given);
    if (!isMessage) return;
    await given.ended;
    _followFile(queue.state);
    // The store locked before the app said so: the queue is empty.
    if (!isClosed && state.phase == OpenPhase.reading) {
      _problem(OpenProblem.failed, chat: chat);
    }
  }

  ListedFile? _followed() =>
      queue.state.files.firstWhereOrNull((file) => file.id == _followedId);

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

  void _follow(GivenFiles given) {
    final id = _followedId = given.ids.single;
    _run = queue.state.files.firstWhere((file) => file.id == id).run;
    unawaited(_queueStates?.cancel());
    _queueStates = queue.stream.listen(_followFile);
  }

  /// The one file: its progress, then its result, and the history row when it
  /// could not be written at once.
  void _followFile(FileQueueState queued) {
    if (isClosed) return;
    final file =
        queued.files.firstWhereOrNull((file) => file.id == _followedId);
    if (file == null) return;
    if (file.isGoing) {
      if (state.phase != OpenPhase.working) return;
      final progress = queued.runs[_run]!.progress;
      if (progress == state.progress) return;
      return emit(state.copyWith(progress: progress));
    }
    final password = state.pendingPassword;
    switch (file.outcome) {
      case FileWasOpened(:final opened, :final chat, :final historyRowId):
        if (identical(opened, state.openedFile)) return;
        emit(
          OpenFlowState(
            phase: OpenPhase.openedFile,
            chat: chat,
            openedFile: opened,
            historyRowId: historyRowId,
          ),
        );
      case MessageWasOpened(:final text?, :final chat, :final historyRowId):
        if (state.phase == OpenPhase.openedText) return;
        emit(
          OpenFlowState(
            phase: OpenPhase.openedText,
            chat: chat,
            openedText: text,
            historyRowId: historyRowId,
          ),
        );
      case FileDidNotOpen(:final problem, :final chat):
        unawaited(_dismissFollowed());
        _problem(problem, chat: chat);
      case _ when file.tryAgain != null:
        unawaited(_dismissFollowed());
        _problem(file.tryAgain!, chat: file.sender);
      case _ when file.file.setback != null:
        unawaited(_dismissFollowed());
        _problem(OpenProblem.failed, chat: state.chat);
      case _
          when state.phase == OpenPhase.password ||
              state.phase == OpenPhase.confirmMessage:
        return;
      case _ when file.wouldLoseOlder:
        // The queue looked once more and spent nothing: asked again, now with
        // the warning, for the same file in the queue.
        _askToOpen(
          file.sender!,
          isOlderMissing: true,
          text: switch (file.recognition) {
            RecognisedMessage(:final text) => text,
            _ => null,
          },
          filePath: switch (file.recognition) {
            RecognisedChatFile(:final filePath) => filePath,
            _ => null,
          },
        );
      case _ when password != null:
        // Stopped, or the password does not fit: asked again, for the same
        // file in the queue.
        emit(
          OpenFlowState(
            phase: OpenPhase.password,
            pendingPassword: password,
            isPasswordWrong: file.isPasswordWrong,
          ),
        );
      case _:
        // Stopped before its key was spent: nothing to say, back to the
        // choice.
        unawaited(_dismissFollowed());
        emit(const OpenFlowState());
    }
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

    await _openPasswordFile(item, password);
  }

  /// The queue opens a password file into one hand-off copy, which goes with
  /// this page ([_dismissFollowed]), at a lock and at every launch.
  Future<void> _openPasswordFile(
    PendingPasswordItem item,
    String password,
  ) async {
    final filePath = item.filePath!;
    // One the last password did not fit is in the queue already.
    final file = _followed() ??
        ListedFile(
          IncomingFile(
            filePath: filePath,
            key: await recognition.keyOf(filePath),
            recognition: RecognisedPasswordItem(item),
          ),
        );
    if (isClosed) return;
    emit(
      OpenFlowState(
        phase: OpenPhase.working,
        workingName: UserFileNames.withoutFuzz(path.basename(filePath)),
        pendingPassword: item,
      ),
    );
    _follow(queue.openWithPassword([file], password, placedOn: pageChatId));
  }

  /// Stops a file that is opening.
  void cancel() {
    if (_run case final run? when state.phase == OpenPhase.working) {
      queue.cancel(run);
    }
  }

  /// The person leaves while the file is opening: the queue goes on with it and
  /// shows how it ends, also when that is before this page is gone.
  void leaveToQueue() {
    if (!(_followed()?.isGoing ?? false) && state.phase != OpenPhase.working) {
      return;
    }
    _followedId = null;
    unawaited(_queueStates?.cancel());
  }

  /// More files came while the one was opening: the queue's screen shows them
  /// all.
  void addMeanwhile(List<String> filePaths) {
    if (state.phase != OpenPhase.working || filePaths.isEmpty) return;
    leaveToQueue();
    _listFiles(filePaths);
  }

  /// Back to "Open what you got".
  Future<void> startOver() async {
    if (state.phase == OpenPhase.working) return;
    await _dismissFollowed();
    await _dropArrivedCopy();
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

  /// This page showed how it ended, so the queue need not; a password file's
  /// plain copy goes too.
  Future<void> _dismissFollowed() async {
    final id = _followedId;
    _followedId = null;
    unawaited(_queueStates?.cancel());
    if (id != null) await queue.dismiss([id]);
  }

  Future<void> _dropArrivedCopy() async {
    final copy = _arrivedCopy;
    _arrivedCopy = null;
    if (copy != null) await userFileStore.discardPickedCopy(copy);
  }

  @override
  Future<void> close() async {
    leaveToQueue();
    await _dismissFollowed();
    queue.stopWatching();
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
