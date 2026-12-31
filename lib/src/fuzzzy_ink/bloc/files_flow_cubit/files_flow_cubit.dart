import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fuzzzy_ink/src/src.dart';

part 'files_flow_state.dart';

/// Several files at once, or anything dropped on a person's page: every file
/// is recognised by its content ([RecognitionRepository]; nothing is spent)
/// and listed by what can be done with it. Lock and Open give the files to the
/// app's queue ([FileQueueCubit]), which goes on when this page closes; the
/// list shows them there beside the ones that still wait for a button, and
/// finishing one group leaves the other as it was.
///
/// - Nothing is locked or opened until the person presses that group's
///   button, with one exception: while files are being opened from a person,
///   or locked for the person whose page this is, more of the same join them.
/// - If something older is missing altogether and would be lost, the person is
///   asked before anything is given to the queue, also before files join.
/// - Files with a password are asked for one password at a time.
/// - Invites and replies are never opened from here: [pairingRoute] looks at
///   one again and hands it to the screens that ask before they connect.
///
/// A phone's picker copies of files the queue never got go when they leave the
/// list and when the page closes. Closing the page also dismisses the results
/// it showed, unless something it shows still goes on.
class FilesFlowCubit extends Cubit<FilesFlowState> {
  FilesFlowCubit({
    required this.recognition,
    required this.userFileStore,
    required this.queue,
    this.person,
  }) : super(FilesFlowState(files: _byName(queue.state.on(person?.chatId)))) {
    queue.watch();
    _queueStates = queue.stream.listen((_) => _sync());
  }

  final RecognitionRepository recognition;
  final UserFileStore userFileStore;
  final FileQueueCubit queue;

  /// Whose page the files are on; null for Home.
  final ChatGeneralData? person;

  late final StreamSubscription<FileQueueState> _queueStates;

  /// The files of this page the queue has not got.
  List<ListedFile> _ready = const [];

  /// Files given to this page and not used or dropped yet, also while they are
  /// still being recognised.
  final Set<String> _held = {};
  Future<void> _intake = Future<void>.value();

  /// The files the question about older ones is about; null for all.
  Set<String>? _askedAbout;
  bool _isLeftGoing = false;
  void Function()? _stopWatchingLock;

  String? get _page => person?.chatId;

  // -------------------------------------------------------------------------
  // The list
  // -------------------------------------------------------------------------

  static List<ListedFile> _byName(List<ListedFile> files) => [...files]
    ..sort((a, b) => UserFileNames.compare(a.file.name, b.file.name));

  /// The page's own files and the queue's, as they are now. A file the queue
  /// has got is not the page's any more.
  void _sync() {
    if (isClosed) return;
    final queued = queue.state.on(_page);
    final given = {
      for (final file in queued)
        if (file.isGoing) file.file.filePath,
    };
    if (_ready.any((file) => given.contains(file.file.filePath))) {
      _ready = [
        for (final file in _ready)
          if (!given.contains(file.file.filePath)) file,
      ];
      _held.removeAll(given);
    }
    final files = _byName([..._ready, ...queued]);
    // Most of what the queue says is progress, which the rows read themselves.
    if (_isSame(files, state.files)) return;
    final wasGoing = state.isGoing;
    emit(state.copyWith(files: files));
    if (wasGoing && !state.isGoing) unawaited(_judgeList());
  }

