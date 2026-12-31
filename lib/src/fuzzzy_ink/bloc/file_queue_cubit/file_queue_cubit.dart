import 'dart:async';
import 'dart:io';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:path/path.dart' as path;

export 'components/components.dart';

part 'file_queue_state.dart';

/// What was given to a run: the ids of its files, and when that run is over.
typedef GivenFiles = ({List<String> ids, Future<void> ended});

/// What became of files a page gave ([FileQueueCubit.add]): how many were
/// there already, and what has to be asked before some of them join a run.
typedef AddedFiles = ({int repeated, OlderQuestion? question});

/// The app's one owner of files that are being locked or opened (provided
/// app-wide). Pages give it files and show it; closing a page stops nothing.
///
/// - Files a page was given are recognised here ([add]; nothing is spent) and
///   wait for a button, or join a run that goes on. What was given while
///   something went on is never forgotten with its page.
/// - One [FileRun] per person and kind, and one per batch with a password.
///   Its files go one after another; different runs go side by side, and the
///   two core queues ([sendQueue], [receiveQueue]) take their files in turn.
/// - Files can join a person's run while it goes. The running file is never
///   disturbed; the waiting ones are put in order again before each turn.
/// - One person's things open in the order they were locked, because the core
///   keeps only so many keys of skipped ones ([CryptoCoreLockOrder]). One that
///   cannot be opened yet holds back that person's later ones; anything else
///   that fails stops nobody.
/// - Whether opening would put something older out of reach
///   ([RecognitionRepository.losesOlder]) is asked before files are given,
///   before they join, and before one is taken off ([remove]). Much can happen
///   between such an answer and a file's turn, so the run looks once more right
///   before it spends each key ([_wouldLoseOlder]). Nothing else in the app
///   opens what a person sent.
/// - An ordinary file given for a person is only ever locked for that person
///   ([ListedFile.lockFor]).
///
/// How long it keeps things: a result stays until the person closes the page
/// that shows it, clears it on a bar or removes the person, or until the app
/// locks; it is never written down, so a launch starts empty. Plain copies and
/// texts of what had a password are kept nowhere else, so no bar clears them;
/// they go with their list. The text of a message that is in the history goes
/// once no page shows the queue. A password lives in its run and nowhere else.
class FileQueueCubit extends Cubit<FileQueueState> {
  FileQueueCubit({
    required this.cryptoCoreService,
    required this.userFileStore,
    required this.messageDataRepository,
    required this.recognition,
    required this.pendingWork,
    required this.sendQueue,
    required this.receiveQueue,
    int? heldAtOnce,
  })  : heldAtOnce = heldAtOnce ?? (Platform.numberOfProcessors >= 6 ? 2 : 1),
        super(const FileQueueState()) {
    _rows = messageDataRepository.newMessageUpdates.listen(_catchRow);
  }

  final CryptoCoreService cryptoCoreService;
  final UserFileStore userFileStore;
  final MessageDataRepository messageDataRepository;
  final RecognitionRepository recognition;
  final PendingWorkRepository pendingWork;

  /// The core queues for files to and from people (provided app-wide).
  final FileProcessingCubit<FileEncryptionOption> sendQueue;
  final FileProcessingCubit<FileDecryptionOption> receiveQueue;

  /// How many files may stand paused in the middle of being locked. Each keeps
  /// one of the core's threads, and there is one for every processor core: with
  /// all of them taken no message could be locked or opened any more.
  final int heldAtOnce;

  late final StreamSubscription<NewMessageAdded> _rows;
  final Map<FileRun, _Runner> _runners = {};
  int _lastEntry = 0;
  int _lastBatch = 0;

  /// The sizes chat files had when they were given: one that waited its turn
  /// is not held up then.
  final Map<String, FileSizeSample> _samples = {};

  /// How many pages show the queue right now.
  int _pages = 0;

  /// What is being recognised, and the last of it for every page: one page's
  /// files are read in the order they were given.
  final List<_Intake> _intakes = [];
  final Map<String?, Future<void>> _lastIntakes = {};

  /// Password jobs go one at a time over all runs: each needs a thread and a
  /// lot of memory.
  _Runner? _passwordTurn;
  Completer<void>? _passwordTurnEnds;

  // -------------------------------------------------------------------------
  // New files
  // -------------------------------------------------------------------------

  /// Recognises files that were picked or dropped on the page of [person] (null
  /// for Home). Those that fit a run that goes on join it, the others wait for
  /// their button.
  ///
  /// Given while something goes on they are kept, whatever happens to the page;
  /// otherwise they go when [isPageOpen] says that the page has gone.
  Future<AddedFiles> add(
    List<String> filePaths, {
    ChatGeneralData? person,
    bool Function()? isPageOpen,
  }) async {
    if (filePaths.isEmpty) return (repeated: 0, question: null);
    UnfinishedFiles.onAppLocked(_appLocked);
    final page = person?.chatId;
    final intake = _Intake(
      page,
      filePaths,
      runs: _runners.keys.toSet(),
      isKept: state.on(page).any((file) => file.isGoing) ||
          _intakes.any((other) => other.page == page && other.isKept),
    );
    _intakes.add(intake);
    _show();
    final before = _lastIntakes[page] ?? Future<void>.value();
    final reading = before
        .then((_) => _recognise(intake, person, isPageOpen))
        .whenComplete(() => _intakes.remove(intake));
    // Whatever happens to these, the next ones are read.
    _lastIntakes[page] = reading.then((_) {}, onError: (_) {});
    try {
      return await reading;
    } finally {
      _show();
    }
  }

