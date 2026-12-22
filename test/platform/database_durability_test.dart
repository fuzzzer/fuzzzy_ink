import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The app acknowledges a kept result to the core right after its own
/// history row is written, and the core then drops its copy. So the row
/// must be on disk when the write returns: the database is opened with
/// relaxed durability off (security analysis round 2, 2026-12-22: after a
/// power loss the last row could be gone while the core's copy was already
/// dropped). The real database library does not load in a Dart test, so
/// the call is pinned from its source.
void main() {
  final source =
      File('lib/src/core/dependency_injection.dart').readAsStringSync();

  test('the database is opened once, with relaxed durability off', () {
    expect('Isar.open('.allMatches(source), hasLength(1));
    final call = source.substring(source.indexOf('Isar.open('));
    final end = call.indexOf(');');
    expect(call.substring(0, end), contains('relaxedDurability: false'));
    expect(source, isNot(contains('relaxedDurability: true')));
  });
}
