import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fuzzzy_ink/lib.dart';
import 'package:path/path.dart' as path;

export 'components/components.dart';

// ignore_for_file: avoid_redundant_argument_values

part 'file_processing_state.dart';

class FileProcessingCubit<ActualProcessingOption extends FileProcessingOption>
    extends Cubit<FileProcessingState> {
  final CryptoCoreService cryptoCoreService;
  final UserFileStore userFileStore;
  final ActualProcessingOption processingOption;

  /// The receive queue's way to the core: a container's key is spent and
  /// its sealed key kept in one step, and the row is written before the
  /// core's copy is acknowledged. Required for [FileDecryptionOption].
  final PendingWorkRepository? pendingWork;

  FileProcessingCubit({
    required this.cryptoCoreService,
    required this.userFileStore,
    required this.processingOption,
    this.pendingWork,
  }) : super(const FileProcessingState());

  StreamSubscription<FileProcessingProgress>? _progressSubscription;
  FileProcessingHandler? _activeFileProcessingHandler;

  static const progressPostingThrottleDuration = Duration(milliseconds: 100);
  Timer? _throttleTimer;
  double? _pendingProgress;

  /// Two size samples this far apart must agree before a container is
  /// received: receiving consumes the container's key message, so a file
  /// that is still being written (a download, a cloud sync) would be kept
  /// cut off, and never open.
  static const inputStabilityProbeDuration = Duration(milliseconds: 500);

  void markProcessedFilesAsReadAndClear({
    required List<FileProcessingData> readProcessedFiles,
  }) {
    final updatedProcessedFilesList = state.processedFiles
        .where(
          (processedFile) => !readProcessedFiles.contains(processedFile),
        )
        .toList();

    emit(
      state.copyWith(
        processedFiles: updatedProcessedFilesList,
      ),
    );
  }

  void addFilesToProcess({
    required String chatId,
    required String chatName,
    required List<String> filePaths,
  }) {
    final now = DateTime.now();

    final newFilesToBeProcessed = filePaths.map(
      (path) => FileProcessingData(
        chatId: chatId,
        chatName: chatName,
        inputFilePath: path,
        encryptionStartTime: now,
        status: FileProcessingStatus.pending,
      ),
    );

    final updatedQueue = [
      ...state.toBeProcessedFiles,
      ...newFilesToBeProcessed,
    ];

    emit(state.copyWith(toBeProcessedFiles: updatedQueue));

    if (state.currentProcessingFile == null) {
      _startNextFileProcessing();
    }
  }

  void _startNextFileProcessing() {
    final toBeProcessedFiles = state.toBeProcessedFiles;

    if (toBeProcessedFiles.isEmpty) {
      emit(state.copyWithCleanProgress());
      return;
    }

    logger.i('FILE PROCESSING: To be processed files: $toBeProcessedFiles');

    final nextFileData = toBeProcessedFiles.first.copyWith(
      status: FileProcessingStatus.inProgress,
      progress: 0,
    );

    final updatedToBeProcessedFiles = [
      nextFileData,
      ...toBeProcessedFiles.skip(1),
    ];

    emit(
      state.copyWith(
        toBeProcessedFiles: updatedToBeProcessedFiles,
        currentProcessingFile: nextFileData,
        progress: 0,
      ),
    );

    _processFile(fileData: nextFileData);
  }

  /// A send streams the picked file into `<name>.fuzz` in the chat's sealed
  /// folder. A receive first copies the container into that folder — the
  /// copy is what the app keeps — then the core spends its key message and
  /// keeps the sealed file key in one step (`PROTOCOL.md` §10.3a), and the
  /// container is unfuzzed once into a hand-off folder to prove every chunk
  /// opens. That plain copy is wiped at once: the row keeps the container
  /// and its sealed key (§9.6), and "Open" unfuzzes it again when asked.
  ///
  /// From the moment the key is spent the container is never thrown away
  /// unless the run proves it damaged: stopped, failed for any other
  /// reason, or not even started, it gets its row and opens from history.
  Future<void> _processFile({
    required FileProcessingData fileData,
  }) async {
    String? keptContainerPath;
    _Job? spentJob;
    try {
      final chatFolderPath = await userFileStore.chatFolder(
        chatName: fileData.chatName,
        chatId: fileData.chatId,
      );

      final FileProcessingHandler handler;
      final _Job job;

      if (processingOption is FileEncryptionOption) {
        final outputPath = await _fuzzedOutputPath(
          chatFolderPath: chatFolderPath,
          inputFilePath: fileData.inputFilePath,
          fuzzedFileIdentificator: fuzzedFileIdentificator,
        );

        final res = await cryptoCoreService.encryptFileForChat(
          chatId: fileData.chatId,
          inputPath: fileData.inputFilePath,
          outputPath: outputPath,
        );
        if (res is CryptoCoreFailure<FileProcessingHandler>) {
          await _failFile(fileData: fileData, type: _failureTypeOf(res.type));
          return;
        }
        handler = (res as CryptoCoreSuccess<FileProcessingHandler>).data;
        job = (keptPath: outputPath, plainPath: null, received: null);
      } else if (processingOption is FileDecryptionOption) {
        final pendingWork = this.pendingWork;
        if (pendingWork == null) {
          throw StateError('The receive queue needs a PendingWorkRepository');
        }
        if (!await _isInputStable(fileData.inputFilePath)) {
          await _failFile(
            fileData: fileData,
            type: FileProcessingFailureType.stillArriving,
          );
          return;
        }

        keptContainerPath = await UserFileNames.uniqueOutputPath(
          path.join(
            chatFolderPath,
            UserFileNames.cleanPickedFileName(
              path.basename(fileData.inputFilePath),
            ),
          ),
        );
        await File(fileData.inputFilePath).copy(keptContainerPath);

        final res = await pendingWork.receiveFile(
          chatId: fileData.chatId,
          containerPath: keptContainerPath,
          outputDirectoryPath: await userFileStore.newHandoffFolder(),
        );
        if (res is CryptoCoreFailure<CryptoCoreReceivedFile>) {
          // Refused: nothing was spent, so nothing is kept.
          await _deleteKeptContainer(keptContainerPath);
          await _failFile(fileData: fileData, type: _failureTypeOf(res.type));
          return;
        }
        final received =
            (res as CryptoCoreSuccess<CryptoCoreReceivedFile>).data;
        job = (
          keptPath: keptContainerPath,
          plainPath: received.outputPath,
          received: received,
        );
        spentJob = job;
        final receivedHandler = received.handler;
        if (receivedHandler == null) {
          await _keepUnopened(fileData: fileData, job: job);
          return;
        }
        handler = receivedHandler;
      } else {
        throw UnimplementedError(
          'Unsupported FileProcessingOption: ${processingOption.runtimeType}',
        );
      }

      _activeFileProcessingHandler = handler;

      _progressSubscription = handler.progressStream.listen(
        (event) => _onProgress(event: event, fileData: fileData, job: job),
      );

      logger.i('FILE PROCESSING: _progressSubscription set up correctly');
    } catch (error) {
      logger.i('FILE PROCESSING: file processing failed: $error');

      if (spentJob != null) {
        await _keepUnopened(fileData: fileData, job: spentJob);
        return;
      }
      if (keptContainerPath != null) {
        await _deleteKeptContainer(keptContainerPath);
      }
      await _failFile(
        fileData: fileData,
        type: FileProcessingFailureType.unknown,
      );
    }
  }

  /// A received container whose key is spent but which did not finish
  /// opening (stopped, a failed run that proves nothing about the file, a
  /// run that never started): the container and its sealed key are kept and
  /// its row is written, so it opens from the person's history. Nothing is
  /// lost and nothing has to be sent again.
  Future<void> _keepUnopened({
    required FileProcessingData fileData,
    required _Job job,
    FileProcessingStatus status = FileProcessingStatus.failed,
    double? progress,
  }) async {
    final received = job.received!;
    final plainPath = job.plainPath;
    if (plainPath != null) await userFileStore.wipe(plainPath);
    final row = await pendingWork!.saveReceivedFile(
      chatId: fileData.chatId,
      receipt: received.receipt,
      keptKey: received.keptKey,
      containerPath: job.keptPath,
      innerName: received.originalName,
    );
    await userFileStore.discardPickedCopy(fileData.inputFilePath);
    _markFileAsFinished(
      fileData: fileData,
      status: status,
      outputFilePath:
          row?.encryptedMessage ?? userFileStore.storedPathOf(job.keptPath),
      keptFileKey: base64Encode(received.keptKey),
      historyRowId: row?.id,
      progress: progress,
      failure: FileProcessingFailure(
        type: FileProcessingFailureType.keptInHistory,
      ),
    );
    _goToNextFileProcessing();
  }

  Future<bool> _isInputStable(String inputFilePath) async {
    final inputFile = File(inputFilePath);
    final lengthBefore = await inputFile.length();
    await Future<void>.delayed(inputStabilityProbeDuration);
    return await inputFile.length() == lengthBefore;
  }

  Future<void> _onProgress({
    required FileProcessingProgress event,
    required FileProcessingData fileData,
    required _Job job,
  }) async {
    if (event.isCancelled) {
      _resetThrottle();
      if (job.received != null) {
        // Stopped after its key was spent: kept, opened from history.
        await _keepUnopened(
          fileData: fileData,
          job: job,
          status: FileProcessingStatus.canceled,
          progress: event.progress,
        );
        logger.i('FILE PROCESSING: Marked as isCancelled $state');
        return;
      }
      await userFileStore.discardPickedCopy(fileData.inputFilePath);
      _markFileAsFinished(
        fileData: fileData,
        status: FileProcessingStatus.canceled,
        outputFilePath: null,
        progress: event.progress,
      );
      _goToNextFileProcessing();
      logger.i('FILE PROCESSING: Marked as isCancelled $state');
      return;
    }

    // A failure is terminal with isComplete set too — it must win.
    if (event.errorMessage != null) {
      _resetThrottle();
      logger.i('FILE PROCESSING: run failed: ${event.errorMessage}');
      final received = job.received;
      if (received == null) {
        await _failFile(
          fileData: fileData,
          type: FileProcessingFailureType.unknown,
          progress: event.progress,
        );
        return;
      }
      if (event.errorMessage != CryptoCoreFailureType.corrupt.name) {
        // The disk filled up, the output could not be written, the store
        // locked: nothing says the file is bad, so it is kept.
        await _keepUnopened(
          fileData: fileData,
          job: job,
          progress: event.progress,
        );
        return;
      }
      // A chunk did not open: the container is damaged and can never open,
      // so it goes, and the core's copy of its key with it.
      final plainPath = job.plainPath;
      if (plainPath != null) await userFileStore.wipe(plainPath);
      await pendingWork!.dropReceivedFile(
        chatId: fileData.chatId,
        receipt: received.receipt,
        containerPath: job.keptPath,
      );
      await _failFile(
        fileData: fileData,
        type: FileProcessingFailureType.cannotOpenAskResend,
        progress: event.progress,
      );
      return;
    }

    if (event.isComplete) {
      _resetThrottle();
      await _finishFile(fileData: fileData, job: job);
      return;
    }

    _handleThrottledProgress(
      fileData: fileData,
      progress: event.progress,
    );
  }

  /// The plain proof copy of a receive is wiped, then its row is written
  /// (the kept container named after the name its sender sealed inside it)
  /// and the core's copy of its key acknowledged, all before the file is
  /// reported finished. A sent file's row is written by the injector.
  Future<void> _finishFile({
    required FileProcessingData fileData,
    required _Job job,
  }) async {
    _updateFileStatus(
      fileData: fileData,
      newStatus: FileProcessingStatus.inProgress,
      newProgress: 1,
    );

    final received = job.received;
    var storedPath = userFileStore.storedPathOf(job.keptPath);
    int? historyRowId;
    if (received != null) {
      final plainPath = job.plainPath;
      if (plainPath != null) await userFileStore.wipe(plainPath);
      final row = await pendingWork!.saveReceivedFile(
        chatId: fileData.chatId,
        receipt: received.receipt,
        keptKey: received.keptKey,
        containerPath: job.keptPath,
        innerName: received.originalName,
      );
      // A row that could not be written now comes with the next unlock;
      // the file is open all the same.
      storedPath = row?.encryptedMessage ?? storedPath;
      historyRowId = row?.id;
    }
    await userFileStore.discardPickedCopy(fileData.inputFilePath);

    _markFileAsFinished(
      fileData: fileData,
      status: FileProcessingStatus.completed,
      outputFilePath: storedPath,
      keptFileKey: received == null ? null : base64Encode(received.keptKey),
      historyRowId: historyRowId,
      progress: 1,
    );
    _goToNextFileProcessing();
    logger.i('FILE PROCESSING: Marked as isComplete $state');
  }

  Future<void> _deleteKeptContainer(String keptContainerPath) async {
    try {
      final kept = File(keptContainerPath);
      if (await kept.exists()) await kept.delete();
    } catch (error) {
      logger.w('FILE PROCESSING: could not delete $keptContainerPath: $error');
    }
  }

  Future<void> _failFile({
    required FileProcessingData fileData,
    required FileProcessingFailureType type,
    double? progress,
  }) async {
    await userFileStore.discardPickedCopy(fileData.inputFilePath);
    _markFileAsFinished(
      fileData: fileData,
      status: FileProcessingStatus.failed,
      outputFilePath: null,
      progress: progress,
      failure: FileProcessingFailure(type: type),
    );
    _goToNextFileProcessing();
  }

  static FileProcessingFailureType _failureTypeOf(CryptoCoreFailureType type) {
    return switch (type) {
      CryptoCoreFailureType.replay => FileProcessingFailureType.alreadyUnfuzzed,
      CryptoCoreFailureType.wrongChat => FileProcessingFailureType.wrongChat,
      CryptoCoreFailureType.tooOld => FileProcessingFailureType.tooOld,
      CryptoCoreFailureType.newerVersion => FileProcessingFailureType.newerApp,
      CryptoCoreFailureType.unprotected =>
        FileProcessingFailureType.unprotected,
      CryptoCoreFailureType.corrupt ||
      CryptoCoreFailureType.unsupportedFormat =>
        FileProcessingFailureType.corrupt,
      _ => FileProcessingFailureType.unknown,
    };
  }

  void _resetThrottle() {
    _throttleTimer?.cancel();
    _throttleTimer = null;
    _pendingProgress = null;
  }

  void _handleThrottledProgress({
    required FileProcessingData fileData,
    required double progress,
  }) {
    if (_throttleTimer != null) {
      _pendingProgress = progress;
      return;
    }

    _updateFileStatus(
      fileData: fileData,
      newStatus: FileProcessingStatus.inProgress,
      newProgress: progress,
    );

    //Timer callback will collect all acumulated _pendingProgress which was saved while progress was being detected when timer was ON.
    _throttleTimer = Timer(progressPostingThrottleDuration, () {
      if (_pendingProgress != null) {
        _updateFileStatus(
          fileData: fileData,
          newStatus: FileProcessingStatus.inProgress,
          newProgress: _pendingProgress!,
        );
        _pendingProgress = null;
      }
      _throttleTimer = null;
    });
  }

  void _markFileAsFinished({
    required FileProcessingData fileData,
    required FileProcessingStatus status,
    required String? outputFilePath,
    String? keptFileKey,
    int? historyRowId,
    double? progress,
    FileProcessingFailure? failure,
  }) {
    final updatedFile = fileData.copyWith(
      status: status,
      outputFilePath: outputFilePath,
      keptFileKey: keptFileKey,
      historyRowId: historyRowId,
      progress: progress ?? fileData.progress,
      isProcessed: true,
      failure: failure,
    );

    final updatedState =
        _removeFromQueueAndAddToProcessed(fileProcessingData: updatedFile);

    final isActive =
        updatedFile.inputFilePath == state.currentProcessingFile?.inputFilePath;

    emit(
      updatedState.copyWith(
        currentProcessingFile: isActive ? null : state.currentProcessingFile,
        progress: isActive ? 0.0 : state.progress,
      ),
    );
  }

  FileProcessingState _removeFromQueueAndAddToProcessed({
    required FileProcessingData fileProcessingData,
  }) {
    final newToBeProcessed = state.toBeProcessedFiles
        .where((e) => e.inputFilePath != fileProcessingData.inputFilePath)
        .toList();
    final newProcessed = [...state.processedFiles, fileProcessingData];

    return state.copyWith(
      toBeProcessedFiles: newToBeProcessed,
      processedFiles: newProcessed,
    );
  }

  void _goToNextFileProcessing() {
    _cleanCurrentFileProcessingResources();
    _startNextFileProcessing();
  }

  void _cleanCurrentFileProcessingResources() {
    _progressSubscription?.cancel();
    _progressSubscription = null;
    _activeFileProcessingHandler = null;
  }

  void _updateFileStatus({
    required FileProcessingData fileData,
    required FileProcessingStatus newStatus,
    required double newProgress,
  }) {
    final updatedToBeProcessedFiles = state.toBeProcessedFiles.map((item) {
      if (item.inputFilePath == fileData.inputFilePath) {
        return item.copyWith(
          status: newStatus,
          progress: newProgress,
        );
      }
      return item;
    }).toList();

    final isActive =
        fileData.inputFilePath == state.currentProcessingFile?.inputFilePath;

    emit(
      state.copyWith(
        toBeProcessedFiles: updatedToBeProcessedFiles,
        progress: isActive ? newProgress : state.progress,
      ),
    );
  }

  void pauseFile() => _activeFileProcessingHandler?.pause();

  void resumeFile() => _activeFileProcessingHandler?.resume();

  void cancelFile() => _activeFileProcessingHandler?.cancel();

  @override
  Future<void> close() {
    _progressSubscription?.cancel();
    _activeFileProcessingHandler = null;
    return super.close();
  }
}

/// `<name>.fuzz` in the chat's folder, or `<name> (1).fuzz`, … when taken:
/// a send never replaces an existing file.
Future<String> _fuzzedOutputPath({
  required String chatFolderPath,
  required String inputFilePath,
  required String fuzzedFileIdentificator,
}) {
  final fileName =
      UserFileNames.cleanPickedFileName(path.basename(inputFilePath));
  return UserFileNames.uniqueOutputPath(
    path.join(chatFolderPath, '$fileName.$fuzzedFileIdentificator'),
  );
}

/// What a running job leaves: the sealed file the row will keep (the sent
/// container, or the received one), and for a receive the plain proof copy
/// in its hand-off folder and what the core answered when it spent the
/// container's key (its sealed key, its receipt, the sender's file name).
typedef _Job = ({
  String keptPath,
  String? plainPath,
  CryptoCoreReceivedFile? received,
});