  Future<AddedFiles> _recognise(
    _Intake intake,
    ChatGeneralData? person,
    bool Function()? isPageOpen,
  ) async {
    const nothing = (repeated: 0, question: null);
    final page = intake.page;
    bool isInUse(ListedFile file) =>
        file.isOpened || (file.outcome == null && !file.isUnusable);
    if (intake.isGone) return nothing;
    final (:files, :repeated) = await recognition.recogniseFiles(
      intake.filePaths,
      known: {
        // One that did not work out, or was locked, may be added again.
        for (final listed in state.on(page))
          if (isInUse(listed)) listed.key,
        // A locked file opens once, whichever page it was given on.
        for (final listed in state.files)
          if (isInUse(listed) && listed.run?.kind == FileRunKind.opening)
            listed.key,
      },
    );
    if (intake.isGone) return nothing;
    if (!intake.isKept && isPageOpen != null && !isPageOpen()) {
      for (final filePath in intake.filePaths) {
        await userFileStore.discardPickedCopy(filePath);
      }
      return nothing;
    }
    final wanted = files.where(intake.isWanted).toList();
    for (final file in files) {
      if (!wanted.contains(file)) {
        await userFileStore.discardPickedCopy(file.filePath);
      }
    }
    if (intake.isGone) return nothing;
    final keys = {for (final file in wanted) file.key};
    // Tried once more: how it ended before does not matter now.
    final replaced = {
      for (final file in state.on(page))
        if (keys.contains(file.key) &&
            !file.isGoing &&
            file.outcome is! FileWasLocked)
          file.id,
    };
    final added = [
      for (final file in wanted.where(intake.isWanted))
        ListedFile(
          file,
          entry: ++_lastEntry,
          placedOn: page,
          lockFor: person,
          isKept: intake.isKept,
        ),
    ];
    intake.isListed = true;
    _show([
      for (final file in state.files)
        if (!replaced.contains(file.id)) file,
      ...added,
    ]);
    await _markRivals();
    if (intake.isGone) return nothing;
    final question = await _join(intake, added);
    return (repeated: repeated.length, question: question);
  }

  /// New files whose person has a run that goes on belong to it, and the run
  /// puts them where they have to be. A file only named like a locked one still
  /// waits for the button, because its name says it was meant for Open; and so
  /// do files that would put something older out of reach, until the answer.
  /// A run that was over before they were read goes on with them; one that was
  /// cancelled meanwhile does not.
  Future<OlderQuestion?> _join(_Intake intake, List<ListedFile> added) async {
    // Meanwhile one may have been taken off, or its person removed.
    List<ListedFile> stillWaiting(List<ListedFile> files) {
      final ids = {for (final file in files) file.id};
      return [
        for (final file in state.files)
          if (file.isUnstarted && ids.contains(file.id)) file,
      ];
    }

    final person = added.firstOrNull?.lockFor;
    final toLock = [
      for (final file in stillWaiting(added))
        if (file.canLock && !file.file.isOnlyNamedLocked) file,
    ];
    if (person != null &&
        _takesMore(intake, FileRun.person(FileRunKind.locking, person))) {
      lock(person, toLock);
    }

    final bySender = <String, List<ListedFile>>{};
    for (final file in added) {
      final sender = file.sender;
      if (sender == null ||
          !_takesMore(intake, FileRun.person(FileRunKind.opening, sender))) {
        continue;
      }
      (bySender[sender.chatId] ??= []).add(file);
    }
    final losing = <ListedFile>[];
    for (final files in bySender.values) {
      final sender = files.first.sender!;
      final losesOlder = await recognition.losesOlder(
        sender,
        files.map((file) => file.order),
        alreadyOpening: ordersGoingFrom(sender.chatId),
      );
      if (intake.isGone) return null;
      final waiting = stillWaiting(files);
      if (losesOlder) {
        losing.addAll(waiting);
      } else {
        open(waiting);
      }
    }
    if (losing.isEmpty) return null;
    return OlderQuestion(
      people: [
        for (final files in _bySender(losing).values) files.first.sender!,
      ],
      ids: {for (final file in losing) file.id},
    );
  }

  bool _takesMore(_Intake intake, FileRun run) =>
      _runners.containsKey(run) || intake.runs.contains(run);

  static Map<String, List<ListedFile>> _bySender(List<ListedFile> files) {
    final bySender = <String, List<ListedFile>>{};
    for (final file in files) {
      final sender = file.sender;
      if (sender != null) (bySender[sender.chatId] ??= []).add(file);
    }
    return bySender;
  }

  /// The places of what runs or waits to be opened from [chatId]: for the
  /// question about older things it is as good as opened.
  List<CryptoCoreLockOrder?> ordersGoingFrom(String chatId) => [
        for (final file in state.files)
          if (file.isGoing && file.sender?.chatId == chatId) file.order,
      ];

  /// Two different replies to one invite are marked, until one is gone.
  Future<void> _markRivals() async {
    final rivals = await recognition.rivalReplies([
      for (final file in state.files)
        if (file.isUnstarted)
          if (file.recognition case final RecognisedReply reply) reply,
    ]);
    bool isRival(ListedFile file) => rivals.contains(file.recognition);
    _change(
      {
        for (final file in state.files)
          if (file.isUnstarted && file.isRivalReply != isRival(file)) file.id,
      },
      (file) => file.moved(isRivalReply: isRival(file)),
    );
  }

  /// What [id] was recognised as when it was looked at once more.
  void recognisedAgain(String id, IncomingFile file) =>
      _change({id}, (listed) => listed.moved(file: file));

  /// Lists files that could not be locked as ready once more, for whom they
  /// were.
  Future<void> prepareAgain(Iterable<String> ids) async {
    for (final file in [
      for (final file in state.files)
        if (ids.contains(file.id)) file,
    ]) {
      final again = await recognition.recogniseIncoming(file.file.filePath);
      _change({file.id}, (file) => file.moved(file: again));
    }
  }

  // -------------------------------------------------------------------------
  // Giving files
  // -------------------------------------------------------------------------

  /// Whether files of this [kind] for the person [chatId] can join a run.
  bool isGoing(FileRunKind kind, String chatId) => _runners.keys
      .any((run) => run.kind == kind && run.chat?.chatId == chatId);

  /// Ordinary files, locked for [chat] one after another; they join what is
  /// being locked for that person already.
  GivenFiles lock(
    ChatGeneralData chat,
    List<ListedFile> files, {
    String? placedOn,
  }) =>
      _give(FileRun.person(FileRunKind.locking, chat), files, placedOn);

  /// Locks [files] with one [password] that was found good enough.
  GivenFiles lockWithPassword(
    List<ListedFile> files,
    String password, {
    String? placedOn,
  }) =>
      _give(
        FileRun.password(FileRunKind.locking, ++_lastBatch),
        files,
        placedOn,
        password: password,
      );

  /// Locked files and messages, each into the run of the person the core
  /// named. [evenIfOlderIsMissing]: the people (their chat ids) the person was
  /// asked about and said to go on. [isFollowed]: [ListedFile.isFollowed].
  GivenFiles open(
    List<ListedFile> files, {
    String? placedOn,
    bool isFollowed = false,
    Set<String> evenIfOlderIsMissing = const {},
  }) {
    final bySender = <FileRun, List<ListedFile>>{};
    for (final file in files) {
      final sender = file.sender;
      if (sender == null) continue;
      bySender
          .putIfAbsent(FileRun.person(FileRunKind.opening, sender), () => [])
          .add(file);
    }
    final given = [
      for (final MapEntry(key: run, value: files) in bySender.entries)
        _give(
          run,
          files,
          placedOn,
          isLossAccepted: evenIfOlderIsMissing.contains(run.chat!.chatId),
          isFollowed: isFollowed,
        ),
    ];
    return (
      ids: [for (final part in given) ...part.ids],
      ended: Future.wait([for (final part in given) part.ended]),
    );
  }

