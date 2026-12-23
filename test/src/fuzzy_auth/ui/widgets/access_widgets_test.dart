import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:fuzzzy_ui_kit/fuzzzy_ui_kit.dart';

import '../../../../helpers/access_harness.dart';

/// The access screens' own pieces: the strength meter, the password field,
/// the note and the print sheet.
void main() {
  late AccessHarness harness;
  final l10n = FuzzzyInkLocalizationsEn();

  setUp(() async {
    harness = AccessHarness();
    await harness.setUp();
  });

  tearDown(() => harness.tearDown());

  testWidgets('the meter: a tip while empty, then the level in words',
      (tester) async {
    await pumpRedesign(tester, const PasswordMeter(password: ''));
    expect(find.text(l10n.accessStrengthHintEmpty), findsOneWidget);

    // Where the password locks something that leaves the device, the meter
    // states the rule: short of the length every such password needs.
    await pumpRedesign(tester, const PasswordMeter(password: 'abc'));
    expect(find.text(l10n.accessStrengthWeak), findsOneWidget);
    expect(find.text(l10n.accessStrengthHintShort(12)), findsOneWidget);
    expect(
      l10n.accessStrengthHintShort(12),
      'Use at least 12 characters. A few random words work well.',
    );

    // Long enough but easy to guess: still the rule's wording.
    await pumpRedesign(
      tester,
      const PasswordMeter(password: 'passwordpassword'),
    );
    expect(find.text(l10n.accessStrengthWeak), findsOneWidget);
    expect(find.text(l10n.accessStrengthHintWeak), findsOneWidget);
    expect(l10n.accessStrengthHintWeak, 'Make it longer.');
    expect(l10n.accessStrengthHintFair, 'Add a few more words.');
    expect(find.textContaining('You can still use it.'), findsNothing);

    await pumpRedesign(
      tester,
      const PasswordMeter(password: 'quiet lantern river orbit maple 58!'),
    );
    expect(find.text(l10n.accessStrengthStrong), findsOneWidget);
    expect(
      tester.getSemantics(find.byKey(const Key('meter.password'))).label,
      l10n.accessStrengthLabel(l10n.accessStrengthStrong),
    );
  });

  testWidgets(
      'the meter as advice (the app password, the safe password): the same '
      'levels, and under Good "You can still use it." (owner, 2026-12-23)',
      (tester) async {
    await pumpRedesign(
      tester,
      const PasswordMeter(password: 'abc', isAdvice: true),
    );
    expect(find.text(l10n.accessStrengthWeak), findsOneWidget);
    expect(find.text(l10n.accessStrengthHintShortAdvice(12)), findsOneWidget);
    expect(
      l10n.accessStrengthHintShortAdvice(12),
      endsWith('You can still use it.'),
    );

    await pumpRedesign(
      tester,
      const PasswordMeter(password: 'passwordpassword', isAdvice: true),
    );
    expect(find.text(l10n.accessStrengthWeak), findsOneWidget);
    expect(find.text(l10n.accessStrengthHintWeakAdvice), findsOneWidget);
    expect(
      l10n.accessStrengthHintWeakAdvice,
      endsWith('You can still use it.'),
    );
    expect(
      l10n.accessStrengthHintFairAdvice,
      endsWith('You can still use it.'),
    );

    // Good and Strong read the same either way.
    await pumpRedesign(
      tester,
      const PasswordMeter(
        password: 'quiet lantern river orbit maple 58!',
        isAdvice: true,
      ),
    );
    expect(find.text(l10n.accessStrengthHintStrong), findsOneWidget);
  });

  testWidgets(
      'the fields for a new app or safe password show the meter as advice',
      (tester) async {
    final password = TextEditingController(text: 'abc');
    final confirm = TextEditingController(text: 'abc');
    addTearDown(password.dispose);
    addTearDown(confirm.dispose);
    await pumpRedesign(
      tester,
      NewPasswordFields(
        passwordController: password,
        confirmController: confirm,
        label: 'Password',
      ),
    );
    expect(find.text(l10n.accessStrengthHintShortAdvice(12)), findsOneWidget);
  });

  test(
      'new password fields are ready with any password typed the same '
      'twice, weak ones included; never with nothing (owner, 2026-12-23)', () {
    for (final password in ['a', 'abc', 'password', '123456', 'ნინო']) {
      expect(
        NewPasswordFields.isReady(password: password, confirm: password),
        isTrue,
        reason: password,
      );
    }
    expect(NewPasswordFields.isReady(password: '', confirm: ''), isFalse);
    expect(NewPasswordFields.isReady(password: 'abc', confirm: 'abd'), isFalse);
  });

  testWidgets('the password field hides, shows, and waits when disabled',
      (tester) async {
    final controller = TextEditingController(text: 'secret');
    addTearDown(controller.dispose);
    await pumpRedesign(
      tester,
      InkPasswordField(controller: controller, label: 'Password', qaId: 'pw'),
      private: true,
    );
    EditableText editable() => tester.widget(kitField('pw'));
    expect(editable().obscureText, isTrue);
    await tester.tap(find.byKey(const Key('iconbtn.pw.peek')));
    await tester.pump();
    expect(editable().obscureText, isFalse);
    expect(find.byType(NoPlaintextCopy), findsWidgets);

    await pumpRedesign(
      tester,
      InkPasswordField(
        controller: controller,
        label: 'Password',
        enabled: false,
        qaId: 'pw',
      ),
    );
    expect(
      find.ancestor(of: kitField('pw'), matching: find.byType(ExcludeFocus)),
      findsWidgets,
    );
  });

  for (final skin in redesignSkins) {
    testWidgets('the print sheet is paper in the ${skin.name} look',
        (tester) async {
      await pumpRedesign(
        tester,
        SingleChildScrollView(
          child: RecoveryKeyPrintSheet(
            recoveryKey: 'AAAQ-EAYE-AUDA-OCAJ-BIFQ-YDIO-B4IB-CEQZ',
            madeOn: DateTime(2026, 10, 26),
          ),
        ),
        skin: skin,
        private: true,
      );
      final paper = FuzzzyTheme.build().extension<FuzzzyColors>()!;
      final box = tester.widget<Container>(
        find.byKey(const Key('recovery_key.print_sheet')),
      );
      expect((box.decoration! as BoxDecoration).color, paper.surface);
      expect(find.textContaining('October 26, 2026'), findsOneWidget);
      expect(find.text('AAAQ EAYE AUDA OCAJ'), findsOneWidget);
      // On paper the "No copy" tag is not printed.
      expect(find.byType(KeyTag), findsNothing);
    });
  }

  forEveryLook('a note with a bold lead and a Why link fits', (
    tester,
    skin,
    reduceMotion,
    textScale,
  ) async {
    await pumpRedesign(
      tester,
      AccessNote(
        tone: AccessNoteTone.danger,
        bold: l10n.accessNoResetBold,
        text: l10n.accessNoResetLine,
        trailing: const WhyLink(topic: InkInfoTopic.noReset),
      ),
      skin: skin,
      reduceMotion: reduceMotion,
      textScale: textScale,
      surface: const Size(320, 600),
    );
    expect(find.textContaining(l10n.accessNoResetBold), findsOneWidget);
    expect(find.byKey(const Key('why.noReset')), findsOneWidget);
  });
}
