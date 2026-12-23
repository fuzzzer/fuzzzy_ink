import 'package:flutter/material.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:fuzzzy_ui_kit/fuzzzy_ui_kit.dart';

/// A new master password or a new password for the safe, and its
/// confirmation, in the redesign (DESIGN.md section
/// 4.1): the field with its eye, the strength meter (Weak · Fair · Good ·
/// Strong), then "Type it again" with one short line while the two differ.
/// The caller's button stays off until [isReady]: something typed, and typed
/// the same twice. The meter only suggests; a weak password goes on with the
/// same one tap. The caller rebuilds on every keystroke.
class NewPasswordFields extends StatelessWidget {
  const NewPasswordFields({
    super.key,
    required this.passwordController,
    required this.confirmController,
    required this.label,
    this.confirmLabel,
    this.onSubmitted,
    this.qaId = 'newPassword',
  });

  final TextEditingController passwordController;
  final TextEditingController confirmController;
  final String label;

  /// "Type it again" when null.
  final String? confirmLabel;
  final VoidCallback? onSubmitted;
  final String qaId;

  /// Whether the two fields hold one password the app takes: anything but
  /// nothing ([PasswordStrengthService.isAccepted]).
  static bool isReady({
    required String password,
    required String confirm,
  }) =>
      password == confirm &&
      sl.get<PasswordStrengthService>().isAccepted(password);

  @override
  Widget build(BuildContext context) {
    final localizations = context.fuzzzyInkLocalizations;
    final space = context.fuzzzySpace;
    final password = passwordController.text;
    final confirm = confirmController.text;
    final mismatch = confirm.isNotEmpty && confirm != password;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        InkPasswordField(
          controller: passwordController,
          label: label,
          qaId: '$qaId.password',
        ),
        SizedBox(height: space.s),
        PasswordMeter(password: password, isAdvice: true, qaId: qaId),
        SizedBox(height: space.m),
        InkPasswordField(
          controller: confirmController,
          label: confirmLabel ?? localizations.accessTypeItAgain,
          errorText: mismatch ? localizations.accessPasswordsDontMatch : null,
          onSubmitted: onSubmitted,
          qaId: '$qaId.confirm',
        ),
      ],
    );
  }
}
