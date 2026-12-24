import 'dart:io';

/// How large a file was at one moment. A second look long enough after it
/// that finds the same size says the file has arrived
/// (`FileProcessingCubit.inputStabilityProbeDuration`).
class FileSizeSample {
  FileSizeSample.of(String filePath)
      : length = File(filePath)
            .length()
            .then<int?>((length) => length, onError: (_) => null),
        since = Stopwatch()..start();

  /// Null when it could not be read.
  final Future<int?> length;
  final Stopwatch since;
}