  /// Tries [password] on [files]; the ones it does not fit are marked
  /// ([ListedFile.isPasswordWrong]) and can be tried with another.
  GivenFiles openWithPassword(
    List<ListedFile> files,
    String password, {
    String? placedOn,
  }) =>
      _give(
        FileRun.password(FileRunKind.opening, ++_lastBatch),
        files,
        placedOn,
        password: password,
      );

  GivenFiles _give(
    FileRun run,
    List<ListedFile> files,
    String? placedOn, {
    String? password,
    bool isLossAccepted = false,
    bool isFollowed = false,
  }) {
    if (files.isEmpty) return (ids: const [], ended: Future<void>.value());
    UnfinishedFiles.onAppLocked(_appLocked);
    final given = <String, ListedFile>{};
    for (final file in files) {
      final listed = file.entry == null ? _listedAs(file, run) : file;
      final item = ListedFile(
        file.file,
        // One that is here already keeps its number.
        entry: listed.entry ?? ++_lastEntry,
        run: run,
        placedOn: listed.entry == null ? placedOn : listed.placedOn,
        lockFor: run.isLocking ? run.chat : null,
        isKept: listed.isKept,
        turn: FileTurn.waiting,
        isLossAccepted: isLossAccepted,
        isFollowed: isFollowed,
      );
      given[item.id] = item;
      if (item.recognition is RecognisedChatFile && !run.isLocking) {
        _samples[item.id] = FileSizeSample.of(item.file.filePath);
      }
    }
    final known = {for (final file in state.files) file.id};
    final going = _runners[run];
    final runner = _runners[run] = going ?? _Runner(run, password: password);
    runner.ids.addAll(given.keys);
    _show([
      for (final file in state.files) given[file.id] ?? file,
      for (final MapEntry(key: id, value: file) in given.entries)
        if (!known.contains(id)) file,
    ]);
    if (going == null) unawaited(_drive(runner));
    return (ids: given.keys.toList(), ended: runner.ended.future);
  }

  /// The screen that asks for a password reads the files again; for a list
  /// they are still the ones that wait there for nobody.
  ListedFile _listedAs(ListedFile file, FileRun run) =>
      run.isLocking && run.chat == null
          ? state.files.firstWhereOrNull(
                (listed) =>
                    listed.canLock &&
                    listed.lockFor == null &&
                    listed.file.filePath == file.file.filePath,
              ) ??
              file
          : file;

  // -------------------------------------------------------------------------
  // A run
  // -------------------------------------------------------------------------

  Future<void> _drive(_Runner runner) async {
    while (true) {
      await runner.gate?.future;
      if (runner.run.chat == null && !await _takePasswordTurn(runner)) continue;
      if (_questionBefore(runner) case final question?) {
        await question.future;
        continue;
      }
      final next = runner.isDetached ? null : _next(runner);
      if (next == null) break;
      if (await _wouldLoseOlder(next)) {
        // As long as that is still what comes next.
        if (_isStillNext(runner, next)) _letAsk(runner);
        continue;
      }
      if (!_isStillNext(runner, next)) continue;
      runner
        ..currentId = next.id
        ..isStopping = false
        ..progress = 0;
      await _process(runner, next);
      runner
        ..currentId = null
        ..isHeld = false
        ..progress = 0;
      _endPasswordTurn(runner);
    }
    _endPasswordTurn(runner);
    runner.password = null;
    if (!runner.isDetached) {
      _runners.remove(runner.run);
      _show(_withoutGoneBlockers(state.files));
    }
    runner.ended.complete();
  }

  /// The last look before a person's key is spent. Whatever was asked, assumed
  /// or left standing before, this compares with what is really opened now.
  /// What this list could not open for good is not missing: it was here.
  Future<bool> _wouldLoseOlder(ListedFile next) async {
    final sender = next.run!.isLocking ? null : next.run!.chat;
    if (sender == null || next.isLossAccepted) return false;
    return recognition.losesOlder(
      sender,
      [next.order],
      alreadyOpening: [
        for (final file in state.files)
          if (file.outcome != null && file.sender?.chatId == sender.chatId)
            file.order,
      ],
    );
  }

  /// Looking takes a moment: it may have been paused, taken off, or have got an
  /// older one before it.
  bool _isStillNext(_Runner runner, ListedFile next) =>
      !runner.isDetached &&
      !runner.isPaused &&
      _questionBefore(runner) == null &&
      (runner.run.isLocking || runner.run.chat == null
                  ? _waitingIn(runner).firstOrNull
                  : _firstInOrder(runner))
              ?.id ==
          next.id;

  /// Nothing more is opened from this person before the answer; the page that
  /// shows them asks.
  void _letAsk(_Runner runner) => _change(
        {for (final file in _waitingIn(runner)) file.id},
        (file) => file.moved(wouldLoseOlder: true),
      );

  /// False when the run has to look again: it was paused while it waited.
  Future<bool> _takePasswordTurn(_Runner runner) async {
    while (_passwordTurn != null && _passwordTurn != runner) {
      await (_passwordTurnEnds ??= Completer<void>()).future;
    }
    if (runner.isPaused) return false;
    _passwordTurn = runner;
    return true;
  }

  void _endPasswordTurn(_Runner runner) {
    if (_passwordTurn != runner) return;
    _passwordTurn = null;
    _passwordTurnEnds?.complete();
    _passwordTurnEnds = null;
  }

  List<ListedFile> _waitingIn(_Runner runner) => [
        for (final file in state.files)
          if (file.run == runner.run && file.turn == FileTurn.waiting) file,
      ];

  /// What is next in a person's opening run, also one that cannot be opened.
  ListedFile? _firstInOrder(_Runner runner) => ListedFile.inLockOrder([
        ...runner.blockers.values,
        ..._waitingIn(runner),
      ]).firstOrNull;

  /// Somebody was asked whether the next file may be taken off: nothing newer
  /// is opened before the answer.
  Completer<void>? _questionBefore(_Runner runner) =>
      runner.asked.isEmpty ? null : runner.asked[_firstInOrder(runner)?.id];

