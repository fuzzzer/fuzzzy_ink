import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/lib.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/many_files_harness.dart';

// ---------------------------------------------------------------------------
// Mocks
// ---------------------------------------------------------------------------

class MockCryptoCoreService extends Mock implements CryptoCoreService {}

class MockUserFileStore extends Mock implements UserFileStore {}

class MockMessageDataRepository extends Mock implements MessageDataRepository {}

class MockFuzzyAuthStore extends Mock implements FuzzyAuthStore {}

class _MockVaultAuthCubit extends MockCubit<VaultAuthState>
    implements VaultAuthCubit {}

class _MockPeople extends MockCubit<ChatGeneralDataListState>
    implements ChatGeneralDataListCubit {}

class _MockLinks extends Mock implements FuzzyLinkHandler {}

const _chatId = '6f1e9b2c-3d4a-4f5b-8c6d-7e8f9a0b1c2d';

FileProcessingData _received(
  String name, {
  FileProcessingFailureType? failure,
  String? keptFileKey,
}) =>
    FileProcessingData(
      keptFileKey: keptFileKey,
      chatId: _chatId,
      chatName: 'Bob',
      inputFilePath: '/received/$name',
      encryptionStartTime: DateTime(2026, 9, 13),
      outputFilePath: failure == null ? '/documents/Bob/$name' : null,
      status: failure == null
          ? FileProcessingStatus.completed
          : FileProcessingStatus.failed,
      failure: failure == null ? null : FileProcessingFailure(type: failure),
    );

