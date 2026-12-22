import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:fuzzzy_ui_kit/fuzzzy_ui_kit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../helpers/people_harness.dart';
import '../../../../../helpers/redesign_harness.dart';

const _digits = '12345 67890 11111 22222 33333 44444 '
    '55555 66666 77777 88888 99999 00000';
const _number = SafetyNumber(version: 1, digits: _digits);
const _indices = [234, 131, 133, 2];

SafetyPictures _pictures(SafetyPicturesStatus status) => SafetyPictures(
      version: 2,
      status: status,
      indices: Uint8List.fromList(
        status == SafetyPicturesStatus.ready ? _indices : const [],
      ),
    );

/// "Is it really Alice?" with the safety pictures: one screen per core
/// status, and only the ready pictures can mark Alice checked from here.
void main() {
  late MockSafetyNumberCubit cubit;
  final alice = personChat(name: 'Alice');

  setUp(() {
    cubit = MockSafetyNumberCubit();
    when(() => cubit.setVerified(verified: any(named: 'verified')))
        .thenAnswer((_) async {});
    when(() => cubit.markSamePictures()).thenAnswer((_) async => true);
    when(() => cubit.markDifferentPictures()).thenReturn(null);
    when(() => cubit.compareAgain()).thenReturn(null);
    when(() => cubit.markMessageSent()).thenReturn(null);
    when(() => cubit.load()).thenAnswer((_) async {});
  });

  Future<MockChatGeneralDataListCubit> pumpPictures(
    WidgetTester tester, {
    SafetyPicturesStatus status = SafetyPicturesStatus.ready,
    bool isVerified = false,
    bool picturesDifferent = false,
    bool saidMessageSent = false,
    FuzzzySkin skin = FuzzzySkin.night,
    Locale locale = const Locale('en'),
    double textScale = 1,
    SafetyNumberState? state,
  }) async {
    whenListen(
      cubit,
      const Stream<SafetyNumberState>.empty(),
      initialState: state ??
          SafetyNumberState(
            status: StateStatus.success,
            safetyNumber: _number,
            safetyPictures: _pictures(status),
            isVerified: isVerified,
            picturesDifferent: picturesDifferent,
            saidMessageSent: saidMessageSent,
          ),
    );
    final list = chatListOf([alice]);
    when(
      () => list.refreshVerification(
        unmarkedByPerson: any(named: 'unmarkedByPerson'),
      ),
    ).thenAnswer((_) async {});
    when(() => list.deleteChat(chatId: any(named: 'chatId')))
        .thenAnswer((_) async {});
    await pumpPeople(
      tester,
      BlocProvider<SafetyNumberCubit>.value(
        value: cubit,
        child: ProvidedSafetyPicturesPage(chatGeneralData: alice),
      ),
      chatList: list,
      skin: skin,
      locale: locale,
      textScale: textScale,
      extraStubs: [AppRouter.chatVerifyNumber],
    );
    return list;
  }

  String nameOf(int index) => SafetyPictureSet.entry(index).name;

  group('ready', () {
    for (final skin in redesignSkins) {
      testWidgets('the 4 pictures in a 2 x 2 grid with their names ($skin)',
          (tester) async {
        await pumpPictures(tester, skin: skin);

        expect(find.text('Is it really Alice?'), findsOneWidget);
        expect(
          find.text('On a call, say the four pictures to each other.'),
          findsOneWidget,
        );
        for (var i = 0; i < 4; i++) {
          expect(find.byKey(Key('picture.pictures.${i + 1}')), findsOneWidget);
          expect(find.text(nameOf(_indices[i])), findsOneWidget);
          expect(
            find.byKey(ValueKey('picture_glyph.${_indices[i]}')),
            findsOneWidget,
          );
        }
        // Two above, two below, in the order they are said.
        final first =
            tester.getTopLeft(find.byKey(const Key('picture.pictures.1')));
        final second =
            tester.getTopLeft(find.byKey(const Key('picture.pictures.2')));
        final third =
            tester.getTopLeft(find.byKey(const Key('picture.pictures.3')));
        expect(second.dy, first.dy);
        expect(second.dx, greaterThan(first.dx));
        expect(third.dy, greaterThan(first.dy));
        expect(third.dx, first.dx);

        expect(
          find.text('Same only if both phones show four pictures.'),
          findsOneWidget,
        );
        expect(find.text('Same pictures'), findsOneWidget);
        expect(find.text('Different pictures'), findsOneWidget);
        await tester.scrollUntilVisible(
          find.text('Very private? Compare the full number.'),
          100,
        );
        expect(
          find.text('Very private? Compare the full number.'),
          findsOneWidget,
        );
        expect(find.text(_digits.split(' ').first), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('a screen reader reads each picture once, by name',
        (tester) async {
      final handle = tester.ensureSemantics();
      await pumpPictures(tester);
      for (var i = 0; i < 4; i++) {
        final label = 'Picture ${i + 1}: ${nameOf(_indices[i])}';
        expect(find.bySemanticsLabel(label), findsOneWidget);
        // The name is not read a second time on its own.
        expect(find.bySemanticsLabel(nameOf(_indices[i])), findsNothing);
      }
      handle.dispose();
    });

    testWidgets('Same pictures marks Checked, then "It\'s really Alice"',
        (tester) async {
      final list = await pumpPictures(tester);
      await tester.tap(find.text('Same pictures'));
      await tester.pumpAndSettle();

      verify(() => cubit.markSamePictures()).called(1);
      verify(
        () => list.refreshVerification(
          unmarkedByPerson: any(named: 'unmarkedByPerson'),
        ),
      ).called(1);
      expect(find.text('to /person/checked Alice'), findsOneWidget);
    });

    testWidgets('a mark that did not happen says so and stays', (tester) async {
      when(() => cubit.markSamePictures()).thenAnswer((_) async => false);
      final list = await pumpPictures(tester);
      await tester.tap(find.text('Same pictures'));
      await tester.pump();
      await tester.pump();
      verifyNever(
        () => list.refreshVerification(
          unmarkedByPerson: any(named: 'unmarkedByPerson'),
        ),
      );
      expect(find.text("Couldn't save that. Try again."), findsOneWidget);
      await tester.pumpAndSettle(const Duration(seconds: 3));
    });

    testWidgets('Different pictures opens the red sheet with Remove',
        (tester) async {
      await pumpPictures(tester);
      await tester.tap(find.text('Different pictures'));
      await tester.pumpAndSettle();

      verify(() => cubit.markDifferentPictures()).called(1);
      expect(find.byKey(const Key('notice.mismatch')), findsOneWidget);
      expect(find.byKey(const Key('btn.mismatch.remove')), findsOneWidget);
    });

    testWidgets(
        'after Different pictures the main button is Remove, never Same',
        (tester) async {
      final list = await pumpPictures(tester, picturesDifferent: true);

      expect(find.text('Same pictures'), findsNothing);
      expect(find.byKey(const Key('btn.pictures.remove')), findsOneWidget);
      expect(find.text('Compare again'), findsOneWidget);
      expect(
        find.byKey(const Key('notice.pictures.different')),
        findsOneWidget,
      );

      await tester.tap(find.byKey(const Key('btn.pictures.remove')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('btn.mismatch.remove')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('btn.removePerson.confirm')));
      await tester.pumpAndSettle(const Duration(seconds: 3));
      verify(() => list.deleteChat(chatId: peopleChatId)).called(1);

      verifyNever(() => cubit.markSamePictures());
    });

    testWidgets('Compare again goes back to comparing', (tester) async {
      await pumpPictures(tester, picturesDifferent: true);
      await tester.tap(find.text('Compare again'));
      await tester.pump();
      verify(() => cubit.compareAgain()).called(1);
    });

    testWidgets('checked before: says so, and Mark as not checked',
        (tester) async {
      final list = await pumpPictures(tester, isVerified: true);
      expect(find.text('You checked Alice before.'), findsOneWidget);
      expect(find.text('Same pictures'), findsNothing);

      await tester.tap(find.text('Mark as not checked'));
      await tester.pump();
      await tester.pump();
      verify(() => cubit.setVerified(verified: false)).called(1);
      verify(
        () => list.refreshVerification(
          unmarkedByPerson: any(named: 'unmarkedByPerson'),
        ),
      ).called(1);
      await tester.pumpAndSettle(const Duration(seconds: 3));
    });

    testWidgets('the small link opens the full number', (tester) async {
      await pumpPictures(tester);
      final link = find.text('Very private? Compare the full number.');
      await tester.scrollUntilVisible(link, 100);
      await tester.tap(link);
      await tester.pumpAndSettle();
      expect(find.text('to /chat/verify/number Alice'), findsOneWidget);
    });

    testWidgets(
        'Georgian: the Georgian names exactly as written, never in capitals, '
        'nothing clips at 200% text', (tester) async {
      await pumpPictures(
        tester,
        locale: const Locale('ka'),
        textScale: 2,
      );
      expect(find.text('სურათები ერთნაირია'), findsOneWidget);
      for (final index in _indices) {
        final ka = safetyPictureNamesKa[index]!;
        expect(find.text(ka), findsOneWidget);
        expect(find.text(nameOf(index)), findsNothing);
        // Dart's toUpperCase turns Mkhedruli into Mtavruli capitals; the
        // name must reach the screen untouched, in a style that keeps it so.
        final text = tester.widget<Text>(find.text(ka));
        expect(text.data, ka);
        expect(RegExp('[\u1C90-\u1CBF]').hasMatch(text.data!), isFalse);
      }
      expect(tester.takeException(), isNull);
    });
  });

  group('never checked from here unless ready', () {
    testWidgets('waiting: says when they appear, offers the full number',
        (tester) async {
      await pumpPictures(
        tester,
        status: SafetyPicturesStatus.waitingForFirstMessage,
      );
      expect(
        find.text("Pictures appear after Alice's first message."),
        findsOneWidget,
      );
      expect(find.byKey(const Key('picture_grid.pictures')), findsNothing);
      expect(find.text('Same pictures'), findsNothing);
      expect(find.text('Same numbers'), findsNothing);

      await tester.tap(find.text('Compare the full number'));
      await tester.pumpAndSettle();
      expect(find.text('to /chat/verify/number Alice'), findsOneWidget);
      verifyNever(() => cubit.markSamePictures());
      verifyNever(
        () => cubit.setVerified(verified: any(named: 'verified')),
      );
    });

    testWidgets(
        'waiting: "already sent a message?" turns into a warning that '
        'points to the full number', (tester) async {
      await pumpPictures(
        tester,
        status: SafetyPicturesStatus.waitingForFirstMessage,
      );
      await tester.tap(find.text('Alice already sent a message?'));
      await tester.pump();
      verify(() => cubit.markMessageSent()).called(1);
    });

    testWidgets('waiting after "already sent": the held-back warning',
        (tester) async {
      await pumpPictures(
        tester,
        status: SafetyPicturesStatus.waitingForFirstMessage,
        saidMessageSent: true,
      );
      expect(find.byKey(const Key('notice.pictures.heldBack')), findsOneWidget);
      expect(
        find.textContaining('Someone may be in between. Compare the full'),
        findsOneWidget,
      );
      expect(find.text('Alice already sent a message?'), findsNothing);
      expect(find.text('Same pictures'), findsNothing);
      await tester.tap(find.byKey(const Key('btn.pictures.fullNumber')));
      await tester.pumpAndSettle();
      expect(find.text('to /chat/verify/number Alice'), findsOneWidget);
      verifyNever(() => cubit.markSamePictures());
    });

    testWidgets('old invite: only the full number, and why', (tester) async {
      await pumpPictures(tester, status: SafetyPicturesStatus.oldInvite);
      expect(
        find.text(
          'No pictures for this connection. Compare the numbers instead.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('picture_grid.pictures')), findsNothing);
      expect(find.text('Same pictures'), findsNothing);
      // The number check is the real check here, with its own Same.
      for (final group in _digits.split(' ')) {
        expect(find.text(group), findsOneWidget);
      }
      expect(find.text('Same numbers'), findsOneWidget);
      verifyNever(() => cubit.markSamePictures());
    });

    testWidgets('mismatch: a danger state, never pictures', (tester) async {
      final list = await pumpPictures(
        tester,
        status: SafetyPicturesStatus.commitMismatch,
      );
      expect(find.text('Someone may be in between'), findsOneWidget);
      expect(
        find.text("Alice's messages don't match the invite you accepted."),
        findsOneWidget,
      );
      expect(find.byKey(const Key('notice.pictures.mismatch')), findsOneWidget);
      expect(find.byKey(const Key('picture_grid.pictures')), findsNothing);
      expect(find.text('Same pictures'), findsNothing);
      expect(find.text('Same numbers'), findsNothing);

      await tester.tap(find.byKey(const Key('btn.pictures.remove')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('btn.removePerson.confirm')));
      await tester.pumpAndSettle(const Duration(seconds: 3));
      verify(() => list.deleteChat(chatId: peopleChatId)).called(1);
      verifyNever(() => cubit.markSamePictures());
      verifyNever(
        () => cubit.setVerified(verified: any(named: 'verified')),
      );
    });

    testWidgets('mismatch: the full number is the main way on', (tester) async {
      await pumpPictures(tester, status: SafetyPicturesStatus.commitMismatch);
      await tester.tap(find.byKey(const Key('btn.pictures.fullNumber')));
      await tester.pumpAndSettle();
      expect(find.text('to /chat/verify/number Alice'), findsOneWidget);
    });
  });

  testWidgets('a number that cannot be read says so', (tester) async {
    await pumpPictures(
      tester,
      state: const SafetyNumberState(status: StateStatus.failed),
    );
    expect(find.byKey(const Key('notice.pictures.failed')), findsOneWidget);
  });

  testWidgets('pictures that cannot be read never hide the number',
      (tester) async {
    await pumpPictures(
      tester,
      state: const SafetyNumberState(
        status: StateStatus.success,
        safetyNumber: _number,
        picturesFailed: true,
      ),
    );
    expect(
      find.text("Couldn't load the pictures. Close and open them again."),
      findsOneWidget,
    );
    for (final group in _digits.split(' ')) {
      expect(find.text(group), findsOneWidget);
    }
    expect(find.text('Same numbers'), findsOneWidget);
    expect(find.text('Same pictures'), findsNothing);
  });

  // -----------------------------------------------------------------------
  // Versions (PQ_LAYER.md §11.1) and the quantum re-check (§11.5)
  // -----------------------------------------------------------------------
  group('post-quantum', () {
    final en = FuzzzyInkLocalizationsEn();

    testWidgets('the pictures show their version, like the number',
        (tester) async {
      await pumpPictures(
        tester,
        state: SafetyNumberState(
          status: StateStatus.success,
          safetyNumber: const SafetyNumber(version: 3, digits: _digits),
          safetyPictures: SafetyPictures(
            version: 4,
            status: SafetyPicturesStatus.ready,
            indices: Uint8List.fromList(_indices),
          ),
        ),
      );
      expect(find.text(en.picturesVersion(4)), findsOneWidget);
    });

    testWidgets(
        'an upgraded chat checked before: only the full number confirms the '
        'quantum protection', (tester) async {
      await pumpPictures(
        tester,
        state: SafetyNumberState(
          status: StateStatus.success,
          safetyNumber: const SafetyNumber(version: 3, digits: _digits),
          safetyPictures: _pictures(SafetyPicturesStatus.ready),
          isVerified: true,
          protection: pqStatusOf(PqChatState.protected),
        ),
      );
      expect(find.text(en.picturesVersion(2)), findsOneWidget);
      expect(find.byKey(const Key('notice.pictures.quantumRecheck')), findsOne);
      expect(find.text('Same pictures'), findsNothing);

      await tester.tap(find.byKey(const Key('notice.pictures.quantumRecheck')));
      await tester.pumpAndSettle();
      expect(find.text('to ${AppRouter.chatVerifyNumber} Alice'), findsOne);
      verifyNever(() => cubit.markSamePictures());
    });
  });
}
