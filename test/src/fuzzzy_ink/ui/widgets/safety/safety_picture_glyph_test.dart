import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:fuzzzy_ui_kit/fuzzzy_ui_kit.dart';

import '../../../../../helpers/redesign_harness.dart';

/// The drawing of one safety picture: the real SVG in the screen's ink where
/// the set has one, a neutral placeholder everywhere else, and never an error.
void main() {
  final placeholder = find.byIcon(Icons.image_outlined);

  /// Lets the SVG load off the test clock, then paints the result.
  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
  }

  test('the set has 256 entries with unique names', () {
    expect(safetyPictureSet, hasLength(SafetyPictureSet.count));
    final names = safetyPictureSet.map((e) => e.name).toSet();
    expect(names, hasLength(SafetyPictureSet.count));
  });

  test('the Georgian list has 256 distinct, non-empty Georgian names', () {
    expect(safetyPictureNamesKa.keys.toSet(), {
      for (var i = 0; i < SafetyPictureSet.count; i++) i,
    });
    final names = safetyPictureNamesKa.values.toList();
    expect(names.toSet(), hasLength(SafetyPictureSet.count));
    // Mkhedruli letters (no capitals exist), spaces and hyphens only.
    final georgian = RegExp(r'^[\u10D0-\u10FF][\u10D0-\u10FF \-]*$');
    for (final name in names) {
      expect(name.trim(), isNotEmpty);
      expect(georgian.hasMatch(name), isTrue, reason: name);
    }
    const ka = Locale('ka');
    const en = Locale('en');
    expect(SafetyPictureSet.name(0, ka), safetyPictureNamesKa[0]);
    expect(SafetyPictureSet.name(0, en), safetyPictureSet[0].name);
  });

  test('every drawing in the set is bundled and painted only in currentColor',
      () async {
    for (final entry in safetyPictureSet.where((e) => e.asset != null)) {
      final svg = await rootBundle.loadString(entry.asset!);
      expect(svg, contains('viewBox="0 0 64 64"'), reason: entry.asset);
      expect(
        RegExp('(fill|stroke)="#').hasMatch(svg),
        isFalse,
        reason: '${entry.asset} has a fixed colour',
      );
    }
  });

  testWidgets('every drawing in the set decodes to a 64 x 64 picture',
      (tester) async {
    await tester.runAsync(() async {
      for (final entry in safetyPictureSet.where((e) => e.asset != null)) {
        final info = await vg.loadPicture(SvgAssetLoader(entry.asset!), null);
        expect(info.size, const Size(64, 64), reason: entry.asset);
        info.picture.dispose();
      }
    });
  });

  for (final skin in redesignSkins) {
    testWidgets(
        'every drawing renders in full ink, never the placeholder '
        '($skin)', (tester) async {
      final drawn = [
        for (var i = 0; i < SafetyPictureSet.count; i++)
          if (safetyPictureSet[i].asset != null) i,
      ];
      for (final index in drawn) {
        await pumpRedesign(
          tester,
          Center(child: SafetyPictureGlyph(index: index, size: 76)),
          skin: skin,
        );
        await settle(tester);
        final svg = tester.widget<SvgPicture>(find.byType(SvgPicture));
        final ink = tester.element(find.byType(SvgPicture)).fuzzzyColors.ink;
        expect(svg.colorFilter, ColorFilter.mode(ink, BlendMode.srcIn));
        expect(svg.width, 76);
        expect(placeholder, findsNothing, reason: 'index $index');
        expect(tester.takeException(), isNull);
      }
    });
  }

  testWidgets('an index without a drawing shows the placeholder',
      (tester) async {
    final index = safetyPictureSet.indexWhere((e) => e.asset == null);
    if (index < 0) return; // every picture is drawn
    await pumpRedesign(tester, SafetyPictureGlyph(index: index, size: 76));
    expect(find.byKey(ValueKey('picture_glyph.$index')), findsOneWidget);
    expect(placeholder, findsOneWidget);
    expect(find.byType(SvgPicture), findsNothing);
  });

  testWidgets('a drawing that fails to load falls back to the placeholder',
      (tester) async {
    await pumpRedesign(
      tester,
      const SafetyPictureGlyph(
        index: 7,
        size: 76,
        asset: 'assets/safety_pictures/missing.svg',
      ),
    );
    await settle(tester);
    expect(find.byKey(const ValueKey('picture_glyph.7')), findsOneWidget);
    expect(placeholder, findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