  ListedFile? _next(_Runner runner) {
    if (runner.run.isLocking || runner.run.chat == null) {
      return _waitingIn(runner).firstOrNull;
    }
    final next = _firstInOrder(runner);
    if (next == null || !runner.blockers.containsKey(next.id)) return next;
    // It is this one's turn, and it cannot be opened yet: everything of this
    // person that comes after it is left alone.
    _change(
      {for (final file in _waitingIn(runner)) file.id},
      (other) => other.moved(heldBackBy: next.key),
    );
    return null;
  }

  Future<void> _process(_Runner runner, ListedFile file) {
    final chat = runner.run.chat;
    final password = runner.password;
    if (runner.run.isLocking) {
      return chat != null
          ? _lockFor(runner, chat, file)
          : _lockWithPassword(runner, file, password!);
    }
    if (password != null) return _openWithPassword(runner, file, password);
    return switch (file.recognition) {
      final RecognisedMessage message => _openMessage(runner, file, message),
      final RecognisedChatFile chatFile => _openChatFile(
          runner,
          file,
          chatFile,
        ),
      _ => Future.value(),
    };
  }

  /// One file through a core queue, followed until it ended there. Null when
  /// it left the queue before its turn.
  Future<FileProcessingData?> _through(
    FileProcessingCubit<FileProcessingOption> queue,
    _Runner runner,
    ListedFile file,
  ) async {
    final chat = runner.run.chat!;
    final ending = runner.ending = Completer<FileProcessingData?>();
    final subscription = queue.stream.listen((state) {
      if (ending.isCompleted) return;
      final done =
          state.processedFiles.firstWhereOrNull((d) => d.id == runner.queuedId);
      if (done != null) return ending.complete(done);
      if (state.currentProcessingFile?.id == runner.queuedId) {
        _isRunning(runner, file.id, state.progress);
      }
    });
    runner
      ..queue = queue
      ..queuedId = queue
          .addFilesToProcess(
            chatId: chat.chatId,
            chatName: chat.chatName,
            filePaths: [file.file.filePath],
            // The result is shown here, whatever page is open.
            isFollowed: true,
            sizeSample: _samples.remove(file.id),
          )
          .single;
    final done = await ending.future;
    unawaited(subscription.cancel());
    runner
      ..queue = null
      ..queuedId = null
      ..ending = null;

    final failure = done?.failure?.type;
    if (runner.isDetached) {
      if (done != null && failure != null && done.keptFileKey == null) {
        // One that met the closed store is counted by the core queue.
        if (failure != FileProcessingFailureType.appLocked) {
          UnfinishedFiles.add(1);
        }
        await _discard(file);
      }
    } else if (failure == FileProcessingFailureType.appLocked) {
      // Faster than the word that the app locks: the store is closed already.
      _lockDown(countedElsewhere: 1);
    }
    return done;
  }

  /// The locked file stays in the person's sealed folder; its history row is
  /// written by the app's listener and caught by [_catchRow].
  Future<void> _lockFor(
    _Runner runner,
    ChatGeneralData chat,
    ListedFile file,
  ) async {
    final done = await _through(sendQueue, runner, file);
    if (runner.isDetached) return;
    final storedPath = done?.outputFilePath;
    if (done?.status == FileProcessingStatus.completed && storedPath != null) {
      _end(
        file.id,
        FileWasLocked(
          _lockedItem(file, userFileStore.resolve(storedPath)),
          chat: chat,
        ),
      );
    } else if (done == null || done.status == FileProcessingStatus.canceled) {
      await _stopLocking([file]);
    } else {
      _end(file.id, _notLocked(file, chat: chat));
    }
  }

  LockedItem _lockedItem(ListedFile file, String lockedFilePath) => LockedItem(
        lockedFilePath: lockedFilePath,
        fileName: path.basename(file.file.filePath),
        fileSize: file.file.size,
        historyRowId: _earlyRows.remove(lockedFilePath),
      );

  /// A computer's own file that is gone. A picker's copy proves nothing: it
  /// is deleted after every try.
  FileWasNotLocked _notLocked(ListedFile file, {ChatGeneralData? chat}) {
    final isPickedCopy = userFileStore.isPickedCopy(file.file.filePath);
    final isMissing = !isPickedCopy && !File(file.file.filePath).existsSync();
    return FileWasNotLocked(
      isMissing ? LockFailure.missing : LockFailure.failed,
      chat: chat,
      canTryAgain: !isPickedCopy && !isMissing,
    );
  }

  /// Stopped files can be locked again, except a phone's plain copies: those
  /// go at once, and the person picks the files again.
  Future<void> _stopLocking(List<ListedFile> files) async {
    final ofPhone = {
      for (final file in files)
        if (userFileStore.isPickedCopy(file.file.filePath)) file.id,
    };
    _change(
      {for (final file in files) file.id},
      (file) => ofPhone.contains(file.id)
          ? file.moved(
              outcome: FileWasNotLocked(
                LockFailure.stopped,
                chat: file.run?.chat,
              ),
            )
          : file.moved(wasStopped: true),
    );
    for (final file in files) {
      if (ofPhone.contains(file.id)) await _discard(file);
    }
  }

  Future<void> _lockWithPassword(
    _Runner runner,
    ListedFile file,
    String password,
  ) async {
    _isRunning(runner, file.id, 0);
    final String outputPath;
    try {
      outputPath = await UserFileNames.reserveOutputPath(
        path.join(
          await userFileStore.basicsFolder(),
          '${UserFileNames.cleanPickedFileName(path.basename(file.file.filePath))}.$fuzzedFileIdentificator',
        ),
      );
    } on FileSystemException catch (error) {
      logger.w('QUEUE: no place for a locked file: ${error.osError}');
      _end(file.id, const FileWasNotLocked(LockFailure.failed));
      return _discard(file);
    }
    final res = await cryptoCoreService.encryptFileWithPassword(
      password: password,
      inputPath: file.file.filePath,
      outputPath: outputPath,
    );
    final last = switch (res) {
      CryptoCoreSuccess(:final data) => await _follow(runner, file.id, data),
      CryptoCoreFailure() => null,
    };
    UserFileNames.releaseOutputPath(outputPath);
    if (runner.isDetached) return _discard(file);
    if (last?.isCancelled ?? false) {
      return runner.isStopping ? _stopLocking([file]) : _waitAgain(file);
    }
    // A failure ends with isComplete set too: it must win.
    final isLocked =
        last != null && last.errorMessage == null && last.isComplete;
    _end(
      file.id,
      isLocked
          ? FileWasLocked(_lockedItem(file, outputPath))
          : _notLocked(file),
    );
    await _discard(file);
  }

