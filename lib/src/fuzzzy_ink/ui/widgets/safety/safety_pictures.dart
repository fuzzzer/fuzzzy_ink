import 'package:flutter/widgets.dart';

part 'safety_picture_set.dart';

/// One picture of the set: its English name and, once the drawing exists,
/// its asset (an SVG painted in `currentColor`, viewBox 0 0 64 64).
@immutable
class SafetyPictureEntry {
  const SafetyPictureEntry({required this.name, this.asset});

  final String name;
  final String? asset;
}

/// Georgian names by index. They come through the language room only; until
/// then every index falls back to the English name.
const safetyPictureNamesKa = <int, String>{};

/// Looks pictures up by the index the core answers (0..255).
abstract final class SafetyPictureSet {
  static const count = 256;

  static SafetyPictureEntry entry(int index) => safetyPictureSet[index];

  /// The name people say for [index] in [locale]: Georgian when the
  /// language room has given one, English otherwise.
  static String name(int index, Locale locale) {
    if (locale.languageCode == 'ka') {
      final ka = safetyPictureNamesKa[index];
      if (ka != null) return ka;
    }
    return safetyPictureSet[index].name;
  }
}
