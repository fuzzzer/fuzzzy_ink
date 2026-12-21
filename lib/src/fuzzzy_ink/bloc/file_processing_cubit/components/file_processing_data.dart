import 'package:fuzzzy_ink/lib.dart';

class FileProcessingData {
  final String chatId;
  final String chatName;
  final DateTime encryptionStartTime;
  final bool isProcessed;
  final String inputFilePath;

  /// Once completed: where the sealed file is kept, relative to the app's
  /// sealed folder (`UserFileStore.storedPathOf`).
  final String? outputFilePath;

  /// A completed receive: the kept container's file key, sealed under the
  /// chat's history key, base64 (`PROTOCOL.md` §9.6).
  final String? keptFileKey;

  /// A receive whose history row the queue already wrote (`null` when it
  /// could not yet: the next unlock writes it).
  final int? historyRowId;
  final FileProcessingStatus status;
  final double progress; // value between 0 and 1
  // set with FileProcessingStatus.failed, and on a canceled receive
  final FileProcessingFailure? failure;

  const FileProcessingData({
    required this.chatId,
    required this.chatName,
    required this.inputFilePath,
    required this.encryptionStartTime,
    this.isProcessed = false,
    this.outputFilePath,
    this.keptFileKey,
    this.historyRowId,
    this.status = FileProcessingStatus.pending,
    this.progress = 0.0,
    this.failure,
  });

  FileProcessingData copyWith({
    String? chatId,
    String? chatName,
    DateTime? encryptionStartTime,
    bool? isProcessed,
    String? inputFilePath,
    String? outputFilePath,
    String? keptFileKey,
    int? historyRowId,
    FileProcessingStatus? status,
    double? progress,
    FileProcessingFailure? failure,
  }) =>
      FileProcessingData(
        chatId: chatId ?? this.chatId,
        chatName: chatName ?? this.chatName,
        encryptionStartTime: encryptionStartTime ?? this.encryptionStartTime,
        isProcessed: isProcessed ?? this.isProcessed,
        inputFilePath: inputFilePath ?? this.inputFilePath,
        outputFilePath: outputFilePath ?? this.outputFilePath,
        keptFileKey: keptFileKey ?? this.keptFileKey,
        historyRowId: historyRowId ?? this.historyRowId,
        status: status ?? this.status,
        progress: progress ?? this.progress,
        failure: failure ?? this.failure,
      );

  @override
  String toString() {
    return 'FileProcessingData(chatId: $chatId, chatName: $chatName, encryptionStartTime: $encryptionStartTime, isProcessed: $isProcessed, inputFilePath: $inputFilePath, outputFilePath: $outputFilePath, status: $status, progress: $progress, failure: ${failure?.type})';
  }
}