  /// A paused password job stepped aside: it starts over when it is its turn
  /// again.
  void _waitAgain(ListedFile file) =>
      _change({file.id}, (file) => file.moved(turn: FileTurn.waiting));

  /// A password job to its last event; null when it ended without one.
  Future<FileProcessingProgress?> _follow(
    _Runner runner,
    String id,
    FileProcessingHandler handler,
  ) async {
    runner.handler = handler;
    // Pressed while this file was still being prepared.
    if (runner.isStopping) {
      handler.cancel();
    } else if (runner.isPaused) {
      _holdPasswordJob(runner);
    }
    try {
      await for (final event in handler.progressStream) {
        if (event.isCancelled ||
            event.errorMessage != null ||
            event.isComplete) {
          return event;
        }
        _isRunning(runner, id, event.progress);
      }
      return null;
    } finally {
      runner.handler = null;
    }
  }

  Future<void> _openChatFile(
    _Runner runner,
    ListedFile file,
    RecognisedChatFile chatFile,
  ) async {
    final done = await _through(receiveQueue, runner, file);
    if (runner.isDetached) return;
    final failure = done?.failure?.type;
    if (done == null ||
        failure == FileProcessingFailureType.stoppedBeforeStart) {
      return _change({file.id}, (file) => file.moved(wasStopped: true));
    }
    if (done.keptFileKey == null && (failure?.canTryAgain ?? false)) {
      runner.blockers[file.id] = file;
      return _keepReady(file, OpenFlowCubit.problemOfFile(done));
    }
    // The core queue has discarded a picker's copy itself.
    final opened = OpenFlowCubit.openedFileOf(done);
    _end(
      file.id,
      opened != null
          ? FileWasOpened(
              opened,
              chat: chatFile.chat,
              historyRowId: done.historyRowId,
            )
          : FileDidNotOpen(
              OpenFlowCubit.problemOfFile(done),
              chat: chatFile.chat,
            ),
    );
  }

  /// It stays on the list with what went wrong; when the file itself is gone
  /// or cannot be read any more, that is what the list says.
  Future<void> _keepReady(ListedFile file, OpenProblem problem) async {
    final again = await recognition.recogniseIncoming(file.file.filePath);
    _change(
      {file.id},
      (file) => again.setback != null
          ? file.moved(file: again)
          : file.moved(tryAgain: problem),
    );
  }

  Future<void> _openMessage(
    _Runner runner,
    ListedFile file,
    RecognisedMessage message,
  ) async {
    final chat = message.chat;
    _isRunning(runner, file.id, 0);
    runner.isMessageOpening = true;
    final opened = await pendingWork.openText(
      chatId: chat.chatId,
      blob: message.text,
    );
    runner.isMessageOpening = false;
    final failure = opened.failure;
    final problem = failure == null
        ? null
        : OpenFlowCubit.problemOfMessage(failure, message.text);
    if (runner.isDetached) {
      if (problem != null) UnfinishedFiles.add(1);
      return _discard(file);
    }
    if (failure == CryptoCoreFailureType.storeLocked) return _lockDown();
    if (problem == OpenProblem.failed) {
      runner.blockers[file.id] = file;
      return _change({file.id}, (file) => file.moved(tryAgain: problem));
    }
    final outcome = problem == null
        ? MessageWasOpened(
            opened.text,
            chat: chat,
            historyRowId: opened.historyRowId,
          )
        : FileDidNotOpen(problem, chat: chat);
    _end(file.id, _pages == 0 ? _withoutKeptText(outcome) : outcome);
    // Used or refused, the file has nothing more to give.
    await _discard(file);
  }

  Future<void> _openWithPassword(
    _Runner runner,
    ListedFile file,
    String password,
  ) async {
    _isRunning(runner, file.id, 0);
    final item = (file.recognition! as RecognisedPasswordItem).item;
    final text = item.text;
    var hasSteppedAside = false;
    final outcome = text != null
        ? await _openPasswordText(text, password)
        : await _openPasswordFile(
            runner,
            file.id,
            item.filePath!,
            password,
            onStopped: () => hasSteppedAside = !runner.isStopping,
          );
    if (runner.isDetached) {
      // Nobody will look at it.
      if (outcome != null) await _wipePlainCopy(outcome);
      return _discard(file);
    }
    if (hasSteppedAside) return _waitAgain(file);
    if (outcome == null) {
      return _change(
        {file.id},
        (file) => runner.isStopping
            ? file.moved(wasStopped: true)
            : file.moved(isPasswordWrong: true),
      );
    }
    _end(file.id, outcome);
    await _discard(file);
  }

  /// Null when [password] does not fit.
  Future<FileOutcome?> _openPasswordText(String text, String password) async {
    final res = await cryptoCoreService.passwordOpenText(
      password: password,
      blob: text,
    );
    return switch (res) {
      CryptoCoreSuccess<String>(:final data) => MessageWasOpened(data),
      CryptoCoreFailure<String>(:final type) => switch (type) {
          CryptoCoreFailureType.wrongPassword => null,
          CryptoCoreFailureType.newerVersion =>
            const FileDidNotOpen(OpenProblem.newerApp),
          _ => const FileDidNotOpen(OpenProblem.damaged),
        },
    };
  }

  /// Null when [password] does not fit, or it was stopped: the file can be
  /// tried again. An opened one is a hand-off copy that lives as long as its
  /// result.
  Future<FileOutcome?> _openPasswordFile(
    _Runner runner,
    String id,
    String filePath,
    String password, {
    required void Function() onStopped,
  }) async {
    final name = UserFileNames.withoutFuzz(path.basename(filePath));
    final String outputPath;
    try {
      outputPath = await userFileStore.newHandoffPath(name);
    } on FileSystemException catch (error) {
      logger.w('QUEUE: no place for an opened file: ${error.osError}');
      return const FileDidNotOpen(OpenProblem.failed);
    }
    final res = await cryptoCoreService.decryptFileWithPassword(
      password: password,
      inputPath: filePath,
      outputPath: outputPath,
    );
    final last = switch (res) {
      CryptoCoreSuccess(:final data) => await _follow(runner, id, data),
      CryptoCoreFailure() => null,
    };
    final error = last?.errorMessage;
    if (last != null && error == null && last.isComplete) {
      return FileWasOpened(OpenedFile(name: name, plainPath: outputPath));
    }
    await userFileStore.wipe(outputPath);
    if (last == null) return const FileDidNotOpen(OpenProblem.failed);
    if (last.isCancelled) {
      onStopped();
      return null;
    }
    if (error == CryptoCoreFailureType.wrongPassword.name) return null;
    return FileDidNotOpen(
      error == CryptoCoreFailureType.newerVersion.name
          ? OpenProblem.newerApp
          : OpenProblem.damaged,
    );
  }

