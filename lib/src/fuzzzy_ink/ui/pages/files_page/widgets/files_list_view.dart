import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:fuzzzy_ui_kit/fuzzzy_ui_kit.dart';

/// The list itself (private: it shows file names): the runs that go on, then
/// what waits for a button, then how the rest ended.
class FilesListView extends StatelessWidget {
  const FilesListView({
    super.key,
    required this.person,
    required this.state,
    required this.onAdd,
    required this.onDropped,
    required this.onRemove,
    required this.onLock,
    required this.onLockWaitingFor,
    required this.onLockAgain,
    required this.onOpen,
    required this.onOpenPairing,
    required this.onRead,
    required this.onShared,
    required this.onClose,
  });

  /// Whose page the files were dropped on; null from Home.
  final ChatGeneralData? person;
  final FilesFlowState state;
  final VoidCallback? onAdd;
  final void Function(List<String> filePaths) onDropped;
  final void Function(String id) onRemove;
  final VoidCallback onLock;

  /// Locks what was meant for somebody whose page this is not.
  final void Function(ChatGeneralData chat) onLockWaitingFor;

  /// Lists the files that could not be locked as ready once more.
  final VoidCallback onLockAgain;
  final VoidCallback onOpen;
  final void Function(ListedFile file) onOpenPairing;
  final void Function(ListedFile file) onRead;
  final void Function(Iterable<String> ids) onShared;
  final VoidCallback onClose;

  /// Nobody can lock for a person who has not accepted yet.
  static bool _isWaiting(ChatGeneralData? person) =>
      person != null && person.setupStatus != ChatSetupStatus.connected;

  @override
  Widget build(BuildContext context) {
    final l = context.fuzzzyInkLocalizations;
    final space = context.fuzzzySpace;
    // The main button is for the files of this page; what waits for somebody
    // else has a button of its own, so nobody gets another person's files.
    final canLock =
        state.toLockFor(person?.chatId).isNotEmpty && !_isWaiting(person);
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
      for (final MapEntry(key: run, value: files) in state.going.entries)
        RunGroup(
          run: run,
          files: files,
          person: person,
          onRemove: (file) => onRemove(file.id),
        ),
      if (state.isGoing) TipLine(qaId: 'files.goesOn', text: l.queueGoesOn),
      for (final chat in _toLockFor) _toLock(context, chat),
      if (state.toOpen.isNotEmpty) _toOpen(context),
      if (state.pairings.isNotEmpty)
        _pairings(context, isBlocked: canLock || canOpen, only: onlyPairing),
      if (!state.isReading && (canLock || canOpen || state.isGoing))
        AddFilesButton(qaId: 'files.add', onPressed: onAdd),
      if (state.unusable.isNotEmpty) _unusable(context),
      if (state.repeatedCount > 0) RepeatedFiles(count: state.repeatedCount),
      if (state.notLocked.isNotEmpty) _notLocked(context),
      if (state.notOpened.isNotEmpty) _notOpened(context),
      ..._locked(),
      if (state.opened.isNotEmpty) _opened(context),
    ];

    return FileDropArea(
      onDropped: onDropped,
      child: FlowScaffold(
        qaId: 'files',
        title: l.filesTitle,
        // While something goes on, leaving ends nothing.
        leading: state.isGoing ? FlowLeading.back : FlowLeading.close,
        onLeading: onClose,
        footer: (state.isReading && state.files.isEmpty) ||
                (state.isGoing && !canLock && !canOpen && onlyPairing == null)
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
                      // Share stands on the list as the next thing to do.
                      variant: state.locked.isEmpty
                          ? FuzzzyButtonVariant.primary
                          : FuzzzyButtonVariant.secondary,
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
        onPressed: () => onRemove(file.id),
      );

  /// Everybody files wait here for: first the people, then nobody yet.
  Iterable<ChatGeneralData?> get _toLockFor {
    final chats = {
      for (final file in state.toLock) file.lockFor?.chatId: file.lockFor,
    };
    return [
      ...chats.values.whereType<ChatGeneralData>(),
      if (chats.containsKey(null)) null,
    ];
  }

  Widget _toLock(BuildContext context, ChatGeneralData? chat) {
    final l = context.fuzzzyInkLocalizations;
    final files = state.toLockFor(chat?.chatId);
    final isElsewhere = chat != null && chat.chatId != person?.chatId;
    return FileListGroup(
      qaId: isElsewhere ? 'files.toLock.${chat.chatName}' : 'files.toLock',
      title: l.filesToLock(files.length),
      rows: [
        for (final file in files)
          FileListRow(
            qaId: file.file.name,
            name: file.file.name,
            mark: FileRowMark.plain,
            detail: [
              if (file.wasStopped) l.queueStoppedBeforeLock,
              incomingFileWords(l, file.file),
            ].join(' '),
            trailing: [_remove(file)],
          ),
      ],
      footer: _isWaiting(chat)
          ? TipLine(
              qaId: 'files.waiting',
              text: l.filesLockWhenConnected(chat!.chatName),
            )
          : isElsewhere
              ? Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: IntrinsicWidth(
                    child: FuzzzyButton(
                      label: l.lockForName(_short(context, chat.chatName)),
                      icon: const Icon(Icons.lock_outline),
                      variant: FuzzzyButtonVariant.secondary,
                      qaId: 'files.lock.${chat.chatName}',
                      onPressed:
                          state.isReading ? null : () => onLockWaitingFor(chat),
                    ),
                  ),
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
            name: listedName(l, file).name,
            isFileName: listedName(l, file).isFileName,
            mark: file.tryAgain == null
                ? FileRowMark.locked
                : FileRowMark.attention,
            detail: [
              if (file.wasStopped) l.fileStopped,
              if (file.isPasswordWrong) l.openPasswordWrong,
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
              name: listedName(l, file).name,
              isFileName: listedName(l, file).isFileName,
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
          else if (file.outcome case MessageWasOpened(:final chat, :final text))
            FileListRow(
              qaId: file.file.name,
              name: chat == null
                  ? file.file.name
                  : l.fileMessageFrom(chat.chatName),
              isFileName: chat == null,
              mark: FileRowMark.opened,
              detail: _whereItIs(l, chat),
              trailing: [
                if (text != null) ...[
                  FuzzzyButton(
                    label: l.fileRead,
                    size: FuzzzyButtonSize.s,
                    variant: FuzzzyButtonVariant.secondary,
                    qaId: 'read.${file.file.name}',
                    onPressed: () => onRead(file),
                  ),
                  SizedBox(width: context.fuzzzySpace.s),
                ],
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

  /// What was locked for one person, or with a password, is shared together.
  Iterable<Widget> _locked() {
    final byTarget = <FileRun?, List<ListedFile>>{};
    for (final file in state.locked) {
      (byTarget[file.run] ??= []).add(file);
    }
    return [
      for (final MapEntry(key: run, value: files) in byTarget.entries)
        LockedFilesGroup(
          key: ValueKey(run),
          chat: run?.chat,
          files: files,
          onShared: onShared,
          // The main thing to do next, once nothing else is left to do.
          isNext: byTarget.length == 1 &&
              !state.isGoing &&
              state.toLock.isEmpty &&
              state.toOpen.isEmpty,
        ),
    ];
  }

  Widget _notLocked(BuildContext context) {
    return NotLockedFiles(
      files: state.notLocked,
      onLockAgain: state.isReading ? null : onLockAgain,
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
