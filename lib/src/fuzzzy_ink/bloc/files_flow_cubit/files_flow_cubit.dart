import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fuzzzy_ink/src/src.dart';

part 'files_flow_state.dart';

/// The list of one page: what the app's queue ([FileQueueCubit]) has for it,
/// and what this page has to ask. The queue recognises the files, keeps them
/// and does the work; closing this page stops nothing.
///
/// - Nothing is locked or opened until the person presses that group's
///   button, with one exception: while files are being opened from a person,
///   or locked for the person whose page this is, more of the same join them.
/// - If something older is missing altogether and would be lost, the person is
///   asked ([OlderQuestion]): before files are opened, before they join a run,
///   and before one is taken off it. Questions come one after another, and an
///   answer is only for the files its question is about.
/// - Files with a password are asked for one password at a time.
/// - Invites and replies are never opened from here: [pairingRoute] looks at
///   one again and hands it to the screens that ask before they connect.
class FilesFlowCubit extends Cubit<FilesFlowState> {
  FilesFlowCubit({
    required this.recognition,
    required this.queue,
    this.person,
  }) : super(FilesFlowState(files: _byName(queue.state.on(person?.chatId)))) {
    queue.watch();
    _queueStates = queue.stream.listen((_) => _sync());
  }

  final RecognitionRepository recognition;
  final FileQueueCubit queue;

  /// Whose page the files are on; null for Home.
  final ChatGeneralData? person;

  late final StreamSubscription<FileQueueState> _queueStates;

  /// Asked one after another; the first one stands.
  final List<OlderQuestion> _questions = [];
  final Set<ListedFile> _stoppedAndAsked = {};
  bool? _staysWhole;
  void Function()? _stopWatchingLock;

  String? get _page => person?.chatId;

  // -------------------------------------------------------------------------
  // The list
  // -------------------------------------------------------------------------

  static List<ListedFile> _byName(List<ListedFile> files) => [...files]
    ..sort((a, b) => UserFileNames.compare(a.file.name, b.file.name));

  /// What the queue has for this page now.
  void _sync() {
    if (isClosed) return;
    final files = _byName(queue.state.on(_page));
    final isReading = queue.state.isReading(_page);
    // Most of what the queue says is progress, which the rows read themselves.
    if (isReading == state.isReading && _isSame(files, state.files)) return;
    final wasGoing = state.isGoing;
    emit(state.copyWith(files: files, isReading: isReading));
    _askWhereRunsStopped();
    if (wasGoing && !state.isGoing) unawaited(_judgeList());
  }

  /// A run looked once more before it spent a key and stopped: the same
  /// question as before Open, once for each file.
  void _askWhereRunsStopped() {
    final stopped = [
      for (final file in state.files)
        if (file.wouldLoseOlder &&
            !file.isFollowed &&
            !_stoppedAndAsked.contains(file))
          file,
    ];
    if (stopped.isEmpty) return;
    _stoppedAndAsked.addAll(stopped);
    final people = {
      for (final file in stopped) file.sender!.chatId: file.sender!,
    };
    _ask(
      OlderQuestion(
        people: people.values.toList(),
        ids: {for (final file in stopped) file.id},
      ),
    );
  }

