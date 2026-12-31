import 'package:fuzzzy_ink/src/src.dart';

/// How a file on the list ended.
sealed class FileOutcome {
  const FileOutcome();
}

/// Locked, for [chat] or with a password.
class FileWasLocked extends FileOutcome {
  const FileWasLocked(this.item, {this.chat});

  final LockedItem item;
  final ChatGeneralData? chat;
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

/// One file on the list: on a page that has not used it yet, or in the app's
/// queue ([FileQueueCubit]) once Lock or Open was pressed for it.
class ListedFile {
  const ListedFile(
    this.file, {
    this.entry,
    this.run,
    this.placedOn,
    this.turn,
    this.outcome,
    this.wasStopped = false,
    this.tryAgain,
    this.heldBackBy,
    this.isPasswordWrong = false,
    this.isRivalReply = false,
  });

  final IncomingFile file;

  /// Its number in the queue; null while it only waits on a page.
  final int? entry;

  /// The run it was given to last.
  final FileRun? run;

  /// The chat id of the page it was dropped or chosen on; null for Home.
  final String? placedOn;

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
      !_wasGivenToLock &&
      (file.setback != null || recognition is RecognisedProblem);

  /// On a page, with the marks that are the page's to give.
  ListedFile markedAsRival({required bool isRival}) =>
      ListedFile(file, placedOn: placedOn, isRivalReply: isRival);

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
  }) {
    return ListedFile(
      file ?? this.file,
      entry: entry,
      run: run,
      placedOn: placedOn,
      turn: turn,
      outcome: outcome,
      wasStopped: wasStopped,
      tryAgain: tryAgain,
      heldBackBy: heldBackBy,
      isPasswordWrong: isPasswordWrong,
    );
  }
}