/// T-0334: the "Failed to process files" snackbar was gated on a change of
/// the failed list's *length*; the first failure (previous list `null`) and
/// every later single-file batch (length 1 → 1) were silent.
void main() {
  late MockMessageDataRepository mockRepo;
  late MockFuzzyAuthStore authStore;
  late ChatFileInjectorCubit injector;
  late FuzzzyInkLocalizations l10n;

  setUpAll(() {
    registerFallbackValue(
      MessageData(
        id: 0,
        type: MessageType.file,
        chatId: _chatId,
        encryptedMessage: '',
        decryptedMessage: '',
        sentAt: DateTime(2026),
        isSent: false,
      ),
    );
  });

  setUp(() {
    mockRepo = MockMessageDataRepository();
    when(
      () => mockRepo.addMessage(
        any(),
        notifyListeners: any(named: 'notifyListeners'),
      ),
    ).thenAnswer((_) async => 1);

    authStore = MockFuzzyAuthStore();
    whenListen(
      authStore,
      const Stream<FuzzyAuthState>.empty(),
      initialState: const FuzzyAuthState.initial()
          .copyWith(status: AuthStateStatus.authenticated),
    );

    injector = ChatFileInjectorCubit(messageDataRepository: mockRepo);
  });

  tearDown(() => injector.close());

  Future<void> pumpListeners(WidgetTester tester) async {
    final mockService = MockCryptoCoreService();
    await tester.pumpWidget(
      MultiBlocProvider(
        providers: [
          BlocProvider<FileProcessingCubit<FileEncryptionOption>>(
            create: (_) => FileProcessingCubit<FileEncryptionOption>(
              processingOption: const FileEncryptionOption(),
              cryptoCoreService: mockService,
              userFileStore: MockUserFileStore(),
            ),
          ),
          BlocProvider<FileProcessingCubit<FileDecryptionOption>>(
            create: (_) => FileProcessingCubit<FileDecryptionOption>(
              processingOption: const FileDecryptionOption(),
              cryptoCoreService: mockService,
              userFileStore: MockUserFileStore(),
            ),
          ),
          BlocProvider<ChatFileInjectorCubit>.value(value: injector),
          BlocProvider<FuzzyAuthStore>.value(value: authStore),
        ],
        child: MaterialApp(
          navigatorKey: navigatorKey,
          scaffoldMessengerKey: scaffoldMessengerKey,
          localizationsDelegates: FuzzzyInkLocalizations.localizationsDelegates,
          supportedLocales: FuzzzyInkLocalizations.supportedLocales,
          home: const GlobalBlocListeners(
            child: Scaffold(body: Text('chat')),
          ),
        ),
      ),
    );
    l10n = FuzzzyInkLocalizations.of(navigatorKey.currentContext!)!;
  }

  Future<void> inject(
    WidgetTester tester,
    List<FileProcessingData> files,
  ) async {
    await injector.injectProcessedFile(
      processedFiles: files,
      filesAreEncrypted: false,
    );
    await tester.pump();
  }

  Future<void> dismissSnackBar(WidgetTester tester) async {
    scaffoldMessengerKey.currentState!.removeCurrentSnackBar();
    await tester.pumpAndSettle();
  }

  testWidgets(
      'a failed receive shows the snackbar with the file-specific reason, '
      'on the first failure and on the next one', (tester) async {
    await pumpListeners(tester);

    await inject(tester, [
      _received('a.fuzz', failure: FileProcessingFailureType.corrupt),
    ]);
    expect(find.byType(SnackBar), findsOneWidget);
    expect(
      find.textContaining(
        '${l10n.failedToProcessFiles}: [a.fuzz (${l10n.fileCorrupt})]',
      ),
      findsOneWidget,
    );
    await dismissSnackBar(tester);
    expect(find.byType(SnackBar), findsNothing);

    await inject(tester, [
      _received('a.fuzz', failure: FileProcessingFailureType.alreadyUnfuzzed),
    ]);
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.textContaining(l10n.alreadyReceived), findsOneWidget);
    await dismissSnackBar(tester);
  });

  testWidgets('two consecutive failures queue two snackbars', (tester) async {
    await pumpListeners(tester);

    await inject(tester, [
      _received('a.fuzz', failure: FileProcessingFailureType.corrupt),
    ]);
    await inject(tester, [
      _received('b.fuzz', failure: FileProcessingFailureType.tooOld),
    ]);
    expect(find.textContaining(l10n.fileCorrupt), findsOneWidget);

    await dismissSnackBar(tester);
    expect(find.textContaining(l10n.fileTooOld), findsOneWidget);
    await dismissSnackBar(tester);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('a clean batch and an empty batch show nothing', (tester) async {
    await pumpListeners(tester);

    await inject(tester, [_received('ok.bin')]);
    await inject(tester, const []);
    await tester.pump();
    expect(find.byType(SnackBar), findsNothing);
    // A received file's row is written by the receive queue itself, before
    // the core's copy of its key is acknowledged: never a second time here.
    verifyNever(() => mockRepo.addMessage(any(), notifyListeners: true));
  });

  testWidgets('a sent file gets its row from the injector', (tester) async {
    await pumpListeners(tester);

    await injector.injectProcessedFile(
      processedFiles: [_received('sent.bin')],
      filesAreEncrypted: true,
    );
    await tester.pump();
    expect(find.byType(SnackBar), findsNothing);
    verify(() => mockRepo.addMessage(any(), notifyListeners: true)).called(1);
  });

  /// Review finding 2: the messages lie above every page, so while the app is
  /// locked they would show file names on the lock screen.
  group('the app locks in the middle of a batch', () {
    late ManyFilesHarness h;
    late StreamController<FuzzyAuthState> auth;
    final open = const FuzzyAuthState.initial()
        .copyWith(status: AuthStateStatus.authenticated);
    final locked = open.copyWith(status: AuthStateStatus.locked);

    setUp(() {
      h = ManyFilesHarness();
      auth = StreamController<FuzzyAuthState>.broadcast();
      whenListen(authStore, auth.stream, initialState: open);
    });

    tearDown(() async {
      UnfinishedFiles.forget();
      await auth.close();
      await h.dispose();
    });

    Future<void> pump(WidgetTester tester) async {
      final vault = _MockVaultAuthCubit();
      when(vault.lock).thenAnswer((_) async {});
      when(vault.checkVaultStatus).thenAnswer((_) async {});
      final people = _MockPeople();
      when(people.refreshVerification).thenAnswer((_) async {});
      final links = _MockLinks();
      when(() => links.hasPendingPayload).thenReturn(false);
      sl.safeRegisterSingleton<FuzzyLinkHandler>(links);
      addTearDown(() => sl.unregister<FuzzyLinkHandler>());
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<FileProcessingCubit<FileEncryptionOption>>.value(
              value: h.sendQueue,
            ),
            BlocProvider<FileProcessingCubit<FileDecryptionOption>>.value(
              value: h.receiveQueue,
            ),
            BlocProvider<ChatFileInjectorCubit>.value(value: injector),
            BlocProvider<FuzzyAuthStore>.value(value: authStore),
            BlocProvider<VaultAuthCubit>.value(value: vault),
            BlocProvider<ChatGeneralDataListCubit>.value(value: people),
          ],
          child: MaterialApp(
            navigatorKey: navigatorKey,
            scaffoldMessengerKey: scaffoldMessengerKey,
            localizationsDelegates:
                FuzzzyInkLocalizations.localizationsDelegates,
            supportedLocales: FuzzzyInkLocalizations.supportedLocales,
            home: const GlobalBlocListeners(
              child: Scaffold(body: Text('lock screen')),
            ),
          ),
        ),
      );
    }

    Future<void> become(WidgetTester tester, FuzzyAuthState state) async {
      when(() => authStore.state).thenReturn(state);
      auth.add(state);
      await tester.pump();
      await tester.pump();
    }

    testWidgets(
        'no file is named on the lock screen; after the unlock the number is '
        'said once', (tester) async {
      await pump(tester);
      final running = h.jobs['divorce 1.pdf'] = HandJob();
      late LockFlowCubit flow;
      await tester.runAsync(() async {
        flow = h.lockFlow(LockTarget.person(nino));
        await flow.addFiles([
          for (var i = 1; i <= 4; i++) h.own('divorce $i.pdf'),
        ]);
        await flow.lock();
        await until(() => h.started.length == 1);
        await Future<void>.delayed(const Duration(milliseconds: 20));
      });

      await become(tester, locked);
      await tester.runAsync(() async {
        // The page goes, and the running file fails after all.
        await flow.close();
        running.fail(CryptoCoreFailureType.io);
        await until(() => h.sendQueue.state.currentProcessingFile == null);
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle();
      expect(h.started, ['divorce 1.pdf']);
      expect(find.byType(SnackBar), findsNothing);
      expect(find.textContaining('divorce'), findsNothing);

      await become(tester, open);
      expect(
        find.text('The app locked before 4 files were done. Choose them '
            'again.'),
        findsOneWidget,
      );
      await dismissSnackBar(tester);
      await become(tester, locked);
      await become(tester, open);
      expect(find.byType(SnackBar), findsNothing);
    });

    testWidgets('a file kept in the history while locked counts as done',
        (tester) async {
      await pump(tester);
      await become(tester, locked);
      await injector.injectProcessedFile(
        processedFiles: [
          _received('a.pdf', failure: FileProcessingFailureType.corrupt),
          _received(
            'b.pdf',
            failure: FileProcessingFailureType.keptInHistory,
            keptFileKey: 'a2V5',
          ),
        ],
        filesAreEncrypted: false,
      );
      await tester.pump();
      expect(UnfinishedFiles.takeAtUnlock(), 1);
    });

    testWidgets('a message that names a file goes when the app locks',
        (tester) async {
      await pump(tester);
      // One shown, one waiting behind it.
      for (final name in ['divorce.pdf', 'divorce too.pdf']) {
        await injector.injectProcessedFile(
          processedFiles: [
            _received(name, failure: FileProcessingFailureType.corrupt),
          ],
          filesAreEncrypted: false,
        );
        await tester.pump();
      }
      l10n = FuzzzyInkLocalizations.of(navigatorKey.currentContext!)!;
      expect(find.textContaining('divorce.pdf'), findsOneWidget);
      await become(tester, locked);
      expect(find.textContaining('divorce'), findsNothing);
      await tester.pumpAndSettle();
      expect(find.byType(SnackBar), findsNothing);
    });
  });
}
