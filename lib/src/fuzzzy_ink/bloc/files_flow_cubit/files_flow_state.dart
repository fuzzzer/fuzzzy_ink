part of 'files_flow_cubit.dart';

enum FilesPhase {
  /// The list: what each file is, what can be done with it, how it ended.
  list,

  /// Opening, one file after another.
  opening,

  /// The password for the files locked with one.
  password;

  bool get isOpening => this == opening;
}

/// How a file on the list ended.
sealed class FileOutcome {
  const FileOutcome();
}

/// Locked by the Lock flow; for [chat], or with a password.
class FileWasLocked extends FileOutcome {
  const FileWasLocked({this.chat});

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

  final String text;
  final ChatGeneralData? chat;
  final int? historyRowId;
}

/// It did not open, and why.
class FileDidNotOpen extends FileOutcome {
  const FileDidNotOpen(this.problem, {this.chat});

  final OpenProblem problem;
  final ChatGeneralData? chat;
}

/// One file on the list.
class ListedFile {
  const ListedFile(
    this.file, {
    this.outcome,
    this.wasStopped = false,
    this.tryAgain,
    this.heldBackBy,
    this.isRivalReply = false,
  });

  final IncomingFile file;
  final FileOutcome? outcome;

  /// Cancel came before its turn: nothing was spent, it can still be opened.
  final bool wasStopped;

  /// Why it did not open this time; that passes, and its key is not spent.
  final OpenProblem? tryAgain;

  /// The [key] of an older one from the same person that could not be opened
  /// yet ([tryAgain]). This one was left alone, its key unspent, because
  /// opening it might have put the older one out of reach.
  final String? heldBackBy;

  bool get isHeldBack => heldBackBy != null;

  /// Another, different reply to the same invite is on the list
  /// ([RecognitionRepository.rivalReplies]).
  final bool isRivalReply;

  String get key => file.key;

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

  /// The order one person's things are opened in: as they were locked. The
  /// ones without a place come from before the chat was protected, so they
  /// are older; among themselves they only have their names.
  static int compareLocked(ListedFile a, ListedFile b) {
    final (orderA, orderB) = (a.order, b.order);
    if (orderA != null && orderB != null) return orderA.compareTo(orderB);
    if (orderA != null) return 1;
    if (orderB != null) return -1;
    return UserFileNames.compare(a.file.name, b.file.name);
  }

  bool get canLock => outcome == null && file.isOrdinary;

  bool get needsPassword =>
      outcome == null && recognition is RecognisedPasswordItem;

  /// Opens with the others.
  bool get canOpen =>
      outcome == null &&
      (recognition is RecognisedChatFile ||
          recognition is RecognisedMessage ||
          recognition is RecognisedPasswordItem);

  /// An invite or a reply: opened on its own, on the screens that ask first.
  bool get isPairing =>
      outcome == null &&
      (recognition is RecognisedInvite ||
          recognition is RecognisedReply ||
          recognition is RecognisedSecondReply);

  bool get isOpened => outcome is FileWasOpened || outcome is MessageWasOpened;

  bool get isUnusable =>
      outcome == null &&
      (file.setback != null || recognition is RecognisedProblem);

  ListedFile copyWith({
    IncomingFile? file,
    FileOutcome? outcome,
    bool? isRivalReply,
  }) {
    return ListedFile(
      file ?? this.file,
      outcome: outcome ?? this.outcome,
      wasStopped: wasStopped,
      tryAgain: tryAgain,
      heldBackBy: heldBackBy,
      isRivalReply: isRivalReply ?? this.isRivalReply,
    );
  }
}

class FilesFlowState {
  const FilesFlowState({
    this.phase = FilesPhase.list,
    this.files = const [],
    this.isReading = false,
    this.repeatedCount = 0,
    this.position = 1,
    this.total = 0,
    this.progress = 0,
    this.workingName,
    this.isPaused = false,
    this.isPasswordWrong = false,
    this.didPasswordFitSome = false,
    this.missingOlderFrom = const [],
    this.asksAboutOlder = false,
  });

  final FilesPhase phase;
  final List<ListedFile> files;

  /// New files are still being recognised.
  final bool isReading;

  /// How many of the last files added were on the list already.
  final int repeatedCount;

  /// Which file is opening, from 1, of how many.
  final int position;
  final int total;

  /// 0..1 of the file that is opening.
  final double progress;
  final String? workingName;
  final bool isPaused;

  /// The last password fitted none of the files.
  final bool isPasswordWrong;

  /// It fitted some; the rest need another.
  final bool didPasswordFitSome;

  /// People something older is missing from, which opening what is listed now
  /// would put out of reach for good.
  final List<ChatGeneralData> missingOlderFrom;

  /// Open was pressed all the same: ask first, nothing was opened.
  final bool asksAboutOlder;

  List<ListedFile> get toLock => files.where((file) => file.canLock).toList();

  List<ListedFile> get toOpen => files.where((file) => file.canOpen).toList();

  List<ListedFile> get needingPassword =>
      files.where((file) => file.needsPassword).toList();

  List<ListedFile> get pairings =>
      files.where((file) => file.isPairing).toList();

  List<ListedFile> get unusable =>
      files.where((file) => file.isUnusable).toList();

  List<ListedFile> get locked =>
      files.where((file) => file.outcome is FileWasLocked).toList();

  List<ListedFile> get opened => files.where((file) => file.isOpened).toList();

  List<ListedFile> get notOpened =>
      files.where((file) => file.outcome is FileDidNotOpen).toList();

  /// Something was locked or opened (or tried) here.
  bool get hasOutcomes => files.any((file) => file.outcome != null);

  /// Nothing on the list waits for the person any more.
  bool get isFinished =>
      !isReading && files.every((file) => file.outcome != null);

  FilesFlowState copyWith({
    FilesPhase? phase,
    List<ListedFile>? files,
    bool? isReading,
    int? repeatedCount,
    int? position,
    int? total,
    double? progress,
    String? workingName,
    bool? isPaused,
    bool? isPasswordWrong,
    bool? didPasswordFitSome,
    List<ChatGeneralData>? missingOlderFrom,
    bool? asksAboutOlder,
  }) {
    return FilesFlowState(
      phase: phase ?? this.phase,
      files: files ?? this.files,
      isReading: isReading ?? this.isReading,
      repeatedCount: repeatedCount ?? this.repeatedCount,
      position: position ?? this.position,
      total: total ?? this.total,
      progress: progress ?? this.progress,
      workingName: workingName ?? this.workingName,
      isPaused: isPaused ?? this.isPaused,
      isPasswordWrong: isPasswordWrong ?? this.isPasswordWrong,
      didPasswordFitSome: didPasswordFitSome ?? this.didPasswordFitSome,
      missingOlderFrom: missingOlderFrom ?? this.missingOlderFrom,
      asksAboutOlder: asksAboutOlder ?? this.asksAboutOlder,
    );
  }

  // Never a name or an opened text: states end up in logs.
  @override
  String toString() =>
      'FilesFlowState($phase, files: ${files.length}, reading: $isReading, '
      'at: $position of $total, progress: $progress, paused: $isPaused)';
}
