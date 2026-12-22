import 'dart:async';
import 'dart:typed_data';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/lib.dart';
import 'package:mocktail/mocktail.dart';

import '../../../../helpers/kept_results.dart';

// ---------------------------------------------------------------------------
// Mocks
// ---------------------------------------------------------------------------

class MockCryptoCoreService extends Mock implements CryptoCoreService {}

class MockChatGeneralDataListRepository extends Mock
    implements ChatGeneralDataListRepository {}

class MockMessageDataRepository extends Mock implements MessageDataRepository {}

class MockUserFileStore extends Mock implements UserFileStore {}

const _chatId = '6f1e9b2c-3d4a-4f5b-8c6d-7e8f9a0b1c2d';
const _invitation = CryptoCoreInvitation(chatId: _chatId, content: 'Fuzz/inv');
const _acceptance = CryptoCoreAcceptance(chatId: _chatId, content: 'Fuzz/acc');

final _invitedChat = ChatGeneralData(
  chatId: _chatId,
  chatName: 'Alice',
  setupStatus: ChatSetupStatus.invited,
  didAcceptInvitation: false,
);

/// A message repository whose history adds nothing while the test runs.
MockMessageDataRepository _quietMessages() {
  final messages = MockMessageDataRepository();
  when(() => messages.newMessageUpdates)
      .thenAnswer((_) => const Stream.empty());
  return messages;
}

const _notReady = PqStatus(
  state: PqChatState.partnerNotReady,
  fromStart: false,
  refusesClassical: false,
  epoch: 0,
  checked: false,
);
const _sending = PqStatus(
  state: PqChatState.sendingProtected,
  fromStart: false,
  refusesClassical: false,
  epoch: 1,
  checked: false,
);
const _upgraded = PqStatus(
  state: PqChatState.protected,
  fromStart: false,
  refusesClassical: true,
  epoch: 1,
  checked: false,
);
const _born = PqStatus(
  state: PqChatState.protected,
  fromStart: true,
  refusesClassical: true,
  epoch: 1,
  checked: false,
);

