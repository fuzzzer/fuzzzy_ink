part of 'open_flow_cubit.dart';

/// What Open was given.
sealed class OpenRequest {
  const OpenRequest();
}

/// Pasted text (read from the clipboard only on the tap), or a pasted link.
class OpenPastedText extends OpenRequest {
  const OpenPastedText(this.text);

  final String text;
}

/// A chosen or dropped file.
class OpenChosenFile extends OpenRequest {
  const OpenChosenFile(this.filePath);

  final String filePath;
}

/// A `.fuzz` file another app handed to this one (the system's "open
/// with"): like a chosen file, except that a message or a person's file waits
/// for the person's Open, and a reply for their Connect, before anything is
/// spent — it arrived; nobody here chose it yet (security review
/// 2026-10-26).
class OpenArrivedFile extends OpenRequest {
  const OpenArrivedFile(this.filePath);

  final String filePath;
}

/// A tapped message link: the blob only. It is recognised (nothing spent)
/// and opened only when the person taps Open (security review 2026-10-26).
class OpenMessageLink extends OpenRequest {
  const OpenMessageLink({required this.encryptedMessage});

  /// The blob without its `Fuzz/` prefix.
  final String encryptedMessage;
}

enum OpenPhase {
  choose,
  reading,
  working,
  password,

  /// Several files, or one that is not for Open: listed by what each is
  /// (`FilesPage`), nothing opened yet.
  files,

  /// Recognised and waiting for the person's Open: "Open the message from
  /// {name}?". For what came by link or from another app, and for anything
  /// that would put an older item out of reach.
  confirmMessage,
  openedText,
  openedFile,
  problem;

  bool get isBusy => this == reading || this == working;
}

/// The "can't open" screens (DESIGN.md section 7, errors).
enum OpenProblem {
  alreadyOpened,
  notFromYourPeople,
  damaged,
  tooOld,
  newerApp,
  ownInvite,
  alreadyConnected,
  notFuzzzy,
  stillArriving,

  /// A file whose message is spent and whose container is damaged: only a
  /// resend helps.
  askResend,

  /// A file that did not finish opening (stopped, or the run failed) but
  /// is kept with its sealed key: it opens from the person's history.
  keptInHistory,

  /// A well-formed protected message or file no chat here can place: too
  /// old, already opened on this phone, or meant for someone else. Never
  /// called damaged, and never tied to a person (nothing is authenticated).
  unplaced,

  /// Locked without quantum protection in a chat that accepts only
  /// protected messages now: refused, nothing spent.
  unprotected,

  /// An unprotected reply to this phone's protected invite: a possible
  /// downgrade attempt, not damage (`PQ_LAYER.md` §9.4).
  downgradedReply,

  /// Longer than a locked message can be: too much was copied, or an app
  /// without the length limit locked a genuinely long text. Nothing is
  /// read from it and nothing is spent.
  tooLong,
  failed,
}

/// Where Open hands over to the adding-a-person flow.
sealed class OpenRoute {
  const OpenRoute();
}

/// An invite from someone else: "Who sent it?" next.
class OpenRouteInvite extends OpenRoute {
  const OpenRouteInvite(this.invitation);

  final String invitation;
}

/// The reply to an invite this phone sent: finish connecting — at once for
/// a paste, after "Connect with {name}?" when it [arrived] from outside.
class OpenRouteReply extends OpenRoute {
  const OpenRouteReply({
    required this.chat,
    required this.acceptance,
    this.arrived = false,
  });

  final ChatGeneralData chat;
  final String acceptance;
  final bool arrived;
}

/// A second, different reply to an invite already answered: the
/// "someone else may have answered" warning.
class OpenRouteSecondReply extends OpenRoute {
  const OpenRouteSecondReply(this.chat);

  final ChatGeneralData chat;
}

/// A password item waiting for its password.
class PendingPasswordItem {
  const PendingPasswordItem.text(String this.text) : filePath = null;

  const PendingPasswordItem.file(String this.filePath) : text = null;

  final String? text;
  final String? filePath;
}

/// An opened file: a person's file is kept locked ([keptRow], opened again
/// on demand); a password file is one hand-off copy ([plainPath]) that lives
/// only while it is shown.
class OpenedFile {
  const OpenedFile({required this.name, this.keptRow, this.plainPath});

  final String name;
  final MessageData? keptRow;
  final String? plainPath;

  OpenedFile withKeptRow(MessageData row) =>
      OpenedFile(name: name, keptRow: row, plainPath: plainPath);
}

class OpenFlowState {
  const OpenFlowState({
    this.phase = OpenPhase.choose,
    this.chat,
    this.openedText,
    this.openedFile,
    this.historyRowId,
    this.problem,
    this.route,
    this.progress = 0,
    this.workingName,
    this.pendingPassword,
    this.isPasswordWrong = false,
    this.isBusy = false,
    this.pendingMessage,
    this.pendingFilePath,
    this.filePaths = const [],
    this.isOlderMissing = false,
  });

  final OpenPhase phase;

  /// The person it came from, when there is one.
  final ChatGeneralData? chat;

  /// Opened text: shown, never copyable; kept only in the sealed history.
  final String? openedText;
  final OpenedFile? openedFile;

  /// The new row in the person's history (the glow on their page).
  final int? historyRowId;
  final OpenProblem? problem;

  /// One-shot: the page leaves for another flow.
  final OpenRoute? route;
  final double progress;
  final String? workingName;
  final PendingPasswordItem? pendingPassword;
  final bool isPasswordWrong;
  final bool isBusy;

  /// The `Fuzz/` blob [OpenPhase.confirmMessage] waits to open.
  final String? pendingMessage;

  /// Or the person's file it waits to open.
  final String? pendingFilePath;

  /// [OpenPhase.confirmMessage]: something older from [chat] is missing, and
  /// opening this one would put it out of reach for good.
  final bool isOlderMissing;

  /// What [OpenPhase.files] lists.
  final List<String> filePaths;

  OpenFlowState copyWith({
    double? progress,
    bool? isPasswordWrong,
    bool? isBusy,
    int? historyRowId,
    OpenedFile? openedFile,
  }) {
    return OpenFlowState(
      phase: phase,
      chat: chat,
      openedText: openedText,
      openedFile: openedFile ?? this.openedFile,
      historyRowId: historyRowId ?? this.historyRowId,
      problem: problem,
      route: route,
      progress: progress ?? this.progress,
      workingName: workingName,
      pendingPassword: pendingPassword,
      isPasswordWrong: isPasswordWrong ?? this.isPasswordWrong,
      isBusy: isBusy ?? this.isBusy,
      pendingMessage: pendingMessage,
      pendingFilePath: pendingFilePath,
      filePaths: filePaths,
      isOlderMissing: isOlderMissing,
    );
  }

  // Never the opened text: states end up in logs.
  @override
  String toString() =>
      'OpenFlowState($phase, problem: $problem, route: ${route.runtimeType}, '
      'progress: $progress, wrong: $isPasswordWrong, busy: $isBusy)';
}
