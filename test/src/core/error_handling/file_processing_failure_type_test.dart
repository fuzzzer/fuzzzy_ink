import 'package:flutter_test/flutter_test.dart';
import 'package:fuzzzy_ink/src/src.dart';

void main() {
  test('an unprotected chat file is refused in plain words', () {
    final en = FuzzzyInkLocalizationsEn();
    expect(
      FileProcessingFailureType.unprotected.toUiMessage(en),
      "This file isn't quantum-protected, so it wasn't opened. Ask them to "
      'lock it again.',
    );
  });
}
