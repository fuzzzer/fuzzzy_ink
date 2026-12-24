import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fuzzzy_ink/lib.dart';

class GlobalBlocListeners extends StatelessWidget {
  const GlobalBlocListeners({
    super.key,
    required this.child,
  });

  final Widget child;

  /// Once after the unlock: how many files the lock kept from being locked or
  /// opened. No names; the history shows what is there.
  static void _sayWhatTheLockLeft() {
    final count = UnfinishedFiles.takeAtUnlock();
    final navigatorContext = navigatorKey.currentContext;
    if (count == 0 || navigatorContext == null) return;
    scaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text(
          navigatorContext.fuzzzyInkLocalizations.filesUnfinishedAtLock(count),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocListener(
      listeners: [
        BlocListener<FileProcessingCubit<FileEncryptionOption>,
            FileProcessingState>(
          listenWhen: (previous, current) =>
              previous.processedFiles.length != current.processedFiles.length,
          listener: (context, state) {
            if (state.processedFiles.isNotEmpty == true) {
              final readProcessedFiles = state.processedFiles;

              context.read<ChatFileInjectorCubit>().injectProcessedFile(
                    processedFiles: state.processedFiles,
                    filesAreEncrypted: true,
                  );

              context
                  .read<FileProcessingCubit<FileEncryptionOption>>()
                  .markProcessedFilesAsReadAndClear(
                    readProcessedFiles: readProcessedFiles,
                  );
            }
          },
        ),
        BlocListener<FileProcessingCubit<FileDecryptionOption>,
            FileProcessingState>(
          listenWhen: (previous, current) =>
              previous.processedFiles.length != current.processedFiles.length,
          listener: (context, state) {
            if (state.processedFiles.isNotEmpty == true) {
              final readProcessedFiles = state.processedFiles;

              context.read<ChatFileInjectorCubit>().injectProcessedFile(
                    processedFiles: state.processedFiles,
                    filesAreEncrypted: false,
                  );

              context
                  .read<FileProcessingCubit<FileDecryptionOption>>()
                  .markProcessedFilesAsReadAndClear(
                    readProcessedFiles: readProcessedFiles,
                  );
            }
          },
        ),
        BlocListener<ChatFileInjectorCubit, ChatFileInjectorState>(
          // Every injected batch is a fresh list, so a new instance means a
          // new batch; a length compare skipped every single-file failure
          // (T-0334). The empty list of a clean batch never shows.
          listenWhen: (previous, current) =>
              !identical(
                previous.failedToAddProcessedFiles,
                current.failedToAddProcessedFiles,
              ) &&
              current.failedToAddProcessedFiles?.isNotEmpty == true,
          listener: (context, state) {
            final failed = state.failedToAddProcessedFiles ?? const [];
            // The messages lie above every page, the lock screen too, and
            // they name files: while the app is locked they are only counted.
            if (!context.read<FuzzyAuthStore>().state.status.hasAccess) {
              UnfinishedFiles.add(
                // One kept in the history is done: it opens from there.
                failed.where((file) => file.keptFileKey == null).length,
              );
              return;
            }
            final localizations = FuzzzyInkLocalizations.of(
              navigatorKey.currentContext!,
            )!;

            scaffoldMessengerKey.currentState?.showSnackBar(
              SnackBar(
                behavior: SnackBarBehavior.floating,
                content: Text(
                  ' ${localizations.failedToProcessFiles}: ${state.failedToAddProcessedFiles?.map(
                    (file) {
                      final name = file.inputFilePath.split('/').last;
                      final reason =
                          file.failure?.type.toUiMessage(localizations);
                      return reason == null ? name : '$name ($reason)';
                    },
                  ).toList()}',
                ),
              ),
            );
          },
        ),
        BlocListener<FuzzyAuthStore, FuzzyAuthState>(
          listenWhen: (previous, current) =>
              !previous.status.hasAccess && current.status.hasAccess,
          listener: (context, __) {
            // Unlocked: one light buzz; the shell lifts in (LiftIn).
            unawaited(InkHaptics.light());
            final router = AppRouter.routerInstance;
            if (router != null) {
              final currentLocation =
                  router.routerDelegate.currentConfiguration.uri.toString();
              if (currentLocation == AppRouter.chatUnlock ||
                  currentLocation == AppRouter.recover) {
                // Back where the app locked (private screens aside).
                AppRouter.returnAfterUnlock(router);
              } else if (currentLocation == AppRouter.setup) {
                AppRouter.forgetReturnPlace();
                router.go(AppRouter.home);
              }
            }

            // What the core spent a key for and this phone never saved (a
            // kill, a lock or a database error came first) is saved now,
            // before anything else uses the store.
            if (sl.isRegistered<PendingWorkRepository>()) {
              unawaited(sl.get<PendingWorkRepository>().replay());
            }
            // Verified flags live in the store, which only now is open.
            context.read<ChatGeneralDataListCubit>().refreshVerification();
            // A first run, a recovery or an erase may have changed the vault.
            context.read<VaultAuthCubit>().checkVaultStatus();

            _sayWhatTheLockLeft();

            final handler = sl.get<FuzzyLinkHandler>();
            if (handler.hasPendingPayload) {
              handler.processPendingPayload();
            }
          },
        ),
        BlocListener<FuzzyAuthStore, FuzzyAuthState>(
          // The typed password opened the app and the biometric copy an
          // older version kept went with it: said once, where it is seen.
          listenWhen: (_, current) =>
              current.biometricReset && current.status.hasAccess,
          listener: (_, __) {
            final navigatorContext = navigatorKey.currentContext;
            if (navigatorContext == null) return;
            showInkToast(
              navigatorContext,
              message: navigatorContext.fuzzzyInkLocalizations.accessBioReset,
            );
          },
        ),
        BlocListener<FuzzyAuthStore, FuzzyAuthState>(
          listenWhen: (previous, current) =>
              previous.status.hasAccess && !current.status.hasAccess,
          // The whole app locks: the vault's key is wiped with the store's,
          // the app's copy leaves the clipboard and every plain hand-off or
          // picker copy goes (security review 2026-10-26).
          listener: (context, __) {
            // First: the pages with running files close right after this.
            UnfinishedFiles.appLocked();
            UnfinishedFiles.add(
              context
                      .read<FileProcessingCubit<FileEncryptionOption>>()
                      .dropWaitingAtLock() +
                  context
                      .read<FileProcessingCubit<FileDecryptionOption>>()
                      .dropWaitingAtLock(),
            );
            // A message that names a file must not stay over the lock screen,
            // nor fade out there.
            scaffoldMessengerKey.currentState
              ?..removeCurrentSnackBar()
              ..clearSnackBars()
              ..removeCurrentSnackBar();
            context.read<VaultAuthCubit>().lock();
            // Before the Open screen goes: a .fuzz file still waiting there
            // waits for the unlock instead.
            if (sl.isRegistered<FuzzyLinkHandler>()) {
              sl.get<FuzzyLinkHandler>().keepWaitingFileAtLock();
            }
            unawaited(CopyGuard.clearOnLock());
            if (sl.isRegistered<UserFileStore>()) {
              unawaited(sl.get<UserFileStore>().wipeAtLock());
            }
          },
        ),
        BlocListener<FuzzyAuthStore, FuzzyAuthState>(
          listenWhen: (previous, current) =>
              previous.status != current.status &&
              (current.status.isLocked ||
                  current.status.isStorageUnavailable ||
                  current.status.isKeysMissing ||
                  current.status.isSetupRequired),
          listener: (context, state) {
            final router = AppRouter.routerInstance;
            if (router == null) return;
            if (state.status.isSetupRequired) {
              AppRouter.forgetReturnPlace();
              RecentHistoryRow.forgetAll();
              UnfinishedFiles.forget();
              context.read<VaultAuthCubit>().checkVaultStatus();
              router.go(AppRouter.setup);
              return;
            }
            if (state.status.isLocked) AppRouter.rememberReturnPlace(router);
            final currentLocation =
                router.routerDelegate.currentConfiguration.uri.toString();
            // The recovery page is the locked app's own way in.
            if (currentLocation != AppRouter.recover) {
              router.go(AppRouter.chatUnlock);
            }
          },
        ),
      ],
      child: child,
    );
  }
}
