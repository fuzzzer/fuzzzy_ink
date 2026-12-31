import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:fuzzzy_ui_kit/fuzzzy_ui_kit.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../../helpers/many_files_harness.dart' show mom, nino, ninoId;
import '../../../../../helpers/people_harness.dart';
import '../../../../../helpers/queue_states.dart';

class _MockFiles extends MockCubit<FilesFlowState> implements FilesFlowCubit {}

/// The bar on a person's page and on Home, and the list it opens.
void main() {
  const locking = FileRunKind.locking;
  final both = [
    queuedFile('a.fuzz', entry: 1, chat: nino, turn: FileTurn.running),
    queuedFile('b.fuzz', entry: 2, chat: nino, turn: FileTurn.waiting),
    queuedFile(
      'c.jpg',
      entry: 3,
      kind: locking,
      chat: nino,
      turn: FileTurn.running,
    ),
  ];
  final bar = find.byKey(const Key('queue.bar'));

  Future<FileQueueCubit> pump(
    WidgetTester tester,
    FileQueueState state, {
    ChatGeneralData? person,
    FuzzzySkin skin = FuzzzySkin.night,
    double textScale = 1,
  }) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final queue = fileQueueWith(state);
    await pumpPeople(
      tester,
      Scaffold(body: Column(children: [FileQueueBar(person: person)])),
      fileQueue: queue,
      skin: skin,
      textScale: textScale,
    );
    await tester.pump(const Duration(seconds: 1));
    return queue;
  }

  testWidgets('nothing to say: no bar', (tester) async {
    await pump(tester, const FileQueueState(), person: nino);
    expect(bar, findsNothing);
    // Mom's files are on her page, not on Nino's.
    await pump(
      tester,
      queueOf([
        queuedFile('m.fuzz', entry: 1, chat: mom, turn: FileTurn.running),
      ]),
      person: nino,
    );
    expect(bar, findsNothing);
  });

  testWidgets(
      'locking and opening at once: a line each, never a name; one sentence '
      'for a screen reader, and a tap opens the list', (tester) async {
    final semantics = tester.ensureSemantics();
    await pump(
      tester,
      queueOf(
        both,
        progress: 0.5,
        paused: {FileRun.person(locking, nino)},
      ),
      person: nino,
    );
    expect(find.text('Opening'), findsOneWidget);
    expect(find.text('2 left'), findsOneWidget);
    expect(find.text('Locking'), findsOneWidget);
    expect(find.text('Paused · 1 left'), findsOneWidget);
    expect(find.textContaining('a.fuzz'), findsNothing);
    final values = tester
        .widgetList<FuzzzyProgressBar>(find.byType(FuzzzyProgressBar))
        .map((progress) => progress.value);
    expect(values, [0.25, 0.5]);
    expect(
      find.bySemanticsLabel('Opening, 2 left. Locking, Paused · 1 left'),
      findsOneWidget,
    );
    semantics.dispose();
    await tester.tap(bar);
    await tester.pumpAndSettle();
    expect(find.textContaining('to ${AppRouter.files}'), findsOneWidget);
  });

  testWidgets('a file dropped here for somebody else shows its whole run',
      (tester) async {
    await pump(
      tester,
      queueOf([
        queuedFile('m 1.fuzz', entry: 1, chat: mom, turn: FileTurn.running),
        queuedFile(
          'm 2.fuzz',
          entry: 2,
          chat: mom,
          placedOn: ninoId,
          turn: FileTurn.waiting,
        ),
      ]),
      person: nino,
    );
    expect(find.text('2 left'), findsOneWidget);
  });

  testWidgets('the end: what was done and what was not, until it is cleared',
      (tester) async {
    final queue = await pump(
      tester,
      queueOf([
        queuedFile(
          'a.fuzz',
          entry: 1,
          chat: nino,
          outcome: MessageWasOpened(null, chat: nino, historyRowId: 1),
        ),
        queuedFile(
          'c.jpg',
          entry: 3,
          kind: locking,
          chat: nino,
          outcome: lockedOutcome('c.jpg', chat: nino),
        ),
        queuedFile(
          'd.fuzz',
          entry: 4,
          chat: nino,
          tryAgain: OpenProblem.stillArriving,
        ),
      ]),
      person: nino,
    );
    expect(
      find.text('1 file opened · 1 file locked · 1 not done'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('iconbtn.queue.dismiss')));
    verify(() => queue.dismissEnded(ninoId)).called(1);
  });

  for (final skin in [FuzzzySkin.paper, FuzzzySkin.night]) {
    testWidgets(
        'the largest text on a 320 px phone: the bar and the list fit ($skin)',
        (tester) async {
      await pump(
        tester,
        queueOf(both, paused: {both.last.run!}),
        person: nino,
        skin: skin,
        textScale: 2,
      );
      expect(tester.takeException(), isNull);

      final cubit = _MockFiles();
      when(() => cubit.state).thenReturn(FilesFlowState(files: both));
      final files = MockChatFileCubit();
      when(() => files.state).thenReturn(const ChatFileState());
      tester.view.physicalSize = const Size(320, 2400);
      await tester.pumpWidget(const SizedBox());
      await pumpPeople(
        tester,
        MultiBlocProvider(
          providers: [
            BlocProvider<FilesFlowCubit>.value(value: cubit),
            BlocProvider<ChatFileCubit>.value(value: files),
          ],
          child: FilesFlowView(person: nino),
        ),
        chatList: chatListOf([nino]),
        fileQueue: fileQueueWith(queueOf(both, progress: 0.4)),
        skin: skin,
        textScale: 2,
      );
      expect(find.text('Opening from Nino'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('60 files: progress rebuilds the running row alone',
      (tester) async {
    final many = [
      for (var i = 0; i < 60; i++)
        queuedFile(
          'photo $i.jpg.fuzz',
          entry: i,
          chat: nino,
          turn: i == 0 ? FileTurn.running : FileTurn.waiting,
        ),
    ];
    final states = StreamController<FileQueueState>();
    final queue = fileQueueWith();
    whenListen(
      queue,
      states.stream,
      initialState: queueOf(many, progress: 0.1),
    );
    final cubit = _MockFiles();
    when(() => cubit.state).thenReturn(FilesFlowState(files: many));
    final files = MockChatFileCubit();
    when(() => files.state).thenReturn(const ChatFileState());
    await pumpPeople(
      tester,
      MultiBlocProvider(
        providers: [
          BlocProvider<FilesFlowCubit>.value(value: cubit),
          BlocProvider<ChatFileCubit>.value(value: files),
        ],
        child: FilesFlowView(person: nino),
      ),
      chatList: chatListOf([nino]),
      fileQueue: queue,
    );
    expect(find.byType(FileListRow, skipOffstage: false), findsNWidgets(60));

    var rebuiltRows = 0;
    debugOnRebuildDirtyWidget = (element, _) {
      if (element.widget is FileListRow || element.widget is FileListGroup) {
        rebuiltRows++;
      }
    };
    states.add(queueOf(many, progress: 0.6));
    await tester.pump();
    await tester.pump();
    debugOnRebuildDirtyWidget = null;
    expect(find.text('File 1 of 60 · 60%'), findsOneWidget);
    expect(rebuiltRows, 0);
    await states.close();
  });
}
