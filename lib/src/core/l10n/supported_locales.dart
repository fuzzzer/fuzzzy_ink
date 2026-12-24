import 'package:flutter/material.dart';
import 'package:fuzzzy_ink/lib.dart';

class SupportedLocales {
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ka'),
    Locale('en'),
    Locale('af'),
    Locale('az'),
    Locale('bs'),
    Locale('de'),
    Locale('es'),
    Locale('fil'),
    Locale('fr'),
    Locale('hr'),
    Locale('it'),
    Locale('pt'),
    Locale('sq'),
    Locale('sw'),
    Locale('zu'),
  ];

  /// What the app gives `MaterialApp`: every language it ships, English
  /// first. Flutter opens a phone whose languages the app lacks in the first
  /// one, and the generated list is in alphabetical order.
  static final List<Locale> appLocales = List.unmodifiable(<Locale>[
    const Locale('en'),
    for (final locale in FuzzzyInkLocalizations.supportedLocales)
      if (locale.languageCode != 'en') locale,
  ]);
}