  // -------------------------------------------------------------------------
  // Pause, Cancel, one that waits
  // -------------------------------------------------------------------------

  /// Holds one run; the others go on.
  ///
  /// A file that is being opened steps aside and starts over later, which
  /// costs nothing but the time: no thread of the core waits for it, and no
  /// half-opened plain copy lies there meanwhile. A file that is being locked
  /// stands where it is, as long as not too many do ([heldAtOnce]): then a file
  /// for a person is finished first, because a new start would spend another
  /// key, and one with a password starts over.
  void pause(FileRun run) {
    final runner = _runners[run];
    if (runner == null || runner.isPaused) return;
    // Between two files, and before a message, nothing else can hold it.
    runner.gate = Completer<void>();
    if (runner.handler != null) _holdPasswordJob(runner);
    if (runner.queuedId case final id?) {
      final keepsThread = run.isLocking && _isInCore(runner);
      if (!keepsThread || _canHold) {
        runner.isHeld = keepsThread;
        runner.queue!.pauseFiles([id]);
      }
    }
    _show();
  }

  bool get _canHold =>
      _runners.values.where((runner) => runner.isHeld).length < heldAtOnce;

  void _holdPasswordJob(_Runner runner) {
    if (runner.run.isLocking && _canHold) {
      runner.isHeld = true;
      runner.handler!.pause();
      _endPasswordTurn(runner);
    } else {
      runner.handler!.cancel();
    }
  }

  void resume(FileRun run) {
    final runner = _runners[run];
    if (runner == null || !runner.isPaused) return;
    _goOn(runner);
    _show();
  }

  void _goOn(_Runner runner) {
    final gate = runner.gate;
    final wasHeld = runner.isHeld;
    runner
      ..gate = null
      ..isHeld = false;
    gate?.complete();
    if (wasHeld) runner.handler?.resume();
    if (runner.queuedId case final id?) runner.queue!.resumeFiles([id]);
  }

  /// Stops the running file (a received one whose key is spent is kept, and
  /// opens from the history) and leaves the waiting ones as they are. What is
  /// done stays done.
  void cancel(FileRun run) {
    for (final intake in _intakes) {
      intake.runs.remove(run);
    }
    final runner = _runners[run];
    if (runner == null) return;
    final waiting = [
      for (final file in state.files)
        if (file.run == run && file.isGoing && file.id != runner.currentId)
          file,
    ];
    if (run.isLocking) {
      unawaited(_stopLocking(waiting));
    } else {
      _change(
        {for (final file in waiting) file.id},
        (file) => file.moved(wasStopped: true),
      );
    }
    runner.isStopping = true;
    runner.handler?.cancel();
    runner.forgetQuestions();
    _leaveCoreQueue(runner);
    if (runner.isPaused) _goOn(runner);
    _show();
  }

  /// The running file is told to stop; one that is still behind somebody
  /// else's leaves the core queue, unspent.
  void _leaveCoreQueue(_Runner runner) {
    final id = runner.queuedId;
    if (id == null) return;
    final hasLeft = runner.queue!.cancelFiles([id]).contains(id);
    if (hasLeft) runner.ending?.complete(null);
  }

  /// Takes a file that is not running off the list; the person's own file
  /// stays where it is.
  ///
  /// When the rest of its run would put it out of reach for good, it stays, and
  /// so does the run before it, until [answerRemoving]: the answer names whom
  /// to ask about.
  Future<OlderQuestion?> remove(String id) async {
    final file = state.files.firstWhereOrNull((file) => file.id == id);
    if (file == null || file.isRunning || _hasStarted(file)) return null;
    final runner = _runners[file.run];
    final sender = file.sender;
    final isInOrder = runner != null &&
        sender != null &&
        !runner.run.isLocking &&
        (file.isGoing || runner.blockers.containsKey(id));
    if (isInOrder) {
      if (runner.asked.containsKey(id)) return null;
      runner.asked[id] = Completer<void>();
      // It may stand in the core queue already, behind somebody else's.
      if (runner.currentId == id) _holdTurn(runner);
      final losesOlder = await recognition.losesOlder(sender, [
        for (final other in {
          ...runner.blockers,
          for (final file in state.files)
            if (file.run == runner.run && file.isGoing) file.id: file,
        }.values)
          if (other.id != id) other.order,
      ]);
      if (runner.asked.containsKey(id) && losesOlder) {
        runner.losing.add(id);
        return OlderQuestion(
          people: [sender],
          ids: {id},
          isAboutRemoving: true,
        );
      }
    }
    await answerRemoving(id, isTakenOff: true);
    return null;
  }

  /// Kept, it stays exactly where it was; either way its run goes on.
  Future<void> answerRemoving(String id, {required bool isTakenOff}) async {
    final runner = _runners.values
        .firstWhereOrNull((runner) => runner.asked.containsKey(id));
    final hasAsked = isTakenOff && (runner?.isLossKnown(id) ?? false);
    final dropped = isTakenOff ? _drop({id}) : null;
    if (hasAsked) {
      _change(
        {for (final file in _waitingIn(runner!)) file.id},
        (file) => file.moved(turn: file.turn, isLossAccepted: true),
      );
    }
    runner?.asked.remove(id)?.complete();
    if (runner != null && runner.currentId == id && !runner.isPaused) {
      if (runner.queuedId case final id?) runner.queue!.resumeFiles([id]);
    }
    await dropped;
    if (isTakenOff) await _markRivals();
  }

  void _holdTurn(_Runner runner) {
    if (runner.queuedId case final id?) runner.queue!.pauseFiles([id]);
  }

  /// The page that gave these shows how they ended.
  Future<void> dismiss(Iterable<String> ids) => _drop(ids.toSet());

  /// The cross on the bar of [chatId]'s page (null for Home): what has ended
  /// goes. What still waits for a button stays, and so does what had a password
  /// and was opened: it is kept nowhere else, so its list has to be seen first.
  Future<void> clear(String? chatId) => _drop({
        for (final file in state.of(chatId))
          if (canClear(file)) file.id,
      });

  static bool canClear(ListedFile file) =>
      !file.isGoing && !file.isUnstarted && !file.isOnlyHere;

