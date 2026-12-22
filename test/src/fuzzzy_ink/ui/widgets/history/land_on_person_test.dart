import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:fuzzzy_ui_kit/fuzzzy_ui_kit.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';

class MockChatGeneralDataListCubit extends MockCubit<ChatGeneralDataListState>
    implements ChatGeneralDataListCubit {}

final _nino = ChatGeneralData(
  chatId: '6f1e9b2c-3d4a-4f5b-8c6d-7e8f9a0b1c2d',
  chatName: 'Nino',
  setupStatus: ChatSetupStatus.connected,
  didAcceptInvitation: false,
);

void main() {
  late MockChatGeneralDataListCubit list;

  setUp(() {
    list = MockChatGeneralDataListCubit();
    whenListen(
      list,
      const Stream<ChatGeneralDataListState>.empty(),
      initialState: const ChatGeneralDataListState(status: StateStatus.success),
    );
    when(
      () => list.refreshVerification(
        unmarkedByPerson: any(named: 'unmarkedByPerson'),
      ),
    ).thenAnswer((_) async {});
  });

  Future<GoRouter> pumpRouted(
    WidgetTester tester, {
    required bool returnsToPerson,
    int? row,
    String? toast,
  }) async {
    final router = GoRouter(
      navigatorKey: navigatorKey,
      routes: [
        GoRoute(path: '/', builder: (_, __) => const Text('home')),
        GoRoute(
          path: AppRouter.person,
          builder: (_, state) => Text(
            state.uri.queryParameters['chat'] == _nino.chatId
                ? 'person Nino'
                : 'someone else',
          ),
        ),
        GoRoute(
          path: AppRouter.lockFor,
          builder: (context, _) => TextButton(
            onPressed: () => landOnPerson(
              context,
              chat: _nino,
              returnsToPerson: returnsToPerson,
              historyRowId: row,
              toast: toast,
            ),
            child: const Text('done'),
          ),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      BlocProvider<ChatGeneralDataListCubit>.value(
        value: list,
        child: MaterialApp.router(
          theme: FuzzzyTheme.build(inkPack, FuzzzySkin.night),
          localizationsDelegates: FuzzzyInkLocalizations.localizationsDelegates,
          supportedLocales: FuzzzyInkLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    return router;
  }

  tearDown(() => RecentHistoryRow.take(_nino.chatId));

  testWidgets(
      'from Home: Home comes back with the person on top, the row '
      'marked once', (tester) async {
    final router = await pumpRouted(tester, returnsToPerson: false, row: 7);
    unawaited(router.push(AppRouter.lockFor));
    await tester.pumpAndSettle();
    await tester.tap(find.text('done'));
    await tester.pumpAndSettle();
    expect(find.text('person Nino'), findsOneWidget);
    expect(router.canPop(), isTrue);
    expect(RecentHistoryRow.take(_nino.chatId), 7);
    expect(RecentHistoryRow.take(_nino.chatId), isNull);
  });

  for (final returnsToPerson in [false, true]) {
    testWidgets(
        'the trust chips are read again before the person shows '
        '(${returnsToPerson ? 'from the person page' : 'from Home'}; '
        'security analysis round 2)', (tester) async {
      final router = await pumpRouted(tester, returnsToPerson: returnsToPerson);
      if (returnsToPerson) {
        unawaited(router.push(PersonPage.location(_nino.chatId)));
        await tester.pumpAndSettle();
      }
      unawaited(router.push(AppRouter.lockFor));
      await tester.pumpAndSettle();
      await tester.tap(find.text('done'));
      await tester.pumpAndSettle();
      verify(() => list.refreshVerification()).called(1);
    });
  }

  testWidgets('from the person page: the flow just closes', (tester) async {
    final router = await pumpRouted(tester, returnsToPerson: true);
    unawaited(
      router.push(PersonPage.location(_nino.chatId)),
    );
    unawaited(router.push(AppRouter.lockFor));
    await tester.pumpAndSettle();
    await tester.tap(find.text('done'));
    await tester.pumpAndSettle();
    expect(find.text('person Nino'), findsOneWidget);
    expect(RecentHistoryRow.peek(_nino.chatId), isNull);
  });

  for (final returnsToPerson in [false, true]) {
    testWidgets(
        'the "In X\'s history now." card shows at the top once landed '
        '(${returnsToPerson ? 'from the person page' : 'from Home'})',
        (tester) async {
      final router = await pumpRouted(
        tester,
        returnsToPerson: returnsToPerson,
        row: 3,
        toast: "In Nino's history now.",
      );
      if (returnsToPerson) {
        unawaited(router.push(PersonPage.location(_nino.chatId)));
      }
      unawaited(router.push(AppRouter.lockFor));
      await tester.pumpAndSettle();
      await tester.tap(find.text('done'));
      await tester.pump();
      await tester.pump();

      final card = find.text("In Nino's history now.");
      expect(card, findsOneWidget);
      final screen = tester.getSize(find.byType(MaterialApp));
      expect(
        tester.getCenter(card).dy,
        lessThan(screen.height / 3),
        reason: 'a small card at the top (DESIGN.md section 5)',
      );
      await tester.pumpAndSettle(const Duration(seconds: 3));
      expect(card, findsNothing);
    });
  }
}
