import 'dart:async';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:fuzzzy_ui_kit/fuzzzy_ui_kit.dart';
import 'package:go_router/go_router.dart';

export 'components/components.dart';

/// Several files at once, and anything dropped on a person's page: what each
/// file is, then one button per action, Lock and Open. Nothing happens before
/// a button is pressed, and each group ends in the same list, so the other
/// one stays ready. Shown on its own route, or in place by Open.
///
/// One thing alone ends on the screen Open always showed for it.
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
              cryptoCoreService: sl.get<CryptoCoreService>(),
              userFileStore: sl.get<UserFileStore>(),
              receiveQueue:
                  context.read<FileProcessingCubit<FileDecryptionOption>>(),
              sendQueue:
                  context.read<FileProcessingCubit<FileEncryptionOption>>(),
              pendingWork: sl.get<PendingWorkRepository>(),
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
  /// The Lock flow that is shown in place, and the files it was given.
  LockPagePayload? _locking;
  List<String> _lockingPaths = const [];

  /// Lock is done and its files are being looked at again.
  bool _isComingBack = false;

  /// The opened message that is being read, by the key of its file.
  String? _readingKey;
  bool _isPicking = false;

  /// The newest history row locking wrote for a person.
  final Map<String, (ChatGeneralData, int?)> _lockedFor = {};

  FilesFlowCubit get _cubit => context.read<FilesFlowCubit>();

  // -------------------------------------------------------------------------
  // Lock
  // -------------------------------------------------------------------------

  void _lock(FilesFlowState state) {
    final person = widget.person;
    if (person != null) return _startLocking(LockPagePayload(chat: person));
    // From Home: "Who's it for?" first, as always.
    final people = context.read<ChatGeneralDataListCubit>().state;
    showLockWhoSheet(
      context,
      people: people.chatList ?? const [],
      verifiedChatIds: people.verifiedChatIds,
      onChosen: _startLocking,
    );
  }

  void _startLocking(LockPagePayload target) {
    if (!mounted) return;
    setState(() {
      _locking = target;
      _lockingPaths = _cubit.lendToLock();
    });
  }

  Future<void> _lockFinished(Set<String> lockedPaths, int? rowId) async {
    if (_isComingBack) return;
    _isComingBack = true;
    final chat = _locking?.chat;
    if (chat != null && lockedPaths.isNotEmpty) {
      _lockedFor[chat.chatId] = (chat, rowId);
    }
    await _cubit.markLocked(lockedPaths, chat: chat);
    if (!mounted) return;
    _isComingBack = false;
    if (_cubit.state.files.isEmpty) return _leave();
    // All done, and Lock has shown how each file ended: nothing to come
    // back to.
    if (lockedPaths.isNotEmpty && _cubit.state.isFinished) {
      if (_cubit.state.opened.isEmpty && _cubit.state.notOpened.isEmpty) {
        return _leave();
      }
    }
    setState(() => _locking = null);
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
  Future<void> _askAboutOlder(List<ChatGeneralData> people) async {
    final l = context.fuzzzyInkLocalizations;
    final goesOn = await FuzzzyDialog.show<bool>(
      context,
      qaId: 'files.older',
      title: l.openOlderTitle,
      content: Text(
        [for (final chat in people) l.openOlderMissing(chat.chatName)]
            .join('\n\n'),
      ),
      actions: [
        Builder(
          builder: (dialogContext) => FuzzzyButton(
            label: l.openLinkNotNow,
            size: FuzzzyButtonSize.s,
            qaId: 'files.older.notNow',
            onPressed: () => Navigator.of(dialogContext).pop(false),
          ),
        ),
        Builder(
          builder: (dialogContext) => FuzzzyButton(
            label: l.openAnyway,
            variant: FuzzzyButtonVariant.destructive,
            size: FuzzzyButtonSize.s,
            qaId: 'files.older.open',
            onPressed: () => Navigator.of(dialogContext).pop(true),
          ),
        ),
      ],
    );
    if (!mounted) return;
    _cubit.keepForLater();
    if (goesOn ?? false) await _open(evenIfOlderIsMissing: true);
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

  /// Everything went to one person: their page, with the new row glowing.
  /// Otherwise back to where the files came from.
  void _leave() {
    final l = context.fuzzzyInkLocalizations;
    final rows = {..._lockedFor};
    var hasOpened = false;
    var isRowMissing = false;
    for (final file in _cubit.state.opened) {
      final (chat, rowId) = switch (file.outcome) {
        FileWasOpened(:final chat, :final historyRowId) => (chat, historyRowId),
        MessageWasOpened(:final chat, :final historyRowId) => (
            chat,
            historyRowId,
          ),
        _ => (null, null),
      };
      if (chat == null) continue;
      hasOpened = true;
      if (rowId == null) isRowMissing = true;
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
    final l = context.fuzzzyInkLocalizations;
    final locking = _locking;
    if (locking != null) {
      return LockPage(
        payload: locking,
        filePaths: _lockingPaths,
        onFinished: _lockFinished,
      );
    }

    return BlocConsumer<FilesFlowCubit, FilesFlowState>(
      listenWhen: (previous, current) =>
          (previous.phase.isOpening && !current.phase.isOpening) ||
          (!previous.asksAboutOlder && current.asksAboutOlder),
      listener: (context, state) {
        if (state.asksAboutOlder) {
          unawaited(_askAboutOlder(state.missingOlderFrom));
        } else if (state.isPasswordWrong) {
          InkHaptics.heavy();
        } else if (state.opened.isNotEmpty) {
          InkHaptics.light();
          CastKeeperCues.cue(CastKeeperCue.opened);
        }
      },
      builder: (context, state) {
        final cubit = context.read<FilesFlowCubit>();
        switch (state.phase) {
          case FilesPhase.opening:
            return PopScope(
              canPop: false,
              child: FlowWorkingView(
                qaId: 'files.working',
                title: l.workingOpening,
                icon: CupertinoIcons.lock_open,
                fileName: state.workingName ?? '',
                progress: state.progress,
                step: state.total > 1
                    ? l.workingFileOf(state.position, state.total)
                    : null,
                isPaused: state.isPaused,
                onPause: state.total > 1 ? cubit.pause : null,
                onResume: cubit.resume,
                onCancel: cubit.cancel,
              ),
            );
          case FilesPhase.password:
            return SensitiveScreen(
              child: _backTo(cubit.backToList, _passwordView(context, state)),
            );
          case FilesPhase.list:
            final only = state.files.length == 1 && !state.isReading
                ? _onlyFile(context, state.files.single)
                : null;
            if (only != null) return only;
            final reading = state.files
                .firstWhereOrNull((file) => file.key == _readingKey)
                ?.outcome;
            if (reading is MessageWasOpened) {
              void back() => setState(() => _readingKey = null);
              return SensitiveScreen(
                child: _backTo(back, _message(reading, onDone: back)),
              );
            }
            return SensitiveScreen(
              child: _backTo(
                state.hasOutcomes ? _leave : null,
                FilesListView(
                  person: widget.person,
                  state: state,
                  onAdd: _isPicking ? null : _add,
                  onDropped: cubit.addFiles,
                  onRemove: cubit.removeFile,
                  onLock: () => _lock(state),
                  onOpen: _open,
                  onOpenPairing: _openPairing,
                  onRead: (file) => setState(() => _readingKey = file.key),
                  onClose: _leave,
                ),
              ),
            );
        }
      },
    );
  }

  /// The system's back goes to [onBack]; null lets it close the page.
  Widget _backTo(VoidCallback? onBack, Widget child) => PopScope(
        canPop: onBack == null,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) onBack?.call();
        },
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

  /// One thing alone, once it ended or when it cannot be opened: the screen
  /// Open always had for it. Null while the list has something to ask.
  Widget? _onlyFile(BuildContext context, ListedFile file) {
    final outcome = file.outcome;
    final recognition = file.recognition;
    switch (outcome) {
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
      case final MessageWasOpened message:
        return SensitiveScreen(
          child: _backTo(_leave, _message(message, onDone: _leave)),
        );
      case FileDidNotOpen(:final problem, :final chat):
        return _problem(problem, chat);
      case FileWasLocked() || null:
        return recognition is RecognisedProblem && outcome == null
            ? _problem(recognition.problem, recognition.chat)
            : null;
    }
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

/// The list itself (private: it shows file names).
class FilesListView extends StatelessWidget {
  const FilesListView({
    super.key,
    required this.person,
    required this.state,
    required this.onAdd,
    required this.onDropped,
    required this.onRemove,
    required this.onLock,
    required this.onOpen,
    required this.onOpenPairing,
    required this.onRead,
    required this.onClose,
  });

  /// Whose page the files were dropped on; null from Home.
  final ChatGeneralData? person;
  final FilesFlowState state;
  final VoidCallback? onAdd;
  final void Function(List<String> filePaths) onDropped;
  final void Function(String key) onRemove;
  final VoidCallback onLock;
  final VoidCallback onOpen;
  final void Function(ListedFile file) onOpenPairing;
  final void Function(ListedFile file) onRead;
  final VoidCallback onClose;

  /// Nobody can lock for a person who has not accepted yet.
  bool get _isPersonWaiting =>
      person != null && person!.setupStatus != ChatSetupStatus.connected;

  @override
  Widget build(BuildContext context) {
    final l = context.fuzzzyInkLocalizations;
    final space = context.fuzzzySpace;
    final canLock = state.toLock.isNotEmpty && !_isPersonWaiting;
    final canOpen = state.toOpen.isNotEmpty;
    // Alone on the list, an invite or a reply gets the main button.
    final onlyPairing = !canLock && !canOpen && state.pairings.length == 1
        ? state.pairings.single
        : null;
    final parts = [
      if (state.isReading) const _Reading(),
      for (final chat in state.missingOlderFrom)
        InkNotice(
          kind: InkNoticeKind.warning,
          text: l.openOlderMissing(chat.chatName),
          qaId: 'files.olderMissing.${chat.chatName}',
        ),
      if (state.toLock.isNotEmpty) _toLock(context),
      if (state.toOpen.isNotEmpty) _toOpen(context),
      if (state.pairings.isNotEmpty)
        _pairings(context, isBlocked: canLock || canOpen, only: onlyPairing),
      if (!state.isReading && (canLock || canOpen))
        AddFilesButton(qaId: 'files.add', onPressed: onAdd),
      if (state.unusable.isNotEmpty) _unusable(context),
      if (state.repeatedCount > 0) RepeatedFiles(count: state.repeatedCount),
      if (state.notOpened.isNotEmpty) _notOpened(context),
      if (state.opened.isNotEmpty) _opened(context),
      if (state.locked.isNotEmpty) _locked(context),
    ];

    return FileDropArea(
      onDropped: onDropped,
      child: FlowScaffold(
        qaId: 'files',
        title: l.filesTitle,
        leading: FlowLeading.close,
        onLeading: onClose,
        footer: state.isReading && state.files.isEmpty
            ? null
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (canLock)
                    FuzzzyButton(
                      label: person == null
                          ? l.lockAction
                          : l.lockForName(_short(context, person!.chatName)),
                      icon: const Icon(Icons.lock_outline),
                      size: FuzzzyButtonSize.l,
                      qaId: 'files.lock',
                      onPressed: state.isReading ? null : onLock,
                    ),
                  if (canLock && canOpen) SizedBox(height: space.s),
                  if (canOpen)
                    FuzzzyButton(
                      label: l.open,
                      icon: const Icon(CupertinoIcons.lock_open),
                      variant: canLock
                          ? FuzzzyButtonVariant.secondary
                          : FuzzzyButtonVariant.primary,
                      size: FuzzzyButtonSize.l,
                      qaId: 'files.open',
                      onPressed: state.isReading ? null : onOpen,
                    ),
                  if (onlyPairing != null)
                    FuzzzyButton(
                      label: l.open,
                      size: FuzzzyButtonSize.l,
                      qaId: 'files.pairing',
                      onPressed: onlyPairing.isRivalReply || state.isReading
                          ? null
                          : () => onOpenPairing(onlyPairing),
                    ),
                  if (!canLock && !canOpen && onlyPairing == null)
                    FuzzzyButton(
                      label: l.flowDone,
                      size: FuzzzyButtonSize.l,
                      qaId: 'files.done',
                      onPressed: onClose,
                    ),
                ],
              ),
        children: [
          for (final (index, part) in parts.indexed) ...[
            if (index > 0) SizedBox(height: space.l),
            part,
          ],
        ],
      ),
    );
  }

  /// A long name must not push the button's label out of the button.
  static String _short(BuildContext context, String name) {
    final most = MediaQuery.textScalerOf(context).scale(1) > 1.3 ? 8 : 18;
    final characters = name.characters;
    return characters.length <= most ? name : '${characters.take(most)}…';
  }

  Widget _remove(ListedFile file) => RemoveFileButton(
        qaId: file.file.name,
        name: file.file.name,
        onPressed: state.isReading ? null : () => onRemove(file.key),
      );

  Widget _toLock(BuildContext context) {
    final l = context.fuzzzyInkLocalizations;
    return FileListGroup(
      qaId: 'files.toLock',
      title: l.filesToLock(state.toLock.length),
      rows: [
        for (final file in state.toLock)
          FileListRow(
            qaId: file.file.name,
            name: file.file.name,
            mark: FileRowMark.plain,
            detail: incomingFileWords(l, file.file),
            trailing: [_remove(file)],
          ),
      ],
      footer: _isPersonWaiting
          ? TipLine(
              qaId: 'files.waiting',
              text: l.filesLockWhenConnected(person!.chatName),
            )
          : null,
    );
  }

  Widget _toOpen(BuildContext context) {
    final l = context.fuzzzyInkLocalizations;
    return FileListGroup(
      qaId: 'files.toOpen',
      title: l.filesToOpen(state.toOpen.length),
      rows: [
        for (final file in state.toOpen)
          FileListRow(
            qaId: file.file.name,
            name: file.file.name,
            mark: file.tryAgain == null
                ? FileRowMark.locked
                : FileRowMark.attention,
            detail: [
              if (file.wasStopped) l.fileStopped,
              if (file.isHeldBack) l.fileHeldBack(file.sender?.chatName ?? ''),
              if (file.tryAgain case final problem?)
                problemRowWords(
                  l,
                  problem,
                  name: file.sender?.chatName ?? '',
                ),
              incomingFileWords(l, file.file, person: person),
            ].join(' '),
            trailing: [_remove(file)],
          ),
      ],
    );
  }

  Widget _pairings(
    BuildContext context, {
    required bool isBlocked,
    required ListedFile? only,
  }) {
    final l = context.fuzzzyInkLocalizations;
    String detail(ListedFile file) => switch (file.recognition) {
          RecognisedReply(:final chat) when file.isRivalReply =>
            l.fileRivalReplies(chat.chatName),
          _ => incomingFileWords(l, file.file),
        };
    // A warning about a second answer never waits.
    bool canGo(ListedFile file) =>
        file.recognition is RecognisedSecondReply ||
        (!isBlocked && !file.isRivalReply && !state.isReading);

    return FileListGroup(
      qaId: 'files.pairings',
      rows: [
        for (final file in state.pairings)
          FileListRow(
            qaId: file.file.name,
            name: file.file.name,
            mark: file.isRivalReply || file.recognition is RecognisedSecondReply
                ? FileRowMark.attention
                : FileRowMark.person,
            detail: detail(file),
            trailing: [
              if (file != only && canGo(file))
                FuzzzyButton(
                  label: l.open,
                  size: FuzzzyButtonSize.s,
                  variant: FuzzzyButtonVariant.secondary,
                  qaId: 'pairing.${file.file.name}',
                  onPressed: () => onOpenPairing(file),
                ),
              _remove(file),
            ],
          ),
      ],
      footer: isBlocked && state.pairings.any((file) => !canGo(file))
          ? TipLine(qaId: 'files.blocked', text: l.filesFinishOthersFirst)
          : null,
    );
  }

  Widget _unusable(BuildContext context) {
    final l = context.fuzzzyInkLocalizations;
    return FileListGroup(
      qaId: 'files.unusable',
      title: l.filesNotUsable,
      rows: [
        for (final file in state.unusable)
          FileListRow(
            qaId: file.file.name,
            name: file.file.name,
            mark: FileRowMark.attention,
            detail: incomingFileWords(l, file.file, person: person),
            trailing: [_remove(file)],
          ),
      ],
    );
  }

  Widget _notOpened(BuildContext context) {
    final l = context.fuzzzyInkLocalizations;
    return FileListGroup(
      qaId: 'files.notOpened',
      title: l.filesNotOpened,
      rows: [
        for (final file in state.notOpened)
          if (file.outcome case FileDidNotOpen(:final problem, :final chat))
            FileListRow(
              qaId: file.file.name,
              name: file.file.name,
              mark: FileRowMark.attention,
              detail: problemRowWords(l, problem, name: chat?.chatName ?? ''),
            ),
      ],
    );
  }

  Widget _opened(BuildContext context) {
    final l = context.fuzzzyInkLocalizations;
    final hasFiles = state.opened.any((file) => file.outcome is FileWasOpened);
    return FileListGroup(
      qaId: 'files.opened',
      title: l.historyFilterOpened,
      rows: [
        for (final file in state.opened)
          if (file.outcome case final FileWasOpened outcome)
            _OpenedRow(file: file, outcome: outcome)
          else if (file.outcome case MessageWasOpened(:final chat))
            FileListRow(
              qaId: file.file.name,
              name: chat == null
                  ? file.file.name
                  : l.fileMessageFrom(chat.chatName),
              isFileName: chat == null,
              mark: FileRowMark.opened,
              detail: _whereItIs(l, chat),
              trailing: [
                FuzzzyButton(
                  label: l.fileRead,
                  size: FuzzzyButtonSize.s,
                  variant: FuzzzyButtonVariant.secondary,
                  qaId: 'read.${file.file.name}',
                  onPressed: () => onRead(file),
                ),
                SizedBox(width: context.fuzzzySpace.s),
              ],
            ),
      ],
      footer: hasFiles
          ? TipLine(
              icon: Icons.lock_outline,
              text: l.openedSaveTip,
              trailing: const WhyLink(
                topic: InkInfoTopic.files,
                qaId: 'files.why.files',
              ),
              qaId: 'files.tip.files',
            )
          : null,
    );
  }

  static String _whereItIs(FuzzzyInkLocalizations l, ChatGeneralData? chat) =>
      chat == null ? l.openedNotKept : l.openedInHistoryNow(chat.chatName);

  Widget _locked(BuildContext context) {
    final l = context.fuzzzyInkLocalizations;
    return FileListGroup(
      qaId: 'files.locked',
      title: l.fileCardLocked,
      rows: [
        for (final file in state.locked)
          if (file.outcome case FileWasLocked(:final chat))
            FileListRow(
              qaId: file.file.name,
              name: file.file.name,
              mark: FileRowMark.locked,
              detail: chat == null
                  ? l.lockedWithPassword
                  : l.lockedForName(chat.chatName),
            ),
      ],
    );
  }
}

/// An opened file: Open (the viewer inside the app, for pictures and text)
/// and Save.
class _OpenedRow extends StatelessWidget {
  const _OpenedRow({required this.file, required this.outcome});

  final ListedFile file;
  final FileWasOpened outcome;

  @override
  Widget build(BuildContext context) {
    final l = context.fuzzzyInkLocalizations;
    final opened = outcome.opened;
    final name = UserFileNames.forDisplay(opened.name);
    return FileListRow(
      qaId: file.file.name,
      name: name,
      mark: FileRowMark.opened,
      detail: FilesListView._whereItIs(l, outcome.chat),
      trailing: [
        if (OpenedFileActions.canShow(opened)) ...[
          FuzzzyIconButton(
            qaId: 'show.${file.file.name}',
            icon: const Icon(Icons.visibility_outlined),
            semanticLabel: l.fileOpenNamed(name),
            onPressed: () => OpenedFileActions.open(context, opened),
          ),
          SizedBox(width: context.fuzzzySpace.xs),
        ],
        SaveFileButton(
          qaId: file.file.name,
          name: name,
          onPressed: () => OpenedFileActions.save(context, opened),
        ),
        SizedBox(width: context.fuzzzySpace.xs),
      ],
    );
  }
}

/// While the files are recognised.
class _Reading extends StatelessWidget {
  const _Reading();

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Row(
        children: [
          const FuzzzyProgressRing(qaId: 'files.reading'),
          SizedBox(width: context.fuzzzySpace.m),
          Expanded(
            child: Text(
              context.fuzzzyInkLocalizations.openReading,
              style: context.fuzzzyTextStyles.body.copyWith(
                color: context.fuzzzyColors.inkMute,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
