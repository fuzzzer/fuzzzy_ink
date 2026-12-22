import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The release workflow's structure, pinned from its text (security analysis
/// round 2, 2026-12-22). A signing secret may only be read by a job that
/// names the protected GitHub environment `release` and runs on `v*` tags,
/// and that job builds nothing; the private kit's deploy key is off the
/// disk before the first build command of every job. The GitHub settings
/// that make the environment mean something are in
/// `documents/security/RELEASE.md` §2.1.
void main() {
  final workflow = File('.github/workflows/main.yaml').readAsStringSync();

  /// The deploy keys every branch's build and check jobs need; read-only.
  const repositorySecrets = {
    'FUZZY_DESIGN_DEPLOY_KEY',
    'FUZZZY_HANDBOOK_DEPLOY_KEY',
  };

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

  Set<String> secretsReadBy(String job) =>
      RegExp(r'secrets\.([A-Z0-9_]+)').allMatches(job).map((m) {
        return m.group(1)!;
      }).toSet();

  /// The job's lines that run something, without comments.
  String commands(String job) => job
      .split('\n')
      .where((line) => !line.trimLeft().startsWith('#'))
      .join('\n');

  test('the jobs are found', () {
    expect(
      jobs().keys,
      containsAll([
        'flutter-test',
        'android',
        'android-sign',
        'windows',
        'windows-sign',
        'macos',
        'macos-sign',
        'attest',
      ]),
    );
  });

  test(
      'a job that reads a signing secret names the release environment and '
      'runs on v* tags only', () {
    final signing = <String>[];
    for (final MapEntry(key: name, value: job) in jobs().entries) {
      final secrets = secretsReadBy(job).difference(repositorySecrets);
      if (secrets.isEmpty) continue;
      signing.add(name);
      expect(
        job,
        contains('\n    environment: release\n'),
        reason: '$name reads $secrets outside the release environment',
      );
      expect(
        job,
        contains("\n    if: startsWith(github.ref, 'refs/tags/v')\n"),
        reason: '$name reads $secrets on a run that is not a release tag',
      );
    }
    expect(signing, ['android-sign', 'windows-sign', 'macos-sign']);
  });

  test('no other job names the release environment', () {
    for (final MapEntry(key: name, value: job) in jobs().entries) {
      if (const {'android-sign', 'windows-sign', 'macos-sign'}.contains(name)) {
        continue;
      }
      expect(job, isNot(contains('environment:')), reason: name);
    }
  });

  test('a signing job builds nothing and runs no dependency code', () {
    for (final name in ['android-sign', 'windows-sign', 'macos-sign']) {
      final job = commands(jobs()[name]!);
      for (final build in [
        'flutter build',
        'flutter pub',
        'flutter test',
        'cargo ',
        'gradle',
        'pod install',
        'npm ',
        'pub-git-auth',
      ]) {
        expect(job, isNot(contains(build)), reason: '$name runs "$build"');
      }
    }
    // The Android one has no checkout at all; the other two fetch only
    // their signing script (and the entitlements file it signs with).
    expect(commands(jobs()['android-sign']!), isNot(contains('checkout')));
    for (final name in ['windows-sign', 'macos-sign']) {
      final job = jobs()[name]!;
      expect(job, contains('sparse-checkout:'), reason: name);
      expect(job, contains('sparse-checkout-cone-mode: false'), reason: name);
    }
  });

  test('the build jobs sign nothing: no signing secret, no signing script', () {
    for (final name in ['android', 'windows', 'macos', 'linux']) {
      final job = commands(jobs()[name]!);
      expect(secretsReadBy(job).difference(repositorySecrets), isEmpty);
      expect(job, isNot(contains('sign_macos_direct')), reason: name);
      expect(job, isNot(contains('sign_windows_release')), reason: name);
      expect(job, isNot(contains('apksigner')), reason: name);
    }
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

  test('the attestation waits for all three signing jobs', () {
    final attest = jobs()['attest']!;
    for (final name in ['android-sign', 'windows-sign', 'macos-sign']) {
      expect(attest, contains(name));
    }
  });
}
