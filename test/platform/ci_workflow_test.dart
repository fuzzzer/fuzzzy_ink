import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The release workflow's structure, pinned from its text (security analysis
/// round 2, 2026-12-22). A signing secret may only be read by a job that
/// names the protected GitHub environment `release` and runs on `v*` tags,
/// and that job builds nothing; the private kit's deploy key is off the
/// disk before the first build command of every job. The GitHub settings
/// that make the environment mean something are in
/// `documents/security/RELEASE.md` §2.1.
///
/// Round 3: naming the environment protects nothing while the same secrets
/// are still repository secrets, or while the environment has no rules. A
/// guard job outside the environment refuses the release in both cases,
/// and every signing job needs it.
void main() {
  final workflow = File('.github/workflows/main.yaml').readAsStringSync();

  /// The one repository secret: the read-only deploy key of the private
  /// design kit, which every branch's build and check jobs need. Nothing
  /// else may be read outside the release environment.
  const repositorySecrets = {'FUZZY_DESIGN_DEPLOY_KEY'};

  const signingJobs = ['android-sign', 'windows-sign', 'macos-sign'];

  /// The job that refuses a release while the settings are incomplete.
  const guard = 'release-secrets-moved';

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
        guard,
      ]),
    );
  });

  test(
      'a job that reads a signing secret names the release environment and '
      'runs on v* tags only', () {
    final signing = <String>[];
    for (final MapEntry(key: name, value: job) in jobs().entries) {
      // The guard only asks whether a name is set; pinned below.
      if (name == guard) continue;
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
    expect(signing, signingJobs);
  });

  group("fail closed until the owner's settings exist (round 3)", () {
    Set<String> signingSecrets() => {
          for (final name in signingJobs) ...secretsReadBy(jobs()[name]!),
        };

    test('there are thirteen signing secrets', () {
      expect(signingSecrets(), hasLength(13));
    });

    test('every signing job needs the guard', () {
      for (final name in signingJobs) {
        final needs = RegExp(r'^    needs: \[(.*)\]$', multiLine: true)
            .firstMatch(jobs()[name]!)
            ?.group(1)
            ?.split(', ');
        expect(needs, contains(guard), reason: name);
      }
    });

    test(
        'the guard names no environment, so what it sees can only be a '
        'repository secret, and it runs on v* tags', () {
      final job = jobs()[guard]!;
      expect(job, isNot(contains('\n    environment:')));
      expect(
        job,
        contains("\n    if: startsWith(github.ref, 'refs/tags/v')\n"),
      );
      expect(commands(job), isNot(contains('checkout')));
    });

    test(
        'the guard asks about every signing secret, and only whether it is '
        'set: no value reaches the job', () {
      final job = commands(jobs()[guard]!);
      expect(secretsReadBy(job), signingSecrets());
      final mentions = RegExp(r'secrets\.[A-Z0-9_]+').allMatches(job).length;
      final presenceOnly = RegExp(
        r"^          LEFT_([A-Z0-9_]+): \$\{\{ secrets\.\1 != '' \}\}$",
        multiLine: true,
      ).allMatches(job).length;
      expect(presenceOnly, 13);
      expect(mentions, presenceOnly);
      // A name still set as a repository secret stops the run.
      expect(job, contains(r'[ "$value" = "true" ] && left+='));
      expect(job, contains('exit 1'));
    });

    test(
        'the guard refuses an environment that is missing or unprotected: '
        'required reviewer, no administrator bypass, v* tags only', () {
      final job = commands(jobs()[guard]!);
      expect(job, contains('permissions: { actions: read }'));
      expect(job, contains(r'gh api "repos/$REPOSITORY/environments/release"'));
      expect(job, contains('select(.type == "required_reviewers")'));
      expect(job, contains('.can_admins_bypass == false'));
      expect(
        job,
        contains('.deployment_branch_policy.custom_branch_policies == true'),
      );
      expect(job, contains('.type == "tag" and .name == "v*"'));
      // Every check ends in a refusal, never in a warning.
      expect('|| refuse'.allMatches(job).length, 6);
      expect(job, contains('refuse() { echo "::error::'));
      expect(job, contains('exit 1; }'));
    });

    test('the repository token of the guard can only read', () {
      final job = jobs()[guard]!;
      expect(
        RegExp(r'^    permissions: (.*?)(\s+#.*)?$', multiLine: true)
            .firstMatch(job)
            ?.group(1),
        '{ actions: read }',
      );
    });
  });

  test('no other job names the release environment', () {
    for (final MapEntry(key: name, value: job) in jobs().entries) {
      if (signingJobs.contains(name)) continue;
      expect(job, isNot(contains('\n    environment:')), reason: name);
    }
  });

  test('a signing job builds nothing and runs no dependency code', () {
    for (final name in signingJobs) {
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
    for (final name in signingJobs) {
      expect(attest, contains(name));
    }
  });

  test(
      'the documented verify commands name the signed APK, the tag and the '
      'commit (round 3)', () {
    final release = File('documents/security/RELEASE.md').readAsStringSync();
    final verify = RegExp(r'gh attestation verify[^\n]*')
        .allMatches(release.substring(release.indexOf('## 3. Verifying')))
        .map((match) => match.group(0)!)
        .where((line) => line.contains(' -R '))
        .toList();
    expect(verify, isNotEmpty);
    for (final line in verify) {
      expect(line, contains('--source-ref'), reason: line);
      expect(line, contains('--source-digest'), reason: line);
      expect(line, isNot(contains('android-apk/')), reason: line);
    }
    expect(release, contains('android-apk-signed/app-production-release.apk'));
    // The false claim of round 2 is gone.
    expect(release, isNot(contains('which is the safe failure')));
  });
}
