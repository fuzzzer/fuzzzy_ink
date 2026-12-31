import 'dart:async';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:fuzzzy_ui_kit/fuzzzy_ui_kit.dart';

/// What the icon at the start of a file's row says about it.
enum FileRowMark {
  /// An ordinary file.
  plain,

  /// Locked, or locked just now.
  locked,

  /// Opened just now.
  opened,

  /// An invite or an acceptance.
  person,

  /// Being locked or opened now.
  locking,
  opening,

  /// It cannot be used, or it went wrong.
  attention;

  IconData get icon => switch (this) {
        plain => Icons.description_outlined,
        locked => Icons.lock_outline,
        opened => Icons.check,
        person => Icons.person_add_alt,
        locking => Icons.lock_outline,
        opening => Icons.lock_open,
        attention => Icons.priority_high,
      };
}

/// One file among several: its name (the ending stays visible), one line
/// about it, and what can be done with it ([trailing]).
class FileListRow extends StatelessWidget {
  const FileListRow({
    super.key,
    required this.qaId,
    required this.name,
    required this.mark,
    this.isFileName = true,
    this.detail,
    this.below,
    this.trailing = const [],
  });

  final String qaId;
  final String name;
  final FileRowMark mark;

  /// A long file name is shortened in the middle, so its ending stays. A
  /// sentence ([name] is "A message from Nino") shows in full instead.
  final bool isFileName;
  final String? detail;

  /// Under the name instead of [detail]: the progress of a running file.
  final Widget? below;
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context) {
    final colors = context.fuzzzyColors;
    final type = context.fuzzzyTextStyles;
    final space = context.fuzzzySpace;
    final detail = this.detail;
    final below = this.below;

    return Container(
      key: Key('row.$qaId'),
      constraints: const BoxConstraints(minHeight: 60),
      padding:
          EdgeInsetsDirectional.fromSTEB(space.m, space.s, space.xs, space.s),
      child: Row(
        children: [
          ExcludeSemantics(
            child: Icon(
              mark.icon,
              size: context.fuzzzyIconSize.l,
              color:
                  mark == FileRowMark.attention ? colors.warning : colors.ink,
            ),
          ),
          SizedBox(width: space.m),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isFileName ? FileCard.middleEllipsis(name) : name,
                  maxLines: isFileName ? 2 : null,
                  overflow: isFileName ? TextOverflow.ellipsis : null,
                  style: type.titleS.copyWith(color: colors.ink),
                ),
                if (detail != null)
                  Text(
                    detail,
                    style: type.bodyS.copyWith(color: colors.inkMute),
                  ),
                if (below != null) below,
              ],
            ),
          ),
          SizedBox(width: space.s),
          ...trailing,
        ],
      ),
    );
  }
}

/// A heading and its files, in one box with hairlines between the rows.
class FileListGroup extends StatelessWidget {
  const FileListGroup({
    super.key,
    required this.qaId,
    required this.rows,
    this.title,
    this.header,
    this.footer,
  });

  final String qaId;
  final String? title;

  /// Buttons for all of these files, between the heading and the box.
  final Widget? header;
  final List<Widget> rows;

  /// A line or buttons that belong to these files.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final colors = context.fuzzzyColors;
    final space = context.fuzzzySpace;
    final title = this.title;
    final header = this.header;
    final footer = this.footer;
    return Column(
      key: Key('group.$qaId'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null) ...[
          Semantics(
            header: true,
            child: Text(
              title,
              style: context.fuzzzyTextStyles.titleS.copyWith(
                color: colors.ink,
              ),
            ),
          ),
          SizedBox(height: header == null ? space.s : space.xs / 2),
        ],
        if (header != null) ...[header, SizedBox(height: space.m)],
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surface,
            border: Border.all(color: colors.line),
            borderRadius: BorderRadius.circular(context.fuzzzyRadius.l),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, row) in rows.indexed) ...[
                if (index > 0) Divider(height: 1, color: colors.line),
                row,
              ],
            ],
          ),
        ),
        if (footer != null) ...[SizedBox(height: space.s), footer],
      ],
    );
  }
}

/// The cross that takes a file off a list; quiet, with a 44 px target.
class RemoveFileButton extends StatelessWidget {
  const RemoveFileButton({
    super.key,
    required this.qaId,
    required this.name,
    required this.onPressed,
  });

