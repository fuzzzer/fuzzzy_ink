import 'dart:async';
import 'dart:io';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:fuzzzy_ui_kit/fuzzzy_ui_kit.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:path/path.dart' as path;
import 'package:shared_preferences/shared_preferences.dart';

import '../../../../../helpers/drops.dart';
import '../../../../../helpers/many_files_harness.dart';
import '../../../../../helpers/people_harness.dart' hide MockChatFileCubit;
import '../../../../../helpers/queue_states.dart';

class _MockFiles extends MockCubit<FilesFlowState> implements FilesFlowCubit {}

class _MockChatFiles extends MockCubit<ChatFileState>
    implements ChatFileCubit {}

ListedFile _file(
  String name, {
  Recognition? recognition,
  FileSetback? setback,
  FileOutcome? outcome,
  bool wasStopped = false,
  bool isRivalReply = false,
}) =>
    ListedFile(
      IncomingFile(
        filePath: '/x/$name',
        key: '/x/$name',
        size: 2400000,
        recognition: recognition,
        setback: setback,
      ),
      outcome: outcome,
      wasStopped: wasStopped,
      isRivalReply: isRivalReply,
    );

ListedFile _from(ChatGeneralData chat, String name) => _file(
      name,
      recognition: RecognisedChatFile(chat: chat, filePath: '/x/$name'),
    );

OpenedFile _opened(String name) =>
    OpenedFile(name: name, plainPath: '/handoff/$name');

