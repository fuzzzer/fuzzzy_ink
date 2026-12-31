import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fuzzzy_ink/src/src.dart';
import 'package:fuzzzy_ui_kit/fuzzzy_ui_kit.dart';
import 'package:go_router/go_router.dart';

export 'widgets/widgets.dart';

/// The Home tab (DESIGN.md sections 2 and 4): the mark, two big tiles (Lock,
/// Open), then the people. Every person comes from
/// [ChatGeneralDataListCubit]; trust comes from its verified flags. With
/// Fuzzzy Cast on, Fuzzz keeps the screen ([CastKeeper]), except while the
/// empty Home's own picture shows Fuzzz.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChatGeneralDataListCubit, ChatGeneralDataListState>(
      builder: (context, state) {
        final people = state.chatList ?? const <ChatGeneralData>[];
        final isLoaded = state.status.isSuccess;

        return CastKeeper(
          role: CastKeepers.home,
          tabPath: AppRouter.home,
          qaId: 'home',
          enabled: !(isLoaded && people.isEmpty),
          child: ColoredBox(
            color: context.fuzzzyColors.ground,
            child: SafeArea(
              bottom: false,
              child: CustomScrollView(
                key: const Key('home.scroll'),
                slivers: [
                  const SliverToBoxAdapter(child: HomeHeader()),
                  SliverToBoxAdapter(
                    child: HomeActionTiles(
                      onLock: () => showLockWhoSheet(
                        context,
                        people: people,
                        verifiedChatIds: state.verifiedChatIds,
                      ),
                      onOpen: () => context.push(AppRouter.open),
                    ),
                  ),
                  // Whoever they are for: also files with a password, which
                  // are on nobody's page.
                  SliverToBoxAdapter(
                    child: FileQueueBar(
                      margin: EdgeInsets.fromLTRB(
                        context.fuzzzySpace.l + context.fuzzzySpace.xs,
                        context.fuzzzySpace.m,
                        context.fuzzzySpace.l + context.fuzzzySpace.xs,
                        0,
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: HomeSectionHeader(
                      count: isLoaded ? people.length : null,
                      onAdd: isLoaded && people.isNotEmpty
                          ? () => showAddPersonSheet(context)
                          : null,
                    ),
                  ),
                  ..._content(context, state, people),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  List<Widget> _content(
    BuildContext context,
    ChatGeneralDataListState state,
    List<ChatGeneralData> people,
  ) {
    switch (state.status) {
      case StateStatus.initial:
      case StateStatus.loading:
        return const [SliverToBoxAdapter(child: HomeLoadingRows())];
      case StateStatus.failed:
        return const [SliverToBoxAdapter(child: HomeLoadError())];
      case StateStatus.success:
        if (people.isEmpty) {
          return const [
            SliverFillRemaining(hasScrollBody: false, child: HomeEmptyState()),
          ];
        }
        return [
          const SliverToBoxAdapter(child: HomeListTop()),
          SliverList.builder(
            itemCount: people.length,
            itemBuilder: (context, index) => _personRow(
              context,
              people[index],
              state.verifiedChatIds,
            ),
          ),
          SliverToBoxAdapter(
            child: AddPersonRow(onTap: () => showAddPersonSheet(context)),
          ),
          SliverToBoxAdapter(
            child: SizedBox(height: context.fuzzzySpace.xl),
          ),
        ];
    }
  }

  Widget _personRow(
    BuildContext context,
    ChatGeneralData chat,
    Set<String> verifiedChatIds,
  ) {
    return PersonRow(
      key: ValueKey(chat.chatId),
      qaId: chat.chatId,
      name: chat.chatName,
      trust: trustOf(chat, verifiedChatIds),
      onTap: () => openPerson(context, chat),
      onLongPress: () => showChatDeletionDialog(
        context,
        chatId: chat.chatId,
        chatName: chat.chatName,
      ),
    );
  }

  /// A waiting invite, a connected and checked person, or a connected one
  /// whose numbers were not compared (or could not be read).
  static PersonTrust trustOf(
    ChatGeneralData chat,
    Set<String> verifiedChatIds,
  ) {
    if (chat.setupStatus == ChatSetupStatus.invited) return PersonTrust.waiting;
    return verifiedChatIds.contains(chat.chatId)
        ? PersonTrust.checked
        : PersonTrust.notChecked;
  }

  /// A person's page: waiting for their reply, or connected with their
  /// history.
  static void openPerson(BuildContext context, ChatGeneralData chat) {
    context.push(PersonPage.location(chat.chatId));
  }
}
