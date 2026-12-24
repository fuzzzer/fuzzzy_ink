import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:fuzzzy_ui_kit/fuzzzy_ui_kit.dart';

/// "What's the password?" for a password-locked text or file (private). A
/// wrong one turns the field red with one short line, no shake, one firm
/// buzz (DESIGN.md section 10, "Wrong password").
class OpenPasswordView extends StatelessWidget {
  const OpenPasswordView({super.key, required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OpenFlowCubit, OpenFlowState>(
      listenWhen: (previous, current) =>
          !previous.isPasswordWrong && current.isPasswordWrong,
      listener: (_, __) => InkHaptics.heavy(),
      builder: (context, state) => OpenPasswordForm(
        isBusy: state.isBusy,
        isWrong: state.isPasswordWrong,
        onBack: onBack,
        onOpen: context.read<OpenFlowCubit>().openWithPassword,
      ),
    );
  }
}

/// The password question itself; for several files with [line] (how many)
/// and [below] (which).
class OpenPasswordForm extends StatefulWidget {
  const OpenPasswordForm({
    super.key,
    required this.onBack,
    required this.onOpen,
    this.isBusy = false,
    this.isWrong = false,
    this.line,
    this.below,
  });

  final VoidCallback onBack;
  final void Function(String password) onOpen;
  final bool isBusy;
  final bool isWrong;
  final String? line;
  final Widget? below;

  @override
  State<OpenPasswordForm> createState() => _OpenPasswordFormState();
}

class _OpenPasswordFormState extends State<OpenPasswordForm> {
  final _password = TextEditingController();

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  void _open() => widget.onOpen(_password.text);

  @override
  Widget build(BuildContext context) {
    final localizations = context.fuzzzyInkLocalizations;

    final below = widget.below;

    return FlowScaffold(
      qaId: 'open.password',
      title: localizations.openLockedWithPassword,
      onLeading: widget.onBack,
      footer: FuzzzyButton(
        label: localizations.open,
        icon: const Icon(CupertinoIcons.lock_open),
        size: FuzzzyButtonSize.l,
        loading: widget.isBusy,
        qaId: 'open.password.open',
        onPressed: _open,
      ),
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const FlowHero(
              glyph: HeroGlyph(
                icon: Icons.key_outlined,
                qaId: 'open.password.glyph',
              ),
            ),
            FlowTitle(
              title: localizations.openPasswordTitle,
              line: widget.line,
            ),
            SizedBox(height: context.fuzzzySpace.l),
            GuardedTextField(
              controller: _password,
              label: localizations.openPasswordLabel,
              obscure: true,
              autofocus: true,
              errorText:
                  widget.isWrong ? localizations.openPasswordWrong : null,
              onSubmitted: (_) => _open(),
              qaId: 'open.password',
            ),
            if (below != null) ...[
              SizedBox(height: context.fuzzzySpace.l),
              below,
            ],
          ],
        ),
      ],
    );
  }
}
