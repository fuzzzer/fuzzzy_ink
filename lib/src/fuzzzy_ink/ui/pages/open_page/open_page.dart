import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:go_router/go_router.dart';

export 'components/components.dart';
export 'widgets/widgets.dart';

/// Open (DESIGN.md section 4.8): "Open what you got" — Paste it, Choose a
/// file, and links, which come here and wait for Open ("Open the message
/// from {name}?", security review 2026-10-26) — then whatever it was:
/// the opened message or file (private), the password question, or one
/// "can't open" screen. Invites go on to "I got an invite" (straight to
/// "Who sent it?"), replies connect on the invite's page, and a second reply
/// goes to "Someone else may have answered".
class OpenPage extends StatelessWidget {
  const OpenPage({super.key, this.payload = const OpenPagePayload()});

  final OpenPagePayload payload;

  @override
  Widget build(BuildContext context) {
    final request = payload.request;
    return MultiBlocProvider(
      providers: [
        BlocProvider(
          create: (context) {
            final cubit = OpenFlowCubit(
              cryptoCoreService: sl.get<CryptoCoreService>(),
              chatRepository: sl.get<ChatGeneralDataListRepository>(),
              userFileStore: sl.get<UserFileStore>(),
              queue: context.read<FileQueueCubit>(),
              pageChatId: payload.person?.chatId,
              pendingWork: sl.get<PendingWorkRepository>(),
              recognition: sl.get<RecognitionRepository>(),
            );
            if (request != null) cubit.open(request);
            return cubit;
          },
        ),
        // Opens a kept file again for Open and Save; wipes every plain copy
        // it made when Open closes.
        BlocProvider(
          create: (_) => ChatFileCubit(
            cryptoCoreService: sl.get<CryptoCoreService>(),
            userFileStore: sl.get<UserFileStore>(),
          ),
        ),
      ],
      child: OpenFlowView(
        person: payload.person,
        returnsToPerson: payload.returnsToPerson,
      ),
    );
  }
}

/// The flow's screens, one per phase.
class OpenFlowView extends StatelessWidget {
  const OpenFlowView({super.key, this.person, this.returnsToPerson = false});

  /// Whose page Open was opened from.
  final ChatGeneralData? person;
  final bool returnsToPerson;

  void _followRoute(BuildContext context, OpenRoute route) {
    final cubit = context.read<OpenFlowCubit>();
    switch (route) {
      case OpenRouteInvite(:final invitation):
        cubit.routeTaken();
        context.pushReplacement(AppRouter.chatAccept, extra: invitation);
      case OpenRouteReply(:final chat, :final acceptance, :final arrived):
        cubit.routeTaken();
        context.pushReplacement(
          AppRouter.chatInvitation,
          extra: ChatInvitationPagePayload(
            chatName: chat.chatName,
            chatId: chat.chatId,
            prefillAcceptanceContent: acceptance,
            confirmReply: arrived,
          ),
        );
      case OpenRouteSecondReply(:final chat):
        cubit.routeTaken();
        // "Someone else may have answered": Check numbers or Remove.
        context.pushReplacement(AppRouter.personAnsweredTwice, extra: chat);
    }
  }

  void _done(BuildContext context, OpenFlowState state) {
    final chat = state.chat;
    if (chat == null) {
      context.goBack();
      return;
    }
    landOnPerson(
      context,
      chat: chat,
      returnsToPerson: returnsToPerson,
      historyRowId: state.historyRowId,
      // A message whose row could not be written now is kept by the core
      // and added at the next unlock: said instead of "in history now".
      toast: state.historyRowId != null
          ? context.fuzzzyInkLocalizations.openedInHistoryNow(chat.chatName)
          : state.phase == OpenPhase.openedText
              ? context.fuzzzyInkLocalizations.historyNotSavedYet
              : null,
      castMoment: FuzzzyCastMoment.opened,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Opened: the keeper of the tab the person goes back to is surprised,
    // then happy.
    return BlocListener<OpenFlowCubit, OpenFlowState>(
      listenWhen: (previous, current) =>
          previous.phase != current.phase &&
          (current.phase == OpenPhase.openedText ||
              current.phase == OpenPhase.openedFile ||
              current.phase == OpenPhase.problem),
      listener: (context, state) {
        if (state.phase == OpenPhase.problem) {
          // A refused message writes no history row but can still change
          // a chat's trust in the core (a wrong reveal withdraws a
          // pictures check): the chips are read again (security analysis
          // round 2, 2026-12-22).
          unawaited(
            context.read<ChatGeneralDataListCubit>().refreshVerification(),
          );
          return;
        }
        CastKeeperCues.cue(CastKeeperCue.opened);
      },
      child: BlocConsumer<OpenFlowCubit, OpenFlowState>(
        listenWhen: (previous, current) =>
            (current.route != null && previous.route != current.route) ||
            (current.phase == OpenPhase.openedFile &&
                previous.phase != OpenPhase.openedFile),
        listener: (context, state) {
          final route = state.route;
          if (route != null) return _followRoute(context, route);
          // A file finished opening: one light buzz.
          InkHaptics.light();
        },
        builder: (context, state) {
          final cubit = context.read<OpenFlowCubit>();
          final localizations = context.fuzzzyInkLocalizations;
          switch (state.phase) {
            case OpenPhase.choose:
              return OpenChooseView(onClose: context.goBack);
            case OpenPhase.files:
              return FilesPage(
                payload: FilesPagePayload(
                  filePaths: state.filePaths,
                  person: person,
                  returnsToPerson: returnsToPerson,
                ),
              );
            case OpenPhase.reading:
              return const OpenReadingView();
            case OpenPhase.working:
              // Back leaves the file to the queue.
              return PopScope(
                onPopInvokedWithResult: (didPop, _) {
                  if (didPop) cubit.leaveToQueue();
                },
                child: FileDropArea(
                  onDropped: cubit.addMeanwhile,
                  child: FlowWorkingView(
                    qaId: 'open.working',
                    title: localizations.workingOpening,
                    icon: CupertinoIcons.lock_open,
                    fileName: state.workingName ?? '',
                    progress: state.progress,
                    onLeave: context.goBack,
                    onCancel: cubit.cancel,
                  ),
                ),
              );
            case OpenPhase.password:
              return SensitiveScreen(
                child: OpenPasswordView(onBack: cubit.startOver),
              );
            case OpenPhase.confirmMessage:
              final chat = state.chat;
              if (chat == null) return const OpenReadingView();
              return OpenConfirmView(
                chat: chat,
                isFile: state.pendingFilePath != null,
                isOlderMissing: state.isOlderMissing,
                onOpen: cubit.confirmOpen,
                onNotNow: context.goBack,
              );
            case OpenPhase.openedText:
              return SensitiveScreen(
                child: OpenedTextView(
                  state: state,
                  onDone: () => _done(context, state),
                ),
              );
            case OpenPhase.openedFile:
              return SensitiveScreen(
                child: OpenedFileView(
                  state: state,
                  onDone: () => _done(context, cubit.state),
                ),
              );
            case OpenPhase.problem:
              return OpenProblemView(
                problem: state.problem ?? OpenProblem.failed,
                chat: state.chat,
                onBack: cubit.startOver,
                onGoToPerson: (chat) => landOnPerson(
                  context,
                  chat: chat,
                  returnsToPerson: returnsToPerson,
                ),
              );
          }
        },
      ),
    );
  }
}
