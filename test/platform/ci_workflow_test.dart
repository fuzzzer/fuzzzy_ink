import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The code-quality parts of the workflow, pinned from its text: the private
/// kit's deploy key is off the disk before the first build command of every
/// job that fetched it, the ML-KEM known answers run on every shipping
/// architecture, and the libcrux build switches are checked.
///
/// Release signing is not pinned here: it is managed outside this
/// repository's code work, and the signing steps are as published.
void main() {
  final workflow = File('.github/workflows/main.yaml').readAsStringSync();

  /// Each job's text by name: a job starts at a two-space key under `jobs:`.
  Map<String, String> jobs() {
    final body = workflow.substring(workflow.indexOf('\njobs:\n') + 7);
    final starts = RegExp(r'^  ([A-Za-z0-9_-]+):[ \t]*$', multiLine: true)
        .allMatches(body)
        .toList();
    return {
      for (var i = 0; i < starts.length; i++)
        starts[i].group(1)!: body.substring(
          starts[i].start,
          i + 1 < starts.length ? starts[i + 1].start : body.length,
        ),
    };
  }

  /// The job's lines that run something, without comments.
  String commands(String job) => job
      .split('\n')
      .where((line) => !line.trimLeft().startsWith('#'))
      .join('\n');

  test('the jobs are found', () {
    expect(
      jobs().keys,
      containsAll([
        'rust',
        'flutter-test',
        'android',
        'linux',
        'windows',
        'macos',
        'rust-linux-arm64',
        'rust-armv7',
        'rust-repro',
        'attest',
      ]),
    );
  });

  test(
      "the private kit's deploy key is deleted before the first build "
      'command of every job that fetched it, cargo build included', () {
    var withKey = 0;
    for (final MapEntry(key: name, value: text) in jobs().entries) {
      final job = commands(text);
      final keyAt = job.indexOf('./.github/actions/pub-git-auth\n');
      if (keyAt < 0) continue;
      withKey++;
      final cleanupAt = job.indexOf('./.github/actions/pub-git-auth-cleanup');
      expect(cleanupAt, greaterThan(keyAt), reason: '$name never deletes it');
      final whileKeyIsThere = job.substring(keyAt, cleanupAt);
      for (final build in [
        'cargo build',
        'cargo test',
        'flutter build',
        'flutter test',
        'flutter analyze',
      ]) {
        expect(
          whileKeyIsThere,
          isNot(contains(build)),
          reason: '$name runs "$build" while the deploy key is on disk',
        );
      }
      expect(whileKeyIsThere, contains('flutter pub get --enforce-lockfile'));
    }
    expect(withKey, greaterThanOrEqualTo(5));
  });

  test(
      'the ML-KEM known answers run on x86_64, the portable path, Apple '
      'silicon, aarch64 Linux and armv7', () {
    const knownAnswers = '--locked -- vectors:: pq::';
    final rust = commands(jobs()['rust']!);
    expect(rust, contains(r'test "$(uname -m)" = x86_64'));
    expect(knownAnswers.allMatches(rust).length, 2);
    expect(rust, contains('LIBCRUX_DISABLE_SIMD128: "1"'));
    expect(rust, contains('LIBCRUX_DISABLE_SIMD256: "1"'));
    final macos = commands(jobs()['macos']!);
    expect(macos, contains(r'test "$(uname -m)" = arm64'));
    expect(macos, contains(knownAnswers));
    final arm64 = commands(jobs()['rust-linux-arm64']!);
    expect(arm64, contains(r'test "$(uname -m)" = aarch64'));
    expect(arm64, contains(knownAnswers));
    expect(
      commands(jobs()['rust-armv7']!),
      contains(
        '--locked --target armv7-unknown-linux-gnueabihf -- vectors:: pq::',
      ),
    );
  });

  test('the libcrux build switches are checked where a core is built', () {
    for (final name in ['rust', 'rust-repro']) {
      final job = commands(jobs()[name]!);
      expect(job, contains('libcrux build switches are unset'), reason: name);
      expect(
        job,
        contains(
          'for name in LIBCRUX_DISABLE_SIMD128 LIBCRUX_DISABLE_SIMD256 '
          'LIBCRUX_ENABLE_SIMD128 LIBCRUX_ENABLE_SIMD256; do',
        ),
        reason: name,
      );
    }
  });

  test('a release waits for the known answers on both ARM runners', () {
    final attest = jobs()['attest']!;
    expect(attest, contains('rust-linux-arm64'));
    expect(attest, contains('rust-armv7'));
  });
}