  final String qaId;
  final String name;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      identifier: 'remove.$qaId',
      button: true,
      container: true,
      label: context.fuzzzyInkLocalizations.filesRemove(name),
      child: FuzzzyTappable(
        key: Key('remove.$qaId'),
        onTap: onPressed,
        focusRadius: context.fuzzzyRadius.s,
        builder: (context, active) => SizedBox.square(
          dimension: kFuzzzyMinTouchTarget,
          child: Icon(
            Icons.close,
            size: context.fuzzzyIconSize.m,
            color: active
                ? context.fuzzzyColors.ink
                : context.fuzzzyColors.inkMute,
          ),
        ),
      ),
    );
  }
}

/// Save on a file's row: the icon turns into a check once the system saved
/// it.
class SaveFileButton extends StatefulWidget {
  const SaveFileButton({
    super.key,
    required this.qaId,
    required this.name,
    required this.onPressed,
  });

  final String qaId;
  final String name;

  /// Answers whether it was saved.
  final Future<bool> Function() onPressed;

  @override
  State<SaveFileButton> createState() => _SaveFileButtonState();
}

class _SaveFileButtonState extends State<SaveFileButton> {
  bool _isSaved = false;
  bool _isBusy = false;

  Future<void> _press() async {
    if (_isBusy) return;
    _isBusy = true;
    final isSaved = await widget.onPressed();
    _isBusy = false;
    if (!mounted || !isSaved) return;
    unawaited(InkHaptics.light());
    setState(() => _isSaved = true);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.fuzzzyInkLocalizations;
    return FuzzzyIconButton(
      qaId: 'save.${widget.qaId}',
      icon: Icon(_isSaved ? Icons.check : Icons.save_alt),
      semanticLabel: _isSaved
          ? '${l.fileSaveNamed(widget.name)}, ${l.confirmHandedOver}'
          : l.fileSaveNamed(widget.name),
      onPressed: _press,
    );
  }
}

/// "Add files" under a list.
class AddFilesButton extends StatelessWidget {
  const AddFilesButton({
    super.key,
    required this.qaId,
    required this.onPressed,
  });

  final String qaId;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      // The kit's button takes all the width it is offered.
      child: IntrinsicWidth(
        child: FuzzzyButton(
          label: context.fuzzzyInkLocalizations.filesAdd,
          icon: const Icon(Icons.add),
          variant: FuzzzyButtonVariant.secondary,
          qaId: qaId,
          onPressed: onPressed,
        ),
      ),
    );
  }
}

/// Folders, files that are gone and files that cannot be read.
class UnusableFiles extends StatelessWidget {
  const UnusableFiles({super.key, required this.files, this.qaId = 'unusable'});

  final List<IncomingFile> files;
  final String qaId;

  @override
  Widget build(BuildContext context) {
    final l = context.fuzzzyInkLocalizations;
    return FileListGroup(
      qaId: qaId,
      title: l.filesNotUsable,
      rows: [
        for (final file in files)
          FileListRow(
            qaId: file.name,
            name: file.name,
            mark: FileRowMark.attention,
            detail: fileSetbackWords(l, file.setback!),
          ),
      ],
    );
  }
}

/// Files that could not be locked, or were stopped, each with why, and Try
/// again for those that are still there.
class NotLockedFiles extends StatelessWidget {
  const NotLockedFiles({
    super.key,
    required this.files,
    required this.onLockAgain,
  });

  final List<ListedFile> files;

  /// Lists them as ready once more.
  final VoidCallback? onLockAgain;

  @override
  Widget build(BuildContext context) {
    final l = context.fuzzzyInkLocalizations;
    return FileListGroup(
      qaId: 'notLocked',
      title: l.filesNotLocked,
      rows: [
        for (final file in files)
          if (file.outcome case FileWasNotLocked(:final failure))
            FileListRow(
              qaId: file.file.name,
              name: file.file.name,
              mark: FileRowMark.attention,
              detail: switch (failure) {
                LockFailure.stopped => l.lockStoppedNothingKept,
                LockFailure.missing => l.fileMissing,
                _ => l.fileNotLocked,
              },
            ),
      ],
      footer: files.any(
        (file) => switch (file.outcome) {
          FileWasNotLocked(:final canTryAgain) => canTryAgain,
          _ => false,
        },
      )
          ? Align(
              alignment: AlignmentDirectional.centerStart,
              child: IntrinsicWidth(
                child: FuzzzyButton(
                  label: l.tryAgain,
                  variant: FuzzzyButtonVariant.secondary,
                  qaId: 'files.lockAgain',
                  onPressed: onLockAgain,
                ),
              ),
            )
          : null,
    );
  }
}

