import 'package:flutter/material.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:fuzzzy_ui_kit/fuzzzy_ui_kit.dart';

/// The 4 safety pictures two people say aloud on a call, in a 2 × 2 grid,
/// numbered 1 to 4 so both read them in the same order. Each tile is the
/// drawing and its name. Screen readers read each picture once, as
/// "Picture 1: cat"; the drawing itself is left out of semantics.
class SafetyPictureGrid extends StatelessWidget {
  const SafetyPictureGrid({super.key, required this.indices, this.qaId});

  /// The core's 4 indices (0..255), in the order they are said.
  final List<int> indices;
  final String? qaId;

  @override
  Widget build(BuildContext context) {
    final space = context.fuzzzySpace;
    final tiles = [
      for (var i = 0; i < indices.length; i++)
        _PictureTile(number: i + 1, index: indices[i], qaId: qaId),
    ];

    final rows = <Widget>[];
    for (var i = 0; i < tiles.length; i += 2) {
      if (i > 0) rows.add(SizedBox(height: space.s));
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(child: tiles[i]),
              SizedBox(width: space.s),
              Expanded(
                child: i + 1 < tiles.length
                    ? tiles[i + 1]
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      );
    }

    return Semantics(
      identifier: qaId == null ? null : 'picture_grid.$qaId',
      label: context.fuzzzyInkLocalizations.picturesGridLabel,
      container: true,
      child: Column(
        key: qaId == null ? null : Key('picture_grid.$qaId'),
        mainAxisSize: MainAxisSize.min,
        children: rows,
      ),
    );
  }
}

class _PictureTile extends StatelessWidget {
  const _PictureTile({required this.number, required this.index, this.qaId});

  final int number;
  final int index;
  final String? qaId;

  @override
  Widget build(BuildContext context) {
    final colors = context.fuzzzyColors;
    final space = context.fuzzzySpace;
    final type = context.fuzzzyTextStyles;
    final name = SafetyPictureSet.name(index, Localizations.localeOf(context));

    return Semantics(
      container: true,
      label: context.fuzzzyInkLocalizations.pictureLabel(number, name),
      excludeSemantics: true,
      child: Container(
        key: qaId == null ? null : Key('picture.$qaId.$number'),
        padding: EdgeInsets.fromLTRB(space.s, space.s, space.s, space.m),
        decoration: BoxDecoration(
          color: colors.surface,
          border: Border.all(color: colors.line),
          borderRadius: BorderRadius.circular(context.fuzzzyRadius.l),
        ),
        child: Column(
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: Text(
                '$number',
                style: type.label.copyWith(color: colors.inkMute),
              ),
            ),
            SafetyPictureGlyph(index: index, size: 72),
            SizedBox(height: space.s),
            Text(
              name,
              textAlign: TextAlign.center,
              style: type.titleS.copyWith(color: colors.ink),
            ),
          ],
        ),
      ),
    );
  }
}

/// The drawing for picture [index], in ink. The drawings are SVGs painted in
/// `currentColor` (viewBox 0 0 64 64) listed in [safetyPictureSet]; until
/// they are in the app (and an SVG renderer is added, see the task receipt)
/// a neutral placeholder stands in, the same for every index so it never
/// suggests a wrong picture. Never read by screen readers.
class SafetyPictureGlyph extends StatelessWidget {
  const SafetyPictureGlyph({super.key, required this.index, this.size = 64});

  final int index;
  final double size;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: SizedBox.square(
        key: ValueKey('picture_glyph.$index'),
        dimension: size,
        child: Icon(
          Icons.image_outlined,
          size: size * 0.6,
          color: context.fuzzzyColors.inkFaint,
        ),
      ),
    );
  }
}
