import 'package:fuzzzy_ink/src/src.dart';

/// What `AppRouter.files` takes as `extra`: the dropped or chosen
/// [filePaths] (none to show only what the app's queue has), and whose page
/// they were dropped on ([person]; null from Home). [returnsToPerson]: that page, or a screen of its flow, is right
/// underneath, so Done closes this one.
class FilesPagePayload {
  const FilesPagePayload({
    required this.filePaths,
    this.person,
    this.returnsToPerson = false,
  });

  final List<String> filePaths;
  final ChatGeneralData? person;
  final bool returnsToPerson;
}
