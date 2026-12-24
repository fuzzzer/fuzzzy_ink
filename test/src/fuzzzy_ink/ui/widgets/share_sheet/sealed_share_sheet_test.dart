import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/lib.dart';
import 'package:fuzzzy_ui_kit/fuzzzy_ui_kit.dart';

final _invitation = 'Fuzz/RlVaWgEB${'A' * 263}';

/// Records what the guard writes instead of touching the system clipboard.
class _FakeSecureClipboard extends SecureClipboard {
  final writes = <String>[];

  @override
  Future<void> write(
    String text, {
    required bool sensitive,
    required Duration clearAfter,
  }) async =>
      writes.add(text);

  @override
  Future<ClipboardClearResult> clearIfStillOurs() async =>
      ClipboardClearResult.cleared;
}

Widget _host(
  SealedShareContent content, {
  String? personName,
  void Function(SealedShareResult?)? onResult,
}) =>
    MaterialApp(
      theme: FuzzzyTheme.build(inkPack, FuzzzySkin.night),
      localizationsDelegates: FuzzzyInkLocalizations.localizationsDelegates,
      supportedLocales: FuzzzyInkLocalizations.supportedLocales,
      home: Scaffold(
        body: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              final result = await showSealedShareSheet(
                context,
                content: content,
                personName: personName,
              );
              onResult?.call(result);
            },
            child: const Text('open'),
          ),
        ),
      ),
    );

