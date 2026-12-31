import 'package:fuzzzy_ink/src/src.dart';

/// How a file on the list ended.
sealed class FileOutcome {
  const FileOutcome();
}

/// Locked, for [chat] or with a password.
class FileWasLocked extends FileOutcome {
  const FileWasLocked(this.item, {this.chat, this.isShared = false});

  final LockedItem item;
  final ChatGeneralData? chat;

  /// This very file went out through the share sheet.
  final bool isShared;
}

/// A locked file that opened; [chat] is null for one with a password.
class FileWasOpened extends FileOutcome {
  const FileWasOpened(this.opened, {this.chat, this.historyRowId});

  final OpenedFile opened;
  final ChatGeneralData? chat;
  final int? historyRowId;
}

/// A locked message (or a text with a password) that opened.
class MessageWasOpened extends FileOutcome {
  const MessageWasOpened(this.text, {this.chat, this.historyRowId});

  /// Null for one that is in [chat]'s history and that nobody was there to
  /// read: the history has it, sealed.
  final String? text;
  final ChatGeneralData? chat;
  final int? historyRowId;

  bool get isKeptInHistory => chat != null && historyRowId != null;

  MessageWasOpened withoutText() =>
      MessageWasOpened(null, chat: chat, historyRowId: historyRowId);
}

/// It was not locked, and why.
class FileWasNotLocked extends FileOutcome {
  const FileWasNotLocked(this.failure, {this.chat, this.canTryAgain = false});

  final LockFailure failure;
  final ChatGeneralData? chat;

  /// The person's own file is still there.
  final bool canTryAgain;
}

/// It did not open, and why.
class FileDidNotOpen extends FileOutcome {
  const FileDidNotOpen(this.problem, {this.chat});

  final OpenProblem problem;
  final ChatGeneralData? chat;
}

/// Where a file that was given to the app's queue stands.
enum FileTurn { waiting, running }

/// One file the app's queue ([FileQueueCubit]) was given: ready for a button
/// ([isUnstarted]), in a run once Lock or Open was pressed for it, or done.
class ListedFile {
  const ListedFile(
    this.file, {
    this.entry,
    this.run,
    this.placedOn,
    this.lockFor,
    this.isKept = false,
    this.turn,
    this.outcome,
    this.wasStopped = false,
    this.tryAgain,
    this.heldBackBy,
    this.isPasswordWrong = false,
    this.wouldLoseOlder = false,
    this.isLossAccepted = false,
    this.isFollowed = false,
    this.isRivalReply = false,
  });

  final IncomingFile file;

  /// Its number in the queue; null before the queue has it.
  final int? entry;

  /// The run it was given to last.
  final FileRun? run;

  /// The chat id of the page it was dropped or chosen on; null for Home.
  final String? placedOn;

  /// The person an ordinary file was dropped for, or was to be locked for: it
  /// is never offered for anybody else. Null when nobody was chosen yet.
  final ChatGeneralData? lockFor;

  /// It was given while something went on, so the page said it may be left: it
  /// stays, also without a page, until it is used, removed or the app locks.
  final bool isKept;

  /// Null when nothing happens to it: it waits for a button, or has ended.
  final FileTurn? turn;
  final FileOutcome? outcome;

  /// Cancel came before its turn: nothing was spent, it can still be used.
  final bool wasStopped;

  /// Why it did not open this time; that passes, and its key is not spent.
  final OpenProblem? tryAgain;

  /// The [key] of an older one from the same person that could not be opened
  /// yet ([tryAgain]). This one was left alone, its key unspent, because
  /// opening it might have put the older one out of reach.
  final String? heldBackBy;

  bool get isHeldBack => heldBackBy != null;

  /// The last password did not open it; it can be tried with another.
  final bool isPasswordWrong;

  /// Its turn had come, and opening it, or an older one with it, would have put
  /// something older out of reach that is not here: nothing was spent, the
  /// person is to be asked.
  final bool wouldLoseOlder;

  /// The person was asked about that and said to go on.
  final bool isLossAccepted;

  /// One file alone, on a screen of its own: that screen asks and shows how it
  /// ends, not a list that lies under it.
  final bool isFollowed;

  /// Another, different reply to the same invite is on the list
  /// ([RecognitionRepository.rivalReplies]).
  final bool isRivalReply;

  /// The file itself. The queue can have it twice, once for each person it
  /// is locked for; [id] tells those apart.
  String get key => file.key;

  String get id => entry == null ? key : 'queue:$entry';

  /// In a run that goes on, waiting or running.
  bool get isGoing => turn != null;

