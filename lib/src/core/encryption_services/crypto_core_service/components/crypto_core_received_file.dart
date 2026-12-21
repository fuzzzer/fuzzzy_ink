import 'dart:typed_data';

import 'package:fuzzzy_ink/lib.dart';

/// A chat-mode file receive whose key message is spent: the file key sealed
/// under the chat's history key ([keptKey]), with which the kept container
/// opens again (`CryptoCoreService.openKeptFileForChat`), the name the
/// sender sealed inside it, and the [receipt] to acknowledge once the
/// container's history row is written (`PROTOCOL.md` §10.3a).
///
/// [handler] streams the first opening to [outputPath] (the sender's file
/// name inside the directory the caller chose). Both are null when that run
/// could not even start: the key is spent and kept all the same, so the
/// container is kept and opens from history.
class CryptoCoreReceivedFile {
  final String? outputPath;
  final FileProcessingHandler? handler;
  final Uint8List keptKey;
  final String receipt;
  final String originalName;

  const CryptoCoreReceivedFile({
    required this.outputPath,
    required this.handler,
    required this.keptKey,
    required this.receipt,
    required this.originalName,
  });
}
