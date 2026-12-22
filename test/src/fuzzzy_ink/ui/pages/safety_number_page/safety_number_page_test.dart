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

/// "Is it really Alice?": the numbers, the version that made them (two
/// builds that compute them differently never show silently different
/// digits), and what Same numbers, Different numbers and Mark as not checked
/// do.
void main() {
  late MockSafetyNumberCubit cubit;
  final alice = personChat(name: 'Alice');

  setUp(() {
    cubit = MockSafetyNumberCubit();
    when(() => cubit.setVerified(verified: any(named: 'verified')))
        .thenAnswer((_) async {});
  });

  Future<MockChatGeneralDataListCubit> pumpSafety(
    WidgetTester tester, {
    bool isVerified = false,
    FuzzzySkin skin = FuzzzySkin.night,
    SafetyNumberState? state,
  }) async {
    whenListen(
      cubit,
      const Stream<SafetyNumberState>.empty(),
      initialState: state ??
          SafetyNumberState(
            status: StateStatus.success,
            safetyNumber: const SafetyNumber(version: 7, digits: _digits),
            isVerified: isVerified,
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
        child: ProvidedSafetyNumberPage(chatGeneralData: alice),
      ),
      chatList: list,
      skin: skin,
    );
    return list;
  }

  for (final skin in redesignSkins) {
    testWidgets(
        'shows the 12 groups together with the version that made them, '
        'and Same / Different numbers ($skin)', (tester) async {
      await pumpSafety(tester, skin: skin);

      expect(find.text('Is it really Alice?'), findsOneWidget);
      expect(find.text('Compare on a call, or side by side.'), findsOneWidget);
      for (final group in _digits.split(' ')) {
        expect(find.text(group), findsOneWidget);
      }
      final en = FuzzzyInkLocalizationsEn();
      expect(find.text(en.safetyNumberVersion(7)), findsOneWidget);
      expect(find.text('Same numbers'), findsOneWidget);
      expect(find.text('Different numbers'), findsOneWidget);
      expect(find.text('Mark as not checked'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
      'Same numbers saves Checked, refreshes trust, then "It\'s '
      'really Alice"', (tester) async {
    final list = await pumpSafety(tester);
    await tester.tap(find.text('Same numbers'));
    await tester.pumpAndSettle();

    verify(() => cubit.setVerified(verified: true)).called(1);
    verify(
      () => list.refreshVerification(
        unmarkedByPerson: any(named: 'unmarkedByPerson'),
      ),
    ).called(1);
    expect(find.text('to /person/checked Alice'), findsOneWidget);
  });

  testWidgets('a mark the core refuses says so and stays', (tester) async {
    final list = await pumpSafety(tester);
    when(() => cubit.state).thenReturn(
      const SafetyNumberState(
        status: StateStatus.failed,
        safetyNumber: SafetyNumber(version: 7, digits: _digits),
      ),
    );
    await tester.tap(find.text('Same numbers'));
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

  testWidgets('Different numbers: the red sheet, then Remove asks first',
      (tester) async {
    final list = await pumpSafety(tester);
    await tester.tap(find.text('Different numbers'));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('notice.mismatch')), findsOneWidget);
    expect(find.textContaining("Don't send Alice anything."), findsOneWidget);
    expect(find.textContaining('Someone may be in between.'), findsOneWidget);
    await tester.tap(find.byKey(const Key('btn.mismatch.remove')));
    await tester.pumpAndSettle();
    expect(find.text('Remove Alice?'), findsOneWidget);
    await tester.tap(find.byKey(const Key('btn.removePerson.confirm')));
    await tester.pumpAndSettle(const Duration(seconds: 3));
    verify(() => list.deleteChat(chatId: peopleChatId)).called(1);
    expect(find.text('to /'), findsOneWidget);
  });

  testWidgets('checked before: says so, and Mark as not checked',
      (tester) async {
    final list = await pumpSafety(tester, isVerified: true);
    expect(find.text('You checked Alice before.'), findsOneWidget);
    expect(find.byKey(const Key('notice.safety.checkedBefore')), findsOne);
    expect(find.text('Same numbers'), findsNothing);

    await tester.tap(find.text('Mark as not checked'));
    await tester.pump();
    await tester.pump();
    verify(() => cubit.setVerified(verified: false)).called(1);
    // The list is told it was the person, so the missing check is not
    // reported as withdrawn by the core (security analysis round 2).
    verify(
      () => list.refreshVerification(unmarkedByPerson: alice.chatId),
    ).called(1);
    expect(find.text('Alice is now Not checked.'), findsOneWidget);
    await tester.pumpAndSettle(const Duration(seconds: 3));
  });

  testWidgets('numbers that cannot be read say so', (tester) async {
    await pumpSafety(
      tester,
      state: const SafetyNumberState(status: StateStatus.failed),
    );
    expect(find.byKey(const Key('notice.safety.failed')), findsOneWidget);
  });

  // -----------------------------------------------------------------------
  // Versions 1 and 3 (PQ_LAYER.md §11.1) and the quantum re-check (§11.5)
  // -----------------------------------------------------------------------
  group('post-quantum versions', () {
    final en = FuzzzyInkLocalizationsEn();
    const v1 = SafetyNumber(version: 1, digits: _digits);
    const v3 = SafetyNumber(version: 3, digits: _digits);

    SafetyNumberState stateOf(
      SafetyNumber number,
      PqStatus? protection, {
      bool isVerified = false,
    }) =>
        SafetyNumberState(
          status: StateStatus.success,
          safetyNumber: number,
          isVerified: isVerified,
          protection: protection,
        );

    String versionLine(WidgetTester tester) => tester
        .widget<Text>(find.byKey(const ValueKey('safety_number_version')))
        .data!;

    testWidgets('version 1: compare again if the other phone shows 3',
        (tester) async {
      await pumpSafety(
        tester,
        state: stateOf(v1, pqStatusOf(PqChatState.partnerNotReady)),
      );
      expect(versionLine(tester), en.safetyNumberV1);
    });

    testWidgets(
        'version 3 on a chat created protected: version 1 on the other '
        'phone is a warning, never "wait"', (tester) async {
      await pumpSafety(
        tester,
        state: stateOf(v3, pqStatusOf(PqChatState.protected, fromStart: true)),
      );
      expect(versionLine(tester), en.safetyNumberV3FromStart);
      expect(versionLine(tester), contains("don't mark it checked"));
    });

    testWidgets('version 3 on an upgraded chat: exchange a message, compare',
        (tester) async {
      await pumpSafety(
        tester,
        state: stateOf(v3, pqStatusOf(PqChatState.protected)),
      );
      expect(versionLine(tester), en.safetyNumberV3Upgraded);
    });

    test(
        'version 3 with no status read takes the strict words (fail closed, '
        'security analysis round 1)', () {
      expect(
        ProvidedSafetyNumberPage.versionLine(en, v3, null),
        en.safetyNumberV3FromStart,
      );
      expect(
        ProvidedSafetyNumberPage.versionLine(en, v1, null),
        en.safetyNumberV1,
      );
    });

    testWidgets(
        'checked before the upgrade: asks to compare the new number and '
        'offers Same numbers again', (tester) async {
      final list = await pumpSafety(
        tester,
        state: stateOf(
          v3,
          pqStatusOf(PqChatState.protected),
          isVerified: true,
        ),
      );
      expect(find.byKey(const Key('notice.safety.quantumRecheck')), findsOne);
      expect(find.text(en.safetyQuantumRecheck('Alice')), findsOneWidget);
      expect(find.text('You checked Alice before.'), findsNothing);
      expect(find.text('Mark as not checked'), findsNothing);

      await tester.tap(find.text('Same numbers'));
      await tester.pumpAndSettle();
      verify(() => cubit.setVerified(verified: true)).called(1);
      verify(
        () => list.refreshVerification(
          unmarkedByPerson: any(named: 'unmarkedByPerson'),
        ),
      ).called(1);
    });

    testWidgets('checked on the new number: nothing more to do',
        (tester) async {
      await pumpSafety(
        tester,
        state: stateOf(
          v3,
          pqStatusOf(PqChatState.protected, checked: true),
          isVerified: true,
        ),
      );
      expect(
        find.byKey(const Key('notice.safety.quantumRecheck')),
        findsNothing,
      );
      expect(find.text('You checked Alice before.'), findsOneWidget);
      expect(find.text('Mark as not checked'), findsOneWidget);
    });

    testWidgets('a chat created protected never asks for the re-check',
        (tester) async {
      await pumpSafety(
        tester,
        state: stateOf(
          v3,
          pqStatusOf(PqChatState.protected, fromStart: true),
          isVerified: true,
        ),
      );
      expect(
        find.byKey(const Key('notice.safety.quantumRecheck')),
        findsNothing,
      );
    });
  });

  // -----------------------------------------------------------------------
  // Security analysis round 1 (2026-12-21)
  // -----------------------------------------------------------------------
  group('security analysis round 1', () {
    final en = FuzzzyInkLocalizationsEn();
    const v3 = SafetyNumber(version: 3, digits: _digits);

    SafetyNumberState stateOf(PqStatus? protection, {bool isVerified = true}) =>
        SafetyNumberState(
          status: StateStatus.success,
          safetyNumber: v3,
          isVerified: isVerified,
          protection: protection,
        );

    testWidgets(
        'Different numbers on a checked chat due for the re-check unmarks it '
        'before the red sheet, so Close leaves it not checked', (tester) async {
      final list = await pumpSafety(
        tester,
        state: stateOf(pqStatusOf(PqChatState.protected)),
      );
      await tester.tap(find.text('Different numbers'));
      await tester.pumpAndSettle();

      verify(() => cubit.setVerified(verified: false)).called(1);
      verify(
        () => list.refreshVerification(
          unmarkedByPerson: any(named: 'unmarkedByPerson'),
        ),
      ).called(1);
      expect(find.byKey(const Key('notice.mismatch')), findsOneWidget);
    });

    testWidgets('Different numbers on a chat never checked saves nothing',
        (tester) async {
      await pumpSafety(
        tester,
        state: stateOf(pqStatusOf(PqChatState.protected), isVerified: false),
      );
      await tester.tap(find.text('Different numbers'));
      await tester.pumpAndSettle();

      verifyNever(() => cubit.setVerified(verified: any(named: 'verified')));
      expect(find.byKey(const Key('notice.mismatch')), findsOneWidget);
    });

    for (final waiting in [
      PqChatState.sendingProtected,
      PqChatState.upgrading,
    ]) {
      testWidgets(
          'checked, upgraded here, partner not switched ($waiting): wait, '
          'no Same or Different', (tester) async {
        await pumpSafety(tester, state: stateOf(pqStatusOf(waiting)));
        expect(find.byKey(const Key('notice.safety.quantumWaiting')), findsOne);
        expect(find.text(en.safetyQuantumWaiting('Alice')), findsOneWidget);
        expect(
          find.byKey(const Key('notice.safety.quantumRecheck')),
          findsNothing,
        );
        expect(find.text('Same numbers'), findsNothing);
        expect(find.text('Different numbers'), findsNothing);
        expect(find.text('Mark as not checked'), findsOneWidget);
      });
    }

    for (final waiting in [
      PqChatState.sendingProtected,
      PqChatState.upgrading,
    ]) {
      testWidgets(
          'never checked, upgraded here, partner not switched ($waiting): '
          'the same wait, and neither Same nor Different, which would be a '
          'sure false mismatch (security analysis round 2)', (tester) async {
        await pumpSafety(
          tester,
          state: stateOf(pqStatusOf(waiting), isVerified: false),
        );
        expect(find.byKey(const Key('notice.safety.quantumWaiting')), findsOne);
        expect(find.text(en.safetyQuantumWaiting('Alice')), findsOneWidget);
        expect(find.text('Same numbers'), findsNothing);
        expect(find.text('Different numbers'), findsNothing);
        expect(find.text('Mark as not checked'), findsNothing);
        expect(find.byKey(const Key('notice.mismatch')), findsNothing);
        verifyNever(() => cubit.setVerified(verified: any(named: 'verified')));
      });
    }

    testWidgets(
        'never checked on a fully protected chat still compares: Same and '
        'Different', (tester) async {
      await pumpSafety(
        tester,
        state: stateOf(pqStatusOf(PqChatState.protected), isVerified: false),
      );
      expect(find.text('Same numbers'), findsOneWidget);
      expect(find.text('Different numbers'), findsOneWidget);
    });

    testWidgets(
        'status unreadable on a checked chat: no "checked before", no Same, '
        'strict words', (tester) async {
      await pumpSafety(tester, state: stateOf(null));
      expect(
        find.byKey(const Key('notice.safety.protectionUnknown')),
        findsOne,
      );
      expect(find.text('You checked Alice before.'), findsNothing);
      expect(find.text('Same numbers'), findsNothing);
      expect(find.text('Mark as not checked'), findsOneWidget);
      expect(
        tester
            .widget<Text>(find.byKey(const ValueKey('safety_number_version')))
            .data,
        en.safetyNumberV3FromStart,
      );
    });

    testWidgets('status unreadable on an unchecked chat: Different only',
        (tester) async {
      await pumpSafety(tester, state: stateOf(null, isVerified: false));
      expect(find.text('Same numbers'), findsNothing);
      expect(find.text('Different numbers'), findsOneWidget);
    });
  });
}
