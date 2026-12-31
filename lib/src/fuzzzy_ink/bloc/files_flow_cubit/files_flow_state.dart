part of 'files_flow_cubit.dart';

enum FilesPhase {
  /// The list: what each file is, what can be done with it, what happens to it
  /// now, how it ended.
  list,

  /// The password for the files locked with one.
  password,
}

class FilesFlowState {
  const FilesFlowState({
    this.phase = FilesPhase.list,
    this.files = const [],
    this.isReading = false,
    this.repeatedCount = 0,
    this.isPasswordWrong = false,
    this.didPasswordFitSome = false,
    this.missingOlderFrom = const [],
    this.question,
  });

  final FilesPhase phase;

  /// What the app's queue has for this page ([FileQueueState.on]), by name.
  final List<ListedFile> files;

  /// New files are still being recognised.
  final bool isReading;

  /// How many of the last files added were on the list already.
  final int repeatedCount;

  /// The last password fitted none of the files.
  final bool isPasswordWrong;

  /// It fitted some; the rest need another.
  final bool didPasswordFitSome;

  /// People something older is missing from, which opening what is listed now
  /// would put out of reach for good.
  final List<ChatGeneralData> missingOlderFrom;

  /// To be asked now; nothing was opened or taken off yet.
  final OlderQuestion? question;

  bool get asksAboutOlder => question != null;

  /// Ready for a Lock button.
  List<ListedFile> get toLock => files.where((file) => file.canLock).toList();

  /// The ones of [toLock] that are for [chatId], or for nobody yet (null).
  List<ListedFile> toLockFor(String? chatId) =>
      toLock.where((file) => file.lockFor?.chatId == chatId).toList();

  /// Ready for the Open button.
  List<ListedFile> get toOpen => files.where((file) => file.canOpen).toList();

  List<ListedFile> get needingPassword =>
      files.where((file) => file.needsPassword).toList();

  List<ListedFile> get pairings =>
      files.where((file) => file.isPairing).toList();

  List<ListedFile> get unusable =>
      files.where((file) => file.isUnusable).toList();

  /// The runs that go on: the running file first, then the waiting ones in the
  /// order they will have their turn.
  Map<FileRun, List<ListedFile>> get going {
    final runs = <FileRun, List<ListedFile>>{};
    for (final file in files) {
      final run = file.run;
      if (run != null && file.isGoing) (runs[run] ??= []).add(file);
    }
    return {
      for (final MapEntry(key: run, value: files) in runs.entries)
        run: [
          ...files.where((file) => file.isRunning),
          ..._inTurn(run, files.where((file) => !file.isRunning)),
        ],
    };
  }

  static List<ListedFile> _inTurn(FileRun run, Iterable<ListedFile> files) =>
      !run.isLocking && run.chat != null
          ? ListedFile.inLockOrder(files)
          : (files.toList()..sort((a, b) => a.entry!.compareTo(b.entry!)));

  List<ListedFile> get locked =>
      files.where((file) => file.outcome is FileWasLocked).toList();

  List<ListedFile> get notLocked =>
      files.where((file) => file.outcome is FileWasNotLocked).toList();

  List<ListedFile> get opened => files.where((file) => file.isOpened).toList();

  List<ListedFile> get notOpened =>
      files.where((file) => file.outcome is FileDidNotOpen).toList();

  /// Something is being locked or opened, or waits for its turn.
  bool get isGoing => files.any((file) => file.isGoing);

  /// Something was locked or opened (or tried) here.
  bool get hasOutcomes => files.any((file) => file.outcome != null);

  /// Nothing on the list goes on or waits for the person any more.
  bool get isFinished =>
      !isReading && files.every((file) => file.outcome != null);

  FilesFlowState copyWith({
    FilesPhase? phase,
    List<ListedFile>? files,
    bool? isReading,
    int? repeatedCount,
    bool? isPasswordWrong,
    bool? didPasswordFitSome,
    List<ChatGeneralData>? missingOlderFrom,
  }) {
    return FilesFlowState(
      phase: phase ?? this.phase,
      files: files ?? this.files,
      isReading: isReading ?? this.isReading,
      repeatedCount: repeatedCount ?? this.repeatedCount,
      isPasswordWrong: isPasswordWrong ?? this.isPasswordWrong,
      didPasswordFitSome: didPasswordFitSome ?? this.didPasswordFitSome,
      missingOlderFrom: missingOlderFrom ?? this.missingOlderFrom,
      question: question,
    );
  }

  /// Null when nothing is to be asked any more.
  FilesFlowState withQuestion(
    OlderQuestion? question, {
    List<ChatGeneralData>? missingOlderFrom,
  }) =>
      FilesFlowState(
        phase: phase,
        files: files,
        isReading: isReading,
        repeatedCount: repeatedCount,
        isPasswordWrong: isPasswordWrong,
        didPasswordFitSome: didPasswordFitSome,
        missingOlderFrom: missingOlderFrom ?? this.missingOlderFrom,
        question: question,
      );

  // Never a name or an opened text: states end up in logs.
  @override
  String toString() =>
      'FilesFlowState($phase, files: ${files.length}, reading: $isReading, '
      'going: $isGoing)';
}
