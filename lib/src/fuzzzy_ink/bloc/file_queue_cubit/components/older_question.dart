import 'package:fuzzzy_ink/src/src.dart';

/// "Something older is missing": what the person is asked, whom it is about and
/// exactly which files the answer is for ([ListedFile.id]).
class OlderQuestion {
  const OlderQuestion({
    required this.people,
    required this.ids,
    this.isAboutRemoving = false,
  });

  final List<ChatGeneralData> people;
  final Set<String> ids;

  /// Taking [ids] off a run would put them out of reach; that run opens
  /// nothing newer until the answer.
  final bool isAboutRemoving;
}
