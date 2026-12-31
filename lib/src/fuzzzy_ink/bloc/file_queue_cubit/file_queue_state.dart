part of 'file_queue_cubit.dart';

class FileQueueState {
  const FileQueueState({
    this.files = const [],
    this.runs = const {},
    this.readingOn = const [],
  });

  /// Every file the queue was given, in that order, until it is dismissed:
  /// ready for a button, waiting, running, and how the rest ended.
  final List<ListedFile> files;

  /// The runs that go on; a run that is over is not in here any more.
  final Map<FileRun, FileRunStatus> runs;

  /// The pages (their chat id; null for Home) whose new files are being
  /// recognised.
  final List<String?> readingOn;

  /// Files of the page of [chatId] are being recognised; of any, for Home.
  bool isReading(String? chatId) =>
      chatId == null ? readingOn.isNotEmpty : readingOn.contains(chatId);

  /// What the list of [chatId]'s page shows; everything for Home (null). A run
  /// is shown whole, so that Pause and Cancel there stop nothing that is not
  /// on the screen: the person's own runs, and those a file that was dropped
  /// on this page is in.
  List<ListedFile> on(String? chatId) {
    if (chatId == null) return files;
    final runs = {
      for (final file in files)
        if (file.run != null && (file.placedOn == chatId || file.isOf(chatId)))
          file.run,
    };
    return [
      for (final file in files)
        if (runs.contains(file.run) ||
            (file.isUnstarted &&
                (file.placedOn == chatId || file.isOf(chatId))))
          file,
    ];
  }

  /// What the bar of [chatId]'s page counts and clears: only what is that
  /// person's, or nobody's and was given there. Everything for Home.
  List<ListedFile> of(String? chatId) => [
        for (final file in files)
          if (file.isOf(chatId)) file,
      ];

  // Never a name: states end up in logs.
  @override
  String toString() => 'FileQueueState(files: ${files.length}, '
      'reading: ${readingOn.length}, '
      'runs: ${[
        for (final MapEntry(key: run, value: status) in runs.entries)
          '${run.kind.name}: ${status.left} of ${status.total}',
      ]})';
}
