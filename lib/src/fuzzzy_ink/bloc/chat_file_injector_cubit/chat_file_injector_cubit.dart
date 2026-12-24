import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fuzzzy_ink/lib.dart';

part 'chat_file_injector_state.dart';

class ChatFileInjectorCubit extends Cubit<ChatFileInjectorState> {
  ChatFileInjectorCubit({
    required this.messageDataRepository,
  }) : super(
          const ChatFileInjectorState(
            status: StateStatus.initial,
          ),
        );

  final MessageDataRepository messageDataRepository;

  Future<void> injectProcessedFile({
    required List<FileProcessingData> processedFiles,
    required bool filesAreEncrypted,
  }) async {
    if (processedFiles.isEmpty) {
      emit(
        state.copyWith(
          status: StateStatus.failed,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        status: StateStatus.loading,
      ),
    );

    final List<Future<int>> addMessageFutures = [];
    final List<FileProcessingData> failedToAddProcessedFiles = [];

    for (final file in processedFiles) {
      final outputPath = file.outputFilePath;

      if (outputPath == null) {
        failedToAddProcessedFiles.add(file);
        continue;
      }

      // A received file's row is written by the receive queue itself,
      // before the core's copy of its key is acknowledged
      // ([PendingWorkRepository.saveReceivedFile]); only sent files get
      // their row here.
      if (!filesAreEncrypted) {
        if (file.status != FileProcessingStatus.completed) {
          failedToAddProcessedFiles.add(file);
        }
        continue;
      }

      if (file.status == FileProcessingStatus.completed) {
        final message = MessageData(
          id: 0,
          type: MessageType.file,
          chatId: file.chatId,
          encryptedMessage: outputPath,
          decryptedMessage: '',
          sentAt: DateTime.now(),
          isSent: filesAreEncrypted,
          keptFileKey: file.keptFileKey,
        );

        final addMessageFuture = messageDataRepository.addMessage(
          message,
          notifyListeners: true,
        );

        addMessageFutures.add(addMessageFuture);
      } else {
        failedToAddProcessedFiles.add(file);
      }
    }

    await addMessageFutures.wait;

    emit(
      state.copyWith(
        status: StateStatus.success,
        // An open screen shows how the files it follows ended, and the ones
        // the lock kept from starting are counted already.
        failedToAddProcessedFiles: [
          for (final file in failedToAddProcessedFiles)
            if (!file.isFollowed &&
                file.failure?.type != FileProcessingFailureType.appLocked)
              file,
        ],
      ),
    );
  }
}