void main() {
  group('SealedShareContent', () {
    test('an invitation offers its https link and a QR code', () {
      final content = SealedShareContent.invitation(_invitation);

      expect(content.link, startsWith('https://ink.fuzzzycore.com/invite#'));
      expect(content.canShowQrCode, isTrue);
      expect(content.sealedText, _invitation);
    });

    test('a message shares the Fuzz/ text; its link carries no chat id', () {
      final content = SealedShareContent.message(
        encryptedMessage: 'RlVaWgED',
      );

      expect(content.sealedText, 'Fuzz/RlVaWgED');
      expect(
        content.link,
        'https://ink.fuzzzycore.com/message#RlVaWgED',
      );
    });

    test('a link too long for a QR code still goes as a link', () {
      final content = SealedShareContent.message(
        encryptedMessage: 'A' * 2000,
      );

      expect(content.link, isNotNull);
      expect(content.canShowQrCode, isFalse);
    });

    test('a message too long for a link goes only as a file', () {
      final content = SealedShareContent.message(
        encryptedMessage: 'A' * (FuzzyLinkParser.maxPayloadLength + 1),
      );

      expect(content.link, isNull);
      expect(content.canShowQrCode, isFalse);
    });
  });

  group('showSealedShareSheet', () {
    testWidgets(
        'an invitation: "Share invite", any way, link, QR code, file and '
        'copy as text', (tester) async {
      await tester
          .pumpWidget(_host(SealedShareContent.invitation(_invitation)));
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('Share invite'), findsOneWidget);
      expect(find.text('Any way. Even publicly.'), findsOneWidget);
      expect(find.text('Send a link'), findsOneWidget);
      expect(find.text('Show a QR code'), findsOneWidget);
      expect(
        find.text('Send as a file'),
        ShareHelper.canShareFiles ? findsOneWidget : findsNothing,
      );
      expect(find.text('Copy as text'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a message names who can open it', (tester) async {
      await tester.pumpWidget(
        _host(
          SealedShareContent.message(
            encryptedMessage: 'RlVaWgED',
          ),
          personName: 'Nino',
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('Share locked message'), findsOneWidget);
      expect(find.text('Only Nino can open it.'), findsOneWidget);
    });

    testWidgets('without a link: no link row and no QR row; file and text',
        (tester) async {
      await tester.pumpWidget(
        _host(
          SealedShareContent.message(
            encryptedMessage: 'A' * (FuzzyLinkParser.maxPayloadLength + 1),
          ),
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      expect(find.text('Send a link'), findsNothing);
      expect(find.text('Show a QR code'), findsNothing);
      expect(find.text('Copy as text'), findsOneWidget);
    });

    // The post-quantum invite (about 1900 characters) and acceptance (about
    // 2060) are too long to scan from a screen (PQ_LAYER.md §15): the QR
    // option disappears, the link, the file and the text stay.
    for (final (kind, content) in [
      (
        'invite',
        SealedShareContent.invitation('Fuzz/RlVaWgEI${'A' * 1880}'),
      ),
      (
        'acceptance',
        SealedShareContent.acceptance('Fuzz/RlVaWgEJ${'A' * 2045}'),
      ),
    ]) {
      testWidgets('a post-quantum $kind: link, file and text, no QR code',
          (tester) async {
        expect(content.link, isNotNull);
        expect(content.canShowQrCode, isFalse);
        await tester.pumpWidget(_host(content));
        await tester.tap(find.text('open'));
        await tester.pumpAndSettle();

        expect(find.text('Send a link'), findsOneWidget);
        expect(find.text('Show a QR code'), findsNothing);
        expect(find.byKey(const Key('share.qr')), findsNothing);
        expect(
          find.text('Send as a file'),
          ShareHelper.canShareFiles ? findsOneWidget : findsNothing,
        );
        expect(find.text('Copy as text'), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets(
        'the QR code option closes the sheet and shows the code full screen',
        (tester) async {
      SealedShareResult? result;
      await tester.pumpWidget(
        _host(
          SealedShareContent.invitation(_invitation),
          onResult: (r) => result = r,
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Show a QR code'));
      await tester.pumpAndSettle();

      expect(find.text('Send a link'), findsNothing);
      expect(find.byType(QrCodeView), findsOneWidget);
      expect(find.byType(InkMark), findsOneWidget);
      expect(
        find.text('Safe to show anyone. Only their acceptance connects you.'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Close'));
      await tester.pumpAndSettle();
      expect(find.byType(QrCodeView), findsNothing);
      expect(result?.action, SealedShareAction.qrCode);
    });

    testWidgets(
        'copy as text copies only the locked text, confirms in its row, then '
        'closes the sheet', (tester) async {
      final clipboard = _FakeSecureClipboard();
      final previous = CopyGuard.clipboardGuard;
      final guard = ClipboardGuard(clipboard: clipboard);
      CopyGuard.clipboardGuard = guard;
      addTearDown(() => CopyGuard.clipboardGuard = previous);
      SealedShareResult? result;

      await tester.pumpWidget(
        _host(
          SealedShareContent.invitation(_invitation),
          onResult: (r) => result = r,
        ),
      );
      await tester.tap(find.text('open'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Copy as text'));
      await tester.pump();
      expect(clipboard.writes, [_invitation]);
      expect(find.text('Copied. It stays locked.'), findsOneWidget);
      expect(find.text('Copy as text'), findsNothing);

      await tester.pump(InkMotionTiming.sheetCloseAfterCopy);
      await tester.pumpAndSettle();
      expect(find.text('Share invite'), findsNothing);
      expect(result?.action, SealedShareAction.copied);
      expect(result?.isDone, isTrue);

      // The clipboard's own clear timer belongs to the guard.
      guard.dispose();
    });
  });

  testWidgets('several locked files go out in one share, as files only',
      (tester) async {
    await tester.pumpWidget(
      _host(
        SealedShareContent.lockedFiles(['/sealed/a.fuzz', '/sealed/b.fuzz']),
        personName: 'Nino',
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Share 2 locked files'), findsOneWidget);
    expect(find.text('Only Nino can open them.'), findsOneWidget);
    expect(find.text('Send as files'), findsOneWidget);
    expect(find.text('All of them together'), findsOneWidget);
    expect(find.text('Send a link'), findsNothing);
    expect(find.text('Copy as text'), findsNothing);
  });

  testWidgets('QrCodeView draws even the longest link a QR code is offered for',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: FuzzzyTheme.build(inkPack, FuzzzySkin.night),
        home: Center(
          child: SizedBox(
            width: 300,
            child: QrCodeView(
              data: 'https://ink.fuzzzycore.com/message#'
                  '${'A' * (SealedShareContent.maxQrCodeLinkLength - 35)}',
            ),
          ),
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(QrCodeView)), const Size(300, 300));
  });
}
