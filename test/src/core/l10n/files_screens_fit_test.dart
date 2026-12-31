import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/drops.dart';
import '../../../helpers/fit_harness.dart';
import '../../../helpers/people_harness.dart';
import '../../../helpers/queue_states.dart';
import '../../../helpers/redesign_harness.dart';

class _MockFiles extends MockCubit<FilesFlowState> implements FilesFlowCubit {}

class _MockLock extends MockCubit<LockFlowState> implements LockFlowCubit {}

class _MockOpen extends MockCubit<OpenFlowState> implements OpenFlowCubit {}

ListedFile _file(
  String name, {
  Recognition? recognition,
  FileSetback? setback,
  FileOutcome? outcome,
  bool wasStopped = false,
  String? heldBackBy,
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
      heldBackBy: heldBackBy,
      isRivalReply: isRivalReply,
    );

/// The screens for several files at once, in every language but English, on a
/// 320 px phone with larger text and the app's own fonts: nothing overflows
/// and no word is broken in the middle.
///
/// `INK_FIT_SHOTS=<folder>` also saves each screen as a picture, and
/// `INK_FIT_LANGS=de,ka` runs only those languages.
void main() {
  const phone = Size(320, 640);
  // Everything on the page at once: a list builds only what is in view.
  const tall = Size(320, 1900);
  const textScale = 1.3;
  final languages = fitLanguages('ka,af,az,bs,de,es,fil,fr,hr,it,pt,sq,sw,zu');

  final tamar = personChat(name: 'Tamar');
  final giorgi = ChatGeneralData(
    chatId: '0a1b2c3d-4e5f-4a6b-8c7d-9e0f1a2b3c4d',
    chatName: 'Giorgi',
    setupStatus: ChatSetupStatus.invited,
    didAcceptInvitation: false,
  );

  ListedFile from(String name, {FileOutcome? outcome, bool heldBack = false}) =>
      _file(
        name,
        recognition: RecognisedChatFile(chat: tamar, filePath: '/x/$name'),
        outcome: outcome,
        heldBackBy: heldBack ? '/x/lease.pdf.fuzz' : null,
      );
  final passwordFile = _file(
    'plan.fuzz',
    recognition: const RecognisedPasswordItem(PendingPasswordItem.text('F/BQ')),
  );
  // One run of each kind, and one for somebody else.
  final going = [
    for (final (index, (name, chat, kind)) in [
      ('lease.pdf.fuzz', tamar, FileRunKind.opening),
      ('second.fuzz', tamar, FileRunKind.opening),
      ('beach.jpg', tamar, FileRunKind.locking),
      ('sea.jpg', tamar, FileRunKind.locking),
      ('plan.fuzz', null, FileRunKind.opening),
    ].indexed)
      queuedFile(
        name,
        entry: index,
        kind: kind,
        chat: chat,
        placedOn: tamar.chatId,
        turn: index.isEven ? FileTurn.running : FileTurn.waiting,
      ),
  ];
  final paused = {FileRun.person(FileRunKind.locking, tamar)};
  LockFileChoice choice(int number) =>
      LockFileChoice(filePath: '/x/photo-$number.jpg', size: 2400000);

  setUpAll(loadFitFonts);

  void show(WidgetTester tester, Size size) {
    tester.view.physicalSize = size * tester.view.devicePixelRatio;
    addTearDown(tester.view.resetPhysicalSize);
  }

  for (final code in languages) {
    final locale = Locale(code);

    group('$code: the list', () {
      final states = <String, (FilesFlowState, ChatGeneralData?)>{
        'files-mixed': (
          FilesFlowState(
            files: [
              _file('beach.jpg'),
              _file('notes.fuzz'),
              from('lease.pdf.fuzz'),
              from('second.fuzz', heldBack: true),
              _file('Trip', setback: FileSetback.folder),
              _file('gone.jpg', setback: FileSetback.missing),
              _file(
                'old.fuzz',
                recognition: const RecognisedProblem(OpenProblem.newerApp),
              ),
            ],
            repeatedCount: 2,
          ),
          giorgi,
        ),
        'files-older-missing': (
          FilesFlowState(
            files: [from('a.fuzz'), from('b.fuzz')],
            missingOlderFrom: [tamar],
          ),
          tamar,
        ),
        'files-invites': (
          FilesFlowState(
            files: [
              _file('beach.jpg'),
              _file(
                'invite.fuzz',
                recognition: const RecognisedInvite('Fuzz/i'),
              ),
              for (final name in ['one.fuzz', 'two.fuzz'])
                _file(
                  name,
                  recognition:
                      RecognisedReply(chat: giorgi, acceptance: 'Fuzz/$name'),
                  isRivalReply: true,
                ),
            ],
          ),
          tamar,
        ),
        'files-opening': (
          FilesFlowState(files: going),
          tamar,
        ),
        'files-password': (
          FilesFlowState(
            phase: FilesPhase.password,
            files: [passwordFile, passwordFile],
          ),
          null,
        ),
        'files-password-others': (
          FilesFlowState(
            phase: FilesPhase.password,
            files: [passwordFile, passwordFile],
            didPasswordFitSome: true,
          ),
          null,
        ),
        'files-results': (
          FilesFlowState(
            files: [
              from(
                'lease.pdf.fuzz',
                outcome: FileWasOpened(
                  const OpenedFile(
                    name: 'lease.pdf',
                    plainPath: '/h/lease.pdf',
                  ),
                  chat: tamar,
                ),
              ),
              from(
                'note.fuzz',
                outcome: MessageWasOpened('see you at 6', chat: tamar),
              ),
              from(
                'bad.fuzz',
                outcome: FileDidNotOpen(OpenProblem.damaged, chat: tamar),
              ),
              _file(
                'late.fuzz',
                recognition:
                    RecognisedChatFile(chat: tamar, filePath: '/x/late.fuzz'),
                wasStopped: true,
              ),
              _file(
                'beach.jpg',
                outcome: lockedOutcome('beach.jpg', chat: tamar),
              ),
            ],
          ),
          tamar,
        ),
      };

      Future<void> pump(
        WidgetTester tester,
        FilesFlowState state,
        ChatGeneralData? person,
        Size size,
      ) async {
        final cubit = _MockFiles();
        when(() => cubit.state).thenReturn(
          state.copyWith(files: givenOn(person, state.files)),
        );
        when(cubit.openAll).thenAnswer((_) async {});
        final files = MockChatFileCubit();
        when(() => files.state).thenReturn(const ChatFileState());
        show(tester, size);
        await pumpPeople(
          tester,
          MultiBlocProvider(
            providers: [
              BlocProvider<FilesFlowCubit>.value(value: cubit),
              BlocProvider<ChatFileCubit>.value(value: files),
            ],
            child: FilesFlowView(person: person, returnsToPerson: true),
          ),
          chatList: chatListOf([tamar, giorgi]),
          locale: locale,
          textScale: textScale,
          fileQueue: fileQueueWith(
            queueOf(state.files, progress: 0.4, paused: paused),
          ),
        );
      }

      for (final MapEntry(key: name, value: (state, person))
          in states.entries) {
        for (final size in [phone, tall]) {
          testWidgets('$name, ${size.height.toInt()} high', (tester) async {
            await pump(tester, state, person, size);
            await expectFits(tester, '$code/$name-${size.height.toInt()}');
          });
        }
      }

      for (final (name, files) in [
        ('files-bar', going),
        (
          'files-bar-ended',
          [
            queuedFile(
              'a.fuzz',
              entry: 1,
              chat: tamar,
              outcome: FileWasOpened(
                const OpenedFile(name: 'a'),
                chat: tamar,
              ),
            ),
            queuedFile(
              'b.jpg',
              entry: 2,
              kind: FileRunKind.locking,
              chat: tamar,
              outcome: lockedOutcome('b.jpg', chat: tamar),
            ),
            queuedFile('c.fuzz', entry: 3, chat: tamar, wasStopped: true),
          ],
        ),
      ]) {
        testWidgets(name, (tester) async {
          show(tester, phone);
          await pumpPeople(
            tester,
            Scaffold(body: Center(child: FileQueueBar(person: tamar))),
            locale: locale,
            textScale: textScale,
            fileQueue: fileQueueWith(
              queueOf(files, progress: 0.4, paused: paused),
            ),
          );
          await expectFits(tester, '$code/$name');
        });
      }

      for (final isAboutRemoving in [false, true]) {
        final what =
            isAboutRemoving ? 'one is taken off' : 'older ones are lost';
        testWidgets('the question before $what', (tester) async {
          final cubit = _MockFiles();
          final ask = FilesFlowState(
            files: [from('a.fuzz')],
            missingOlderFrom: [tamar],
            question: OlderQuestion(
              people: [tamar],
              ids: const {},
              isAboutRemoving: isAboutRemoving,
            ),
          );
          whenListen(
            cubit,
            Stream.value(ask),
            initialState: FilesFlowState(
              files: [from('a.fuzz')],
              missingOlderFrom: [tamar],
            ),
          );
          final files = MockChatFileCubit();
          when(() => files.state).thenReturn(const ChatFileState());
          show(tester, phone);
          await pumpPeople(
            tester,
            MultiBlocProvider(
              providers: [
                BlocProvider<FilesFlowCubit>.value(value: cubit),
                BlocProvider<ChatFileCubit>.value(value: files),
              ],
              child: FilesFlowView(person: tamar, returnsToPerson: true),
            ),
            chatList: chatListOf([tamar]),
            locale: locale,
            textScale: textScale,
          );
          await tester.pumpAndSettle();
          expect(
            find.text(
              isAboutRemoving
                  ? lookupFuzzzyInkLocalizations(locale).queueTakeOff
                  : lookupFuzzzyInkLocalizations(locale).openAnyway,
            ),
            findsWidgets,
          );
          await expectFits(
            tester,
            '$code/files-${isAboutRemoving ? 'take-off' : 'older'}-question',
          );
        });
      }
    });

    testWidgets('$code: files dragged over a page', (tester) async {
      await pumpRedesign(
        tester,
        FileDropArea(
          line: lookupFuzzzyInkLocalizations(locale).dropForName('Tamar'),
          onDropped: (_) {},
          child: const SizedBox.expand(),
        ),
        locale: locale,
        surface: phone,
        textScale: textScale,
      );
      await dragOver(tester);
      await expectFits(tester, '$code/files-drop');
      await dragAway(tester);
      await tester.pumpAndSettle();
      await drop(tester, []);
      await expectFits(tester, '$code/files-drop-unreadable');
      await tester.pumpAndSettle(const Duration(seconds: 5));
    });

    group('$code: Lock and Open', () {
      setUp(
        () => sl.safeRegisterSingleton<PasswordStrengthService>(
          PasswordStrengthService(),
        ),
      );
      tearDown(() => sl.unregister<PasswordStrengthService>());

      for (final (name, chat, state) in [
        (
          'files-lock-list',
          tamar,
          LockFlowState(
            kind: LockKind.file,
            files: [choice(1), choice(2)],
            alreadyLocked: [passwordFile.file, passwordFile.file],
            repeatedCount: 1,
          ),
        ),
        (
          'files-lock-empty',
          tamar,
          const LockFlowState(kind: LockKind.file),
        ),
        (
          'files-lock-progress',
          tamar,
          LockFlowState(
            phase: LockPhase.working,
            kind: LockKind.file,
            files: [choice(1)],
            progress: 0.4,
          ),
        ),
      ]) {
        testWidgets(name, (tester) async {
          final cubit = _MockLock();
          when(() => cubit.state).thenReturn(state);
          await pumpRedesign(
            tester,
            BlocProvider<LockFlowCubit>.value(
              value: cubit,
              child: LockFlowView(chat: chat),
            ),
            locale: locale,
            surface: const Size(320, 900),
            textScale: textScale,
          );
          await expectFits(tester, '$code/$name');
        });
      }

      for (final (name, chat, locked, failed) in [
        ('files-locked', tamar, 2, 1),
        ('files-locked-many', tamar, 41, 0),
        ('files-locked-password', null, 2, 0),
        ('files-locked-none', tamar, 0, 2),
      ]) {
        testWidgets(name, (tester) async {
          await pumpRedesign(
            tester,
            LockedFilesView(
              chat: chat,
              locked: [
                for (var i = 0; i < locked; i++)
                  queuedFile(
                    'photo-$i.jpg',
                    entry: i,
                    kind: FileRunKind.locking,
                    // One went out already, the rest have not.
                    outcome: lockedOutcome('photo-$i.jpg', isShared: i == 0),
                  ),
              ],
              notLocked: [
                for (var i = locked; i < locked + failed; i++)
                  queuedFile(
                    'photo-$i.jpg',
                    entry: i,
                    kind: FileRunKind.locking,
                    outcome: const FileWasNotLocked(
                      LockFailure.failed,
                      canTryAgain: true,
                    ),
                  ),
              ],
              onShared: (_) {},
              onLockAgain: () {},
              onDone: () {},
            ),
            locale: locale,
            surface: name == 'files-locked-many' ? phone : const Size(320, 900),
            textScale: textScale,
          );
          await expectFits(tester, '$code/$name');
          if (name != 'files-locked') return;
          await tester.tap(find.byKey(const Key('btn.locked.share')));
          await tester.pumpAndSettle();
          await expectFits(tester, '$code/files-share');
        });
      }

      testWidgets('Open, before anything is chosen', (tester) async {
        final cubit = _MockOpen();
        when(() => cubit.state).thenReturn(const OpenFlowState());
        final files = MockChatFileCubit();
        when(() => files.state).thenReturn(const ChatFileState());
        await pumpRedesign(
          tester,
          MultiBlocProvider(
            providers: [
              BlocProvider<OpenFlowCubit>.value(value: cubit),
              BlocProvider<ChatFileCubit>.value(value: files),
            ],
            child: const OpenFlowView(),
          ),
          locale: locale,
          surface: phone,
          textScale: textScale,
        );
        await expectFits(tester, '$code/files-open');
      });
    });
  }
}