  /// The list of [chatId]'s page closes. When [staysWhole] (something it shows
  /// goes on, or was still being read) everything on it is kept. Otherwise the
  /// person has seen how things ended, and what waited for a button there goes
  /// too, unless it was given while something went on.
  Future<void> leavePage(String? chatId, {required bool staysWhole}) async {
    final shown = {for (final file in state.on(chatId)) file.id};
    if (staysWhole) {
      return _change(
        {
          for (final file in state.files)
            if (shown.contains(file.id) && file.isUnstarted) file.id,
        },
        (file) => file.placed(on: file.placedOn, isKept: true),
      );
    }
    final leaving = {
      for (final file in state.files)
        if (shown.contains(file.id) &&
            !file.isGoing &&
            (file.isUnstarted
                ? file.placedOn == chatId && !file.isKept
                : file.isOf(chatId)))
          file.id,
    };
    // Somebody else's, dropped here: seen on this page, still on theirs.
    _change(
      {
        for (final file in state.files)
          if (chatId != null &&
              file.placedOn == chatId &&
              !file.isUnstarted &&
              !file.isOf(chatId))
            file.id,
      },
      (file) => file.placed(on: file.person!.chatId, isKept: file.isKept),
    );
    await _drop(leaving);
  }

  /// The share sheet took these.
  void markShared(Iterable<String> ids) => _change(
        ids.toSet(),
        (file) => switch (file.outcome) {
          FileWasLocked(:final item, :final chat) => file.moved(
              outcome: FileWasLocked(item, chat: chat, isShared: true),
            ),
          _ => file,
        },
      );

  Future<void> _drop(Set<String> ids) async {
    final dropped = [
      for (final file in state.files)
        if (ids.contains(file.id) && !file.isRunning && !_hasStarted(file))
          file,
    ];
    if (dropped.isEmpty) return;
    final gone = {for (final file in dropped) file.id};
    gone.forEach(_samples.remove);
    for (final runner in _runners.values) {
      runner.ids.removeAll(gone);
      gone.forEach(runner.blockers.remove);
    }
    _show(
      _withoutGoneBlockers([
        for (final file in state.files)
          if (!gone.contains(file.id)) file,
      ]),
    );
    for (final runner in _runners.values) {
      if (gone.contains(runner.currentId)) _leaveCoreQueue(runner);
      // Paused with nothing left, it would never end, and nobody could see it.
      final hasLeft =
          state.files.any((file) => file.run == runner.run && file.isGoing);
      if (runner.isPaused && !hasLeft) _goOn(runner);
    }
    for (final file in dropped) {
      if (file.outcome case final outcome?) {
        await _wipePlainCopy(outcome);
      } else {
        await _discard(file);
      }
    }
  }

  /// Its turn came, but the list has not heard yet that it runs.
  bool _hasStarted(ListedFile file) {
    final runner = _runners[file.run];
    if (!file.isGoing || runner == null || runner.currentId != file.id) {
      return false;
    }
    return runner.queue == null || _isInCore(runner);
  }

  /// The core queue has begun with the run's file, also when it is paused.
  static bool _isInCore(_Runner runner) =>
      runner.queue?.state.toBeProcessedFiles.any(
        (file) =>
            file.id == runner.queuedId &&
            file.status == FileProcessingStatus.inProgress,
      ) ??
      false;

  /// The person is removed: nothing of theirs goes on, and their results go.
  /// Answers once the running file has let go of their folder.
  Future<void> forgetChat(String chatId) async {
    final theirs = [
      for (final runner in _runners.values)
        if (runner.run.chat?.chatId == chatId) runner,
    ];
    for (final intake in _intakes) {
      intake.forget(chatId);
    }
    for (final runner in theirs) {
      cancel(runner.run);
    }
    await Future.wait([for (final runner in theirs) runner.ended.future]);
    await _drop({
      for (final file in state.files)
        if (file.person?.chatId == chatId || file.lockFor?.chatId == chatId)
          file.id,
    });
  }

  // -------------------------------------------------------------------------
  // Pages
  // -------------------------------------------------------------------------

  /// A page shows the queue from now on; [stopWatching] when it closes.
  void watch() => _pages++;

  void stopWatching() {
    if (--_pages > 0 || isClosed) return;
    _show([
      for (final file in state.files)
        if (file.outcome case final MessageWasOpened outcome
            when outcome.isKeptInHistory)
          file.moved(outcome: outcome.withoutText())
        else
          file,
    ]);
  }

  static FileOutcome _withoutKeptText(FileOutcome outcome) =>
      outcome is MessageWasOpened && outcome.isKeptInHistory
          ? outcome.withoutText()
          : outcome;

  // -------------------------------------------------------------------------
  // The app locks
  // -------------------------------------------------------------------------

  void _appLocked() => _lockDown();

  /// Nothing more is started, and nothing is left to show: names, results,
  /// plain copies and passwords go. What was asked for and is not done is
  /// counted here, each once: also files given while something went on, which
  /// the page said would be looked after. [countedElsewhere] and what is still
  /// on its way is counted when it comes back.
  void _lockDown({int countedElsewhere = 0}) {
    final files = state.files;
    var onTheirWay = countedElsewhere;
    final started = <String>{};
    for (final runner in _runners.values) {
      runner
        ..isDetached = true
        ..isStopping = true
        ..password = null
        ..handler?.cancel()
        ..forgetQuestions();
      if (_isInCore(runner) || runner.isMessageOpening) {
        onTheirWay++;
        started.add(runner.currentId!);
      } else {
        _leaveCoreQueue(runner);
      }
      if (runner.isPaused) _goOn(runner);
    }
    _runners.clear();
    _samples.clear();
    var notDone = files
        .where(
          (file) =>
              file.outcome == null &&
              !file.wasStopped &&
              (!file.isUnstarted || file.isKept),
        )
        .length;
    for (final intake in _intakes) {
      intake.isGone = true;
      if (intake.isListed) continue;
      if (intake.isKept) notDone += intake.filePaths.length;
      for (final filePath in intake.filePaths) {
        unawaited(userFileStore.discardPickedCopy(filePath));
      }
    }
    _intakes.clear();
    UnfinishedFiles.add(notDone - onTheirWay);
    if (!isClosed) emit(const FileQueueState());
    for (final file in files) {
      if (file.outcome case final outcome?) unawaited(_wipePlainCopy(outcome));
      // A locked file another app handed over may wait for the unlock.
      final path = file.file.filePath;
      if (started.contains(file.id) || userFileStore.isIncoming(path)) continue;
      unawaited(_discard(file));
    }
  }

  // -------------------------------------------------------------------------

