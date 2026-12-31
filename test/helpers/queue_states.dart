import 'package:fuzzzy_ink/src/src.dart';

/// Files as the app's queue has them, for screens that only show it. A file
/// for a person is locked for or from [chat]; without one, with a password.
ListedFile queuedFile(
  String name, {
  required int entry,
  FileRunKind kind = FileRunKind.opening,
  ChatGeneralData? chat,
  int batch = 1,
  String? placedOn,
  FileTurn? turn,
  FileOutcome? outcome,
  bool wasStopped = false,
  OpenProblem? tryAgain,
  int size = 2400000,
}) {
  final filePath = '/x/$name';
  final isLocking = kind == FileRunKind.locking;
  return ListedFile(
    IncomingFile(
      filePath: filePath,
      key: filePath,
      size: size,
      recognition: isLocking
          ? null
          : chat == null
              ? RecognisedPasswordItem(PendingPasswordItem.file(filePath))
              : RecognisedChatFile(chat: chat, filePath: filePath),
    ),
    entry: entry,
    run: chat == null
        ? FileRun.password(kind, batch)
        : FileRun.person(kind, chat),
    placedOn: placedOn ?? chat?.chatId,
    lockFor: isLocking ? chat : null,
    turn: turn,
    outcome: outcome,
    wasStopped: wasStopped,
    tryAgain: tryAgain,
  );
}

/// The file [name] was locked for [chat], or with a password.
FileWasLocked lockedOutcome(
  String name, {
  ChatGeneralData? chat,
  bool isShared = false,
}) =>
    FileWasLocked(
      LockedItem(
        lockedFilePath: '/sealed/$name.fuzz',
        fileName: name,
        fileSize: 2400000,
      ),
      chat: chat,
      isShared: isShared,
    );

/// The queue with [files]; every run in them counts all of its files, and
/// [progress] is how far each running file is.
FileQueueState queueOf(
  List<ListedFile> files, {
  double progress = 0,
  Set<FileRun> paused = const {},
}) {
  final going = {
    for (final file in files)
      if (file.isGoing) file.run!,
  };
  return FileQueueState(
    files: files,
    runs: {
      for (final run in going)
        run: FileRunStatus(
          total: files.where((file) => file.run == run).length,
          left: files.where((file) => file.run == run && file.isGoing).length,
          progress: progress,
          isPaused: paused.contains(run),
        ),
    },
  );
}

/// [files] as [person]'s page gives them to the queue: the ordinary ones are
/// for that person.
List<ListedFile> givenOn(ChatGeneralData? person, List<ListedFile> files) => [
      for (final file in files)
        if (file.run == null && file.file.isOrdinary && person != null)
          ListedFile(
            file.file,
            entry: file.entry,
            placedOn: person.chatId,
            lockFor: person,
            outcome: file.outcome,
            wasStopped: file.wasStopped,
          )
        else
          file,
    ];
