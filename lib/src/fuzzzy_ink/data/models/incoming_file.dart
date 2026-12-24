import 'package:fuzzzy_ink/src/src.dart';
import 'package:path/path.dart' as path;

/// Why a picked or dropped thing cannot be used at all.
enum FileSetback {
  folder,

  /// Moved or deleted since it was chosen.
  missing,
  unreadable,
}

/// One picked or dropped file, recognised by its content. A [setback] says it
/// cannot be used at all, a [recognition] what Fuzzzy Ink made of it; with
/// neither it is an ordinary file, ready to be locked.
class IncomingFile {
  const IncomingFile({
    required this.filePath,
    required this.key,
    this.size = 0,
    this.recognition,
    this.setback,
  });

  final String filePath;

  /// The file itself, whatever way its path was written: two paths to one
  /// file have one key.
  final String key;
  final int size;
  final Recognition? recognition;
  final FileSetback? setback;

  String get name => baseNameOf(filePath);

  bool get isOrdinary => recognition == null && setback == null;

  /// An ordinary file that is only named like a locked one.
  bool get isOnlyNamedLocked => isOrdinary && isNamedLocked(filePath);

  static bool isNamedLocked(String filePath) =>
      filePath.toLowerCase().endsWith('.$fuzzedFileIdentificator');

  static String baseNameOf(String filePath) =>
      UserFileNames.forDisplay(path.basename(filePath));

  /// Never the name or the content: states end up in logs.
  @override
  String toString() =>
      'IncomingFile(${recognition.runtimeType}, setback: $setback)';
}