  /// The rows of files locked just now, when they came before the word that
  /// the file is done; by the path of the locked file.
  final Map<String, int> _earlyRows = {};

  /// A file's history row, for the glow on the person's page: a locked file's
  /// always comes this way, an opened one's only when it could not be written
  /// at once.
  void _catchRow(NewMessageAdded added) {
    final row = added.message;
    if (row.type != MessageType.file) return;
    final sentPath =
        row.isSent ? userFileStore.resolve(row.encryptedMessage) : null;
    for (final file in state.files) {
      final outcome = switch (file.outcome) {
        FileWasLocked(:final item, :final chat, :final isShared)
            when item.lockedFilePath == sentPath =>
          FileWasLocked(
            item.withHistoryRow(row.id),
            chat: chat,
            isShared: isShared,
          ),
        FileWasOpened(:final opened, :final chat, historyRowId: null)
            when !row.isSent &&
                opened.keptRow?.encryptedMessage == row.encryptedMessage =>
          FileWasOpened(
            OpenedFile(name: opened.name, keptRow: row),
            chat: chat,
            historyRowId: row.id,
          ),
        _ => null,
      };
      if (outcome != null) return _end(file.id, outcome);
    }
    if (sentPath != null && isGoing(FileRunKind.locking, row.chatId)) {
      _earlyRows[sentPath] = row.id;
    }
  }

  void _isRunning(_Runner runner, String id, double progress) {
    if (runner.isDetached || isClosed) return;
    final isKnown = state.files.any((file) => file.id == id && file.isRunning);
    // A small file reports far more often than anybody can see.
    if (isKnown && (progress - runner.progress).abs() < 0.01) return;
    runner.progress = progress;
    if (isKnown) return _show();
    _change({id}, (file) => file.moved(turn: FileTurn.running));
  }

  void _end(String id, FileOutcome outcome) =>
      _change({id}, (file) => file.moved(outcome: outcome));

  void _change(Set<String> ids, ListedFile Function(ListedFile file) change) {
    if (ids.isEmpty) return;
    _show([
      for (final file in state.files)
        if (ids.contains(file.id)) change(file) else file,
    ]);
  }

  /// Emits [files] (the same list as before when only a run changed) with
  /// where every run stands.
  void _show([List<ListedFile>? files]) {
    if (isClosed) return;
    final shown = files ?? state.files;
    emit(
      FileQueueState(
        files: shown,
        readingOn: [for (final intake in _intakes) intake.page],
        runs: {
          for (final runner in _runners.values)
            runner.run: FileRunStatus(
              total: runner.ids.length,
              left: shown
                  .where(
                    (file) => file.isGoing && runner.ids.contains(file.id),
                  )
                  .length,
              progress: runner.progress,
              isPaused: runner.isPaused,
              isFileGoingOn: runner.isPaused &&
                  runner.run.isLocking &&
                  !runner.isHeld &&
                  _isInCore(runner),
            ),
        },
      ),
    );
  }

  /// The older one a file waited for has left the list, is done with, or
  /// cannot be used any more (gone, a folder now, not readable).
  static List<ListedFile> _withoutGoneBlockers(List<ListedFile> files) {
    final canStillOpen = {
      for (final file in files)
        if (file.canOpen || file.isGoing) file.key,
    };
    return [
      for (final file in files)
        if (file.isHeldBack && !canStillOpen.contains(file.heldBackBy))
          file.moved()
        else
          file,
    ];
  }

  Future<void> _discard(ListedFile file) =>
      userFileStore.discardPickedCopy(file.file.filePath);

  Future<void> _wipePlainCopy(FileOutcome outcome) async {
    if (outcome case FileWasOpened(:final opened)) {
      if (opened.plainPath case final copy?) await userFileStore.wipe(copy);
    }
  }

  @override
  Future<void> close() async {
    await _rows.cancel();
    return super.close();
  }
}

/// What the queue holds on to for one run while it goes.
class _Runner {
  _Runner(this.run, {this.password});

  final FileRun run;

  /// The run's own password, gone with it.
  String? password;

  /// Every file given to it since it began.
  final Set<String> ids = {};
  final Completer<void> ended = Completer<void>();

  /// Files of this run that could not be opened yet, as they were.
  final Map<String, ListedFile> blockers = {};

  /// The file whose turn it is, and how far it is.
  String? currentId;
  double progress = 0;
  bool isStopping = false;

  /// The app locked: what still comes back is only counted.
  bool isDetached = false;

  /// A message is being opened: at a lock nobody knows yet how it ends.
  bool isMessageOpening = false;

  /// Set while it is paused.
  Completer<void>? gate;
  bool get isPaused => gate != null;

  /// Its running file stands paused and keeps a thread of the core.
  bool isHeld = false;

  /// The files somebody was asked about before they are taken off, each until
  /// its answer ([FileQueueCubit.remove]).
  final Map<String, Completer<void>> asked = {};

  /// The ones among them the question was really put for.
  final Set<String> losing = {};

  bool isLossKnown(String id) => losing.remove(id);

  void forgetQuestions() {
    losing.clear();
    for (final question in asked.values) {
      question.complete();
    }
    asked.clear();
  }

  /// The running file's place in a core queue, or its password job.
  FileProcessingCubit<FileProcessingOption>? queue;
  int? queuedId;
  Completer<FileProcessingData?>? ending;
  FileProcessingHandler? handler;
}

/// Files a page has just given, until they are recognised.
class _Intake {
  _Intake(
    this.page,
    this.filePaths, {
    required this.runs,
    required this.isKept,
  });

  final String? page;
  final List<String> filePaths;

  /// What went on when they came, and was not cancelled since.
  final Set<FileRun> runs;

  /// People who were removed while these were read.
  final Set<String> _forgotten = {};

  void forget(String chatId) {
    _forgotten.add(chatId);
    runs.removeWhere((run) => run.chat?.chatId == chatId);
  }

  /// Of a removed person nothing is listed: neither what they sent, nor what was
  /// given on their page, except for what somebody else sent.
  bool isWanted(IncomingFile file) {
    if (_forgotten.isEmpty) return true;
    final sender = switch (file.recognition) {
      RecognisedChatFile(:final chat) => chat.chatId,
      RecognisedMessage(:final chat) => chat.chatId,
      _ => null,
    };
    return sender != null
        ? !_forgotten.contains(sender)
        : !_forgotten.contains(page);
  }

  /// Something went on when they came: they outlive their page.
  final bool isKept;

  /// They are on the list now.
  bool isListed = false;

  /// The app locked: they are nobody's any more.
  bool isGone = false;
}
