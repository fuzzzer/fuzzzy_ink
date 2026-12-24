import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/src/src.dart';

/// The thirteen languages added after English and Georgian (agent translated):
/// every string present, offered in the app, and English still the
/// language for a phone the app does not speak.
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

  Map<String, dynamic> readArb(String code) => jsonDecode(
        File('lib/src/core/l10n/app_$code.arb').readAsStringSync(),
      ) as Map<String, dynamic>;

  final englishKeys = {
    for (final key in readArb('en').keys)
      if (!key.startsWith('@')) key,
  };

  for (final code in added) {
    test('$code: every English key, none empty, no extra key', () {
      final arb = readArb(code);
      expect(arb['@@locale'], code);
      final keys = {
        for (final key in arb.keys)
          if (!key.startsWith('@')) key,
      };
      expect(keys, englishKeys);
      for (final key in keys) {
        expect(
          arb[key],
          isA<String>().having((s) => s.trim(), 'text', isNotEmpty),
          reason: key,
        );
      }
    });

    test('$code: brand names and the two language names stay as written', () {
      final l10n = lookupFuzzzyInkLocalizations(Locale(code));
      expect(l10n.fuzzzyInk, 'Fuzzzy Ink');
      expect(l10n.fuzzzyCast, 'Fuzzzy Cast');
      expect(l10n.languageEnglish, 'English');
      expect(l10n.languageGeorgian, 'ქართული');
    });
  }

  test('the app list and the generated list carry every added language', () {
    final listed =
        SupportedLocales.supportedLocales.map((l) => l.languageCode).toSet();
    final generated = FuzzzyInkLocalizations.supportedLocales
        .map((l) => l.languageCode)
        .toSet();
    expect(listed, {'ka', 'en', ...added});
    expect(generated, listed);
    expect(
      SupportedLocales.appLocales.map((l) => l.languageCode).toSet(),
      listed,
    );
  });

  group('which language a phone opens in', () {
    Locale resolve(List<Locale> phone) =>
        basicLocaleListResolution(phone, SupportedLocales.appLocales);

    test('English stays first: a phone the app does not speak gets English',
        () {
      expect(SupportedLocales.appLocales.first, const Locale('en'));
      expect(resolve([const Locale('nl', 'NL')]), const Locale('en'));
      expect(resolve([const Locale('ru')]), const Locale('en'));
    });

    test('English and Georgian phones open as before', () {
      expect(resolve([const Locale('en', 'US')]), const Locale('en'));
      expect(resolve([const Locale('ka', 'GE')]), const Locale('ka'));
      expect(
        resolve([const Locale('nl'), const Locale('ka')]),
        const Locale('ka'),
      );
    });

    test('a phone set to an added language opens in it', () {
      expect(resolve([const Locale('hr', 'HR')]), const Locale('hr'));
      expect(resolve([const Locale('fil', 'PH')]), const Locale('fil'));
      expect(resolve([const Locale('az', 'AZ')]), const Locale('az'));
      expect(resolve([const Locale('zu', 'ZA')]), const Locale('zu'));
      expect(resolve([const Locale('de', 'DE')]), const Locale('de'));
      expect(resolve([const Locale('de', 'AT')]), const Locale('de'));
      expect(resolve([const Locale('it', 'IT')]), const Locale('it'));
      expect(resolve([const Locale('es', 'MX')]), const Locale('es'));
      expect(resolve([const Locale('fr', 'CA')]), const Locale('fr'));
      expect(resolve([const Locale('pt', 'BR')]), const Locale('pt'));
      expect(resolve([const Locale('pt', 'PT')]), const Locale('pt'));
    });
  });

  test('the Language sheet names each added language in its own language', () {
    expect(
      SettingsLookAndLanguageSection.addedLanguageNames.keys.toSet(),
      added.toSet(),
    );
    final en = lookupFuzzzyInkLocalizations(const Locale('en'));
    for (final code in added) {
      expect(
        SettingsLookAndLanguageSection.languageName(en, code),
        SettingsLookAndLanguageSection.addedLanguageNames[code],
      );
    }
    // The existing rows read as before.
    expect(SettingsLookAndLanguageSection.languageName(en, 'en'), 'English');
    expect(SettingsLookAndLanguageSection.languageName(en, 'ka'), 'ქართული');
    expect(
      SettingsLookAndLanguageSection.languageName(en, 'phone'),
      en.lookLikeMyPhone,
    );
  });

  test('check pictures keep their English names in the added languages', () {
    for (final code in added) {
      expect(
        SafetyPictureSet.name(0, Locale(code)),
        safetyPictureSet[0].name,
        reason: code,
      );
    }
  });
}