  bool get isRunning => turn == FileTurn.running;

  /// Lock or Open was never pressed for it.
  bool get isUnstarted => run == null;

  /// Whose it is: who it is locked for, or who sent it. Null for a file with a
  /// password, one for nobody yet, an invite and one that cannot be used:
  /// those belong to the page they were given on ([placedOn]).
  ChatGeneralData? get person => run == null
      ? file.isOrdinary
          ? lockFor
          : sender
      : run!.chat;

  /// On the bar of the page of [chatId], or of Home (null) for everybody.
  bool isOf(String? chatId) =>
      chatId == null || (person?.chatId ?? placedOn) == chatId;

  Recognition? get recognition => file.recognition;

  /// Who a locked file or message is from.
  ChatGeneralData? get sender => switch (recognition) {
        RecognisedChatFile(:final chat) => chat,
        RecognisedMessage(:final chat) => chat,
        _ => null,
      };

  /// Its place among what [sender] locked; a hint for sorting only.
  CryptoCoreLockOrder? get order => switch (recognition) {
        RecognisedChatFile(:final order) => order,
        RecognisedMessage(:final order) => order,
        _ => null,
      };

  /// One person's things in the order they are opened: as they were locked,
  /// and by name where nothing says it.
  static List<ListedFile> inLockOrder(Iterable<ListedFile> files) =>
      CryptoCoreLockOrder.sorted(
        files,
        orderOf: (file) => file.order,
        otherwise: (a, b) => UserFileNames.compare(a.file.name, b.file.name),
      );

  bool get _isReady => outcome == null && turn == null;

  bool get canLock => _isReady && (file.isOrdinary || _wasGivenToLock);

  /// Something locked already that the person wanted locked once more.
  bool get _wasGivenToLock => (run?.isLocking ?? false) && file.setback == null;

  bool get needsPassword =>
      _isReady && !_wasGivenToLock && recognition is RecognisedPasswordItem;

  /// Opens with the others.
  bool get canOpen =>
      _isReady &&
      !_wasGivenToLock &&
      (recognition is RecognisedChatFile ||
          recognition is RecognisedMessage ||
          recognition is RecognisedPasswordItem);

  /// An invite or a reply: opened on its own, on the screens that ask first.
  bool get isPairing =>
      _isReady &&
      !_wasGivenToLock &&
      (recognition is RecognisedInvite ||
          recognition is RecognisedReply ||
          recognition is RecognisedSecondReply);

  bool get isOpened => outcome is FileWasOpened || outcome is MessageWasOpened;

  bool get isUnusable =>
      _isReady &&
      (file.setback != null ||
          (!_wasGivenToLock && recognition is RecognisedProblem));

  /// The result is kept nowhere but here: a file or text that had a password.
  bool get isOnlyHere => isOpened && person == null;

  /// The same file in the queue, somewhere else in its life: every mark that
  /// is not named goes.
  ListedFile moved({
    IncomingFile? file,
    FileTurn? turn,
    FileOutcome? outcome,
    bool wasStopped = false,
    OpenProblem? tryAgain,
    String? heldBackBy,
    bool isPasswordWrong = false,
    bool wouldLoseOlder = false,
    bool? isLossAccepted,
    bool isRivalReply = false,
  }) {
    return ListedFile(
      file ?? this.file,
      entry: entry,
      run: run,
      placedOn: placedOn,
      lockFor: lockFor,
      isKept: isKept,
      turn: turn,
      outcome: outcome,
      wasStopped: wasStopped,
      tryAgain: tryAgain,
      heldBackBy: heldBackBy,
      isPasswordWrong: isPasswordWrong,
      wouldLoseOlder: wouldLoseOlder,
      // It holds while the file is in its run, and no longer.
      isLossAccepted: isLossAccepted ?? (turn != null && this.isLossAccepted),
      isFollowed: isFollowed,
      isRivalReply: isRivalReply,
    );
  }

  /// The same file, in the same state, under another roof.
  ListedFile placed({required String? on, required bool isKept}) => ListedFile(
        file,
        entry: entry,
        run: run,
        placedOn: on,
        lockFor: lockFor,
        isKept: isKept,
        turn: turn,
        outcome: outcome,
        wasStopped: wasStopped,
        tryAgain: tryAgain,
        heldBackBy: heldBackBy,
        isPasswordWrong: isPasswordWrong,
        wouldLoseOlder: wouldLoseOlder,
        isLossAccepted: isLossAccepted,
        isFollowed: isFollowed,
        isRivalReply: isRivalReply,
      );
}