void main() {
  group('the list', () {
    late _MockFiles cubit;
    late _MockChatFiles chatFiles;

    setUp(() {
      cubit = _MockFiles();
      chatFiles = _MockChatFiles();
      when(() => chatFiles.state).thenReturn(const ChatFileState());
      when(cubit.openAll).thenAnswer((_) async {});
      when(cubit.prepareAgain).thenAnswer((_) async {});
      when(() => cubit.addFiles(any())).thenAnswer((_) async {});
      when(() => cubit.removeFile(any())).thenAnswer((_) async {});
      when(() => cubit.openWithPassword(any())).thenAnswer((_) async {});
      when(() => cubit.pairingRoute(any())).thenAnswer((_) async => null);
    });

    Future<void> pump(
      WidgetTester tester,
      FilesFlowState state, {
      ChatGeneralData? person,
      FuzzzySkin skin = FuzzzySkin.night,
      double textScale = 1,
      Widget Function(ChatInvitationPagePayload payload)? invitationPage,
      FileQueueCubit? queue,
    }) async {
      when(() => cubit.state).thenReturn(
        state.copyWith(files: givenOn(person, state.files)),
      );
      tester.view.physicalSize = const Size(390, 844) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      await pumpPeople(
        tester,
        MultiBlocProvider(
          providers: [
            BlocProvider<FilesFlowCubit>.value(value: cubit),
            BlocProvider<ChatFileCubit>.value(value: chatFiles),
          ],
          child: FilesFlowView(person: person, returnsToPerson: true),
        ),
        chatList: chatListOf([nino, mom, luka]),
        skin: skin,
        textScale: textScale,
        fileQueue: queue,
        extraStubs: [AppRouter.chatAccept],
        pages: {
          if (invitationPage != null)
            AppRouter.chatInvitation: (state) =>
                invitationPage(state.extra! as ChatInvitationPagePayload),
        },
      );
    }

    final mixed = FilesFlowState(
      files: [
        _file('beach.jpg'),
        _file('notes.fuzz'),
        _from(nino, 'lease.pdf.fuzz'),
        _from(mom, 'recipe.fuzz'),
        _file('Trip', setback: FileSetback.folder),
        _file(
          'old.fuzz',
          recognition: const RecognisedProblem(OpenProblem.newerApp),
        ),
      ],
      repeatedCount: 2,
    );

    for (final skin in [FuzzzySkin.paper, FuzzzySkin.night]) {
      testWidgets(
          'a mixed drop: two groups, one button each, and whose '
          'history something else goes into ($skin)', (tester) async {
        await pump(tester, mixed, person: nino, skin: skin);
        expect(find.byType(SensitiveScreen), findsOneWidget);
        expect(find.text('2 files to lock'), findsOneWidget);
        expect(find.text('2 files to open'), findsOneWidget);
        expect(find.text('Lock for Nino'), findsOneWidget);
        expect(find.byKey(const Key('btn.files.open')), findsOneWidget);
        expect(find.textContaining('From Nino'), findsOneWidget);
        expect(
          find.text("From Mom, so it goes into Mom's history."),
          findsOneWidget,
        );
        expect(
          find.textContaining("Named .fuzz, but Fuzzzy Ink didn't lock it."),
          findsOneWidget,
        );
        verifyNever(cubit.openAll);
        await tester.scrollUntilVisible(
          find.text('2 files were already in the list.'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        expect(
          find.text('This is a folder. Add the files that are in it.'),
          findsOneWidget,
        );
        expect(
          find.text('Needs a newer Fuzzzy Ink. Update the app, then try '
              'again.'),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('Open opens; a cross takes a file off; a drop adds',
        (tester) async {
      await pump(tester, mixed, person: nino);
      await tester.tap(find.byKey(const Key('remove.beach.jpg')));
      verify(() => cubit.removeFile('/x/beach.jpg')).called(1);
      await tester.tap(find.byKey(const Key('btn.files.open')));
      verify(cubit.openAll).called(1);
      await drop(tester, ['/y.jpg']);
      verify(() => cubit.addFiles(['/y.jpg'])).called(1);
    });

    testWidgets('the largest text and a very long name fit', (tester) async {
      await pump(
        tester,
        mixed,
        person: nino.copyWith(chatName: 'Alexandria-Theodora von Hohenstein'),
        textScale: 3.1,
      );
      expect(tester.takeException(), isNull);
      expect(find.text('Lock for Alexandr…'), findsOneWidget);
    });

    testWidgets(
        "on the page of someone who hasn't accepted, nothing can be "
        'locked yet, and it says so', (tester) async {
      await pump(
        tester,
        FilesFlowState(files: [_file('a.jpg')]),
        person: luka,
      );
      expect(find.byKey(const Key('btn.files.lock')), findsNothing);
      expect(
        find.text("You can lock for Luka once you're connected."),
        findsOneWidget,
      );
      expect(find.byKey(const Key('btn.files.done')), findsOneWidget);
    });

    testWidgets('from Home, Lock asks who it is for', (tester) async {
      await pump(tester, FilesFlowState(files: [_file('a.jpg')]));
      await tester.tap(find.byKey(const Key('btn.files.lock')));
      await tester.pumpAndSettle();
      expect(find.text("Who's it for?"), findsOneWidget);
      expect(find.text('Lock with a password'), findsOneWidget);
    });

    group('invites and replies', () {
      final reply = RecognisedReply(chat: luka, acceptance: 'Fuzz/AgE');

      testWidgets('wait while other files are ready, and say why',
          (tester) async {
        await pump(
          tester,
          FilesFlowState(
            files: [
              _file('a.jpg'),
              _file('reply.fuzz', recognition: reply),
            ],
          ),
          person: nino,
        );
        expect(
          find.text('An acceptance for your invite to Luka'),
          findsOneWidget,
        );
        expect(
          find.text(
            'Lock or open the other files first, or remove them.',
          ),
          findsOneWidget,
        );
        expect(find.byKey(const Key('btn.pairing.reply.fuzz')), findsNothing);
      });

      testWidgets(
          'alone, a reply asks "Connect with …?" on the real page: nothing '
          'connects before Connect (review finding 8)', (tester) async {
        final handshake = MockHandshakeCubit();
        when(() => handshake.state).thenReturn(
          const HandshakeState(status: StateStatus.initial),
        );
        final reader = MockInvitationReaderCubit();
        when(() => reader.state).thenReturn(
          const InvitationReaderState(status: StateStatus.initial),
        );
        when(() => cubit.pairingRoute('/x/reply.fuzz')).thenAnswer(
          (_) async => OpenRouteReply(
            chat: luka,
            acceptance: 'Fuzz/AgE',
            arrived: true,
          ),
        );
        await pump(
          tester,
          FilesFlowState(files: [_file('reply.fuzz', recognition: reply)]),
          invitationPage: (payload) => MultiBlocProvider(
            providers: [
              BlocProvider<HandshakeCubit>.value(value: handshake),
              BlocProvider<InvitationReaderCubit>.value(value: reader),
            ],
            child: ProvidedChatInvitationPage(payload: payload),
          ),
        );
        await tester.tap(find.byKey(const Key('btn.files.pairing')));
        await tester.pump();
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('Connect with Luka?'), findsOneWidget);
        verifyNever(
          () => handshake.completeHandshake(
            acceptanceContent: any(named: 'acceptanceContent'),
            chatId: any(named: 'chatId'),
          ),
        );
        when(
          () => handshake.completeHandshake(
            acceptanceContent: any(named: 'acceptanceContent'),
            chatId: any(named: 'chatId'),
          ),
        ).thenAnswer((_) async {});
        await tester.tap(find.byKey(const Key('btn.replyLink.connect')));
        verify(
          () => handshake.completeHandshake(
            acceptanceContent: 'Fuzz/AgE',
            chatId: lukaId,
          ),
        ).called(1);
      });

      testWidgets(
          'alone, a reply goes to "Connect with …?", never further by '
          'itself', (tester) async {
        when(() => cubit.pairingRoute('/x/reply.fuzz')).thenAnswer(
          (_) async => OpenRouteReply(
            chat: luka,
            acceptance: 'Fuzz/AgE',
            arrived: true,
          ),
        );
        await pump(
          tester,
          FilesFlowState(files: [_file('reply.fuzz', recognition: reply)]),
        );
        await tester.tap(find.byKey(const Key('btn.files.pairing')));
        await tester.pumpAndSettle();
        expect(
          find.text('to /chat/invitation Luka reply Fuzz/AgE'),
          findsOneWidget,
        );
      });

      testWidgets('a second reply is a warning that never waits',
          (tester) async {
        when(() => cubit.pairingRoute('/x/second.fuzz'))
            .thenAnswer((_) async => OpenRouteSecondReply(nino));
        await pump(
          tester,
          FilesFlowState(
            files: [
              _file('a.jpg'),
              _file(
                'second.fuzz',
                recognition: RecognisedSecondReply(nino),
              ),
            ],
          ),
          person: nino,
        );
        expect(
          find.text(
            'Someone else may have accepted. Your invite to Nino was '
            'accepted twice.',
          ),
          findsOneWidget,
        );
        await tester.tap(find.byKey(const Key('btn.pairing.second.fuzz')));
        await tester.pumpAndSettle();
        expect(find.text('to /person/answered-twice Nino'), findsOneWidget);
      });

      testWidgets('two different replies: the warning, and no way to connect',
          (tester) async {
        await pump(
          tester,
          FilesFlowState(
            files: [
              for (final name in ['one.fuzz', 'two.fuzz'])
                _file(name, recognition: reply, isRivalReply: true),
            ],
          ),
        );
        expect(
          find.textContaining(
            'There are two different acceptances for your invite to Luka',
          ),
          findsNWidgets(2),
        );
        expect(find.text('Open'), findsNothing);
      });
    });

    testWidgets(
        'something older is missing: said on the list, asked on Open, and '
        'only "Open anyway" goes on', (tester) async {
      final ready = FilesFlowState(
        files: [_from(nino, 'a.fuzz')],
        missingOlderFrom: [nino],
      );
      final states = StreamController<FilesFlowState>.broadcast();
      addTearDown(states.close);
      whenListen(cubit, states.stream, initialState: ready);
      when(() => cubit.openAll(evenIfOlderIsMissing: true))
          .thenAnswer((_) async {});
      await pump(tester, ready, person: nino);
      expect(
        find.byKey(const Key('notice.files.olderMissing.Nino')),
        findsOneWidget,
      );

      Future<void> ask() async {
        when(() => cubit.state).thenReturn(ready);
        states.add(ready);
        await tester.pump();
        states.add(
          ready.withQuestion(OlderQuestion(people: [nino], ids: const {})),
        );
        await tester.pumpAndSettle();
        expect(find.text('Something older is missing'), findsOneWidget);
        expect(
          find.textContaining("Older things from Nino aren't here."),
          findsWidgets,
        );
      }

      await ask();
      await tester.tap(find.byKey(const Key('btn.files.older.notNow')));
      await tester.pumpAndSettle();
      verify(cubit.keepForLater).called(1);
      verifyNever(() => cubit.openAll(evenIfOlderIsMissing: true));

      await ask();
      await tester.tap(find.byKey(const Key('btn.files.older.open')));
      await tester.pumpAndSettle();
      verify(() => cubit.openAll(evenIfOlderIsMissing: true)).called(1);
    });

    testWidgets(
        'taking a waiting file off is asked in its own words: Keep it keeps '
        'it, Take it off takes it', (tester) async {
      final going = FilesFlowState(files: [_from(nino, 'a.fuzz')]);
      final states = StreamController<FilesFlowState>.broadcast();
      addTearDown(states.close);
      whenListen(cubit, states.stream, initialState: going);
      when(() => cubit.openAll(evenIfOlderIsMissing: true))
          .thenAnswer((_) async {});
      await pump(tester, going, person: nino);

      Future<void> ask() async {
        when(() => cubit.state).thenReturn(going);
        states.add(going);
        await tester.pump();
        states.add(
          going.withQuestion(
            OlderQuestion(
              people: [nino],
              ids: const {'queue:1'},
              isAboutRemoving: true,
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Take it off the list?'), findsOneWidget);
        expect(
          find.text(
            'More from Nino is waiting to open. After that, this one, or an '
            "older one that isn't here, may not open any more.",
          ),
          findsOneWidget,
        );
        expect(find.text('Something older is missing'), findsNothing);
        expect(find.text('Open anyway'), findsNothing);
        expect(find.text('Not now'), findsNothing);
      }

      await ask();
      await tester.tap(find.text('Keep it'));
      await tester.pumpAndSettle();
      verify(cubit.keepForLater).called(1);
      verifyNever(() => cubit.openAll(evenIfOlderIsMissing: true));

      await ask();
      await tester.tap(find.text('Take it off'));
      await tester.pumpAndSettle();
      verify(() => cubit.openAll(evenIfOlderIsMissing: true)).called(1);
    });

    testWidgets(
        'one that could not open yet says why, and the later ones '
        'why they wait', (tester) async {
      await pump(
        tester,
        FilesFlowState(
          files: [
            ListedFile(
              _from(nino, 'a.fuzz').file,
              tryAgain: OpenProblem.stillArriving,
            ),
            ListedFile(
              _from(nino, 'b.fuzz').file,
              heldBackBy: '/x/a.fuzz',
            ),
          ],
        ),
        person: nino,
      );
      expect(find.textContaining('Still arriving.'), findsOneWidget);
      expect(
        find.textContaining(
          'Not opened yet. An older one from Nino has to open first.',
        ),
        findsOneWidget,
      );
      expect(find.byKey(const Key('btn.files.open')), findsOneWidget);
    });

    testWidgets(
        'opening: which file of how many, what waits in its turn, and Pause '
        'and Cancel for the run they stand in', (tester) async {
      final run = FileRun.person(FileRunKind.opening, nino);
      final files = [
        queuedFile('a.fuzz', entry: 1, chat: nino, turn: FileTurn.waiting),
        queuedFile('b.fuzz', entry: 2, chat: nino, turn: FileTurn.running),
        queuedFile(
          'c.fuzz',
          entry: 3,
          chat: nino,
          outcome: FileWasOpened(_opened('c'), chat: nino),
        ),
        queuedFile('m.fuzz', entry: 4, chat: mom, turn: FileTurn.running),
      ];
      final queue = fileQueueWith(queueOf(files, progress: 0.4));
      await pump(
        tester,
        FilesFlowState(files: files),
        person: nino,
        queue: queue,
      );
      expect(find.text('Opening from Nino'), findsOneWidget);
      expect(find.text('Opening from Mom'), findsOneWidget);
      expect(find.text('2 left'), findsOneWidget);
      expect(find.text('File 2 of 3 · 40%'), findsOneWidget);
      expect(find.text('Waiting · 2.3 MB'), findsOneWidget);
      double top(String name) =>
          tester.getTopLeft(find.byKey(Key('row.$name'))).dy;
      expect(top('b.fuzz'), lessThan(top('a.fuzz')));
      expect(
        find.text('You can leave this page. The files go on.'),
        findsOneWidget,
      );
      expect(find.byKey(const Key('iconbtn.files.back')), findsOneWidget);
      expect(find.byKey(const Key('btn.files.done')), findsNothing);

      await tester.tap(find.byKey(const Key('btn.run.opening.Nino.pause')));
      verify(() => queue.pause(run)).called(1);
      await tester.tap(find.byKey(const Key('btn.run.opening.Nino.cancel')));
      verify(() => queue.cancel(run)).called(1);
      await tester.tap(find.byKey(const Key('remove.a.fuzz')));
      verify(() => cubit.removeFile('queue:1')).called(1);
      expect(find.byKey(const Key('remove.b.fuzz')), findsNothing);

      final paused = fileQueueWith(
        queueOf(files, progress: 0.4, paused: {run}),
      );
      await tester.pumpWidget(const SizedBox());
      await pump(
        tester,
        FilesFlowState(files: files),
        person: nino,
        queue: paused,
      );
      expect(find.text('Paused · 2 left'), findsOneWidget);
      expect(find.text('File 2 of 3 · Paused · 40%'), findsOneWidget);
      await tester.tap(find.byKey(const Key('btn.run.opening.Nino.resume')));
      verify(() => paused.resume(run)).called(1);
    });

    testWidgets('one file opens as it always did: no count, no Pause',
        (tester) async {
      final file =
          queuedFile('a.fuzz', entry: 1, chat: nino, turn: FileTurn.running);
      final queue = fileQueueWith(queueOf([file], progress: 0.4));
      await pump(tester, FilesFlowState(files: [file]), queue: queue);
      expect(find.byType(FlowWorkingView), findsOneWidget);
      expect(find.text('40%'), findsOneWidget);
      expect(find.textContaining('File 1'), findsNothing);
      expect(find.text('Pause'), findsNothing);
      await tester.tap(find.byKey(const Key('btn.files.working.cancel')));
      verify(() => queue.cancel(file.run!)).called(1);
      // It can be left, and more can be dropped meanwhile.
      expect(find.byKey(const Key('iconbtn.files.working.back')), findsOne);
      await drop(tester, ['/y/b.fuzz']);
      verify(() => cubit.addFiles(['/y/b.fuzz'])).called(1);
    });

    testWidgets(
        'one file that is finished first although Pause was pressed: no Paused '
        'and nothing to press for it (recheck, B)', (tester) async {
      final file = queuedFile(
        'a.jpg',
        entry: 1,
        kind: FileRunKind.locking,
        chat: nino,
        turn: FileTurn.running,
      );
      FileQueueState paused({required bool isFileGoingOn}) => FileQueueState(
            files: [file],
            runs: {
              file.run!: FileRunStatus(
                total: 1,
                left: 1,
                progress: 0.4,
                isPaused: true,
                isFileGoingOn: isFileGoingOn,
              ),
            },
          );
      await pump(
        tester,
        FilesFlowState(files: [file]),
        queue: fileQueueWith(paused(isFileGoingOn: true)),
      );
      expect(find.text('40%'), findsOneWidget);
      expect(find.text('Paused'), findsNothing);
      expect(find.text('Go on'), findsNothing);
      expect(find.text('Pause'), findsNothing);
      expect(find.text('Cancel'), findsOneWidget);

      await tester.pumpWidget(const SizedBox());
      await pump(
        tester,
        FilesFlowState(files: [file]),
        queue: fileQueueWith(paused(isFileGoingOn: false)),
      );
      expect(find.text('Paused'), findsOneWidget);
      expect(find.text('Go on'), findsOneWidget);
    });

    testWidgets(
        'locked files stand together with one Share for each person; what was '
        'not locked can be tried again', (tester) async {
      await pump(
        tester,
        FilesFlowState(
          files: [
            for (final (index, (name, chat))
                in [('a.jpg', nino), ('b.jpg', nino), ('c.jpg', mom)].indexed)
              queuedFile(
                name,
                entry: index,
                kind: FileRunKind.locking,
                chat: chat,
                outcome: lockedOutcome(name, chat: chat),
              ),
            queuedFile(
              'd.jpg',
              entry: 9,
              kind: FileRunKind.locking,
              chat: nino,
              outcome: FileWasNotLocked(
                LockFailure.failed,
                chat: nino,
                canTryAgain: true,
              ),
            ),
          ],
        ),
      );
      expect(find.text('2 files locked for Nino'), findsOneWidget);
      expect(find.byKey(const Key('iconbtn.save.a.jpg.fuzz')), findsOne);
      await tester.tap(find.byKey(const Key('btn.files.lockAgain')));
      verify(cubit.prepareAgain).called(1);
      await tester.scrollUntilVisible(
        find.text('1 file locked for Mom'),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      expect(
        find.byKey(const Key('btn.locked.share'), skipOffstage: false),
        findsNWidgets(2),
      );
    });

    testWidgets('the password question says how many and which',
        (tester) async {
      final locked = [
        for (final name in ['a.fuzz', 'b.fuzz'])
          _file(
            name,
            recognition:
                const RecognisedPasswordItem(PendingPasswordItem.file('/x')),
          ),
      ];
      await pump(
        tester,
        FilesFlowState(
          phase: FilesPhase.password,
          files: [...locked, _file('c.jpg')],
        ),
      );
      expect(find.byType(SensitiveScreen), findsOneWidget);
      expect(find.text('2 files need a password'), findsOneWidget);
      expect(find.text('a.fuzz'), findsOneWidget);
      await tester.enterText(
        find.byKey(const Key('field.open.password')),
        'one',
      );
      await tester.tap(find.byKey(const Key('btn.open.password.open')));
      verify(() => cubit.openWithPassword('one')).called(1);

      await pump(
        tester,
        FilesFlowState(
          phase: FilesPhase.password,
          files: [locked.last, _file('c.jpg')],
          didPasswordFitSome: true,
        ),
      );
      expect(
        find.text('That opened the others. 1 file needs another password.'),
        findsOneWidget,
      );
    });

    testWidgets(
        'an opened message says who it is from in full; a long file name '
        'keeps its shortening', (tester) async {
      final long =
          nino.copyWith(chatName: 'Alexandria-Theodora von Hohenstein');
      const fileName = 'a-very-long-holiday-photo-name.jpg.fuzz';
      await pump(
        tester,
        FilesFlowState(
          files: [
            _file(
              'note.fuzz',
              outcome: MessageWasOpened('see you at 6', chat: long),
            ),
            _file(
              fileName,
              outcome: FileDidNotOpen(OpenProblem.tooOld, chat: long),
            ),
          ],
        ),
        person: long,
      );
      final heading = find.text(
        'A message from Alexandria-Theodora von Hohenstein',
        skipOffstage: false,
      );
      expect(heading, findsOneWidget);
      expect(
        tester.renderObject<RenderParagraph>(heading).didExceedMaxLines,
        isFalse,
      );
      expect(find.text(fileName, skipOffstage: false), findsNothing);
      expect(
        find.text('a-very-long-ho…-name.jpg.fuzz', skipOffstage: false),
        findsOneWidget,
      );
    });

    testWidgets(
        'results: each opened file has Open and Save, a message has '
        'Read, a failure its reason, and the files to lock are still ready',
        (tester) async {
      await pump(
        tester,
        FilesFlowState(
          files: [
            _file(
              'beach.jpg.fuzz',
              outcome: FileWasOpened(_opened('beach.jpg'), chat: nino),
            ),
            _file(
              'lease.pdf.fuzz',
              outcome: FileWasOpened(_opened('lease.pdf'), chat: mom),
            ),
            _file(
              'note.fuzz',
              outcome: MessageWasOpened('see you at 6', chat: nino),
            ),
            _file(
              'x.fuzz',
              outcome: FileDidNotOpen(OpenProblem.tooOld, chat: nino),
            ),
            _file('photo.png'),
          ],
        ),
        person: nino,
      );
      expect(find.byKey(const Key('btn.files.lock')), findsOneWidget);
      expect(
        find.text('Too old to open. Ask Nino to lock it again.'),
        findsOneWidget,
      );
      expect(find.text("In Mom's history now."), findsOneWidget);
      expect(find.textContaining('see you at 6'), findsNothing);
      await tester.scrollUntilVisible(
        find.byKey(const Key('btn.read.note.fuzz')),
        100,
        scrollable: find.byType(Scrollable).first,
      );
      // A picture can be shown here; a PDF is Save only, as always.
      expect(find.byKey(const Key('iconbtn.show.beach.jpg.fuzz')), findsOne);
      expect(find.byKey(const Key('iconbtn.save.beach.jpg.fuzz')), findsOne);
      expect(
        find.byKey(const Key('iconbtn.show.lease.pdf.fuzz')),
        findsNothing,
      );
      expect(find.byKey(const Key('iconbtn.save.lease.pdf.fuzz')), findsOne);

      await tester.tap(find.byKey(const Key('btn.read.note.fuzz')));
      await tester.pump();
      expect(find.text('see you at 6'), findsOneWidget);
      expect(find.byType(SensitiveScreen), findsOneWidget);
      await tester.tap(find.byKey(const Key('btn.opened.done')));
      await tester.pump();
      expect(find.text('see you at 6'), findsNothing);
      expect(find.byKey(const Key('btn.files.lock')), findsOneWidget);
    });

    testWidgets('one thing alone ends on the screen Open always showed',
        (tester) async {
      await pump(
        tester,
        FilesFlowState(
          files: [
            _file(
              'lease.pdf.fuzz',
              outcome: FileWasOpened(_opened('lease.pdf'), chat: nino),
            ),
          ],
        ),
      );
      expect(find.byType(OpenedFileView), findsOneWidget);
      expect(find.text('From Nino'), findsOneWidget);

      await pump(
        tester,
        FilesFlowState(
          files: [
            _file(
              'x.fuzz',
              recognition: RecognisedProblem(
                OpenProblem.alreadyOpened,
                chat: nino,
              ),
            ),
          ],
        ),
      );
      expect(find.byType(OpenProblemView), findsOneWidget);
      expect(find.text('Go to Nino'), findsOneWidget);
    });
  });

  /// The real flows, queues and file store behind the real pages; only the
  /// core and the database are stand-ins.
  group("dropped on a person's page", () {
    late ManyFilesHarness h;
    late Future<void> Function() stopKeeping;

    setUp(() {
      h = ManyFilesHarness();
      stopKeeping = h.keepSentRows();
      sl
        ..safeRegisterSingleton<CryptoCoreService>(h.crypto)
        ..safeRegisterSingleton<UserFileStore>(h.store)
        ..safeRegisterSingleton<MessageDataRepository>(h.messages)
        ..safeRegisterSingleton<ChatGeneralDataListRepository>(h.people)
        ..safeRegisterSingleton<PendingWorkRepository>(h.pendingWork)
        ..safeRegisterSingleton<RecognitionRepository>(h.recognition)
        ..safeRegisterSingleton<PasswordStrengthService>(
          PasswordStrengthService(),
        );
    });

    tearDown(() async {
      await stopKeeping();
      await h.dispose();
      sl
        ..unregister<CryptoCoreService>()
        ..unregister<UserFileStore>()
        ..unregister<MessageDataRepository>()
        ..unregister<ChatGeneralDataListRepository>()
        ..unregister<PendingWorkRepository>()
        ..unregister<RecognitionRepository>()
        ..unregister<PasswordStrengthService>();
    });

    Future<void> pumpPerson(WidgetTester tester) async {
      SharedPreferences.setMockInitialValues({'fuzzzy_cast_enabled': false});
      final preferences =
          PreferencesService(await SharedPreferences.getInstance());
      tester.view.physicalSize = const Size(900, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final history = MockConnectedChatCubit();
      when(() => history.state).thenReturn(
        const ConnectedChatState(
          status: StateStatus.success,
          messages: [],
          hasFetchedAllMessages: true,
        ),
      );
      when(history.reloadMessages).thenAnswer((_) async {});
      final router = GoRouter(
        initialLocation: '/start',
        routes: [
          GoRoute(
            path: '/start',
            builder: (_, __) => BlocProvider<ConnectedChatCubit>.value(
              value: history,
              child: const ProvidedPersonPage(chatId: ninoId),
            ),
          ),
          GoRoute(
            path: AppRouter.files,
            builder: (_, state) =>
                FilesPage(payload: state.extra! as FilesPagePayload),
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<ChatGeneralDataListCubit>.value(
              value: chatListOf([nino, mom, luka]),
            ),
            BlocProvider<FileProcessingCubit<FileEncryptionOption>>.value(
              value: h.sendQueue,
            ),
            BlocProvider<FileProcessingCubit<FileDecryptionOption>>.value(
              value: h.receiveQueue,
            ),
            BlocProvider<FileQueueCubit>.value(value: h.fileQueue),
            BlocProvider(
              create: (_) =>
                  FuzzzyCastSettingsCubit(preferencesService: preferences),
            ),
          ],
          child: MaterialApp.router(
            theme: FuzzzyTheme.build(inkPack, FuzzzySkin.night),
            localizationsDelegates:
                FuzzzyInkLocalizations.localizationsDelegates,
            supportedLocales: FuzzzyInkLocalizations.supportedLocales,
            routerConfig: router,
          ),
        ),
      );
      await tester.pump();
    }

    /// The flows read real files, so real time passes between frames.
    Future<void> show(WidgetTester tester, Finder finder) async {
      for (var i = 0; i < 400; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump(const Duration(milliseconds: 20));
        if (finder.evaluate().isNotEmpty) return;
      }
      fail('never shown: $finder');
    }

    testWidgets(
        'a mixed drop: nothing starts; Lock locks and shares, comes '
        'back to Open, and Done lands on the page', (tester) async {
      h.isFrom(nino, 'lease.pdf.fuzz');
      final dropped = [
        h.own('b.jpg'),
        h.own('lease.pdf.fuzz'),
        h.own('a.jpg'),
      ];
      await pumpPerson(tester);
      await dragOver(tester);
      await tester.pumpAndSettle();
      final hint = find.text('To lock for Nino, or to open.');
      expect(hint, findsOneWidget);
      // The drop state lies above the page's Scaffold: without a Material of
      // its own its words would show Flutter's yellow error underline.
      expect(
        DefaultTextStyle.of(tester.element(hint)).style.decoration,
        isNot(TextDecoration.underline),
      );

      await drop(tester, dropped);
      await show(tester, find.text('2 files to lock'));
      await tester.pumpAndSettle();
      expect(find.text('1 file to open'), findsOneWidget);
      expect(h.started, isEmpty);

      await tester.tap(find.byKey(const Key('btn.files.lock')));
      await show(tester, find.text('2 files locked for Nino'));
      expect(h.started, ['a.jpg', 'b.jpg']);
      expect(find.byKey(const Key('btn.locked.share')), findsOneWidget);
      expect(find.byKey(const Key('btn.files.open')), findsOneWidget);
      expect(find.byKey(const Key('btn.files.lock')), findsNothing);

      await tester.tap(find.byKey(const Key('btn.files.open')));
      await show(tester, find.text("In Nino's history now."));
      expect(h.started.last, 'lease.pdf.fuzz');
      await tester.tap(find.byKey(const Key('btn.files.done')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('btn.person.lock')), findsOneWidget);
      expect(RecentHistoryRow.take(ninoId), isNull, reason: 'the page took it');
      expect(h.addedRows.map((row) => row.isSent), [true, true, false]);
      await tester.pump(const Duration(seconds: 5));
      await tester.pumpAndSettle();
    });

    testWidgets('only ordinary files: locked, shared, and straight back',
        (tester) async {
      final photo = h.own('a.jpg');
      await pumpPerson(tester);
      await drop(tester, [photo]);
      await show(tester, find.text('Lock for Nino'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('btn.files.lock')));
      // One file: the screen it always had.
      await show(tester, find.text('Locked for Nino'));
      expect(find.byType(LockedView), findsOneWidget);
      await tester.tap(find.byKey(const Key('btn.locked.done')));
      await show(tester, find.byKey(const Key('btn.person.lock')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('screen.files')), findsNothing);
      expect(File(photo).existsSync(), isTrue);
    });

    testWidgets(
        'Back while six files are being locked: they go on, the bar on the '
        "person's page says how many are left and comes back to the list, and "
        'the end is said there', (tester) async {
      final jobs = [
        for (var i = 1; i <= 6; i++) h.jobs['p $i.jpg'] = HandJob(),
      ];
      await pumpPerson(tester);
      await drop(tester, [for (var i = 1; i <= 6; i++) h.own('p $i.jpg')]);
      await show(tester, find.text('Lock for Nino'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('btn.files.lock')));
      await show(tester, find.text('Locking for Nino'));
      jobs.first.complete();
      await show(tester, find.text('5 left'));
      await tester.binding.handlePopRoute();
      await show(tester, find.byKey(const Key('btn.person.lock')));
      final bar = find.byKey(const Key('queue.bar'));
      await show(tester, bar);
      await tester.pump(const Duration(seconds: 1));
      expect(find.text('Locking'), findsOneWidget);
      expect(find.text('5 left'), findsOneWidget);
      jobs[1].complete();
      await show(tester, find.text('4 left'));

      await tester.pump(const Duration(seconds: 1));
      await tester.tap(bar);
      await show(tester, find.text('Locking for Nino'));
      expect(find.byKey(const Key('row.p 6.jpg')), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(seconds: 1));
      for (final job in jobs.skip(2)) {
        job.complete();
      }
      await show(tester, find.text('6 files locked'));
      expect(h.addedRows, hasLength(6));

      await tester.pump(const Duration(seconds: 1));
      await tester.tap(bar);
      await show(tester, find.byType(LockedFilesView));
      expect(find.text('6 files locked for Nino'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.byKey(const Key('btn.locked.done')));
      await tester.pumpAndSettle();
      expect(bar, findsNothing, reason: 'the person has seen it');
      expect(h.fileQueue.state.files, isEmpty);
    });

    Future<void> dropAndLock(WidgetTester tester, List<String> names) async {
      await drop(tester, [for (final name in names) h.own(name)]);
      await show(tester, find.byKey(const Key('btn.files.lock')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('btn.files.lock')));
      await show(tester, find.byType(LockedFilesView));
      await tester.pumpAndSettle();
    }

    testWidgets(
        '"Sent to your share menu" stands only for what was shared: files '
        'locked later have their own Share (review 3)', (tester) async {
      await pumpPerson(tester);
      await dropAndLock(tester, ['a.jpg', 'b.jpg']);
      LockedFilesView view() =>
          tester.widget<LockedFilesView>(find.byType(LockedFilesView));
      view().onShared([for (final file in view().locked) file.id]);
      await tester.pumpAndSettle();
      expect(find.text('Sent to your share menu.'), findsOneWidget);
      expect(find.text('Share again'), findsOneWidget);

      await dropAndLock(tester, ['c.jpg', 'd.jpg']);
      expect(find.text('4 files locked for Nino'), findsOneWidget);
      expect(find.text('Now send them.'), findsOneWidget);
      expect(find.text('Share again'), findsNothing);
      expect(find.text('Share'), findsOneWidget);
      // The first two say it themselves.
      expect(
        find.textContaining('Sent to your share menu.', skipOffstage: false),
        findsNWidgets(2),
      );
      await tester.tap(find.byKey(const Key('btn.locked.share')));
      await tester.pumpAndSettle();
      expect(find.text('Share 2 locked files'), findsOneWidget);
    });

    testWidgets(
        'several files, one fails: Try again brings it back, ready for the '
        'same person (review 9)', (tester) async {
      h.refusals['b.jpg'] = CryptoCoreFailureType.io;
      await pumpPerson(tester);
      await dropAndLock(tester, ['a.jpg', 'b.jpg']);
      expect(find.text('Not locked'), findsOneWidget);
      h.refusals.clear();
      await tester.ensureVisible(find.byKey(const Key('btn.files.lockAgain')));
      await tester.tap(find.byKey(const Key('btn.files.lockAgain')));
      await show(tester, find.text('Lock for Nino'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('btn.files.lock')));
      await show(tester, find.text('2 files locked for Nino'));
      await tester.pumpAndSettle();
      expect(h.entry('b.jpg').outcome, isA<FileWasLocked>());
    });

    testWidgets(
        'dropped during a run, then Back while they are still being read: the '
        'bar has them all (review 2)', (tester) async {
      final a = h.jobs['a.jpg'] = HandJob();
      h.jobs['a 2.jpg'] = HandJob();
      await pumpPerson(tester);
      await drop(tester, [h.own('a.jpg'), h.own('a 2.jpg')]);
      await show(tester, find.byKey(const Key('btn.files.lock')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('btn.files.lock')));
      await show(
        tester,
        find.text('You can leave this page. The files go on.'),
      );
      h.isFrom(nino, 'x.fuzz');
      await drop(tester, [
        for (var i = 0; i < 30; i++) h.own('b $i.jpg'),
        h.own('x.fuzz'),
      ]);
      await tester.pump();
      expect(h.fileQueue.state.isReading(ninoId), isTrue);
      await tester.binding.handlePopRoute();
      await show(tester, find.text('32 left'));
      expect(find.text('1 file to open'), findsOneWidget);
      expect(a.calls, isEmpty);
      h.cancelAll();
      await show(tester, find.textContaining('32 not done'));
    });

    testWidgets(
        'files dropped on the page while a run goes join it, and the cross '
        'clears what is done', (tester) async {
      h
        ..isFrom(nino, 'a.fuzz')
        ..isFrom(nino, 'b.fuzz')
        ..isFrom(nino, 'c.fuzz');
      final a = h.jobs['a.fuzz'] = HandJob();
      await pumpPerson(tester);
      await drop(tester, [h.own('a.fuzz'), h.own('b.fuzz')]);
      await show(tester, find.text('2 files to open'));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('btn.files.open')));
      await show(tester, find.text('Opening from Nino'));
      await tester.binding.handlePopRoute();
      await show(tester, find.byKey(const Key('queue.bar')));
      await tester.pump(const Duration(seconds: 1));

      await drop(tester, [h.own('c.fuzz')]);
      await show(tester, find.text('3 left'));
      expect(find.byKey(const Key('btn.files.open')), findsNothing);
      await tester.pump(const Duration(seconds: 1));
      await tester.binding.handlePopRoute();
      await tester.pump(const Duration(seconds: 1));
      a.complete();
      await show(tester, find.text('3 files opened'));
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.byKey(const Key('iconbtn.queue.dismiss')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('queue.bar')), findsNothing);
    });

    testWidgets(
        'a folder and a file that is gone: said, nothing to press but '
        'Done', (tester) async {
      final folder = Directory(path.join(h.root.path, 'Trip'))..createSync();
      await pumpPerson(tester);
      await drop(tester, [folder.path, path.join(h.root.path, 'gone.pdf')]);
      await show(
        tester,
        find.text('This is a folder. Add the files that are in it.'),
      );
      expect(
        find.text("It isn't there any more. It may have been moved or "
            'deleted.'),
        findsOneWidget,
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('btn.files.done')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('btn.person.lock')), findsOneWidget);
    });
  });
}
