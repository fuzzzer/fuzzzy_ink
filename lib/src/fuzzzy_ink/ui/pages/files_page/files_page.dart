import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:fuzzzy_ui_kit/fuzzzy_ui_kit.dart';
import 'package:go_router/go_router.dart';

export 'components/components.dart';
export 'widgets/widgets.dart';

/// Several files at once, and anything dropped on a person's page: what each
/// file is, then one button per action, Lock and Open. The app's queue does
/// the work ([FileQueueCubit]) and this page shows it: what runs, what waits,
/// how the rest ended. It can be left at any time, and the bar on the person's
/// page ([FileQueueBar]) comes back here. Shown on its own route, or in place
/// by Lock and Open.
///
/// One thing alone ends on the screen Lock and Open always showed for it.
class FilesPage extends StatelessWidget {
  const FilesPage({super.key, required this.payload});

  final FilesPagePayload payload;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) {
            final cubit = FilesFlowCubit(
              recognition: sl.get<RecognitionRepository>(),
              queue: context.read<FileQueueCubit>(),
              person: payload.person,
            );
            unawaited(cubit.addFiles(payload.filePaths));
            return cubit;
          },
        ),
        // Opens a kept file again for Open and Save; wipes every plain copy
        // it made when the page closes.
        BlocProvider(
          create: (_) => ChatFileCubit(
            cryptoCoreService: sl.get<CryptoCoreService>(),
            userFileStore: sl.get<UserFileStore>(),
          ),
        ),
      ],
      child: FilesFlowView(
        person: payload.person,
        returnsToPerson: payload.returnsToPerson,
      ),
    );
  }
}

class FilesFlowView extends StatefulWidget {
  const FilesFlowView({super.key, this.person, this.returnsToPerson = false});

  final ChatGeneralData? person;
  final bool returnsToPerson;

  @override
  State<FilesFlowView> createState() => _FilesFlowViewState();
}

class _FilesFlowViewState extends State<FilesFlowView> {
  /// Lock with a password is shown in place, for these files.
  List<String>? _pathsForPassword;

  /// The opened message that is being read, by the key of its file.
  String? _readingKey;
  bool _isPicking = false;

  /// The question that was shown last; each is shown once.
  OlderQuestion? _asked;

  FilesFlowCubit get _cubit => context.read<FilesFlowCubit>();

  // -------------------------------------------------------------------------
  // Lock
  // -------------------------------------------------------------------------

  void _lock() {
    final person = widget.person;
    if (person != null) return _cubit.lockFor(person);
    // From Home: "Who's it for?" first, as always.
    final people = context.read<ChatGeneralDataListCubit>().state;
    showLockWhoSheet(
      context,
      people: people.chatList ?? const [],
      verifiedChatIds: people.verifiedChatIds,
      onChosen: _lockForChosen,
    );
  }

  void _lockForChosen(LockPagePayload target) {
    if (!mounted) return;
    final chat = target.chat;
    if (chat != null) return _cubit.lockFor(chat);
    setState(() => _pathsForPassword = _cubit.pathsToLock);
  }

  // -------------------------------------------------------------------------
  // Open
  // -------------------------------------------------------------------------

  Future<void> _open({bool evenIfOlderIsMissing = false}) async {
    final list = context.read<ChatGeneralDataListCubit>();
    await _cubit.openAll(evenIfOlderIsMissing: evenIfOlderIsMissing);
    // A message in or refused can change a chat's trust in the core: the
    // chips are read again, as Open does.
    unawaited(list.refreshVerification());
  }