  static bool _isSame(List<ListedFile> a, List<ListedFile> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!identical(a[i], b[i])) return false;
    }
    return true;
  }

  /// Adds picked or dropped files: the queue recognises them, and those for a
  /// run that goes on join it.
  Future<void> addFiles(List<String> filePaths) async {
    if (filePaths.isEmpty) return;
    final adding =
        queue.add(filePaths, person: person, isPageOpen: () => !isClosed);
    emit(state.copyWith(repeatedCount: 0));
    _sync();
    final added = await adding;
    if (isClosed) return;
    emit(state.copyWith(repeatedCount: added.repeated));
    _sync();
    await _judgeList();
    if (added.question case final question?) _ask(question);
  }

  /// Older things missing before what would open.
  Future<void> _judgeList() async {
    if (isClosed) return;
    final missing = await _missingOlder(state.toOpen);
    if (isClosed) return;
    emit(state.copyWith(missingOlderFrom: missing));
    _sync();
  }

  /// Takes one file off the list, by its [ListedFile.id]; the person's own
  /// file stays where it is. One whose run would put it out of reach is asked
  /// about first.
  Future<void> removeFile(String id) async {
    if (state.phase != FilesPhase.list) return;
    final file =
        state.files.firstWhereOrNull((file) => file.id == id || file.key == id);
    if (file == null) return;
    final question = await queue.remove(file.id);
    if (question != null) {
      return isClosed
          ? queue.answerRemoving(file.id, isTakenOff: false)
          : _ask(question);
    }
    _sync();
    await _judgeList();
  }

  /// Locks the files that wait here for [chat]: on a person's page hers, on
  /// Home the ones that are for nobody yet, never another person's.
  void lockFor(ChatGeneralData chat) => _lock(chat, state.toLockFor(_page));

  /// Locks the files that were stopped, or wait, for [chat] and nobody else.
  void lockWaitingFor(ChatGeneralData chat) =>
      _lock(chat, state.toLockFor(chat.chatId));

  void _lock(ChatGeneralData chat, List<ListedFile> files) {
    if (state.isReading) return;
    queue.lock(chat, files, placedOn: _page);
    _sync();
  }

  /// Lists the files that could not be locked as ready once more.
  Future<void> prepareAgain() async {
    await queue.prepareAgain([
      for (final file in state.notLocked)
        if ((file.outcome! as FileWasNotLocked).canTryAgain) file.id,
    ]);
    _sync();
  }

  /// The files for nobody yet, for the Lock flow that asks for their password.
  List<String> get pathsToLock =>
      [for (final file in state.toLockFor(null)) file.file.filePath];

  /// Where the invite or reply [key] goes on, looked at once more: the invite
  /// may have been answered since it was listed, and then another reply is a
  /// warning. Null when it is nothing to go on with any more (the list says
  /// why). A reply always asks "Connect with {name}?" first: a file here was
  /// dropped or picked with others, never pasted on purpose.
  Future<OpenRoute?> pairingRoute(String key) async {
    final listed = state.files.firstWhereOrNull((file) => file.key == key);
    if (listed == null || !listed.isPairing || state.isReading) return null;
    // Asked again here: the list may have changed since it was marked.
    final rivals = await recognition.rivalReplies([
      for (final file in state.pairings)
        if (file.recognition case final RecognisedReply reply) reply,
    ]);
    if (rivals.contains(listed.recognition)) return null;
    final again = await recognition.recogniseIncoming(listed.file.filePath);
    if (isClosed) return null;
    queue.recognisedAgain(listed.id, again);
    _sync();
    return switch (again.recognition) {
      RecognisedInvite(:final invitation) => OpenRouteInvite(invitation),
      RecognisedReply(:final chat, :final acceptance) =>
        OpenRouteReply(chat: chat, acceptance: acceptance, arrived: true),
      RecognisedSecondReply(:final chat) => OpenRouteSecondReply(chat),
      _ => null,
    };
  }

  // -------------------------------------------------------------------------
  // Opening
  // -------------------------------------------------------------------------

  Future<List<ChatGeneralData>> _missingOlder(List<ListedFile> files) async {
    final byPerson = <String, List<ListedFile>>{};
    for (final listed in files) {
      final sender = listed.sender;
      if (sender != null) (byPerson[sender.chatId] ??= []).add(listed);
    }
    return [
      for (final MapEntry(key: chatId, value: files) in byPerson.entries)
        if (await recognition.losesOlder(
          files.first.sender!,
          files.map((listed) => listed.order),
          alreadyOpening: queue.ordersGoingFrom(chatId),
        ))
          files.first.sender!,
    ];
  }

  /// Opens every file and message on the list, and asks for the password of
  /// those that need one. Answers when what it gave to the queue has ended.
  ///
  /// When that would put something older out of reach which is not here,
  /// nothing is opened and the person is asked ([FilesFlowState.question]).
  /// With [evenIfOlderIsMissing] this is the yes to that question, for exactly
  /// the files it is about.
  Future<void> openAll({bool evenIfOlderIsMissing = false}) async {
    if (state.phase != FilesPhase.list || state.isReading) return;
    if (evenIfOlderIsMissing) {
      final question = _questions.firstOrNull;
      if (question == null) return _open(state.toOpen);
      _nextQuestion();
      if (question.isAboutRemoving) {
        await queue.answerRemoving(question.ids.single, isTakenOff: true);
        _sync();
        return _judgeList();
      }
      return _open(
        [
          for (final file in state.toOpen)
            if (question.ids.contains(file.id)) file,
        ],
        evenIfOlderIsMissing: {
          for (final chat in question.people) chat.chatId,
        },
      );
    }
    final toOpen = state.toOpen;
    final missing = await _missingOlder(toOpen);
    // Pressed twice, or the list changed: the next press looks again.
    if (isClosed || state.phase != FilesPhase.list || state.isReading) return;
    if (missing.isEmpty) return _open(state.toOpen);
    _ask(
      OlderQuestion(
        people: missing,
        ids: {for (final file in toOpen) file.id},
      ),
    );
  }

  /// [evenIfOlderIsMissing]: the people the person was asked about.
  Future<void> _open(
    List<ListedFile> toOpen, {
    Set<String> evenIfOlderIsMissing = const {},
  }) async {
    final needsPassword = toOpen.any((file) => file.needsPassword);
    emit(
      state.copyWith(
        phase: needsPassword ? FilesPhase.password : null,
        isPasswordWrong: false,
        didPasswordFitSome: false,
      ),
    );
    if (needsPassword) _watchLock();
    final given = queue.open(
      [
        for (final file in toOpen)
          if (!file.needsPassword) file,
      ],
      placedOn: _page,
      evenIfOlderIsMissing: evenIfOlderIsMissing,
    );
    _sync();
    await given.ended;
    _sync();
    await _judgeList();
  }

  void _ask(OlderQuestion question) {
    _questions.add(question);
    if (_questions.length > 1) return;
    emit(
      state.withQuestion(question, missingOlderFrom: _alsoMissing(question)),
    );
  }

  /// A question about taking one off says nothing about what waits here.
  List<ChatGeneralData> _alsoMissing(OlderQuestion question) =>
      question.isAboutRemoving ? state.missingOlderFrom : question.people;

  void _nextQuestion() {
    if (_questions.isNotEmpty) _questions.removeAt(0);
    emit(state.withQuestion(_questions.firstOrNull));
  }

  /// "Not now": nothing was opened, and a file that was to be taken off keeps
  /// its place.
  void keepForLater() {
    final question = _questions.firstOrNull;
    _nextQuestion();
    if (question == null || !question.isAboutRemoving) return;
    unawaited(queue.answerRemoving(question.ids.single, isTakenOff: false));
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
  /// count as not done, unless the queue counts them anyway.
  void _watchLock() {
    _settle();
    final asked = state.needingPassword
        .where((file) => file.isUnstarted && !file.isKept)
        .length;
    _stopWatchingLock =
        UnfinishedFiles.onAppLocked(() => UnfinishedFiles.add(asked));
  }

  void _settle() {
    _stopWatchingLock?.call();
    _stopWatchingLock = null;
  }

  /// The person leaves the page. When something goes on now, everything stays
  /// in the queue, also what ends before the page is gone.
  void leave() => _staysWhole = _isBusy;

  bool get _isBusy => queue.state.on(_page).any((file) => file.isGoing);

  @override
  Future<void> close() async {
    _settle();
    unawaited(_queueStates.cancel());
    final closed = super.close();
    for (final question in _questions) {
      if (!question.isAboutRemoving) continue;
      await queue.answerRemoving(question.ids.single, isTakenOff: false);
    }
    await queue.leavePage(_page, staysWhole: _staysWhole ?? _isBusy);
    queue.stopWatching();
    return closed;
  }
}
