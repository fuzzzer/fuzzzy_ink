import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/src/src.dart';

import '../../helpers/drops.dart';
import '../../helpers/redesign_harness.dart';

/// Files dragged over and dropped on a page, as the desktop plugin tells it.
void main() {
  late List<List<String>> drops;

  setUp(() => drops = []);

  Future<void> pump(WidgetTester tester, {double textScale = 1}) =>
      pumpRedesign(
        tester,
        FileDropArea(
          line: 'To lock for Nino, or to open.',
          onDropped: drops.add,
          child: const Center(child: Text('the page')),
        ),
        textScale: textScale,
        surface: const Size(390, 844),
      );

  testWidgets('dragging over says so, leaving takes it back', (tester) async {
    await pump(tester);
    expect(find.text('Drop files here'), findsNothing);
    await dragOver(tester);
    await tester.pumpAndSettle();
    expect(find.text('Drop files here'), findsOneWidget);
    expect(find.text('To lock for Nino, or to open.'), findsOneWidget);
    await dragAway(tester);
    await tester.pumpAndSettle();
    expect(find.text('Drop files here'), findsNothing);
    expect(drops, isEmpty);
  });

  testWidgets('every dropped path arrives, in one drop', (tester) async {
    await pump(tester);
    await drop(tester, ['/a.jpg', '/b.jpg']);
    await tester.pumpAndSettle();
    expect(drops, [
      ['/a.jpg', '/b.jpg'],
    ]);
    expect(find.text('Drop files here'), findsNothing);
  });

  testWidgets('a drop that brought no file says so', (tester) async {
    await pump(tester);
    await drop(tester, []);
    await tester.pump();
    expect(drops, isEmpty);
    expect(
      find.textContaining("Couldn't read what you dropped."),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
  });

  testWidgets(
      'a covered page takes nothing, and is ready again when it is '
      'back on top', (tester) async {
    await pump(tester);
    await dragOver(tester);
    await tester.pump();
    final navigator = tester.state<NavigatorState>(find.byType(Navigator));
    navigator
        .push<void>(
          MaterialPageRoute(
            builder: (_) => const Scaffold(body: Text('on top')),
          ),
        )
        .ignore();
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    await drop(tester, ['/a.jpg']);
    expect(drops, isEmpty);

    navigator.pop();
    await tester.pumpAndSettle();
    expect(find.text('Drop files here'), findsNothing);
    await drop(tester, ['/a.jpg']);
    expect(drops, hasLength(1));
  });

  testWidgets('the largest text fits', (tester) async {
    await pump(tester, textScale: 3.1);
    await dragOver(tester);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