/// "2 files were already in the list."
class RepeatedFiles extends StatelessWidget {
  const RepeatedFiles({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) => Semantics(
        liveRegion: true,
        child: TipLine(
          qaId: 'files.repeated',
          text: context.fuzzzyInkLocalizations.filesAlreadyListed(count),
        ),
      );
}

/// The system's file picker for one or more files: no storage permission; on
/// a phone it hands back copies in the app's cache, each moved into a folder
/// of its own before anything lists it.
///
/// Files of one name picked together overwrite each other in the iPhone's
/// picker before the app sees them: then fewer files than were picked are
/// there, and that is said.
Future<List<String>> pickFilePaths(BuildContext context) async {
  final result = await FilePicker.platform.pickFiles(allowMultiple: true);
  final picked = [
    for (final file in result?.files ?? const <PlatformFile>[])
      if (file.path case final path?) path,
  ];
  final different = picked.toSet();
  final overwritten = picked.length - different.length;
  final store = sl.get<UserFileStore>();
  final adopted = [
    for (final filePath in different) await store.adoptPickedCopy(filePath),
  ];
  if (overwritten > 0 && context.mounted) {
    showInkToast(
      context,
      message: context.fuzzzyInkLocalizations.filesSameName(overwritten),
      kind: FuzzzyToastKind.error,
      qaId: 'files.sameName',
    );
  }
  return adopted;
}

/// What a row calls [file]: its name, or whom a pasted message is from.
({String name, bool isFileName}) listedName(
  FuzzzyInkLocalizations l,
  ListedFile file,
) {
  final sender = file.sender;
  return file.file.filePath.isEmpty && sender != null
      ? (name: l.fileMessageFrom(sender.chatName), isFileName: false)
      : (name: file.file.name, isFileName: true);
}

String fileSetbackWords(FuzzzyInkLocalizations l, FileSetback setback) =>
    switch (setback) {
      FileSetback.folder => l.fileIsFolder,
      FileSetback.missing => l.fileMissing,
      FileSetback.unreadable => l.couldNotReadFile,
    };

/// One line for a file on a list, before anything happened to it.
/// [person] is whose page this is: something from somebody else says whose
/// history it goes into.
String incomingFileWords(
  FuzzzyInkLocalizations l,
  IncomingFile file, {
  ChatGeneralData? person,
}) {
  String from(ChatGeneralData chat, String words) =>
      person != null && person.chatId != chat.chatId
          ? l.fileFromOther(chat.chatName)
          : words;

  final setback = file.setback;
  if (setback != null) return fileSetbackWords(l, setback);
  return switch (file.recognition) {
    null => file.isOnlyNamedLocked
        ? '${formatFileSize(file.size)} · ${l.fileOnlyNamedLocked}'
        : formatFileSize(file.size),
    RecognisedChatFile(:final chat) => from(
        chat,
        '${l.openedFromName(chat.chatName)} · ${formatFileSize(file.size)}',
      ),
    RecognisedMessage(:final chat) =>
      from(chat, l.fileMessageFrom(chat.chatName)),
    RecognisedPasswordItem() => l.openLockedWithPassword,
    RecognisedInvite() => l.fileInvite,
    RecognisedReply(:final chat) => l.fileReplyFor(chat.chatName),
    RecognisedSecondReply(:final chat) =>
      '${l.twiceTitle}. ${l.twiceLine(chat.chatName)}',
    RecognisedProblem(:final problem, :final chat) =>
      problemRowWords(l, problem, name: chat?.chatName ?? ''),
  };
}

/// [openProblemWords] as one line; the general "Can't open this" is left to
/// the heading above the row.
String problemRowWords(
  FuzzzyInkLocalizations l,
  OpenProblem problem, {
  String name = '',
}) {
  final (title, line) = openProblemWords(l, problem, name: name);
  return title == l.openErrorDamagedTitle ? line : '$title. $line';
}
