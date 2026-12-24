import 'package:fuzzzy_ink/lib.dart';

/// Why a file job ended in [FileProcessingStatus.failed]. The chat-receive
/// prepare step consumes the container's key message and keeps its sealed
/// key. A run that then proves the container damaged ([cannotOpenAskResend])
/// is terminal: the sender has to send it again. A run that is stopped or
/// fails for any other reason ([keptInHistory]) keeps the container and its
/// key: it opens from the person's history. The other cases leave nothing
/// consumed.
enum FileProcessingFailureType {
  wrongPassword,
  alreadyUnfuzzed,
  wrongChat,
  tooOld,
  corrupt,
  stillArriving,
  cannotOpenAskResend,
  cancelled,

  /// A received file that did not finish opening but is kept with its
  /// sealed key, in the person's history.
  keptInHistory,

  /// Made by a newer Fuzzzy Ink.
  newerApp,

  /// Locked without quantum protection in a chat that accepts only
  /// protected files now: refused, nothing spent.
  unprotected,

  /// Cancelled while it was still being prepared: nothing was spent,
  /// written or kept.
  stoppedBeforeStart,

  /// The app locked before its turn: nothing was spent, written or kept.
  /// Counted in [UnfinishedFiles], never named in a message.
  appLocked,
  unknown;

  /// It did not open for a reason that passes, and its key is not spent: the
  /// same file can be tried again.
  bool get canTryAgain => switch (this) {
        stillArriving || stoppedBeforeStart || appLocked || unknown => true,
        _ => false,
      };

  String toUiMessage(
    FuzzzyInkLocalizations localizations, {
    String? customUnknownMessage,
  }) {
    return switch (this) {
      FileProcessingFailureType.wrongPassword =>
        localizations.wrongPasswordFile,
      FileProcessingFailureType.alreadyUnfuzzed =>
        localizations.alreadyReceived,
      FileProcessingFailureType.wrongChat => localizations.wrongChatBlob,
      FileProcessingFailureType.tooOld => localizations.fileTooOld,
      FileProcessingFailureType.corrupt => localizations.fileCorrupt,
      FileProcessingFailureType.stillArriving =>
        localizations.fileStillArriving,
      FileProcessingFailureType.cannotOpenAskResend =>
        localizations.fileCannotBeOpenedAskToResend,
      FileProcessingFailureType.cancelled => localizations.fileCancelled,
      FileProcessingFailureType.keptInHistory =>
        localizations.fileKeptInHistory,
      FileProcessingFailureType.newerApp => localizations.openErrorNewerTitle,
      FileProcessingFailureType.unprotected => localizations.fileUnprotected,
      FileProcessingFailureType.stoppedBeforeStart => localizations.fileStopped,
      FileProcessingFailureType.appLocked ||
      FileProcessingFailureType.unknown =>
        customUnknownMessage ?? localizations.unknownError,
    };
  }
}