  /// Opening would lose something older that is not here: once lost it cannot
  /// be opened any more, so the person decides, and nothing is opened yet.
  ///
  /// Taking a waiting file off has words of its own: there the person opens
  /// nothing, and may lose the very file they take off.
  Future<void> _askAboutOlder(OlderQuestion question) async {
    final l = context.fuzzzyInkLocalizations;
    final isAboutRemoving = question.isAboutRemoving;
    final goesOn = await FuzzzyDialog.show<bool>(
      context,
      qaId: 'files.older',
      title: isAboutRemoving ? l.queueTakeOffTitle : l.openOlderTitle,
      content: Text(
        [
          for (final chat in question.people)
            isAboutRemoving
                ? l.queueTakeOffLine(chat.chatName)
                : l.openOlderMissing(chat.chatName),
        ].join('\n\n'),
      ),
      actions: [
        Builder(
          builder: (dialogContext) => FuzzzyButton(
            label: isAboutRemoving ? l.queueKeepOnList : l.openLinkNotNow,
            size: FuzzzyButtonSize.s,
            qaId: 'files.older.notNow',
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
        ),
        Builder(
          builder: (dialogContext) => FuzzzyButton(
            label: isAboutRemoving ? l.queueTakeOff : l.openAnyway,
            variant: FuzzzyButtonVariant.destructive,
            size: FuzzzyButtonSize.s,
            qaId: 'files.older.open',
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ),
      ],
    );
    if (!mounted) return;
    if (goesOn ?? false) return _open(evenIfOlderIsMissing: true);
    _cubit.keepForLater();
  }

  /// An invite or a reply: on top of the list, on the screens that ask
  /// before they connect anyone.
  Future<void> _openPairing(ListedFile file) async {
    final route = await _cubit.pairingRoute(file.key);
    if (!mounted || route == null) return;
    switch (route) {
      case OpenRouteInvite(:final invitation):
        await context.push(AppRouter.chatAccept, extra: invitation);
      case OpenRouteReply(:final chat, :final acceptance, :final arrived):
        await context.push(
          AppRouter.chatInvitation,
          extra: ChatInvitationPagePayload(
            chatName: chat.chatName,
            chatId: chat.chatId,
            prefillAcceptanceContent: acceptance,
            confirmReply: arrived,
          ),
        );
      case OpenRouteSecondReply(:final chat):
        await context.push(AppRouter.personAnsweredTwice, extra: chat);
    }
  }

  Future<void> _add() async {
    if (_isPicking) return;
    setState(() => _isPicking = true);
    try {
      final picked = await pickFilePaths(context);
      if (mounted) await _cubit.addFiles(picked);
    } catch (error) {
      logger.w('FILES: could not pick files: $error');
      if (mounted) {
        FuzzzyToast.show(
          context,
          message: context.fuzzzyInkLocalizations.errorPickingFiles,
        );
      }
    } finally {
      if (mounted) setState(() => _isPicking = false);
    }
  }

  // -------------------------------------------------------------------------
  // Leaving
  // -------------------------------------------------------------------------

  /// Something goes on: back to where the files came from, whose bar shows it.
  /// Everything went to one person: their page, with the new row glowing.
  void _leave() {
    _cubit.leave();
    final state = _cubit.state;
    if (state.isGoing) return context.goBack();
    final l = context.fuzzzyInkLocalizations;
    final rows = <String, (ChatGeneralData, int?)>{};
    var hasOpened = false;
    var isRowMissing = false;
    for (final file in state.files) {
      final (chat, rowId) = switch (file.outcome) {
        FileWasLocked(:final chat, :final item) => (chat, item.historyRowId),
        FileWasOpened(:final chat, :final historyRowId) => (chat, historyRowId),
        MessageWasOpened(:final chat, :final historyRowId) => (
            chat,
            historyRowId,
          ),
        _ => (null, null),
      };
      if (chat == null) continue;
      if (file.isOpened) {
        hasOpened = true;
        if (rowId == null) isRowMissing = true;
      }
      final known = rows[chat.chatId]?.$2;
      rows[chat.chatId] = (
        chat,
        rowId == null || (known != null && known > rowId) ? known : rowId,
      );
    }

    if (rows.length == 1) {
      final (chat, rowId) = rows.values.single;
      return landOnPerson(
        context,
        chat: chat,
        returnsToPerson: widget.returnsToPerson,
        historyRowId: rowId,
        toast: isRowMissing
            ? l.historyNotSavedYet
            : hasOpened
                ? l.openedInHistoryNow(chat.chatName)
                : null,
        castMoment: hasOpened ? FuzzzyCastMoment.opened : null,
      );
    }
    for (final (chat, rowId) in rows.values) {
      if (rowId != null) {
        RecentHistoryRow.mark(chatId: chat.chatId, messageId: rowId);
      }
    }
    context.goBack();
  }

  // -------------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    final pathsForPassword = _pathsForPassword;
    if (pathsForPassword != null) {
      return LockPage(
        payload: const LockPagePayload.password(),
        filePaths: pathsForPassword,
        onFinished: () => setState(() => _pathsForPassword = null),
      );
    }

    return BlocConsumer<FilesFlowCubit, FilesFlowState>(
      listenWhen: (previous, current) =>
          (previous.isGoing && !current.isGoing) ||
          (!previous.isPasswordWrong && current.isPasswordWrong) ||
          _isNewQuestion(previous, current),
      listener: (context, state) {
        if (state.question case final question? when question != _asked) {
          _asked = question;
          unawaited(_askAboutOlder(question));
        } else if (state.isPasswordWrong) {
          InkHaptics.heavy();
        } else if (state.opened.isNotEmpty) {
          InkHaptics.light();
          CastKeeperCues.cue(CastKeeperCue.opened);
        } else if (state.locked.isNotEmpty) {
          InkHaptics.medium();
          CastKeeperCues.cue(CastKeeperCue.locked);
        }
      },
      builder: (context, state) {
        final cubit = context.read<FilesFlowCubit>();
        if (state.phase == FilesPhase.password) {
          return SensitiveScreen(
            child: _backTo(cubit.backToList, _passwordView(context, state)),
          );
        }
        final only = state.files.length == 1 && !state.isReading
            ? _onlyFile(context, state.files.single)
            : null;
        if (only != null) return only;
        final reading = state.files
            .firstWhereOrNull((file) => file.id == _readingKey)
            ?.outcome;
        if (reading is MessageWasOpened && reading.text != null) {
          void back() => setState(() => _readingKey = null);
          return SensitiveScreen(
            child: _backTo(back, _message(reading, onDone: back)),
          );
        }
        if (_isOnlyLocking(state)) return _onlyLocked(state);
        return SensitiveScreen(
          child: _backTo(
            state.hasOutcomes ? _leave : null,
            FilesListView(
              person: widget.person,
              state: state,
              onAdd: _isPicking ? null : _add,
              onDropped: cubit.addFiles,
              onRemove: cubit.removeFile,
              onLock: _lock,
              onLockWaitingFor: cubit.lockWaitingFor,
              onLockAgain: cubit.prepareAgain,
              onShared: context.read<FileQueueCubit>().markShared,
              onOpen: _open,
              onOpenPairing: _openPairing,
              onRead: (file) => setState(() => _readingKey = file.id),
              onClose: _leave,
            ),
          ),
        );
      },
    );
  }

  static bool _isNewQuestion(FilesFlowState previous, FilesFlowState current) =>
      current.question != null && previous.question != current.question;

  /// Several files locked for one person, or with one password, and nothing
  /// else on the list: the screen Lock always ended on, with Share.
  bool _isOnlyLocking(FilesFlowState state) =>
      state.isFinished &&
      state.files.isNotEmpty &&
      state.locked.length + state.notLocked.length == state.files.length &&
      {for (final file in state.files) file.run}.length == 1;

  Widget _onlyLocked(FilesFlowState state) {
    return _backTo(
      _leave,
      FileDropArea(
        onDropped: _cubit.addFiles,
        child: LockedFilesView(
          chat: state.files.first.run?.chat,
          locked: state.locked,
          notLocked: state.notLocked,
          onShared: context.read<FileQueueCubit>().markShared,
          onLockAgain: _cubit.prepareAgain,
          onDone: _leave,
        ),
      ),
    );
  }

  /// The system's back goes to [onBack]; null lets it close the page.
  Widget _backTo(VoidCallback? onBack, Widget child) => PopScope(
        canPop: onBack == null,
        onPopInvokedWithResult: (didPop, _) =>
            didPop ? _cubit.leave() : onBack?.call(),
        child: child,
      );

  Widget _passwordView(BuildContext context, FilesFlowState state) {
    final l = context.fuzzzyInkLocalizations;
    final waiting = state.needingPassword;
    final isAlone = state.files.length == 1;
    return OpenPasswordForm(
      isWrong: state.isPasswordWrong,
      line: isAlone
          ? null
          : state.didPasswordFitSome
              ? l.openPasswordOthers(waiting.length)
              : l.openPasswordFiles(waiting.length),
      onBack: _cubit.backToList,
      onOpen: _cubit.openWithPassword,
      below: isAlone
          ? null
          : FileListGroup(
              qaId: 'files.password',
              rows: [
                for (final file in waiting)
                  FileListRow(
                    qaId: file.file.name,
                    name: file.file.name,
                    mark: FileRowMark.locked,
                  ),
              ],
            ),
    );
  }

  /// One thing alone, while it runs, once it ended or when it cannot be
  /// opened: the screen Lock and Open always had for it. Null while the list
  /// has something to ask.
  Widget? _onlyFile(BuildContext context, ListedFile file) {
    final outcome = file.outcome;
    final recognition = file.recognition;
    final run = file.run;
    if (file.isGoing && run != null) return _working(file, run);
    switch (outcome) {
      case FileWasLocked(:final item, :final chat, :final isShared):
        return _backTo(
          _leave,
          LockedView(
            chat: chat,
            state: LockFlowState(
              phase: LockPhase.locked,
              item: item,
              isShared: isShared,
            ),
            // A file never goes out as text.
            onShared: ({copied = false}) =>
                context.read<FileQueueCubit>().markShared([file.id]),
            onDone: _leave,
          ),
        );
      case FileWasOpened(:final opened, :final chat, :final historyRowId):
        return SensitiveScreen(
          child: _backTo(
            _leave,
            OpenedFileView(
              state: OpenFlowState(
                phase: OpenPhase.openedFile,
                chat: chat,
                openedFile: opened,
                historyRowId: historyRowId,
              ),
              onDone: _leave,
            ),
          ),
        );
      case final MessageWasOpened message when message.text != null:
        return SensitiveScreen(
          child: _backTo(_leave, _message(message, onDone: _leave)),
        );
      case FileDidNotOpen(:final problem, :final chat):
        return _problem(problem, chat);
      case _:
        return recognition is RecognisedProblem && outcome == null
            ? _problem(recognition.problem, recognition.chat)
            : null;
    }
  }

  /// One file: its progress. Back leaves it to the queue, and more files can
  /// be dropped.
  Widget _working(ListedFile file, FileRun run) {
    final l = context.fuzzzyInkLocalizations;
    final queue = context.read<FileQueueCubit>();
    return _backTo(
      null,
      FileDropArea(
        onDropped: _cubit.addFiles,
        child: BlocSelector<FileQueueCubit, FileQueueState, FileRunStatus>(
          selector: (state) => state.runs[run] ?? const FileRunStatus(),
          builder: (context, status) => FlowWorkingView(
            qaId: 'files.working',
            title: run.isLocking ? l.workingLocking : l.workingOpening,
            icon: run.isLocking ? Icons.lock_outline : CupertinoIcons.lock_open,
            fileName: file.file.name,
            progress: status.progress,
            isPaused: status.standsStill,
            onLeave: _leave,
            // It is finished first ([FileQueueCubit.pause]): nothing to hold.
            onPause: run.isLocking && !status.isFileGoingOn
                ? () => queue.pause(run)
                : null,
            onResume: () => queue.resume(run),
            onCancel: () => queue.cancel(run),
          ),
        ),
      ),
    );
  }

  Widget _message(MessageWasOpened message, {required VoidCallback onDone}) {
    return OpenedTextView(
      state: OpenFlowState(
        phase: OpenPhase.openedText,
        chat: message.chat,
        openedText: message.text,
        historyRowId: message.historyRowId,
      ),
      onDone: onDone,
    );
  }

  Widget _problem(OpenProblem problem, ChatGeneralData? chat) {
    return OpenProblemView(
      problem: problem,
      chat: chat,
      onBack: context.goBack,
      onGoToPerson: (chat) => landOnPerson(
        context,
        chat: chat,
        returnsToPerson: widget.returnsToPerson,
      ),
    );
  }
}
