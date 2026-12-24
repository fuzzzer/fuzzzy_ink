import 'dart:io';
import 'dart:ui' as ui;

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:fuzzzy_ui_kit/fuzzzy_ui_kit.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:mocktail/mocktail.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../../helpers/access_harness.dart' hide MockVaultRepository;
import '../../../helpers/people_harness.dart';

class _MockLock extends MockCubit<LockFlowState> implements LockFlowCubit {}

class _MockOpen extends MockCubit<OpenFlowState> implements OpenFlowCubit {}

class _MockSetup extends MockCubit<MasterPasswordSetupState>
    implements MasterPasswordSetupCubit {}

class _MockCore extends Mock implements CryptoCoreService {}

class _MockSafeItems extends Mock implements VaultRepository {}

/// The app's main screens in German, Spanish, French, Italian and
/// Portuguese, on a 320 px phone with larger text and the app's own fonts:
/// nothing overflows and no word is broken in the middle.
///
/// `INK_FIT_SHOTS=<folder>` also saves each screen as a picture, and
/// `INK_FIT_LANGS=en,ka` runs other languages.
void main() {
  final languages =
      (Platform.environment['INK_FIT_LANGS'] ?? 'de,es,fr,it,pt').split(',');
  final shots = Platform.environment['INK_FIT_SHOTS'];
  const phone = Size(320, 640);
  const textScale = 1.3;

  final tamar = personChat(name: 'Tamar');
  final waiting = personChat(
    name: 'Tamar',
    status: ChatSetupStatus.invited,
  );

  setUpAll(() async {
    registerFallbackValue(BiometricScope.chat);
    registerFallbackValue(AutoLockSettings.standard);
    registerFallbackValue(const OpenPastedText(''));
    // Icons, so the pictures look like the app.
    final icons = File(
      '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/'
      'material_fonts/MaterialIcons-Regular.otf',
    );
    if (icons.existsSync()) {
      final bytes = icons.readAsBytesSync();
      await (FontLoader('MaterialIcons')
            ..addFont(Future.value(ByteData.sublistView(bytes))))
          .load();
    }
  });

  /// The words cut in the middle by a line break, and the texts cut short.
  List<String> brokenTexts(WidgetTester tester) {
    final broken = <String>[];
    void visit(RenderObject object) {
      if (object is RenderParagraph && object.hasSize) {
        final text = object.text.toPlainText(includeSemanticsLabels: false);
        for (final word
            in RegExp(r'[\p{L}\p{M}]{2,}', unicode: true).allMatches(text)) {
          final tops = object
              .getBoxesForSelection(
                TextSelection(baseOffset: word.start, extentOffset: word.end),
              )
              .map((box) => box.top.round())
              .toSet();
          if (tops.length > 1) broken.add('"${word[0]}" in "$text"');
        }
        if (object.didExceedMaxLines) broken.add('cut short: "$text"');
      }
      object.visitChildren(visit);
    }

    tester.binding.renderViews.forEach(visit);
    return broken;
  }

  Future<void> check(WidgetTester tester, String code, String screen) async {
    await tester.pump(const Duration(milliseconds: 600));
    // The app's fonts come from its bundle; measure with them, not with the
    // test font.
    await tester.runAsync(GoogleFonts.pendingFonts);
    await tester.pump(const Duration(milliseconds: 600));
    if (shots != null) {
      final view = tester.binding.renderViews.first;
      await tester.runAsync(() async {
        // The picture of the whole screen.
        // ignore: invalid_use_of_protected_member
        final layer = view.layer! as OffsetLayer;
        final image = await layer.toImage(
          Offset.zero & tester.view.physicalSize,
          pixelRatio: 2 / tester.view.devicePixelRatio,
        );
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        File('$shots/$code/$screen.png')
          ..parent.createSync(recursive: true)
          ..writeAsBytesSync(bytes!.buffer.asUint8List());
      });
    }
    expect(tester.takeException(), isNull, reason: '$code $screen');
    expect(brokenTexts(tester), isEmpty, reason: '$code $screen');
  }

  void onPhone(WidgetTester tester, [Size size = phone]) {
    tester.view.physicalSize = size * tester.view.devicePixelRatio;
    addTearDown(tester.view.resetPhysicalSize);
  }

  for (final code in languages) {
    final locale = Locale(code);
    final l10n = lookupFuzzzyInkLocalizations(locale);

    group('$code: first run, lock screen and settings', () {
      late AccessHarness harness;

      setUp(() async {
        harness = AccessHarness();
        sl
          ..safeRegisterSingleton<CryptoCoreService>(_MockCore())
          ..safeRegisterSingleton<PackageInfo>(
            PackageInfo(
              appName: 'Fuzzzy Ink',
              packageName: 'com.fuzzzycore.ink',
              version: '1.1.0',
              buildNumber: '2',
            ),
          );
      });

      tearDown(() async {
        await harness.tearDown();
        await sl.unregister<CryptoCoreService>();
        await sl.unregister<PackageInfo>();
      });

      Future<void> pump(
        WidgetTester tester,
        Widget page, {
        Size size = phone,
        AuthStateStatus status = AuthStateStatus.authenticated,
      }) async {
        await harness.setUp(
          auth: const FuzzyAuthState.initial().copyWith(status: status),
        );
        await harness.pump(
          tester,
          page,
          locale: locale,
          surface: size,
          textScale: textScale,
        );
      }

      testWidgets('welcome and how it works', (tester) async {
        await pump(tester, const OnboardingPage());
        await check(tester, code, 'welcome');
        await tester.tap(find.text(l10n.accessStart));
        await tester.pumpAndSettle();
        await check(tester, code, 'how-it-works-first');
      });

      for (final (name, state) in [
        (
          'password',
          const MasterPasswordSetupState(quickUnlockAvailable: true),
        ),
        (
          'recovery-key',
          MasterPasswordSetupState(
            step: MasterPasswordSetupStep.recoveryKey,
            status: StateStatus.success,
            recoveryKey: 'ABCD-EFGH-JKLM-NPQR-STUV-WXYZ-2345-6789',
            recoveryWrap: Uint8List(1),
            recoveryLock: Uint8List(1),
            quickUnlockAvailable: true,
          ),
        ),
        (
          'quick-unlock',
          const MasterPasswordSetupState(
            step: MasterPasswordSetupStep.quickUnlock,
            status: StateStatus.success,
            quickUnlockAvailable: true,
          ),
        ),
        (
          'ready',
          const MasterPasswordSetupState(
            step: MasterPasswordSetupStep.ready,
            status: StateStatus.success,
          ),
        ),
      ]) {
        testWidgets('setup: $name', (tester) async {
          final cubit = _MockSetup();
          whenListen(
            cubit,
            const Stream<MasterPasswordSetupState>.empty(),
            initialState: state,
          );
          await pump(
            tester,
            BlocProvider<MasterPasswordSetupCubit>.value(
              value: cubit,
              child: MasterPasswordSetupView(export: FakeRecoveryKeyExport()),
            ),
            status: AuthStateStatus.setupRequired,
          );
          await check(tester, code, 'setup-$name');
        });
      }

      testWidgets('lock screen', (tester) async {
        await pump(
          tester,
          ChatUnlockPage(pendingLink: ValueNotifier(null)),
          status: AuthStateStatus.locked,
        );
        await check(tester, code, 'lock-screen');
      });

      for (final (name, page) in [
        ('settings', const SettingsPage()),
        ('change-password', const ChangeMasterPasswordPage()),
        ('safe-opens-with', const SafeOpensWithPage()),
        (
          'new-recovery-key',
          NewRecoveryKeyPage(export: FakeRecoveryKeyExport())
        ),
        ('how-it-works', const HowItWorksPage()),
        ('legal', const LegalLinksPage()),
        ('about-encryption', const AboutEncryptionPage()),
      ]) {
        // Tall too: rows further down are built only when they are in view.
        for (final height in [640.0, 3600.0]) {
          testWidgets('$name, $height high', (tester) async {
            await pump(tester, page, size: Size(320, height));
            await check(tester, code, '$name-${height.toInt()}');
          });
        }
      }
    });

    group('$code: people', () {
      Future<void> pump(
        WidgetTester tester,
        Widget page, {
        MockChatGeneralDataListCubit? list,
        Size size = phone,
      }) async {
        onPhone(tester, size);
        await pumpPeople(
          tester,
          page,
          chatList: list ?? chatListOf([tamar]),
          locale: locale,
          textScale: textScale,
          extraStubs: [
            AppRouter.chatVerifyNumber,
            AppRouter.chatAccept,
            AppRouter.lockWithPassword,
          ],
        );
      }

      for (final (name, list) in [
        ('home', chatListOf([tamar], unverified: {tamar.chatId})),
        ('home-waiting', chatListOf([waiting])),
        ('home-empty', chatListOf([])),
      ]) {
        testWidgets(name, (tester) async {
          await pump(tester, const Scaffold(body: HomePage()), list: list);
          await check(tester, code, name);
        });
      }

      for (final (name, chat, state) in [
        ('person', tamar, PqChatState.protected),
        ('person-not-protected', tamar, PqChatState.partnerNotReady),
        ('person-upgrading', tamar, PqChatState.upgrading),
        ('person-waiting', waiting, PqChatState.partnerNotReady),
      ]) {
        testWidgets(name, (tester) async {
          final history = MockConnectedChatCubit();
          when(history.reloadMessages).thenAnswer((_) async {});
          when(history.loadOlderMessages).thenAnswer((_) async {});
          MessageData row(int id, MessageType type, {required bool isSent}) =>
              MessageData(
                id: id,
                chatId: peopleChatId,
                type: type,
                encryptedMessage: type.isFile ? 'files/lease.pdf.fuzz' : 'Aw',
                decryptedMessage: type.isFile ? 'files/lease.pdf.fuzz' : 'x',
                sentAt: DateTime(2026, 10, 26, 9, id),
                isSent: isSent,
              );
          whenListen(
            history,
            const Stream<ConnectedChatState>.empty(),
            initialState: ConnectedChatState(
              status: StateStatus.success,
              messages: [
                row(4, MessageType.text, isSent: true),
                row(3, MessageType.text, isSent: false),
                row(2, MessageType.file, isSent: true),
                row(1, MessageType.file, isSent: false),
              ],
              hasFetchedAllMessages: true,
            ),
          );
          await pump(
            tester,
            BlocProvider<ConnectedChatCubit>.value(
              value: history,
              child: ProvidedPersonPage(
                chatId: chat.chatId,
                fileSizeOf: (_) async => 3250000,
              ),
            ),
            list: chatListOf(
              [chat],
              unverified: {chat.chatId},
              protection: {chat.chatId: pqStatusOf(state)},
            ),
            size: const Size(320, 1200),
          );
          await check(tester, code, name);
        });
      }

      testWidgets('invite: the name', (tester) async {
        final cubit = MockChatCreationCubit();
        whenListen(
          cubit,
          const Stream<ChatCreationState>.empty(),
          initialState: const ChatCreationState(status: StateStatus.initial),
        );
        await pump(
          tester,
          BlocProvider<ChatCreationCubit>.value(
            value: cubit,
            child: const ProvidedChatCreationPage(),
          ),
        );
        await check(tester, code, 'invite-name');
      });

      testWidgets('invite: send it', (tester) async {
        final reader = MockInvitationReaderCubit();
        final handshake = MockHandshakeCubit();
        whenListen(
          reader,
          const Stream<InvitationReaderState>.empty(),
          initialState: const InvitationReaderState(
            status: StateStatus.success,
            invitation:
                CryptoCoreInvitation(chatId: peopleChatId, content: 'Fuzz/i'),
          ),
        );
        whenListen(
          handshake,
          const Stream<HandshakeState>.empty(),
          initialState: const HandshakeState(status: StateStatus.initial),
        );
        await pump(
          tester,
          MultiBlocProvider(
            providers: [
              BlocProvider<InvitationReaderCubit>.value(value: reader),
              BlocProvider<HandshakeCubit>.value(value: handshake),
            ],
            child: ProvidedChatInvitationPage(
              payload: ChatInvitationPagePayload(
                chatName: 'Tamar',
                chatId: peopleChatId,
                justMade: true,
              ),
            ),
          ),
        );
        await check(tester, code, 'invite-send');
      });

      testWidgets('got an invite', (tester) async {
        final cubit = MockInvitationAcceptanceCubit();
        whenListen(
          cubit,
          const Stream<InvitationAcceptanceState>.empty(),
          initialState:
              const InvitationAcceptanceState(status: StateStatus.initial),
        );
        await pump(
          tester,
          BlocProvider<InvitationAcceptanceCubit>.value(
            value: cubit,
            child: const ProvidedInvitationAcceptancePage(),
          ),
        );
        await check(tester, code, 'got-invite');
      });

      testWidgets('send the acceptance', (tester) async {
        final reader = MockAcceptanceReaderCubit();
        whenListen(
          reader,
          const Stream<AcceptanceReaderState>.empty(),
          initialState: const AcceptanceReaderState(
            status: StateStatus.success,
            acceptance:
                CryptoCoreAcceptance(chatId: peopleChatId, content: 'Fuzz/r'),
          ),
        );
        await pump(
          tester,
          BlocProvider<AcceptanceReaderCubit>.value(
            value: reader,
            child: ProvidedAcceptanceExportPage(
              payload: AcceptanceExportPagePayload(
                chatGeneralData: tamar,
                hasBackButton: false,
              ),
            ),
          ),
        );
        await check(tester, code, 'send-acceptance');
      });

      testWidgets('connected, checked, accepted twice', (tester) async {
        for (final (name, page) in [
          ('connected', PersonConnectedPage(chat: tamar)),
          ('checked', PersonCheckedPage(chat: tamar)),
          ('accepted-twice', AnsweredTwicePage(chat: tamar)),
        ]) {
          await pump(tester, page);
          await check(tester, code, name);
          await tester.pumpWidget(const SizedBox());
        }
      });

      for (final (name, version, pictures) in [
        ('numbers-v1', 1, null),
        ('numbers-v3', 3, null),
        ('pictures', 3, SafetyPicturesStatus.ready),
        ('pictures-waiting', 3, SafetyPicturesStatus.waitingForFirstMessage),
      ]) {
        testWidgets(name, (tester) async {
          final cubit = MockSafetyNumberCubit();
          when(cubit.load).thenAnswer((_) async {});
          whenListen(
            cubit,
            const Stream<SafetyNumberState>.empty(),
            initialState: SafetyNumberState(
              status: StateStatus.success,
              safetyNumber: SafetyNumber(
                version: version,
                digits: '12345 67890 11111 22222 33333 44444 '
                    '55555 66666 77777 88888 99999 00000',
              ),
              safetyPictures: pictures == null
                  ? null
                  : SafetyPictures(
                      version: 4,
                      status: pictures,
                      indices: Uint8List.fromList(
                        pictures == SafetyPicturesStatus.ready
                            ? const [234, 131, 133, 2]
                            : const [],
                      ),
                    ),
            ),
          );
          await pump(
            tester,
            BlocProvider<SafetyNumberCubit>.value(
              value: cubit,
              child: pictures == null
                  ? ProvidedSafetyNumberPage(chatGeneralData: tamar)
                  : ProvidedSafetyPicturesPage(chatGeneralData: tamar),
            ),
          );
          await check(tester, code, name);
        });
      }
    });

    group('$code: lock and open', () {
      setUp(
        () => sl.safeRegisterSingleton<PasswordStrengthService>(
          PasswordStrengthService(),
        ),
      );
      tearDown(() => sl.unregister<PasswordStrengthService>());

      for (final (name, chat, state) in [
        ('lock-message', tamar, const LockFlowState()),
        ('lock-file', tamar, const LockFlowState(kind: LockKind.file)),
        ('lock-password', null, const LockFlowState()),
        (
          'locked',
          tamar,
          const LockFlowState(
            phase: LockPhase.locked,
            item: LockedItem(lockedText: 'Fuzz/RlVaWgEDAAMB', historyRowId: 4),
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
            surface: phone,
            textScale: textScale,
          );
          await check(tester, code, name);
        });
      }

      for (final (name, state) in [
        ('open', const OpenFlowState()),
        (
          'open-link',
          OpenFlowState(
            phase: OpenPhase.confirmMessage,
            chat: tamar,
            pendingMessage: 'Fuzz/AwEC',
          ),
        ),
        (
          'open-password',
          const OpenFlowState(
            phase: OpenPhase.password,
            pendingPassword: PendingPasswordItem.text('Fuzz/BQ'),
          ),
        ),
        (
          'opened',
          OpenFlowState(
            phase: OpenPhase.openedText,
            chat: tamar,
            openedText: 'see you at 6',
            historyRowId: 3,
          ),
        ),
        for (final problem in OpenProblem.values)
          (
            'problem-${problem.name}',
            OpenFlowState(
              phase: OpenPhase.problem,
              problem: problem,
              chat: tamar,
            ),
          ),
      ]) {
        testWidgets(name, (tester) async {
          final cubit = _MockOpen();
          when(() => cubit.state).thenReturn(state);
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
          await check(tester, code, name);
        });
      }
    });

    group('$code: My safe', () {
      testWidgets('locked, both ways to open it', (tester) async {
        sl.safeRegisterSingleton<PasswordStrengthService>(
          PasswordStrengthService(),
        );
        addTearDown(() => sl.unregister<PasswordStrengthService>());
        final cubit = MockVaultAuthCubit();
        when(cubit.lockoutRemaining).thenAnswer((_) async => Duration.zero);
        whenListen(
          cubit,
          const Stream<VaultAuthState>.empty(),
          initialState: const VaultAuthState(
            status: StateStatus.success,
            authState: VaultAuthEnum.locked,
          ),
        );
        final auth = MockFuzzyAuthStore();
        whenListen(
          auth,
          const Stream<FuzzyAuthState>.empty(),
          initialState: const FuzzyAuthState.initial(),
        );
        await pumpRedesign(
          tester,
          MultiBlocProvider(
            providers: [
              BlocProvider<VaultAuthCubit>.value(value: cubit),
              BlocProvider<FuzzyAuthStore>.value(value: auth),
            ],
            child: const VaultUnlockPage(),
          ),
          locale: locale,
          surface: phone,
          textScale: textScale,
        );
        await check(tester, code, 'safe-locked');
      });

      for (final isEmpty in [false, true]) {
        testWidgets('open, empty $isEmpty', (tester) async {
          final harness = AccessHarness();
          final repository = _MockSafeItems();
          VaultItemMetadata item(String id, String title, VaultItemType type) =>
              VaultItemMetadata(
                id: id,
                title: title,
                type: type,
                groupId: VaultGroupData.generalGroupId,
                tags: const [],
                isFavorite: false,
                hasCustomPassword: false,
                createdAt: DateTime(2026),
                updatedAt: DateTime(2026),
                contentVersion: 1,
              );
          when(() => repository.vaultDataUpdates)
              .thenAnswer((_) => const Stream.empty());
          when(repository.getAllItems).thenAnswer(
            (_) async => VaultSuccess([
              if (!isEmpty) ...[
                item('p1', 'Bank', VaultItemType.password),
                item('n1', 'Passport', VaultItemType.note),
              ],
            ]),
          );
          when(repository.getAllGroups)
              .thenAnswer((_) async => const VaultSuccess([]));
          await harness.setUp();
          await sl.unregister<VaultRepository>();
          sl.safeRegisterSingleton<VaultRepository>(repository);
          addTearDown(harness.tearDown);
          final auth = MockVaultAuthCubit();
          whenListen(
            auth,
            const Stream<VaultAuthState>.empty(),
            initialState: const VaultAuthState(
              status: StateStatus.success,
              authState: VaultAuthEnum.unlocked,
            ),
          );
          await pumpRedesign(
            tester,
            MultiBlocProvider(
              providers: [
                BlocProvider<VaultAuthCubit>.value(value: auth),
                BlocProvider(
                  create: (_) => VaultItemsCubit(vaultRepository: repository),
                ),
                BlocProvider(
                  create: (_) => VaultGroupsCubit(vaultRepository: repository),
                ),
                BlocProvider(
                  create: (_) => VaultSearchCubit(vaultRepository: repository),
                ),
              ],
              child: const VaultHomePage(),
            ),
            locale: locale,
            surface: phone,
            textScale: textScale,
          );
          await check(tester, code, isEmpty ? 'safe-empty' : 'safe-open');
        });
      }
    });

    testWidgets('$code: the three tabs', (tester) async {
      final harness = AccessHarness();
      await harness.setUp();
      addTearDown(harness.tearDown);
      onPhone(tester);
      final router = GoRouter(
        initialLocation: AppRouter.home,
        routes: [
          StatefulShellRoute(
            builder: (_, __, shell) => MainShellPage(
              preferencesService: sl.get<PreferencesService>(),
              navigationShell: shell,
            ),
            navigatorContainerBuilder: MainShellPage.tabStack,
            branches: [
              for (final path in [
                AppRouter.home,
                AppRouter.vaultHome,
                AppRouter.settings,
              ])
                StatefulShellBranch(
                  routes: [
                    GoRoute(path: path, builder: (_, __) => const SizedBox()),
                  ],
                ),
            ],
          ),
        ],
      );
      addTearDown(router.dispose);
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider<VaultAuthCubit>.value(value: harness.vault),
            BlocProvider<ChatGeneralDataListCubit>.value(
              value: chatListOf([]),
            ),
            BlocProvider<FuzzyAuthStore>.value(value: harness.authStore),
          ],
          child: MaterialApp.router(
            theme: FuzzzyTheme.build(inkPack, FuzzzySkin.night),
            locale: locale,
            localizationsDelegates:
                FuzzzyInkLocalizations.localizationsDelegates,
            supportedLocales: FuzzzyInkLocalizations.supportedLocales,
            routerConfig: router,
            builder: (context, app) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: const TextScaler.linear(textScale)),
              child: app!,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await check(tester, code, 'tabs');
    });
  }
}