  static bool _isSame(List<ListedFile> a, List<ListedFile> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!identical(a[i], b[i])) return false;
    }
    return true;
  }

  /// Adds picked or dropped files: they are recognised, and those for a run
  /// that goes on join it.
  Future<void> addFiles(List<String> filePaths) async {
    if (filePaths.isEmpty) return;
    _held.addAll(filePaths);
    return _intake = _intake.then((_) => _recognise(filePaths));
  }

  Future<void> _recognise(List<String> filePaths) async {
    if (isClosed) return;
    emit(state.copyWith(isReading: true, repeatedCount: 0));
    bool isInUse(ListedFile file) =>
        file.isOpened || (file.outcome == null && !file.isUnusable);
    final (:files, :repeated) = await recognition.recogniseFiles(
      filePaths,
      known: {
        // One that did not work out, or was locked, may be added again.
        for (final listed in state.files)
          if (isInUse(listed)) listed.key,
        // A locked file opens once, whichever page it was given on.
        for (final listed in queue.state.files)
          if (isInUse(listed) && listed.run?.kind == FileRunKind.opening)
            listed.key,
      },
    );
    if (isClosed) return;
    final newKeys = {for (final file in files) file.key};
    // Onto the list as it is now: something may have left it meanwhile.
    _ready = [
      for (final file in _ready)
        if (!newKeys.contains(file.key)) file,
      for (final file in files) ListedFile(file, placedOn: _page),
    ];
    emit(
      state.copyWith(
        files: _byName([..._ready, ...queue.state.on(_page)]),
        repeatedCount: repeated.length,
      ),
    );
    // Tried once more: how it ended before does not matter now.
    await queue.dismiss([
      for (final file in queue.state.on(_page))
        if (newKeys.contains(file.key) &&
            !file.isGoing &&
            file.outcome is! FileWasLocked)
          file.id,
    ]);
    await _judgeList();
    await _join(newKeys);
    if (!isClosed) emit(state.copyWith(isReading: false));
  }

  /// New files whose person has a run that goes on belong to it: they were
  /// recognised, and the queue puts them where they have to be. A file only
  /// named like a locked one still waits for the button, because its name says
  /// it was meant for Open.
  Future<void> _join(Set<String> newKeys) async {
    if (isClosed) return;
    final person = this.person;
    bool isGoing(FileRunKind kind, ChatGeneralData? chat) =>
        chat != null && queue.isGoing(kind, chat.chatId);
    final added = _ready.where((file) => newKeys.contains(file.key)).toList();

    final toLock = [
      for (final file in added)
        if (file.canLock &&
            !file.file.isOnlyNamedLocked &&
            isGoing(FileRunKind.locking, person))
          file,
    ];
    if (toLock.isNotEmpty) queue.lock(person!, toLock, placedOn: _page);

    final toOpen = [
      for (final file in added)
        if (file.canOpen && isGoing(FileRunKind.opening, file.sender)) file,
    ];
    final missing = await _missingOlder(_byPerson(toOpen));
    if (isClosed) return;
    final losing = {for (final chat in missing) chat.chatId};
    queue.open(
      [
        for (final file in toOpen)
          if (!losing.contains(file.sender!.chatId)) file,
      ],
      placedOn: _page,
    );
    _sync();
    if (missing.isEmpty) return;
    _askedAbout = {
      for (final file in toOpen)
        if (losing.contains(file.sender!.chatId)) file.key,
    };
    emit(state.copyWith(missingOlderFrom: missing, asksAboutOlder: true));
  }

  /// What the files on the list mean for each other: two different replies to
  /// one invite, and older things missing before what would open.
  Future<void> _judgeList() async {
    if (isClosed) return;
    final rivals = await _rivalReplies();
    final missing = await _missingOlder(_byPerson(state.toOpen));
    if (isClosed) return;
    _ready = [
      for (final file in _ready)
        if (file.isRivalReply == rivals.contains(file.recognition))
          file
        else
          file.markedAsRival(isRival: !file.isRivalReply),
    ];
    emit(state.copyWith(missingOlderFrom: missing));
    _sync();
  }

  Future<List<RecognisedReply>> _rivalReplies() => recognition.rivalReplies([
        for (final file in _ready)
          if (file.recognition case final RecognisedReply reply) reply,
      ]);

  /// Takes one file off the list, by its [ListedFile.id]; the person's own
  /// file stays where it is.
  Future<void> removeFile(String id) async {
    if (state.phase != FilesPhase.list || state.isReading) return;
    final removed = _ready.firstWhereOrNull((file) => file.key == id);
    if (removed == null) {
      final queued = state.files
          .firstWhereOrNull((file) => file.id == id || file.key == id);
      if (queued != null) await queue.remove(queued.id);
    } else {
      _ready = [
        for (final file in _ready)
          if (!identical(file, removed)) file,
      ];
      _sync();
      await _discard(removed.file.filePath);
    }
    _sync();
    await _judgeList();
  }

  /// Locks the ordinary files for [chat].
  void lockFor(ChatGeneralData chat) {
    if (state.isReading) return;
    queue.lock(chat, state.toLock, placedOn: _page);
    _sync();
  }

  /// The ordinary files, for the Lock flow that asks for their password. They
  /// stay this page's until that flow gives them to the queue.
  List<String> get pathsToLock =>
      [for (final file in state.toLock) file.file.filePath];

  /// Where the invite or reply [key] goes on, looked at once more: the invite
  /// may have been answered since it was listed, and then another reply is a
  /// warning. Null when it is nothing to go on with any more (the list says
  /// why). A reply always asks "Connect with {name}?" first: a file here was
  /// dropped or picked with others, never pasted on purpose.
  Future<OpenRoute?> pairingRoute(String key) async {
    final listed = _ready.firstWhereOrNull((file) => file.key == key);
    if (listed == null || !listed.isPairing || state.isReading) return null;
    // Asked again here: the list may have changed since it was marked.
    if ((await _rivalReplies()).contains(listed.recognition)) return null;
    final again = await recognition.recogniseIncoming(listed.file.filePath);
    if (isClosed) return null;
    _ready = [
      for (final file in _ready)
        if (file.key == key) ListedFile(again, placedOn: _page) else file,
    ];
    _sync();
    return switch (again.recognition) {
      RecognisedInvite(:final invitation) => OpenRouteInvite(invitation),
      RecognisedReply(:final chat, :final acceptance) =>
        OpenRouteReply(chat: chat, acceptance: acceptance, arrived: true),
      RecognisedSecondReply(:final chat) => OpenRouteSecondReply(chat),
      _ => null,
    };
  }

  Future<void> _discard(String filePath) async {
    _held.remove(filePath);
    await userFileStore.discardPickedCopy(filePath);
  }

  // -------------------------------------------------------------------------
  // Opening
  // -------------------------------------------------------------------------

  static Iterable<List<ListedFile>> _byPerson(List<ListedFile> files) {
    final byPerson = <String, List<ListedFile>>{};
    for (final listed in files) {
      final sender = listed.sender;
      if (sender != null) (byPerson[sender.chatId] ??= []).add(listed);
    }
    return byPerson.values;
  }

  Future<List<ChatGeneralData>> _missingOlder(
    Iterable<List<ListedFile>> items,
  ) async {
    return [
      for (final ofPerson in items)
        if (await recognition.losesOlder(
          ofPerson.first.sender!,
          ofPerson.map((listed) => listed.order),
          alreadyOpening: [
            for (final file in queue.state.files)
              if (file.isGoing &&
                  file.sender?.chatId == ofPerson.first.sender!.chatId)
                file.order,
          ],
        ))
          ofPerson.first.sender!,
    ];
  }

  /// Opens every file and message on the list, and asks for the password of
  /// those that need one. Answers when what it gave to the queue has ended.
  ///
  /// When that would put something older out of reach which is not here,
  /// nothing is opened and [FilesFlowState.asksAboutOlder] is set, unless the
  /// person already said to go on ([evenIfOlderIsMissing]).
  Future<void> openAll({bool evenIfOlderIsMissing = false}) async {
    if (state.phase != FilesPhase.list || state.isReading) return;
    if (!evenIfOlderIsMissing) {
      _askedAbout = null;
      final missing = await _missingOlder(_byPerson(state.toOpen));
      // Pressed twice, or the list changed: the next press looks again.
      if (isClosed || state.phase != FilesPhase.list || state.isReading) return;
      if (missing.isNotEmpty) {
        emit(state.copyWith(missingOlderFrom: missing, asksAboutOlder: true));
        return;
      }
    }
    final askedAbout = _askedAbout;
    _askedAbout = null;
    final toOpen = [
      for (final file in state.toOpen)
        if (askedAbout == null || askedAbout.contains(file.key)) file,
    ];
    final needsPassword = toOpen.any((file) => file.needsPassword);
    emit(
      state.copyWith(
        phase: needsPassword ? FilesPhase.password : null,
        isPasswordWrong: false,
        didPasswordFitSome: false,
        asksAboutOlder: false,
      ),
    );
    if (needsPassword) _watchLock();
    final given = queue.open(
      [
        for (final file in toOpen)
          if (!file.needsPassword) file,
      ],
      placedOn: _page,
    );
    _sync();
    await given.ended;
    _sync();
    await _judgeList();
  }

  /// "Not now": nothing was opened.
  void keepForLater() {
    _askedAbout = null;
    emit(state.copyWith(asksAboutOlder: false));
  }

  /// Tries [password] on every file that still needs one. The ones it does
  /// not fit stay, and the question comes back for them.
  Future<void> openWithPassword(String password) async {
    if (state.phase != FilesPhase.password) return;
    if (password.isEmpty) {
      emit(state.copyWith(isPasswordWrong: true));
      return;
    }
    final given = queue.openWithPassword(
      state.needingPassword,
      password,
      placedOn: _page,
    );
    _settle();
    emit(
      state.copyWith(
        phase: FilesPhase.list,
        isPasswordWrong: false,
        didPasswordFitSome: false,
      ),
    );
    _sync();
    await given.ended;
    if (isClosed) return;
    _sync();
    final tried = state.files.where((file) => given.ids.contains(file.id));
    final hasLeft = tried.any((file) => file.isPasswordWrong);
    final wasStopped = tried.any((file) => file.wasStopped);
    if (!hasLeft || wasStopped || state.phase != FilesPhase.list) return;
    final didFitSome = tried.any((file) => file.isOpened);
    emit(
      state.copyWith(
        phase: FilesPhase.password,
        isPasswordWrong: !didFitSome,
        didPasswordFitSome: didFitSome,
      ),
    );
    _watchLock();
  }

  /// Back from the password question to the list.
  void backToList() {
    if (state.phase != FilesPhase.password) return;
    emit(state.copyWith(phase: FilesPhase.list));
    _settle();
  }

  /// Open was pressed for files that wait for their password: at a lock they
  /// count as not done, like what the queue has.
  void _watchLock() {
    _settle();
    _stopWatchingLock = UnfinishedFiles.onAppLocked(
      () => UnfinishedFiles.add(
        _ready.where((file) => file.needsPassword).length,
      ),
    );
  }

  void _settle() {
    _stopWatchingLock?.call();
    _stopWatchingLock = null;
  }

  /// The person leaves the page. What goes on now stays in the queue with
  /// everything it belongs to, also when it ends before the page is gone.
  void leave() => _isLeftGoing = state.isGoing;

  @override
  Future<void> close() async {
    _settle();
    unawaited(_queueStates.cancel());
    final closed = super.close();
    if (!_isLeftGoing && !queue.state.on(_page).any((file) => file.isGoing)) {
      await queue.dismissEnded(_page);
    }
    queue.stopWatching();
    final given = {
      for (final file in queue.state.files)
        if (file.isGoing) file.file.filePath,
    };
    for (final filePath in _held.difference(given)) {
      await _discard(filePath);
    }
    return closed;
  }
}
