import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:fuzzzy_ui_kit/fuzzzy_ui_kit.dart';
import 'package:go_router/go_router.dart';

/// Lock → "What?" (step 2 of 2, private): Message | File, the message box
/// (paste allowed, copy and cut refused) or the files (pick, or drop on a
/// computer; something locked already is set apart for Open), and for a password lock the password with its strength, which
/// must reach Good. One main button: Lock.
class LockWhatView extends StatefulWidget {
  const LockWhatView({super.key, required this.chat, required this.onClose});

  /// Null for "Lock with a password".
  final ChatGeneralData? chat;
  final VoidCallback onClose;

  @override
  State<LockWhatView> createState() => _LockWhatViewState();
}

class _LockWhatViewState extends State<LockWhatView> {
  final _message = TextEditingController();
  final _password = TextEditingController();
  bool _isPicking = false;

  @override
  void dispose() {
    _message.dispose();
    _password.dispose();
    super.dispose();
  }

  /// [replaces]: "Change" puts the new choice in place of the one file.
  Future<void> _pick({bool replaces = false}) async {
    if (_isPicking) return;
    setState(() => _isPicking = true);
    try {
      // The system picker: no storage permission; on a phone it hands back
      // a copy in the app's cache, deleted once locked.
      final picked = await pickFilePaths(context);
      if (picked.isEmpty || !mounted) return;
      final cubit = context.read<LockFlowCubit>();
      await (replaces ? cubit.chooseFiles(picked) : cubit.addFiles(picked));
    } catch (error) {
      logger.w('LOCK: could not pick a file: $error');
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

  /// What is locked already goes to the list of files, where it opens; this
  /// screen waits underneath with everything else on it.
  void _openLocked(LockFlowCubit cubit) {
    context.push(
      AppRouter.files,
      extra: FilesPagePayload(
        filePaths: cubit.handOverAlreadyLocked(),
        person: widget.chat,
        returnsToPerson: true,
      ),
    );
  }

  void _lock() {
    FocusScope.of(context).unfocus();
    context
        .read<LockFlowCubit>()
        .lock(text: _message.text, password: _password.text);
  }

  @override
  Widget build(BuildContext context) {
    final localizations = context.fuzzzyInkLocalizations;
    final space = context.fuzzzySpace;
    final chat = widget.chat;
    final title = chat == null
        ? localizations.lockWithPassword
        : localizations.lockForName(chat.chatName);

    return BlocBuilder<LockFlowCubit, LockFlowState>(
      builder: (context, state) {
        final cubit = context.read<LockFlowCubit>();
        final isFile = state.kind == LockKind.file;

        // Files dropped anywhere on the screen (a computer) join the list.
        return FileDropArea(
          onDropped: cubit.addFiles,
          child: FlowScaffold(
            qaId: 'lock.what',
            title: title,
            onLeading: widget.onClose,
            footer: FuzzzyButton(
              label: localizations.lockAction,
              icon: const Icon(Icons.lock_outline),
              size: FuzzzyButtonSize.l,
              loading: state.isBusy || state.isReading,
              qaId: 'lock.do',
              onPressed: _lock,
            ),
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  StepsIndicator(
                    step: 2,
                    total: 2,
                    label: localizations.lockStepWhat,
                    qaId: 'lock.steps',
                  ),
                  SizedBox(height: space.l),
                  // The kit control cannot shrink yet: long words at large text
                  // sizes scale it down instead of overflowing.
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: AlignmentDirectional.centerStart,
                    child: FuzzzySegmentedControl(
                      segments: [
                        localizations.lockKindMessage,
                        localizations.lockKindFile,
                      ],
                      selectedIndex: isFile ? 1 : 0,
                      onChanged: (index) => cubit.chooseKind(
                        index == 1 ? LockKind.file : LockKind.message,
                      ),
                      qaId: 'lock.kind',
                    ),
                  ),
                  SizedBox(height: space.m),
                  if (isFile)
                    _FilesChoice(
                      state: state,
                      onPick: _isPicking ? null : _pick,
                      onChange: _isPicking ? null : () => _pick(replaces: true),
                      onOpenLocked: () => _openLocked(cubit),
                    )
                  else
                    _MessageBox(controller: _message),
                  FlowErrorLine(
                    text: switch (state.failure) {
                      LockFailure.writeSomethingFirst =>
                        localizations.lockWriteSomethingFirst,
                      LockFailure.chooseFileFirst =>
                        localizations.lockChooseFileFirst,
                      LockFailure.stopped =>
                        localizations.lockStoppedNothingKept,
                      LockFailure.textTooLong => localizations.lockTextTooLong,
                      LockFailure.missing => localizations.fileMissing,
                      LockFailure.failed => localizations.lockFailed,
                      LockFailure.passwordNotGood || null => null,
                    },
                    qaId: 'lock.error',
                  ),
                  SizedBox(height: space.s),
                  if (chat == null) ...[
                    _PasswordField(
                      controller: _password,
                      isNotGood: state.failure == LockFailure.passwordNotGood,
                    ),
                    SizedBox(height: space.m),
                    TipLine(
                      icon: Icons.key_outlined,
                      text: localizations.lockSayPassword,
                      trailing: const WhyLink(
                        topic: InkInfoTopic.passwordLocking,
                        qaId: 'lock.why.password',
                      ),
                      qaId: 'lock.tip.password',
                    ),
                  ] else
                    TipLine(
                      icon: Icons.lock_outline,
                      text: isFile && state.isBatch
                          ? localizations.lockOnlyNameOnceEach(chat.chatName)
                          : localizations.lockOnlyNameOnce(chat.chatName),
                      qaId: 'lock.tip.once',
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

/// The message box: paste stays, copy, cut, share and look-up go (the
/// screen's [SensitiveScreen] also refuses the copy shortcuts).
class _MessageBox extends StatelessWidget {
  const _MessageBox({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final colors = context.fuzzzyColors;
    final type = context.fuzzzyTextStyles;
    final radius = BorderRadius.circular(context.fuzzzyRadius.m);
    OutlineInputBorder border(Color color) => OutlineInputBorder(
          borderRadius: radius,
          borderSide: BorderSide(color: color),
        );

    return Semantics(
      identifier: 'field.lock.message',
      textField: true,
      child: TextField(
        key: const Key('field.lock.message'),
        controller: controller,
        minLines: 6,
        maxLines: 12,
        keyboardType: TextInputType.multiline,
        textCapitalization: TextCapitalization.sentences,
        contextMenuBuilder: CopyGuard.plaintextContextMenuBuilder,
        // The message is plaintext until it is locked: no suggestions,
        // autocorrect or keyboard learning (security review 2026-10-26).
        autocorrect: false,
        enableSuggestions: false,
        enableIMEPersonalizedLearning: false,
        smartDashesType: SmartDashesType.disabled,
        smartQuotesType: SmartQuotesType.disabled,
        style: type.body.copyWith(color: colors.fieldText),
        cursorColor: colors.ink,
        decoration: InputDecoration(
          hintText: context.fuzzzyInkLocalizations.lockWriteMessageHint,
          hintStyle: type.body.copyWith(color: colors.hint),
          filled: true,
          fillColor: colors.fill,
          contentPadding: EdgeInsets.all(context.fuzzzySpace.m),
          enabledBorder: border(colors.idleBorder),
          focusedBorder: border(colors.focusBorder),
        ),
      ),
    );
  }
}

/// Nothing chosen: the big button. One file: its card with Change. Several:
/// a list, each with its cross. Under them what was chosen by mistake: files
/// that are locked already, folders, files that are gone.
class _FilesChoice extends StatelessWidget {
  const _FilesChoice({
    required this.state,
    required this.onPick,
    required this.onChange,
    required this.onOpenLocked,
  });

  final LockFlowState state;
  final VoidCallback? onPick;
  final VoidCallback? onChange;
  final VoidCallback onOpenLocked;

  @override
  Widget build(BuildContext context) {
    final l = context.fuzzzyInkLocalizations;
    final space = context.fuzzzySpace;
    final cubit = context.read<LockFlowCubit>();
    final files = state.files;
    final alreadyLocked = state.alreadyLocked;

    final parts = [
      if (files.isEmpty)
        _ChooseFiles(onPick: onPick)
      else if (files.length == 1)
        FileCard(
          name: files.single.name,
          size: formatFileSize(files.single.size),
          qaId: 'lock.file',
          trailing: FuzzzyButton(
            label: l.lockChangeFile,
            variant: FuzzzyButtonVariant.ghost,
            size: FuzzzyButtonSize.s,
            qaId: 'lock.file.change',
            onPressed: onChange,
          ),
        )
      else
        FileListGroup(
          qaId: 'lock.files',
          title: l.filesToLock(files.length),
          rows: [
            for (final file in files)
              FileListRow(
                qaId: file.name,
                name: IncomingFile.baseNameOf(file.filePath),
                mark: FileRowMark.plain,
                detail: formatFileSize(file.size),
                trailing: [
                  RemoveFileButton(
                    qaId: file.name,
                    name: IncomingFile.baseNameOf(file.filePath),
                    onPressed: () => cubit.removeFile(file.filePath),
                  ),
                ],
              ),
          ],
        ),
      if (files.isNotEmpty) AddFilesButton(qaId: 'lock.add', onPressed: onPick),
      if (alreadyLocked.isNotEmpty)
        FileListGroup(
          qaId: 'lock.alreadyLocked',
          title: l.lockForOpen(alreadyLocked.length),
          rows: [
            for (final file in alreadyLocked)
              FileListRow(
                qaId: file.name,
                name: file.name,
                mark: FileRowMark.locked,
                detail: incomingFileWords(l, file),
                trailing: [
                  RemoveFileButton(
                    qaId: file.name,
                    name: file.name,
                    onPressed: () => cubit.removeFile(file.filePath),
                  ),
                ],
              ),
          ],
          footer: Wrap(
            spacing: space.s,
            children: [
              IntrinsicWidth(
                child: FuzzzyButton(
                  label: l.open,
                  icon: const Icon(CupertinoIcons.lock_open),
                  variant: FuzzzyButtonVariant.secondary,
                  qaId: 'lock.alreadyLocked.open',
                  onPressed: onOpenLocked,
                ),
              ),
              IntrinsicWidth(
                child: FuzzzyButton(
                  label: l.lockAnyway,
                  variant: FuzzzyButtonVariant.ghost,
                  qaId: 'lock.alreadyLocked.lock',
                  onPressed: cubit.lockAnyway,
                ),
              ),
            ],
          ),
        ),
      if (state.unusable.isNotEmpty) UnusableFiles(files: state.unusable),
      if (state.repeatedCount > 0) RepeatedFiles(count: state.repeatedCount),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final (index, part) in parts.indexed) ...[
          if (index > 0) SizedBox(height: space.m),
          part,
        ],
      ],
    );
  }
}

class _ChooseFiles extends StatelessWidget {
  const _ChooseFiles({required this.onPick});

  final VoidCallback? onPick;

  @override
  Widget build(BuildContext context) {
    final localizations = context.fuzzzyInkLocalizations;
    final colors = context.fuzzzyColors;
    final type = context.fuzzzyTextStyles;

    return Semantics(
      identifier: 'lock.file.choose',
      button: true,
      child: FuzzzyTappable(
        key: const Key('lock.file.choose'),
        onTap: onPick,
        builder: (context, active) => Container(
          padding: EdgeInsets.symmetric(vertical: context.fuzzzySpace.xl),
          decoration: BoxDecoration(
            color: active ? colors.surface : colors.fill,
            border: Border.all(color: colors.lineStrong),
            borderRadius: BorderRadius.circular(context.fuzzzyRadius.m),
          ),
          child: Column(
            children: [
              Icon(
                Icons.insert_drive_file_outlined,
                size: context.fuzzzyIconSize.l,
                color: colors.ink,
              ),
              SizedBox(height: context.fuzzzySpace.s),
              Text(
                localizations.lockChooseFile,
                textAlign: TextAlign.center,
                style: type.titleS.copyWith(color: colors.ink),
              ),
              Text(
                localizations.lockDropHint,
                textAlign: TextAlign.center,
                style: type.bodyS.copyWith(color: colors.inkMute),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// "Password for this", its strength (Weak · Fair · Good · Strong), and
/// "It needs to reach Good." when Lock was pressed below it.
class _PasswordField extends StatefulWidget {
  const _PasswordField({required this.controller, required this.isNotGood});

  final TextEditingController controller;
  final bool isNotGood;

  @override
  State<_PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<_PasswordField> {
  @override
  Widget build(BuildContext context) {
    final localizations = context.fuzzzyInkLocalizations;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GuardedTextField(
          controller: widget.controller,
          label: localizations.lockPasswordLabel,
          obscure: true,
          errorText:
              widget.isNotGood ? localizations.lockPasswordNotGood : null,
          onChanged: (_) => setState(() {}),
          qaId: 'lock.password',
        ),
        SizedBox(height: context.fuzzzySpace.s),
        // The app's one strength meter (Weak · Fair · Good · Strong).
        PasswordMeter(password: widget.controller.text, qaId: 'lock'),
      ],
    );
  }
}
