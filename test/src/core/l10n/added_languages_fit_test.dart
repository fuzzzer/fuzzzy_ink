import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/src/src.dart';

import '../../../helpers/access_harness.dart';

/// The Georgian fit checks, run for the thirteen added languages: the steps
/// picture on a 320 px phone, and the welcome screen with its Language
/// sheet on a small phone with large text.
void main() {
  const added = [
    'af',
    'az',
    'bs',
    'de',
    'es',
    'fil',
    'fr',
    'hr',
    'it',
    'pt',
    'sq',
    'sw',
    'zu',
  ];

  for (final code in added) {
    testWidgets('$code: the steps picture fits a 320 px phone', (tester) async {
      await pumpRedesign(
        tester,
        Builder(
          builder: (context) => StepPicture(
            qaId: 'invite',
            steps: StepPicture.inviteSteps(context, name: 'Tamar'),
            done: 2,
          ),
        ),
        locale: Locale(code),
        surface: const Size(320, 640),
      );
      expect(tester.takeException(), isNull);
    });
  }

  group('welcome and the Language sheet', () {
    late AccessHarness harness;

    setUp(() async {
      harness = AccessHarness();
      await harness.setUp();
    });

    tearDown(() => harness.tearDown());

    for (final code in added) {
      testWidgets(
          '$code: fits a small phone with large text; every language '
          'is offered', (tester) async {
        await harness.pump(
          tester,
          const OnboardingPage(),
          locale: Locale(code),
          surface: const Size(320, 640),
          textScale: 1.3,
        );
        final l10n = lookupFuzzzyInkLocalizations(Locale(code));
        expect(find.text(l10n.accessStart), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.tap(find.byKey(const Key('btn.welcome.language')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text('English'), findsWidgets);
        expect(find.text('ქართული'), findsWidgets);
        for (final name
            in SettingsLookAndLanguageSection.addedLanguageNames.values) {
          expect(find.text(name, skipOffstage: false), findsWidgets);
        }
      });
    }
  });

  testWidgets('the Language sheet keeps its first rows, then adds the rest',
      (tester) async {
    final harness = AccessHarness();
    await harness.setUp();
    addTearDown(harness.tearDown);
    await harness.pump(tester, const OnboardingPage());
    await tester.tap(find.byKey(const Key('btn.welcome.language')));
    await tester.pumpAndSettle();
    double top(String text) =>
        tester.getTopLeft(find.text(text, skipOffstage: false).last).dy;
    final en = lookupFuzzzyInkLocalizations(const Locale('en'));
    final order = [
      en.lookLikeMyPhone,
      'English',
      'ქართული',
      ...SettingsLookAndLanguageSection.addedLanguageNames.values,
    ];
    for (var i = 1; i < order.length; i++) {
      expect(top(order[i]), greaterThan(top(order[i - 1])), reason: order[i]);
    }
  });
}
