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

  /// The started files by id: the running one, and the paused ones that made
  /// room for somebody else's ([pauseFiles]).
  final Map<int, _StartedFile> _started = {};

  int _lastId = 0;

  /// The sizes received files had when they were queued: a file that waited
  /// its turn has its first size sample already ([_isInputStable]).
  final Map<int, FileSizeSample> _queuedLengths = {};

  /// Entries to hold: one that is not running yet does not start.
  final Set<int> _pausedIds = {};

  static const progressPostingThrottleDuration = Duration(milliseconds: 100);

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

  /// Queues [filePaths] behind what is already there and answers the new
  /// entries' ids, in the same order. [isFollowed]: the caller shows how each
  /// one ended ([FileProcessingData.isFollowed]). [sizeSample]: the size a
  /// single file had when the caller first looked, if that was a while ago.
  List<int> addFilesToProcess({
    required String chatId,
    required String chatName,
    required List<String> filePaths,
    bool isFollowed = false,
    FileSizeSample? sizeSample,
  }) {
    final now = DateTime.now();

    final newFilesToBeProcessed = [
      for (final path in filePaths)
        FileProcessingData(
          id: ++_lastId,
          chatId: chatId,
          chatName: chatName,
          inputFilePath: path,
          encryptionStartTime: now,
          status: FileProcessingStatus.pending,
          isFollowed: isFollowed,
        ),
    ];

    if (processingOption is FileDecryptionOption) {
      for (final file in newFilesToBeProcessed) {
        _queuedLengths[file.id] =
            sizeSample ?? FileSizeSample.of(file.inputFilePath);
      }
    }

    final updatedQueue = [
      ...state.toBeProcessedFiles,
      ...newFilesToBeProcessed,
    ];

    emit(state.copyWith(toBeProcessedFiles: updatedQueue));

    if (state.currentProcessingFile == null) {
      _startNextFileProcessing();
    }
    return [for (final file in newFilesToBeProcessed) file.id];
  }

  /// The first entry nobody holds; one that was paused in the middle goes on
  /// where it was.
  void _startNextFileProcessing() {
    final toBeProcessedFiles = state.toBeProcessedFiles;
    final next = toBeProcessedFiles.firstWhereOrNull(
      (file) =>
          !_pausedIds.contains(file.id) &&
          !(_started[file.id]?.isCancelled ?? false),
    );

    if (next == null) {
      emit(state.copyWithCleanProgress());
      return;
    }

    logger.i('FILE PROCESSING: To be processed files: $toBeProcessedFiles');

    final started = _started[next.id];
    final startsOver = started == null || started.isSetAside;
    final nextFileData = next.copyWith(
      status: FileProcessingStatus.inProgress,
      progress: startsOver ? 0 : next.progress,
    );

    emit(
      state.copyWith(
        toBeProcessedFiles: [
          for (final file in toBeProcessedFiles)
            if (file.id == next.id) nextFileData else file,
        ],
        currentProcessingFile: nextFileData,
        progress: nextFileData.progress,
      ),
    );

    if (started == null) {
      _processFile(fileData: nextFileData);
    } else if (started.isSetAside) {
      _openAgain(fileData: nextFileData, started: started);
    } else if (!started.isSteppingAside) {
      // One that is still stepping aside goes on once it has.
      started.handler?.resume();
    }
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
    final started = _started[fileData.id] = _StartedFile();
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
        started.reservedPath = outputPath;
        if (_isCancelled(fileData)) return _stopBeforeStart(fileData);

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
        if (!await _isInputStable(fileData)) {
          await _failFile(
            fileData: fileData,
            type: FileProcessingFailureType.stillArriving,
          );
          return;
        }

        keptContainerPath = await UserFileNames.reserveOutputPath(
          path.join(
            chatFolderPath,
            UserFileNames.cleanPickedFileName(
              path.basename(fileData.inputFilePath),
            ),
          ),
        );
        started.reservedPath = keptContainerPath;
        await File(fileData.inputFilePath).copy(keptContainerPath);
        // The last moment before the key is spent.
        if (_isCancelled(fileData)) {
          await _deleteKeptContainer(keptContainerPath);
          return _stopBeforeStart(fileData);
        }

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

      _run(fileData: fileData, started: started, handler: handler, job: job);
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

  void _run({
    required FileProcessingData fileData,
    required _StartedFile started,
    required FileProcessingHandler handler,
    required _Job job,
  }) {
    started
      ..job = job
      ..handler = handler
      ..subscription = handler.progressStream.listen(
        (event) => _onProgress(event: event, fileData: fileData, job: job),
      );

    logger.i('FILE PROCESSING: progress subscription set up correctly');
    if (started.isCancelled) {
      handler.cancel();
    } else if (_pausedIds.contains(fileData.id)) {
      // Paused while it was being prepared: the next one has the turn.
      _holdRunningFile();
    }
  }

  /// A received file that stepped aside when it was paused: its container is
  /// opened from the start, with the sealed key it was kept with. No key is
  /// spent, so this can happen any number of times.
  Future<void> _openAgain({
    required FileProcessingData fileData,
    required _StartedFile started,
  }) async {
    started.isSetAside = false;
    final job = started.job!;
    final received = job.received!;
    try {
      final plainPath =
          await userFileStore.newHandoffPath(received.originalName);
      final res = await cryptoCoreService.openKeptFileForChat(
        chatId: fileData.chatId,
        inputPath: job.keptPath,
        keptKey: received.keptKey,
        outputPath: plainPath,
      );
      final again =
          (keptPath: job.keptPath, plainPath: plainPath, received: received);
      switch (res) {
        case CryptoCoreSuccess(:final data):
          _run(fileData: fileData, started: started, handler: data, job: again);
        case CryptoCoreFailure():
          // The store locked meanwhile, say: it opens from the history.
          await _keepUnopened(fileData: fileData, job: again);
      }
    } catch (error) {
      logger.w('FILE PROCESSING: a paused file did not go on: $error');
      await _keepUnopened(fileData: fileData, job: job);
    }
  }

  bool _isCancelled(FileProcessingData fileData) =>
      _started[fileData.id]?.isCancelled ?? false;

  /// A received file that did not open but can be tried again is left to the
  /// screen that follows it. Every other picked copy goes now.
  Future<void> _discardInput(
    FileProcessingData fileData,
    FileProcessingFailureType type,
  ) async {
    final isFollowed = state.toBeProcessedFiles
        .any((file) => file.id == fileData.id && file.isFollowed);
    if (processingOption is FileDecryptionOption &&
        isFollowed &&
        type.canTryAgain) {
      return;
    }
    await userFileStore.discardPickedCopy(fileData.inputFilePath);
  }

  /// Cancelled while it was being prepared: no key was spent and nothing was
  /// written, so there is nothing to keep.
  Future<void> _stopBeforeStart(FileProcessingData fileData) async {
    await _discardInput(fileData, FileProcessingFailureType.stoppedBeforeStart);
    _markFileAsFinished(
      fileData: fileData,
      status: FileProcessingStatus.canceled,
      outputFilePath: null,
      failure: FileProcessingFailure(
        type: FileProcessingFailureType.stoppedBeforeStart,
      ),
    );
    _goToNextFileProcessing(fileData);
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
    _goToNextFileProcessing(fileData);
  }

  Future<bool> _isInputStable(FileProcessingData fileData) async {
    final inputFile = File(fileData.inputFilePath);
    final queued = _queuedLengths[fileData.id];
    // Its first sample is old enough only when it was taken well before.
    if (queued != null &&
        queued.since.elapsed > inputStabilityProbeDuration * 2 &&
        await inputFile.length() == await queued.length) {
      return true;
    }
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
      _resetThrottle(fileData);
      final started = _started[fileData.id];
      if (started != null && started.isSteppingAside && !started.isCancelled) {
        return _setAside(fileData: fileData, started: started);
      }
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
      _goToNextFileProcessing(fileData);
      logger.i('FILE PROCESSING: Marked as isCancelled $state');
      return;
    }

    // A failure is terminal with isComplete set too — it must win.
    if (event.errorMessage != null) {
      _resetThrottle(fileData);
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
      _resetThrottle(fileData);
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
    _goToNextFileProcessing(fileData);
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
    if (type == FileProcessingFailureType.appLocked) UnfinishedFiles.add(1);
    await _discardInput(fileData, type);
    _markFileAsFinished(
      fileData: fileData,
      status: FileProcessingStatus.failed,
      outputFilePath: null,
      progress: progress,
      failure: FileProcessingFailure(type: type),
    );
    _goToNextFileProcessing(fileData);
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
      CryptoCoreFailureType.storeLocked => FileProcessingFailureType.appLocked,
      _ => FileProcessingFailureType.unknown,
    };
  }

  void _resetThrottle(FileProcessingData fileData) =>
      _started[fileData.id]?.resetThrottle();

  void _handleThrottledProgress({
    required FileProcessingData fileData,
    required double progress,
  }) {
    final started = _started[fileData.id];
    if (started == null) return;
    if (started.throttleTimer != null) {
      started.pendingProgress = progress;
      return;
    }

    _updateFileStatus(
      fileData: fileData,
      newStatus: FileProcessingStatus.inProgress,
      newProgress: progress,
    );

    //Timer callback will collect all acumulated _pendingProgress which was saved while progress was being detected when timer was ON.
    started.throttleTimer = Timer(progressPostingThrottleDuration, () {
      if (started.pendingProgress != null) {
        _updateFileStatus(
          fileData: fileData,
          newStatus: FileProcessingStatus.inProgress,
          newProgress: started.pendingProgress!,
        );
        started.pendingProgress = null;
      }
      started.throttleTimer = null;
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
    _pausedIds.remove(fileData.id);
    _queuedLengths.remove(fileData.id);
    final updatedFile = fileData.copyWith(
      // Its screen may have closed since it started.
      isFollowed: state.toBeProcessedFiles
          .firstWhereOrNull((file) => file.id == fileData.id)
          ?.isFollowed,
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

    final isActive = updatedFile.id == state.currentProcessingFile?.id;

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
        .where((e) => e.id != fileProcessingData.id)
        .toList();
    final newProcessed = [...state.processedFiles, fileProcessingData];

    return state.copyWith(
      toBeProcessedFiles: newToBeProcessed,
      processedFiles: newProcessed,
    );
  }

  void _goToNextFileProcessing(FileProcessingData ended) {
    _started.remove(ended.id)?.dispose();
    final running = state.currentProcessingFile;
    // A paused one ended while somebody else's file runs.
    if (running != null && running.id != ended.id) return;
    _startNextFileProcessing();
  }

  void _updateFileStatus({
    required FileProcessingData fileData,
    required FileProcessingStatus newStatus,
    required double newProgress,
  }) {
    final updatedToBeProcessedFiles = state.toBeProcessedFiles.map((item) {
      if (item.id == fileData.id) {
        return item.copyWith(
          status: newStatus,
          progress: newProgress,
        );
      }
      return item;
    }).toList();

    final isActive = fileData.id == state.currentProcessingFile?.id;

    emit(
      state.copyWith(
        toBeProcessedFiles: updatedToBeProcessedFiles,
        progress: isActive ? newProgress : state.progress,
      ),
    );
  }

  /// Holds the entries [ids] (what [addFilesToProcess] answered): the running
  /// one pauses, one that is still waiting does not start, and the next entry
  /// nobody holds gets the turn. Entries of anyone else are never touched, here
  /// and below.
  ///
  /// A file that is being locked pauses where it is, because a new start would
  /// spend another key; its job keeps one of the core's few threads meanwhile,
  /// so whoever pauses many limits them. A file that is being opened steps
  /// aside instead ([_holdRunningFile]).
  void pauseFiles(Iterable<int> ids) {
    _pausedIds.addAll(ids);
    _holdRunningFile();
  }

  /// Nothing happens while the running file is not to be held, or is still
  /// being prepared: then it pauses as soon as it can ([_processFile]).
  void _holdRunningFile() {
    final runningId = state.currentProcessingFile?.id;
    final handler = _started[runningId]?.handler;
    if (handler == null || !_pausedIds.contains(runningId)) return;
    final started = _started[runningId]!;
    if (started.job?.received != null) {
      // Its container and key are kept already. The job ends, and with it the
      // thread it holds and the half-written plain proof.
      started.isSteppingAside = true;
      handler.cancel();
    } else {
      handler.pause();
    }
    _startNextFileProcessing();
  }

  /// The job of a paused received file has ended; nothing plain is left of it.
  Future<void> _setAside({
    required FileProcessingData fileData,
    required _StartedFile started,
  }) async {
    unawaited(started.subscription?.cancel());
    started
      ..handler = null
      ..subscription = null;
    if (started.job?.plainPath case final plainPath?) {
      await userFileStore.wipe(plainPath);
    }
    started
      ..isSteppingAside = false
      ..isSetAside = true;
    if (isClosed) return;
    if (started.isCancelled) {
      return _keepUnopened(
        fileData: fileData,
        job: started.job!,
        status: FileProcessingStatus.canceled,
      );
    }
    // Somebody pressed Go on in the meantime.
    if (state.currentProcessingFile?.id == fileData.id) {
      await _openAgain(fileData: fileData, started: started);
    }
  }

  /// They go on when it is their turn: at once when nothing else runs.
  void resumeFiles(Iterable<int> ids) {
    _pausedIds.removeAll(ids);
    if (state.currentProcessingFile != null) return;
    if (state.toBeProcessedFiles.isNotEmpty) _startNextFileProcessing();
  }

  /// The app locked: whatever still waits leaves the queue without a message,
  /// as it could not start any more. A started file goes on, also a paused
  /// one; its key is out of the store already. Answers how many left; nothing
  /// was spent for them.
  int dropWaitingAtLock() {
    final all = {for (final file in state.toBeProcessedFiles) file.id};
    final left = _takeOff(all, isLocking: true);
    resumeFiles(all);
    return left.length;
  }

  /// Stops the entries [ids]: the running one ends as
  /// [FileProcessingStatus.canceled] (or completes, when it was faster), and
  /// the ones still waiting leave the queue without a trace, their picked
  /// copies deleted. Answers the ids that left; nothing was spent for them.
  Set<int> cancelFiles(Iterable<int> ids) {
    final cancelled = ids.toSet();
    final leaving = _takeOff(cancelled);
    for (final MapEntry(key: id, value: started) in {..._started}.entries) {
      if (!cancelled.contains(id) || started.isCancelled) continue;
      started.isCancelled = true;
      // One that steps aside is stopping already.
      if (!started.isSteppingAside) started.handler?.cancel();
      if (!started.isSetAside) continue;
      // Nothing runs that could say it was stopped.
      final file =
          state.toBeProcessedFiles.firstWhereOrNull((file) => file.id == id);
      if (file == null) continue;
      unawaited(
        _keepUnopened(
          fileData: file,
          job: started.job!,
          status: FileProcessingStatus.canceled,
        ),
      );
    }
    return leaving;
  }

  /// Takes the waiting ones of [ids] off the queue; the started ones stay.
  Set<int> _takeOff(Set<int> ids, {bool isLocking = false}) {
    final leaving = [
      for (final file in state.toBeProcessedFiles)
        if (!_started.containsKey(file.id) && ids.contains(file.id)) file,
    ];
    leaving.map((file) => file.id).forEach(_queuedLengths.remove);
    if (leaving.isNotEmpty) {
      final left = [
        for (final file in state.toBeProcessedFiles)
          if (!leaving.contains(file)) file,
      ];
      emit(state.copyWith(toBeProcessedFiles: left));
      for (final file in leaving) {
        // Another entry may still need the same file.
        if (left.any((other) => other.inputFilePath == file.inputFilePath)) {
          continue;
        }
        // Its key is not spent: the screen that follows it still has it.
        if (!isLocking &&
            file.isFollowed &&
            processingOption is FileDecryptionOption) {
          continue;
        }
        unawaited(userFileStore.discardPickedCopy(file.inputFilePath));
      }
    }
    _pausedIds.removeAll(ids);
    return {for (final file in leaving) file.id};
  }

  /// The screen that followed [ids] closed: they go on in the queue (never
  /// held), and the app itself says when one of them fails.
  void unfollowFiles(Iterable<int> ids) {
    resumeFiles(ids);
    final left = ids.toSet();
    FileProcessingData unfollow(FileProcessingData file) =>
        left.contains(file.id) ? file.copyWith(isFollowed: false) : file;
    final current = state.currentProcessingFile;
    emit(
      state.copyWith(
        currentProcessingFile: current == null ? null : unfollow(current),
        toBeProcessedFiles: state.toBeProcessedFiles.map(unfollow).toList(),
      ),
    );
  }

  @override
  Future<void> close() {
    for (final started in _started.values) {
      started.dispose();
    }
    _started.clear();
    return super.close();
  }
}

/// What the queue holds on to for one file from its start to its end.
class _StartedFile {
  /// Null while the file is still being prepared.
  FileProcessingHandler? handler;
  StreamSubscription<FileProcessingProgress>? subscription;

  /// Also while there is no handler to tell yet.
  bool isCancelled = false;

  _Job? job;

  /// The name in the person's folder nobody else may take meanwhile.
  String? reservedPath;

  /// Paused in the middle of opening: its job is ending, or has ended and is
  /// started again when it goes on ([FileProcessingCubit._openAgain]).
  bool isSteppingAside = false;
  bool isSetAside = false;

  Timer? throttleTimer;
  double? pendingProgress;

  void resetThrottle() {
    throttleTimer?.cancel();
    throttleTimer = null;
    pendingProgress = null;
  }

  void dispose() {
    resetThrottle();
    subscription?.cancel();
    if (reservedPath case final reserved?) {
      UserFileNames.releaseOutputPath(reserved);
    }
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
  return UserFileNames.reserveOutputPath(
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
