import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fuzzzy_ink/lib.dart';

class GlobalBlocProviders extends StatelessWidget {
  const GlobalBlocProviders({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<FuzzyAuthStore>.value(
          value: sl.get<FuzzyAuthStore>()..checkAuthStatus(),
        ),
        BlocProvider<AutoLockCubit>(
          create: (_) => AutoLockCubit(
            repository: sl.get<AutoLockSettingsRepository>(),
          ),
        ),
        BlocProvider<LocalizationCubit>(
          create: (_) => LocalizationCubit(),
        ),
        BlocProvider<ThemeCubit>(
          create: (_) => ThemeCubit(),
        ),
        BlocProvider<FuzzzyCastSettingsCubit>(
          create: (_) => FuzzzyCastSettingsCubit(
            preferencesService: sl.get<PreferencesService>(),
          ),
        ),
        BlocProvider<ChatGeneralDataListCubit>(
          create: (context) => ChatGeneralDataListCubit(
            chatRepository: sl.get<ChatGeneralDataListRepository>(),
            cryptoCoreService: sl.get<CryptoCoreService>(),
            messageDataRepository: sl.get<MessageDataRepository>(),
            userFileStore: sl.get<UserFileStore>(),
          )..fetchChats(),
        ),
        BlocProvider<FileProcessingCubit<FileEncryptionOption>>(
          create: (_) => FileProcessingCubit<FileEncryptionOption>(
            processingOption: const FileEncryptionOption(),
            cryptoCoreService: sl.get<CryptoCoreService>(),
            userFileStore: sl.get<UserFileStore>(),
          ),
        ),
        BlocProvider<FileProcessingCubit<FileDecryptionOption>>(
          create: (_) => FileProcessingCubit<FileDecryptionOption>(
            processingOption: const FileDecryptionOption(),
            cryptoCoreService: sl.get<CryptoCoreService>(),
            userFileStore: sl.get<UserFileStore>(),
            pendingWork: sl.get<PendingWorkRepository>(),
          ),
        ),
        BlocProvider<ChatFileInjectorCubit>(
          create: (_) => ChatFileInjectorCubit(
            messageDataRepository: sl.get<MessageDataRepository>(),
          ),
        ),
        BlocProvider<VaultAuthCubit>(
          create: (context) => sl.get<VaultAuthCubit>()..checkVaultStatus(),
          lazy: false,
        ),
      ],
      child: child,
    );
  }
}