void main() {
  late MockCryptoCoreService mockService;
  late MockChatGeneralDataListRepository mockChatRepo;

  setUpAll(() {
    registerFallbackValue(_invitedChat);
  });

  setUp(() {
    mockService = MockCryptoCoreService();
    stubKeptCore(mockService);
    mockChatRepo = MockChatGeneralDataListRepository();
    when(() => mockChatRepo.getChatByName(any())).thenAnswer((_) async => null);
    when(() => mockChatRepo.getChatById(any())).thenAnswer((_) async => null);
    when(() => mockChatRepo.addChat(any())).thenAnswer((_) async {});
    when(() => mockChatRepo.updateChat(any())).thenAnswer((_) async {});
    when(() => mockChatRepo.deleteChat(any())).thenAnswer((_) async {});
    when(() => mockChatRepo.rememberPairedAcceptance(any(), any()))
        .thenAnswer((_) async {});
    when(() => mockChatRepo.isPairedAcceptance(any(), any()))
        .thenAnswer((_) async => false);
  });

  PendingWorkRepository pendingWork() => PendingWorkRepository(
        cryptoCoreService: mockService,
        messageDataRepository: MockMessageDataRepository(),
        chatRepository: mockChatRepo,
        userFileStore: MockUserFileStore(),
      );

  // -----------------------------------------------------------------------
  // ChatCreationCubit
  // -----------------------------------------------------------------------
  group('ChatCreationCubit', () {
    ChatCreationCubit build() => ChatCreationCubit(
          pendingWork: pendingWork(),
          chatGeneralDataListRepository: mockChatRepo,
        );

    blocTest<ChatCreationCubit, ChatCreationState>(
      'creates the invitation on the core, then the chat record',
      setUp: () {
        when(() => mockService.createInvitation(any())).thenAnswer(
          (invocation) async => CryptoCoreSuccess(
            CryptoCoreInvitation(
              chatId: invocation.positionalArguments.first as String,
              content: 'Fuzz/inv',
            ),
          ),
        );
      },
      build: build,
      act: (cubit) => cubit.createChat(chatName: 'Alice'),
      expect: () => [
        isA<ChatCreationState>()
            .having((s) => s.status, 'status', StateStatus.loading),
        isA<ChatCreationState>()
            .having((s) => s.status, 'status', StateStatus.success)
            .having((s) => s.chatId, 'chatId', isNotNull)
            .having(
              (s) => s.generatedChatInvitation?.content,
              'invitation',
              'Fuzz/inv',
            ),
      ],
      verify: (cubit) {
        final chatId = cubit.state.chatId!;
        expect(cubit.state.generatedChatInvitation?.chatId, chatId);
        verifyInOrder([
          () => mockService.createInvitation(chatId),
          () => mockChatRepo.addChat(
                any(
                  that: isA<ChatGeneralData>()
                      .having((c) => c.chatId, 'chatId', chatId)
                      .having(
                        (c) => c.setupStatus,
                        'setupStatus',
                        ChatSetupStatus.invited,
                      ),
                ),
              ),
        ]);
      },
    );

    blocTest<ChatCreationCubit, ChatCreationState>(
      'a core failure is unknown and no chat record is written',
      setUp: () {
        when(() => mockService.createInvitation(any())).thenAnswer(
          (_) async =>
              const CryptoCoreFailure(CryptoCoreFailureType.storeLocked),
        );
      },
      build: build,
      act: (cubit) => cubit.createChat(chatName: 'Alice'),
      expect: () => [
        isA<ChatCreationState>()
            .having((s) => s.status, 'status', StateStatus.loading),
        isA<ChatCreationState>()
            .having((s) => s.status, 'status', StateStatus.failed)
            .having(
              (s) => s.failure?.type,
              'failure',
              ChatCreationFailureType.unknown,
            ),
      ],
      verify: (_) => verifyNever(() => mockChatRepo.addChat(any())),
    );

    blocTest<ChatCreationCubit, ChatCreationState>(
      'a chat record that cannot be written takes the new core state with it',
      setUp: () {
        when(() => mockService.createInvitation(any())).thenAnswer(
          (invocation) async => CryptoCoreSuccess(
            CryptoCoreInvitation(
              chatId: invocation.positionalArguments.first as String,
              content: 'Fuzz/inv',
            ),
          ),
        );
        when(() => mockChatRepo.addChat(any()))
            .thenThrow(StateError('database is full'));
        when(() => mockService.deleteChat(any()))
            .thenAnswer((_) async => const CryptoCoreSuccess<void>(null));
      },
      build: build,
      act: (cubit) => cubit.createChat(chatName: 'Alice'),
      expect: () => [
        isA<ChatCreationState>()
            .having((s) => s.status, 'status', StateStatus.loading),
        isA<ChatCreationState>()
            .having((s) => s.status, 'status', StateStatus.failed),
      ],
      verify: (_) {
        final chatId = verify(() => mockService.createInvitation(captureAny()))
            .captured
            .single as String;
        verify(() => mockService.deleteChat(chatId)).called(1);
      },
    );

    blocTest<ChatCreationCubit, ChatCreationState>(
      'an existing name never reaches the core',
      setUp: () {
        when(() => mockChatRepo.getChatByName('Alice'))
            .thenAnswer((_) async => _invitedChat);
      },
      build: build,
      act: (cubit) => cubit.createChat(chatName: 'Alice'),
      expect: () => [
        isA<ChatCreationState>()
            .having((s) => s.status, 'status', StateStatus.loading),
        isA<ChatCreationState>()
            .having((s) => s.status, 'status', StateStatus.failed)
            .having(
              (s) => s.failure?.type,
              'failure',
              ChatCreationFailureType.existingName,
            ),
      ],
      verify: (_) => verifyNever(() => mockService.createInvitation(any())),
    );
  });

  // -----------------------------------------------------------------------
  // InvitationReaderCubit / AcceptanceReaderCubit
  // -----------------------------------------------------------------------
  group('InvitationReaderCubit', () {
    blocTest<InvitationReaderCubit, InvitationReaderState>(
      're-displays the current invitation',
      setUp: () {
        when(() => mockService.currentInvitation(_chatId))
            .thenAnswer((_) async => const CryptoCoreSuccess(_invitation));
      },
      build: () => InvitationReaderCubit(cryptoCoreService: mockService),
      act: (cubit) => cubit.generateInvitation(chatId: _chatId),
      expect: () => [
        isA<InvitationReaderState>()
            .having((s) => s.status, 'status', StateStatus.loading),
        isA<InvitationReaderState>()
            .having((s) => s.status, 'status', StateStatus.success)
            .having((s) => s.invitation?.content, 'content', 'Fuzz/inv'),
      ],
    );

    blocTest<InvitationReaderCubit, InvitationReaderState>(
      'an unknown chat fails with the default failure',
      setUp: () {
        when(() => mockService.currentInvitation(_chatId)).thenAnswer(
          (_) async =>
              const CryptoCoreFailure(CryptoCoreFailureType.unknownChat),
        );
      },
      build: () => InvitationReaderCubit(cryptoCoreService: mockService),
      act: (cubit) => cubit.generateInvitation(chatId: _chatId),
      expect: () => [
        isA<InvitationReaderState>()
            .having((s) => s.status, 'status', StateStatus.loading),
        isA<InvitationReaderState>()
            .having((s) => s.status, 'status', StateStatus.failed)
            .having((s) => s.failure, 'failure', isNotNull),
      ],
    );
  });

  group('AcceptanceReaderCubit', () {
    blocTest<AcceptanceReaderCubit, AcceptanceReaderState>(
      're-displays the current acceptance',
      setUp: () {
        when(() => mockService.currentAcceptance(_chatId))
            .thenAnswer((_) async => const CryptoCoreSuccess(_acceptance));
      },
      build: () => AcceptanceReaderCubit(cryptoCoreService: mockService),
      act: (cubit) => cubit.generateAcceptance(chatId: _chatId),
      expect: () => [
        isA<AcceptanceReaderState>()
            .having((s) => s.status, 'status', StateStatus.loading),
        isA<AcceptanceReaderState>()
            .having((s) => s.status, 'status', StateStatus.success)
            .having((s) => s.acceptance?.content, 'content', 'Fuzz/acc'),
      ],
    );

    blocTest<AcceptanceReaderCubit, AcceptanceReaderState>(
      'a locked store fails with the default failure',
      setUp: () {
        when(() => mockService.currentAcceptance(_chatId)).thenAnswer(
          (_) async =>
              const CryptoCoreFailure(CryptoCoreFailureType.storeLocked),
        );
      },
      build: () => AcceptanceReaderCubit(cryptoCoreService: mockService),
      act: (cubit) => cubit.generateAcceptance(chatId: _chatId),
      expect: () => [
        isA<AcceptanceReaderState>()
            .having((s) => s.status, 'status', StateStatus.loading),
        isA<AcceptanceReaderState>()
            .having((s) => s.status, 'status', StateStatus.failed)
            .having((s) => s.failure, 'failure', isNotNull),
      ],
    );
  });

  // -----------------------------------------------------------------------
  // InvitationAcceptanceCubit
  // -----------------------------------------------------------------------
  group('InvitationAcceptanceCubit', () {
    InvitationAcceptanceCubit build() => InvitationAcceptanceCubit(
          chatGeneralDataListRepository: mockChatRepo,
          cryptoCoreService: mockService,
        );

    setUp(() {
      when(() => mockService.peekChatId('Fuzz/inv'))
          .thenReturn(const CryptoCoreSuccess(_chatId));
      when(() => mockService.invitationCarriesPictures(any()))
          .thenReturn(const CryptoCoreSuccess(true));
      when(() => mockService.invitationIsProtected(any()))
          .thenReturn(const CryptoCoreSuccess(true));
      when(() => mockService.deleteChat(_chatId))
          .thenAnswer((_) async => const CryptoCoreSuccess(null));
    });

    group('checkInvitation reads an invite without accepting it', () {
      test('a good invite from someone new', () async {
        expect(await build().checkInvitation('Fuzz/inv'), InvitationCheck.good);
        verifyNever(
          () => mockService.acceptInvitation(
            chatId: any(named: 'chatId'),
            invitation: any(named: 'invitation'),
          ),
        );
        verifyNever(() => mockChatRepo.addChat(any()));
      });

      test('a good invite from an older Fuzzzy Ink says so', () async {
        when(() => mockService.invitationCarriesPictures('Fuzz/inv'))
            .thenReturn(const CryptoCoreSuccess(false));
        expect(
          await build().checkInvitation('Fuzz/inv'),
          InvitationCheck.goodFromOlderApp,
        );
      });

      test(
          'an invite from an older Fuzzzy Ink without quantum protection '
          'says so', () async {
        when(() => mockService.invitationIsProtected('Fuzz/inv'))
            .thenReturn(const CryptoCoreSuccess(false));
        expect(
          await build().checkInvitation('Fuzz/inv'),
          InvitationCheck.goodNotProtected,
        );
      });

      test('an invite whose protection cannot be read is still good', () async {
        when(() => mockService.invitationIsProtected('Fuzz/inv')).thenReturn(
          const CryptoCoreFailure(CryptoCoreFailureType.unsupportedFormat),
        );
        expect(await build().checkInvitation('Fuzz/inv'), InvitationCheck.good);
      });

      test('an invite this phone made is its own', () async {
        when(() => mockChatRepo.getChatById(_chatId))
            .thenAnswer((_) async => _invitedChat);
        expect(
          await build().checkInvitation('Fuzz/inv'),
          InvitationCheck.ownInvitation,
        );
      });

      test('an invite this phone accepted is already connected', () async {
        when(() => mockChatRepo.getChatById(_chatId)).thenAnswer(
          (_) async => _invitedChat.copyWith(
            setupStatus: ChatSetupStatus.connected,
            didAcceptInvitation: true,
          ),
        );
        expect(
          await build().checkInvitation('Fuzz/inv'),
          InvitationCheck.alreadyConnected,
        );
      });

      for (final type in [
        CryptoCoreFailureType.unsupportedFormat,
        CryptoCoreFailureType.corrupt,
      ]) {
        test('an unreadable invite ($type) is damaged', () async {
          when(() => mockService.peekChatId('Fuzz/bad'))
              .thenReturn(CryptoCoreFailure(type));
          expect(
            await build().checkInvitation('Fuzz/bad'),
            InvitationCheck.damaged,
          );
        });
      }

      test('an invite from a newer Fuzzzy Ink needs a newer app', () async {
        when(() => mockService.peekChatId('Fuzz/new')).thenReturn(
          const CryptoCoreFailure(CryptoCoreFailureType.newerVersion),
        );
        expect(
          await build().checkInvitation('Fuzz/new'),
          InvitationCheck.newerApp,
        );
      });
    });

    blocTest<InvitationAcceptanceCubit, InvitationAcceptanceState>(
      'peeks the chat id, accepts on the core, then writes a connected chat',
      setUp: () {
        when(
          () => mockService.acceptInvitation(
            chatId: _chatId,
            invitation: 'Fuzz/inv',
          ),
        ).thenAnswer((_) async => const CryptoCoreSuccess(_acceptance));
      },
      build: build,
      act: (cubit) => cubit.acceptInvitation(
        invitationContent: 'Fuzz/inv',
        chatName: 'Bob',
      ),
      expect: () => [
        isA<InvitationAcceptanceState>()
            .having((s) => s.status, 'status', StateStatus.loading),
        isA<InvitationAcceptanceState>()
            .having((s) => s.status, 'status', StateStatus.success)
            .having((s) => s.chatData?.chatId, 'chatId', _chatId)
            .having(
              (s) => s.chatData?.setupStatus,
              'setupStatus',
              ChatSetupStatus.connected,
            )
            .having(
              (s) => s.chatData?.didAcceptInvitation,
              'didAcceptInvitation',
              true,
            )
            .having(
              (s) => s.generatedAcceptance?.content,
              'acceptance',
              'Fuzz/acc',
            ),
      ],
      verify: (_) {
        verifyInOrder([
          () => mockService.peekChatId('Fuzz/inv'),
          () => mockChatRepo.getChatById(_chatId),
          () => mockService.deleteChat(_chatId),
          () => mockService.acceptInvitation(
                chatId: _chatId,
                invitation: 'Fuzz/inv',
              ),
          () => mockChatRepo.addChat(any()),
        ]);
      },
    );

    for (final type in [
      CryptoCoreFailureType.unsupportedFormat,
      CryptoCoreFailureType.invalidSignature,
      CryptoCoreFailureType.corrupt,
    ]) {
      blocTest<InvitationAcceptanceCubit, InvitationAcceptanceState>(
        '$type from the core is invalidInvitation, no chat written',
        setUp: () {
          when(
            () => mockService.acceptInvitation(
              chatId: _chatId,
              invitation: 'Fuzz/inv',
            ),
          ).thenAnswer((_) async => CryptoCoreFailure(type));
        },
        build: build,
        act: (cubit) => cubit.acceptInvitation(
          invitationContent: 'Fuzz/inv',
          chatName: 'Bob',
        ),
        expect: () => [
          isA<InvitationAcceptanceState>()
              .having((s) => s.status, 'status', StateStatus.loading),
          isA<InvitationAcceptanceState>()
              .having((s) => s.status, 'status', StateStatus.failed)
              .having(
                (s) => s.failure?.type,
                'failure',
                ChatCreationFailureType.invalidInvitation,
              ),
        ],
        verify: (_) => verifyNever(() => mockChatRepo.addChat(any())),
      );
    }

    blocTest<InvitationAcceptanceCubit, InvitationAcceptanceState>(
      'an invite from a newer Fuzzzy Ink is newerApp, no chat written',
      setUp: () {
        when(
          () => mockService.acceptInvitation(
            chatId: _chatId,
            invitation: 'Fuzz/inv',
          ),
        ).thenAnswer(
          (_) async =>
              const CryptoCoreFailure(CryptoCoreFailureType.newerVersion),
        );
      },
      build: build,
      act: (cubit) => cubit.acceptInvitation(
        invitationContent: 'Fuzz/inv',
        chatName: 'Bob',
      ),
      expect: () => [
        isA<InvitationAcceptanceState>()
            .having((s) => s.status, 'status', StateStatus.loading),
        isA<InvitationAcceptanceState>()
            .having((s) => s.status, 'status', StateStatus.failed)
            .having(
              (s) => s.failure?.type,
              'failure',
              ChatCreationFailureType.newerApp,
            ),
      ],
      verify: (_) => verifyNever(() => mockChatRepo.addChat(any())),
    );

    blocTest<InvitationAcceptanceCubit, InvitationAcceptanceState>(
      'a blob that names no chat is invalidInvitation before the core',
      setUp: () {
        when(() => mockService.peekChatId('garbage')).thenReturn(
          const CryptoCoreFailure(CryptoCoreFailureType.unsupportedFormat),
        );
      },
      build: build,
      act: (cubit) => cubit.acceptInvitation(
        invitationContent: 'garbage',
        chatName: 'Bob',
      ),
      expect: () => [
        isA<InvitationAcceptanceState>()
            .having((s) => s.status, 'status', StateStatus.loading),
        isA<InvitationAcceptanceState>()
            .having((s) => s.status, 'status', StateStatus.failed)
            .having(
              (s) => s.failure?.type,
              'failure',
              ChatCreationFailureType.invalidInvitation,
            ),
      ],
      verify: (_) {
        verifyNever(
          () => mockService.acceptInvitation(
            chatId: any(named: 'chatId'),
            invitation: any(named: 'invitation'),
          ),
        );
      },
    );

    blocTest<InvitationAcceptanceCubit, InvitationAcceptanceState>(
      'an invitation for a chat this device already has is ownInvitation',
      setUp: () {
        when(() => mockChatRepo.getChatById(_chatId))
            .thenAnswer((_) async => _invitedChat);
      },
      build: build,
      act: (cubit) => cubit.acceptInvitation(
        invitationContent: 'Fuzz/inv',
        chatName: 'Bob',
      ),
      expect: () => [
        isA<InvitationAcceptanceState>()
            .having((s) => s.status, 'status', StateStatus.loading),
        isA<InvitationAcceptanceState>()
            .having((s) => s.status, 'status', StateStatus.failed)
            .having(
              (s) => s.failure?.type,
              'failure',
              ChatCreationFailureType.ownInvitation,
            ),
      ],
      verify: (_) {
        verifyNever(() => mockService.deleteChat(any()));
        verifyNever(
          () => mockService.acceptInvitation(
            chatId: any(named: 'chatId'),
            invitation: any(named: 'invitation'),
          ),
        );
      },
    );

    blocTest<InvitationAcceptanceCubit, InvitationAcceptanceState>(
      'an existing chat name never reaches the core',
      setUp: () {
        when(() => mockChatRepo.getChatByName('Bob'))
            .thenAnswer((_) async => _invitedChat);
      },
      build: build,
      act: (cubit) => cubit.acceptInvitation(
        invitationContent: 'Fuzz/inv',
        chatName: 'Bob',
      ),
      expect: () => [
        isA<InvitationAcceptanceState>()
            .having((s) => s.status, 'status', StateStatus.loading),
        isA<InvitationAcceptanceState>()
            .having((s) => s.status, 'status', StateStatus.failed)
            .having(
              (s) => s.failure?.type,
              'failure',
              ChatCreationFailureType.existingName,
            ),
      ],
      verify: (_) => verifyNever(() => mockService.peekChatId(any())),
    );
  });

  // -----------------------------------------------------------------------
  // HandshakeCubit
  // -----------------------------------------------------------------------
  group('HandshakeCubit', () {
    HandshakeCubit build() => HandshakeCubit(pendingWork: pendingWork());

    blocTest<HandshakeCubit, HandshakeState>(
      'completes on the core, then marks the chat connected',
      setUp: () {
        when(
          () => mockService.completeHandshakeKept(
            chatId: _chatId,
            acceptance: 'Fuzz/acc',
          ),
        ).thenAnswer((_) async => const CryptoCoreSuccess('receipt-paired'));
        when(() => mockChatRepo.getChatById(_chatId))
            .thenAnswer((_) async => _invitedChat);
      },
      build: build,
      act: (cubit) => cubit.completeHandshake(
        acceptanceContent: 'Fuzz/acc',
        chatId: _chatId,
      ),
      expect: () => [
        isA<HandshakeState>()
            .having((s) => s.status, 'status', StateStatus.loading),
        isA<HandshakeState>()
            .having((s) => s.status, 'status', StateStatus.success)
            .having((s) => s.chatData?.chatId, 'chatId', _chatId),
      ],
      verify: (_) {
        // The core keeps the reply until the chat is marked connected;
        // only then is its copy acknowledged.
        verifyInOrder([
          () => mockService.completeHandshakeKept(
                chatId: _chatId,
                acceptance: 'Fuzz/acc',
              ),
          () => mockChatRepo.rememberPairedAcceptance(_chatId, 'Fuzz/acc'),
          () => mockChatRepo.updateChat(
                any(
                  that: isA<ChatGeneralData>().having(
                    (c) => c.setupStatus,
                    'setupStatus',
                    ChatSetupStatus.connected,
                  ),
                ),
              ),
          () => mockService.acknowledge(
                chatId: _chatId,
                receipt: 'receipt-paired',
              ),
        ]);
      },
    );

    blocTest<HandshakeCubit, HandshakeState>(
      'a chat this phone has no row for is a failure, never a silent success, '
      'and the core keeps the reply',
      setUp: () {
        when(
          () => mockService.completeHandshakeKept(
            chatId: _chatId,
            acceptance: 'Fuzz/acc',
          ),
        ).thenAnswer((_) async => const CryptoCoreSuccess('receipt-paired'));
      },
      build: build,
      act: (cubit) => cubit.completeHandshake(
        acceptanceContent: 'Fuzz/acc',
        chatId: _chatId,
      ),
      expect: () => [
        isA<HandshakeState>()
            .having((s) => s.status, 'status', StateStatus.loading),
        isA<HandshakeState>()
            .having((s) => s.status, 'status', StateStatus.failed),
      ],
      verify: (_) => verifyNever(
        () => mockService.acknowledge(
          chatId: any(named: 'chatId'),
          receipt: any(named: 'receipt'),
        ),
      ),
    );

    blocTest<HandshakeCubit, HandshakeState>(
      'the same reply pasted again after an interrupted try finishes the '
      'pairing from what the core kept, instead of "already used"',
      setUp: () {
        // The earlier try was killed after the core completed the pairing:
        // the row still says invited, the core keeps the reply.
        var row = _invitedChat;
        when(() => mockChatRepo.getChatById(_chatId))
            .thenAnswer((_) async => row);
        when(() => mockChatRepo.updateChat(any())).thenAnswer((call) async {
          row = call.positionalArguments.first as ChatGeneralData;
        });
        var remembered = '';
        when(() => mockChatRepo.rememberPairedAcceptance(any(), any()))
            .thenAnswer((call) async {
          remembered = call.positionalArguments[1] as String;
        });
        when(() => mockChatRepo.isPairedAcceptance(_chatId, any())).thenAnswer(
          (call) async => call.positionalArguments[1] == remembered,
        );
        when(
          () => mockService.completeHandshakeKept(
            chatId: _chatId,
            acceptance: 'Fuzz/acc',
          ),
        ).thenAnswer(
          (_) async => const CryptoCoreFailure(
            CryptoCoreFailureType.invitationAlreadyUsed,
          ),
        );
        when(mockService.storedChats).thenAnswer(
          (_) async => const CryptoCoreSuccess([
            CryptoCoreStoredChat(
              chatId: _chatId,
              isConnected: true,
              pending: 1,
            ),
          ]),
        );
        when(() => mockService.pendingItems(_chatId)).thenAnswer(
          (_) async => CryptoCoreSuccess([
            CryptoCorePendingItem(
              receipt: 'receipt-paired',
              kind: CryptoCorePendingKind.paired,
              row: Uint8List.fromList('Fuzz/acc'.codeUnits),
              seal: Uint8List(0),
            ),
          ]),
        );
      },
      build: build,
      act: (cubit) => cubit.completeHandshake(
        acceptanceContent: 'Fuzz/acc',
        chatId: _chatId,
      ),
      expect: () => [
        isA<HandshakeState>()
            .having((s) => s.status, 'status', StateStatus.loading),
        isA<HandshakeState>()
            .having((s) => s.status, 'status', StateStatus.success)
            .having(
              (s) => s.chatData?.setupStatus,
              'setupStatus',
              ChatSetupStatus.connected,
            ),
      ],
      verify: (_) {
        verify(
          () => mockService.acknowledge(
            chatId: _chatId,
            receipt: 'receipt-paired',
          ),
        ).called(1);
      },
    );

    for (final (core, ui) in [
      (
        CryptoCoreFailureType.invitationAlreadyUsed,
        ChatCreationFailureType.invitationAlreadyUsed
      ),
      (CryptoCoreFailureType.wrongChat, ChatCreationFailureType.wrongChat),
      (
        CryptoCoreFailureType.unsupportedFormat,
        ChatCreationFailureType.invalidAcceptance
      ),
      (
        CryptoCoreFailureType.invalidSignature,
        ChatCreationFailureType.invalidAcceptance
      ),
      (
        CryptoCoreFailureType.corrupt,
        ChatCreationFailureType.invalidAcceptance
      ),
      // An unprotected reply to a protected invite (PQ_LAYER.md §6, §9.4):
      // said as a possible downgrade (security analysis round 1).
      (
        CryptoCoreFailureType.unprotected,
        ChatCreationFailureType.downgradedReply
      ),
      (CryptoCoreFailureType.storeLocked, ChatCreationFailureType.unknown),
      (CryptoCoreFailureType.unknownChat, ChatCreationFailureType.unknown),
    ]) {
      blocTest<HandshakeCubit, HandshakeState>(
        '$core from the core is $ui and the chat stays as it was',
        setUp: () {
          when(
            () => mockService.completeHandshakeKept(
              chatId: _chatId,
              acceptance: 'Fuzz/acc',
            ),
          ).thenAnswer((_) async => CryptoCoreFailure(core));
        },
        build: build,
        act: (cubit) => cubit.completeHandshake(
          acceptanceContent: 'Fuzz/acc',
          chatId: _chatId,
        ),
        expect: () => [
          isA<HandshakeState>()
              .having((s) => s.status, 'status', StateStatus.loading),
          isA<HandshakeState>()
              .having((s) => s.status, 'status', StateStatus.failed)
              .having((s) => s.failure?.type, 'failure', ui),
        ],
        verify: (_) {
          verifyNever(() => mockChatRepo.updateChat(any()));
          verifyNever(
            () => mockChatRepo.rememberPairedAcceptance(any(), any()),
          );
        },
      );
    }
  });

  // -----------------------------------------------------------------------
  // ChatGeneralDataListCubit: the "not verified" mark
  // -----------------------------------------------------------------------
  group('ChatGeneralDataListCubit verification', () {
    const verifiedId = '11111111-1111-4111-8111-111111111111';
    const lockedId = '22222222-2222-4222-8222-222222222222';
    final chats = [
      _invitedChat,
      ChatGeneralData(
        chatId: verifiedId,
        chatName: 'Verified',
        setupStatus: ChatSetupStatus.connected,
        didAcceptInvitation: true,
      ),
      ChatGeneralData(
        chatId: lockedId,
        chatName: 'Unreadable',
        setupStatus: ChatSetupStatus.connected,
        didAcceptInvitation: true,
      ),
      ChatGeneralData(
        chatId: '33333333-3333-4333-8333-333333333333',
        chatName: 'Unverified',
        setupStatus: ChatSetupStatus.connected,
        didAcceptInvitation: false,
      ),
    ];

    ChatGeneralDataListCubit build() {
      when(() => mockChatRepo.chatListUpdates)
          .thenAnswer((_) => const Stream.empty());
      when(() => mockChatRepo.appDataErased)
          .thenAnswer((_) => const Stream.empty());
      when(
        () => mockChatRepo.followQuantumCheck(
          any(),
          checked: any(named: 'checked'),
        ),
      ).thenAnswer((_) async => false);
      when(() => mockChatRepo.getAllChats()).thenAnswer((_) async => chats);
      when(() => mockService.isVerified(any()))
          .thenAnswer((_) async => const CryptoCoreSuccess(false));
      when(() => mockService.isVerified(verifiedId))
          .thenAnswer((_) async => const CryptoCoreSuccess(true));
      when(() => mockService.isVerified(lockedId)).thenAnswer(
        (_) async => const CryptoCoreFailure(CryptoCoreFailureType.storeLocked),
      );
      when(() => mockService.pqStatus(any()))
          .thenAnswer((_) async => const CryptoCoreSuccess(_notReady));
      when(() => mockService.pqStatus(lockedId)).thenAnswer(
        (_) async => const CryptoCoreFailure(CryptoCoreFailureType.storeLocked),
      );
      when(() => mockChatRepo.wasQuantumCheckOffered(any())).thenReturn(false);
      when(() => mockChatRepo.rememberQuantumCheckOffered(any()))
          .thenAnswer((_) async {});
      return ChatGeneralDataListCubit(
        cryptoCoreService: mockService,
        chatRepository: mockChatRepo,
        messageDataRepository: _quietMessages(),
        userFileStore: MockUserFileStore(),
      );
    }

    blocTest<ChatGeneralDataListCubit, ChatGeneralDataListState>(
      'only a chat the core answers "verified" for is checked: an unverified '
      'or unreadable one is not, nor one still waiting for its acceptance',
      build: build,
      act: (cubit) => cubit.fetchChats(),
      skip: 1,
      expect: () => [
        isA<ChatGeneralDataListState>()
            .having((s) => s.status, 'status', StateStatus.success)
            .having(
          (s) => s.verifiedChatIds,
          'verifiedChatIds',
          {verifiedId},
        ),
      ],
      verify: (_) => verifyNever(() => mockService.isVerified(_chatId)),
    );

    blocTest<ChatGeneralDataListCubit, ChatGeneralDataListState>(
      'refreshVerification picks up a chat verified meanwhile',
      build: build,
      act: (cubit) async {
        await cubit.fetchChats();
        when(() => mockService.isVerified(lockedId))
            .thenAnswer((_) async => const CryptoCoreSuccess(true));
        await cubit.refreshVerification();
      },
      skip: 2,
      expect: () => [
        isA<ChatGeneralDataListState>().having(
          (s) => s.verifiedChatIds,
          'verifiedChatIds',
          {verifiedId, lockedId},
        ),
      ],
    );

    blocTest<ChatGeneralDataListCubit, ChatGeneralDataListState>(
      'a trust read started on an older list never overwrites a newer one '
      '(security analysis round 1)',
      build: build,
      act: (cubit) async {
        await cubit.fetchChats();
        final gate = Completer<CryptoCoreResponse<bool>>();
        when(() => mockService.isVerified(verifiedId))
            .thenAnswer((_) => gate.future);
        final stale = cubit.refreshVerification();
        when(() => mockService.isVerified(verifiedId))
            .thenAnswer((_) async => const CryptoCoreSuccess(false));
        await cubit.refreshVerification();
        gate.complete(const CryptoCoreSuccess(true));
        await stale;
      },
      skip: 2,
      expect: () => [
        isA<ChatGeneralDataListState>().having(
          (s) => s.verifiedChatIds,
          'verifiedChatIds',
          isEmpty,
        ),
      ],
    );

    test(
        'a list fetch that finishes after an unmark never puts the stale '
        '"checked" back (security analysis round 2)', () async {
      final cubit = build();
      addTearDown(cubit.close);
      await cubit.fetchChats();
      expect(cubit.state.verifiedChatIds, {verifiedId});

      // A list change starts a fetch in the background; it reads
      // "verified" and is then held on the next core call.
      final gate = Completer<CryptoCoreResponse<PqStatus>>();
      when(() => mockService.pqStatus(verifiedId))
          .thenAnswer((_) => gate.future);
      final stale = cubit.fetchChats();
      await pumpEventQueue();

      // Meanwhile the person unmarks, and the refresh shows nobody checked.
      when(() => mockService.isVerified(verifiedId))
          .thenAnswer((_) async => const CryptoCoreSuccess(false));
      when(() => mockService.pqStatus(verifiedId))
          .thenAnswer((_) async => const CryptoCoreSuccess(_notReady));
      when(() => mockChatRepo.forgetQuantumCheck(verifiedId))
          .thenAnswer((_) async {});
      await cubit.refreshVerification(unmarkedByPerson: verifiedId);
      expect(cubit.state.verifiedChatIds, isEmpty);

      // The held fetch completes with its old answer.
      gate.complete(const CryptoCoreSuccess(_notReady));
      await stale;
      await pumpEventQueue();

      expect(cubit.state.verifiedChatIds, isEmpty);
      expect(cubit.state.status, StateStatus.success);
      expect(cubit.state.chatList, hasLength(chats.length));
      verify(() => mockChatRepo.forgetQuantumCheck(verifiedId)).called(1);
    });
  });

  // -----------------------------------------------------------------------
  // ChatGeneralDataListCubit.deleteChat
  // -----------------------------------------------------------------------
  // -----------------------------------------------------------------------
  // ChatGeneralDataListCubit: quantum protection and the one-time offer
  // -----------------------------------------------------------------------
  group('ChatGeneralDataListCubit quantum protection', () {
    const upgradedId = '44444444-4444-4444-8444-444444444444';
    const bornId = '55555555-5555-4555-8555-555555555555';
    const oldPartnerId = '66666666-6666-4666-8666-666666666666';
    ChatGeneralData connected(String id) => ChatGeneralData(
          chatId: id,
          chatName: id.substring(0, 4),
          setupStatus: ChatSetupStatus.connected,
          didAcceptInvitation: true,
        );
    final chats = [
      _invitedChat,
      connected(upgradedId),
      connected(bornId),
      connected(oldPartnerId),
    ];

    ChatGeneralDataListCubit build() {
      when(() => mockChatRepo.chatListUpdates)
          .thenAnswer((_) => const Stream.empty());
      when(() => mockChatRepo.appDataErased)
          .thenAnswer((_) => const Stream.empty());
      when(
        () => mockChatRepo.followQuantumCheck(
          any(),
          checked: any(named: 'checked'),
        ),
      ).thenAnswer((_) async => false);
      when(() => mockChatRepo.getAllChats()).thenAnswer((_) async => chats);
      when(() => mockService.isVerified(any()))
          .thenAnswer((_) async => const CryptoCoreSuccess(true));
      when(() => mockService.pqStatus(upgradedId))
          .thenAnswer((_) async => const CryptoCoreSuccess(_upgraded));
      when(() => mockService.pqStatus(bornId))
          .thenAnswer((_) async => const CryptoCoreSuccess(_born));
      when(() => mockService.pqStatus(oldPartnerId))
          .thenAnswer((_) async => const CryptoCoreSuccess(_notReady));
      when(() => mockChatRepo.wasQuantumCheckOffered(any())).thenReturn(false);
      when(() => mockChatRepo.rememberQuantumCheckOffered(any()))
          .thenAnswer((_) async {});
      return ChatGeneralDataListCubit(
        cryptoCoreService: mockService,
        chatRepository: mockChatRepo,
        messageDataRepository: _quietMessages(),
        userFileStore: MockUserFileStore(),
      );
    }

    test(
        "reads every connected chat's status; offers the new number only "
        'for an upgraded, fully protected, unchecked chat', () async {
      final cubit = build();
      await cubit.fetchChats();

      expect(cubit.state.protectionOf, {
        upgradedId: _upgraded,
        bornId: _born,
        oldPartnerId: _notReady,
      });
      expect(cubit.state.quantumCheckOfferIds, {upgradedId});
      verifyNever(() => mockService.pqStatus(_chatId));
      await cubit.close();
    });

    test('an offer already shown is never offered again', () async {
      final cubit = build();
      when(() => mockChatRepo.wasQuantumCheckOffered(upgradedId))
          .thenReturn(true);
      await cubit.fetchChats();

      expect(cubit.state.quantumCheckOfferIds, isEmpty);
      await cubit.close();
    });

    test('showing the offer remembers it and drops it from the state',
        () async {
      final cubit = build();
      await cubit.fetchChats();
      await cubit.quantumCheckOffered(upgradedId);

      verify(() => mockChatRepo.rememberQuantumCheckOffered(upgradedId))
          .called(1);
      expect(cubit.state.quantumCheckOfferIds, isEmpty);
      await cubit.close();
    });

    test('a chat checked on the new number is not offered', () async {
      final cubit = build();
      when(() => mockService.pqStatus(upgradedId)).thenAnswer(
        (_) async => const CryptoCoreSuccess(
          PqStatus(
            state: PqChatState.protected,
            fromStart: false,
            refusesClassical: true,
            epoch: 1,
            checked: true,
          ),
        ),
      );
      await cubit.fetchChats();

      expect(cubit.state.quantumCheckOfferIds, isEmpty);
      await cubit.close();
    });

    test('refreshVerification picks up an upgrade that happened meanwhile',
        () async {
      final cubit = build();
      when(() => mockService.pqStatus(oldPartnerId))
          .thenAnswer((_) async => const CryptoCoreSuccess(_notReady));
      await cubit.fetchChats();
      when(() => mockService.pqStatus(oldPartnerId))
          .thenAnswer((_) async => const CryptoCoreSuccess(_sending));
      await cubit.refreshVerification();

      expect(cubit.state.protectionOf[oldPartnerId], _sending);
      await cubit.close();
    });

    test('only an upgraded, protected, unchecked chat is due', () {
      expect(ChatGeneralDataListCubit.isQuantumCheckDue(_upgraded), isTrue);
      expect(ChatGeneralDataListCubit.isQuantumCheckDue(_born), isFalse);
      expect(ChatGeneralDataListCubit.isQuantumCheckDue(_sending), isFalse);
      expect(ChatGeneralDataListCubit.isQuantumCheckDue(_notReady), isFalse);
    });
  });

  group('ChatGeneralDataListCubit.deleteChat', () {
    late MockMessageDataRepository mockMessages;
    late MockUserFileStore mockFiles;

    setUp(() {
      mockMessages = _quietMessages();
      mockFiles = MockUserFileStore();
      when(() => mockMessages.getFilePathsForChat(_chatId))
          .thenAnswer((_) async => ['chats/Alice (6f1e9b2c)/a.pdf.fuzz']);
      when(() => mockMessages.deleteAllMessagesForChat(_chatId))
          .thenAnswer((_) async {});
      when(
        () => mockFiles.deleteChatFiles(
          chatName: any(named: 'chatName'),
          chatId: any(named: 'chatId'),
          storedPaths: any(named: 'storedPaths'),
        ),
      ).thenAnswer((_) async {});
    });

    ChatGeneralDataListCubit build() {
      when(() => mockChatRepo.chatListUpdates)
          .thenAnswer((_) => const Stream.empty());
      when(() => mockChatRepo.appDataErased)
          .thenAnswer((_) => const Stream.empty());
      when(
        () => mockChatRepo.followQuantumCheck(
          any(),
          checked: any(named: 'checked'),
        ),
      ).thenAnswer((_) async => false);
      return ChatGeneralDataListCubit(
        cryptoCoreService: mockService,
        chatRepository: mockChatRepo,
        messageDataRepository: mockMessages,
        userFileStore: mockFiles,
      );
    }

    blocTest<ChatGeneralDataListCubit, ChatGeneralDataListState>(
      'deletes the core state before the chat record',
      setUp: () {
        when(() => mockService.deleteChat(_chatId))
            .thenAnswer((_) async => const CryptoCoreSuccess(null));
      },
      build: build,
      act: (cubit) => cubit.deleteChat(chatId: _chatId),
      expect: () => [
        isA<ChatGeneralDataListState>()
            .having((s) => s.actionStatus, 'actionStatus', StateStatus.loading),
        isA<ChatGeneralDataListState>()
            .having((s) => s.actionStatus, 'actionStatus', StateStatus.success)
            .having((s) => s.actionType, 'actionType', ActionType.delete),
      ],
      verify: (_) {
        verifyInOrder([
          () => mockService.deleteChat(_chatId),
          () => mockChatRepo.deleteChat(_chatId),
        ]);
      },
    );

    blocTest<ChatGeneralDataListCubit, ChatGeneralDataListState>(
      "deletes the chat's sealed files (its folder and every row's) and its "
      'rows with it',
      setUp: () {
        when(() => mockService.deleteChat(_chatId))
            .thenAnswer((_) async => const CryptoCoreSuccess(null));
      },
      build: build,
      seed: () => ChatGeneralDataListState(
        status: StateStatus.success,
        chatList: [_invitedChat],
      ),
      act: (cubit) => cubit.deleteChat(chatId: _chatId),
      verify: (_) {
        verifyInOrder([
          () => mockService.deleteChat(_chatId),
          () => mockFiles.deleteChatFiles(
                chatName: 'Alice',
                chatId: _chatId,
                storedPaths: ['chats/Alice (6f1e9b2c)/a.pdf.fuzz'],
              ),
          () => mockMessages.deleteAllMessagesForChat(_chatId),
        ]);
      },
    );

    blocTest<ChatGeneralDataListCubit, ChatGeneralDataListState>(
      'a locked store keeps the chat record',
      setUp: () {
        when(() => mockService.deleteChat(_chatId)).thenAnswer(
          (_) async =>
              const CryptoCoreFailure(CryptoCoreFailureType.storeLocked),
        );
      },
      build: build,
      act: (cubit) => cubit.deleteChat(chatId: _chatId),
      expect: () => [
        isA<ChatGeneralDataListState>()
            .having((s) => s.actionStatus, 'actionStatus', StateStatus.loading),
        isA<ChatGeneralDataListState>()
            .having((s) => s.actionStatus, 'actionStatus', StateStatus.failed)
            .having((s) => s.actionFailure, 'actionFailure', isNotNull),
      ],
      verify: (_) {
        verifyNever(() => mockChatRepo.deleteChat(any()));
        verifyNever(
          () => mockFiles.deleteChatFiles(
            chatName: any(named: 'chatName'),
            chatId: any(named: 'chatId'),
            storedPaths: any(named: 'storedPaths'),
          ),
        );
      },
    );
  });
}
