import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/src/src.dart';

/// Capitals follow the app's language: Azerbaijani writes i as İ; every
/// other language is upper-cased exactly as String.toUpperCase does.
void main() {
  Future<BuildContext> contextIn(WidgetTester tester, Locale locale) async {
    late BuildContext captured;
    await tester.pumpWidget(
      MaterialApp(
        locale: locale,
        localizationsDelegates: FuzzzyInkLocalizations.localizationsDelegates,
        supportedLocales: FuzzzyInkLocalizations.supportedLocales,
        home: Builder(
          builder: (context) {
            captured = context;
            return const SizedBox.shrink();
          },
        ),
      ),
    );
    return captured;
  }

  testWidgets('Azerbaijani: i becomes İ, ı becomes I', (tester) async {
    final context = await contextIn(tester, const Locale('az'));
    expect('parametrlər'.toUpperCaseFor(context), 'PARAMETRLƏR');
    expect('şifrə ilə'.toUpperCaseFor(context), 'ŞİFRƏ İLƏ');
    expect('qıfıl'.toUpperCaseFor(context), 'QIFIL');
    // Kit widgets capitalise their own label: the dotted i is ready.
    expect('ilə'.readyForUpperCase(context), 'İlə');
    expect('ilə'.readyForUpperCase(context).toUpperCase(), 'İLƏ');
  });

  for (final code in ['en', 'ka', 'hr', 'sq']) {
    testWidgets('$code: the same as toUpperCase', (tester) async {
      final context = await contextIn(tester, Locale(code));
      for (final text in ['my safe', 'ჩემი სეიფი', 'šifra i ključ']) {
        expect(text.toUpperCaseFor(context), text.toUpperCase());
        expect(text.readyForUpperCase(context), text);
      }
    });
  }
}
