import 'package:flutter/widgets.dart';

/// Upper case as the app's language writes it.
///
/// Azerbaijani has a dotted capital: i is İ (and ı is I). Every other
/// language gets plain [String.toUpperCase], exactly as before.
extension LocaleUpperCase on String {
  /// This text in capitals for the app's current language.
  String toUpperCaseFor(BuildContext context) =>
      readyForUpperCase(context).toUpperCase();

  /// For a kit widget that capitalises its own label: in Azerbaijani the
  /// dotted i is capitalised already, so the widget's own upper-casing
  /// gives İ. Every other language: this text unchanged.
  String readyForUpperCase(BuildContext context) =>
      Localizations.maybeLocaleOf(context)?.languageCode == 'az'
          ? replaceAll('i', 'İ')
          : this;
}
