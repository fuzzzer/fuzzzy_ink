import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

/// Measures whether a screen's texts fit, with the app's own fonts. Shared by
/// the screen tests of the added languages.
///
/// `INK_FIT_SHOTS=<folder>` also saves each screen as a picture, and
/// `INK_FIT_LANGS=en,ka` runs other languages than [usual].
List<String> fitLanguages(String usual) =>
    (Platform.environment['INK_FIT_LANGS'] ?? usual).split(',');

/// Icons, so the pictures look like the app; and Georgian letters, which the
/// app's fonts lack: a phone takes them from its own font, a test draws wide
/// boxes. On a Mac its Georgian font stands in; elsewhere Georgian is
/// measured too wide.
Future<void> loadFitFonts() async {
  final flutter = Platform.environment['FLUTTER_ROOT'];
  await _load(
    'MaterialIcons',
    '$flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
  // The names google_fonts falls back to for a letter its file lacks.
  for (final family in ['Inter', 'SpaceGrotesk', 'SpaceMono']) {
    await _load(family, georgianFont);
  }
}

const georgianFont = '/System/Library/Fonts/SFGeorgian.ttf';

Future<void> _load(String family, String path) async {
  final file = File(path);
  if (!file.existsSync()) return;
  final bytes = ByteData.sublistView(file.readAsBytesSync());
  await (FontLoader(family)..addFont(Future.value(bytes))).load();
}

/// The words cut in the middle by a line break, and the texts cut short.
/// Texts in [mayBeCut] (a person's own file names) may end with "…".
List<String> brokenTexts(
  WidgetTester tester, {
  bool Function(String text)? mayBeCut,
}) {
  final broken = <String>[];
  void visit(RenderObject object) {
    if (object is RenderParagraph && object.hasSize) {
      final text = object.text.toPlainText(includeSemanticsLabels: false);
      if (!(mayBeCut?.call(text) ?? false)) {
        for (final word
            in RegExp(r'[\p{L}\p{M}]{2,}', unicode: true).allMatches(text)) {
          final tops = object
              .getBoxesForSelection(
                TextSelection(baseOffset: word.start, extentOffset: word.end),
              )
              .map((box) => box.top.round())
              .toSet();
          if (tops.length > 1) broken.add('"${word[0]}" in "$text"');
        }
        if (object.didExceedMaxLines) broken.add('cut short: "$text"');
      }
    }
    object.visitChildren(visit);
  }

  tester.binding.renderViews.forEach(visit);
  return broken;
}

/// Nothing overflows, no title is cut and no word breaks in the middle on the
/// screen now shown, called [name] ("de/settings").
Future<void> expectFits(
  WidgetTester tester,
  String name, {
  bool Function(String text)? mayBeCut,
}) async {
  await tester.pump(const Duration(milliseconds: 600));
  // The app's fonts come from its bundle; measure with them, not with the
  // test font.
  await tester.runAsync(GoogleFonts.pendingFonts);
  await tester.pump(const Duration(milliseconds: 600));
  final shots = Platform.environment['INK_FIT_SHOTS'];
  if (shots != null) {
    final view = tester.binding.renderViews.first;
    await tester.runAsync(() async {
      // The picture of the whole screen.
      // ignore: invalid_use_of_protected_member
      final layer = view.layer! as OffsetLayer;
      final image = await layer.toImage(
        Offset.zero & tester.view.physicalSize,
        pixelRatio: 2 / tester.view.devicePixelRatio,
      );
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      File('$shots/$name.png')
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync(bytes!.buffer.asUint8List());
    });
  }
  expect(tester.takeException(), isNull, reason: name);
  expect(brokenTexts(tester, mayBeCut: mayBeCut), isEmpty, reason: name);
}
