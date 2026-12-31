part of 'file_queue_cubit.dart';

class FileQueueState {
  const FileQueueState({this.files = const [], this.runs = const {}});

  /// Everything Lock or Open was pressed for, in the order it was given, until
  /// it is dismissed: waiting, running, and how the rest ended.
  final List<ListedFile> files;

  /// The runs that go on; a run that is over is not in here any more.
  final Map<FileRun, FileRunStatus> runs;

  /// What the page of [chatId] shows; everything for Home (null). A run is
  /// shown whole, so that Pause and Cancel there stop nothing that is not on
  /// the screen: the person's own runs, and those a file of this page is in.
  List<ListedFile> on(String? chatId) {
    if (chatId == null) return files;
    final runs = {
      for (final file in files)
        if (file.placedOn == chatId || file.run?.chat?.chatId == chatId)
          file.run,
    };
    return [
      for (final file in files)
        if (runs.contains(file.run)) file,
    ];
  }

  // Never a name: states end up in logs.
  @override
  String toString() => 'FileQueueState(files: ${files.length}, '
      'runs: ${[
        for (final MapEntry(key: run, value: status) in runs.entries)
          '${run.kind.name}: ${status.left} of ${status.total}',
      ]})';
}
