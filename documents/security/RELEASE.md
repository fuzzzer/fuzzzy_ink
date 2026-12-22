# Release procedure, attestations and reproducibility

How a Fuzzzy Ink release is cut from `.github/workflows/main.yaml`, what the pipeline proves about the
artifacts, what it does **not** prove, and how anyone can check both.

## 1. Cutting a release

Every push already runs the full matrix (`rust`, `flutter-test`, `android`, `linux`, `windows`, `macos`,
`rust-repro` ×2 + `rust-repro-compare`). A release is the same workflow on a `v*` tag, which additionally
runs the settings check `release-secrets-moved`, the three signing jobs (`android-sign`, `macos-sign`,
`windows-sign`) and `attest`.

Before the first release from this workflow the owner makes the GitHub settings of §2.1 once. Until the
environment and the move of the secrets (steps 1 to 5) are complete the tag run stops in
`release-secrets-moved` and nothing is signed. The tag rule and the branch rule (steps 6 and 7) are **not**
checked by the workflow, so a green settings check does not mean they exist: look at them by eye before the
first tag (Settings → Rules → Rulesets lists both as *Active*, the tag ruleset targets `v*` with only the
owner on its bypass list, and `CODEOWNERS` is on `main` and `dev`). Without the tag rule anyone with write
access can create a `v*` tag on any commit; signing still waits for the reviewer's click.

1. The commit to release is on a branch with a green run. Bump `version:` in `pubspec.yaml` (release
   candidates keep the previous version; only the final tag bumps it) and commit.
2. Tag it — annotated, from that exact commit — and push the tag:
   ```sh
   git tag -a v1.2.3 -m "fuzzzy_ink v1.2.3"
   git push origin v1.2.3
   ```
   Only an account on the bypass list of the tag rule (§2.1 step 6) can push a `v*` tag: the owner, or the
   role that cuts releases. For anyone else, an agent included, GitHub refuses the push; that is the rule
   working, and the owner pushes the tag.
3. Wait for the tag run (`gh run list --workflow fuzzzy_ink --event push --branch v1.2.3`; the Android job is
   the long pole, ≈ 11 min of machine time). The build and check jobs run on their own. Then the run **waits
   for the owner**: each of the three signing jobs shows "Waiting for review", and the owner opens the run on
   GitHub and clicks *Review deployments* → tick `release` → *Approve and deploy* (one click can approve all
   three). `gh run watch` just sits there until then; it is not stuck. A job nobody approves is failed by
   GitHub after 30 days. Approve only a run whose tag and commit are the ones you meant to release.
   Every job must be green — `attest` needs all of them, so a red or unapproved job means no attestation
   and no release.
4. Download and check everything the run produced (§3), then attach the artifacts and `SHA256SUMS` to a
   GitHub Release (`gh release create v1.2.3 …`). Creating the Release is the publisher's step after the
   owner's go; the pipeline only produces and attests the files.

### 1.1 As run for `v1.1.0` (2026-09-13, from the branch worktree, `agent/chat-harden-rust-crypto-core`)

This is the record of that release, kept as it ran. Since then the signed APK moved to `android-apk-signed/`,
the tag needs the owner's approval click (§1 step 3), and a verify command names the tag and the commit: use
§1 and §3 for a release today, not the commands below.

The bump touches **two** files: `pubspec.yaml` and the Flutter SBOM, which embeds the pub version
(`pkg:pub/fuzzzy_ink@<version>`) — without regenerating it `./sbom.sh flutter --check` fails the `flutter-test` job.

```sh
# 1. bump + changelog + this section, on a green tip (d3b24e3)
sed -i '' 's/^version: 1\.0\.0+1$/version: 1.1.0+2/' pubspec.yaml
./sbom.sh flutter && ./sbom.sh flutter --check                  # SBOM diff must be the version lines only
$EDITOR CHANGELOG.md documents/security/RELEASE.md
git add pubspec.yaml CHANGELOG.md documents/security/RELEASE.md documents/security/sbom/flutter.cdx.json
git diff --cached --check && git diff --cached | grep -iEc 'api[_-]?key|secret|token|password|BEGIN.*PRIVATE'
git commit -F msg.txt                                           # chore(release): v1.1.0 — …
git push origin agent/chat-harden-rust-crypto-core && git ls-remote --heads origin agent/chat-harden-rust-crypto-core
gh run list -R fuzzzer/fuzzzy_ink --commit "$(git rev-parse HEAD)" ; gh run watch <push-run-id> --exit-status

# 2. full regression on that exact tip, locally (the same gates CI runs)
( cd rust/fuzzy_crypto_core && cargo fmt --check && cargo clippy --all-targets --locked -- -D warnings && cargo test --locked )
fvm flutter analyze --fatal-infos --fatal-warnings
fvm dart format --output=none --set-exit-if-changed lib test
( cd rust/fuzzy_crypto_core && cargo build --release --locked ) && fvm flutter test
./sbom.sh rust --check && ./sbom.sh flutter --check

# 3. tag the release commit, annotated, and watch the tag run (ten jobs incl. attest)
git tag -a v1.1.0 -m "Fuzzzy Ink 1.1.0 — Rust crypto core; see documents/security/HARDENING_2026.md"
git push origin v1.1.0 && git ls-remote --tags origin v1.1.0
gh run list -R fuzzzer/fuzzzy_ink --event push --branch v1.1.0 ; gh run watch <tag-run-id> --exit-status

# 4. verify the tag's artifacts once (§3), then delete the download
gh run download <tag-run-id> -R fuzzzer/fuzzzy_ink -D rel && cd rel
shasum -a 256 -c sha256sums/SHA256SUMS
for f in android-apk/app-production-release.apk linux-bundle/lib/libfuzzy_crypto_core.so macos-app/fuzzzy_ink-macos.zip; do
  gh attestation verify "$f" -R fuzzzer/fuzzzy_ink; done
unzip -p android-apk/app-production-release.apk lib/arm64-v8a/libfuzzy_crypto_core.so | shasum -a 256   # == rust-repro-1/SHA256SUMS android line
cd .. && rm -rf rel
```

The GitHub Release itself (step 4 above, `gh release create`) is created after the owner's go, not by the tag.

Artifacts of a run (`gh run download <run-id> -D rel` puts each one in a directory of its name):

| Artifact | Content | In `SHA256SUMS` / attested |
|---|---|---|
| `android-apk` | `app-production-release.apk`, unsigned (production flavor, `--split-debug-info`) | — |
| `android-apk-signed` | the same APK signed by `android-sign` (tags only) | the APK |
| `linux-bundle` | `fuzzzy_ink` + `lib/` + `data/` (the whole bundle directory) | `fuzzzy_ink`, `lib/libfuzzy_crypto_core.so` |
| `windows-bundle-unsigned` | `fuzzzy_ink.exe` + plugin DLLs + `data/`, unsigned | — |
| `windows-bundle` | the same bundle signed by `windows-sign` (tags only) | `fuzzzy_ink.exe`, `fuzzy_crypto_core.dll` |
| `macos-app-unsigned` | `fuzzzy_ink-macos-unsigned.zip` (`ditto` archive of `Fuzzzy Ink.app`, symlinks and modes kept) | — |
| `macos-app` | `fuzzzy_ink-macos.zip`, signed and notarized by `macos-sign` (tags only) | the zip |
| `sha256sums` | `SHA256SUMS` — `sha256sum` lines over the six files above, paths relative to the download directory | — |
| `sbom-rust`, `sbom-flutter` | the CycloneDX SBOMs committed under `documents/security/sbom/` | — |
| `rust-repro-1`, `rust-repro-2` | the Rust core built twice on separate runners + each run's `SHA256SUMS` (§4) | — |

## 2. What is attested — and what is not

`attest` runs `actions/attest-build-provenance` with `SHA256SUMS` as the subject list, so GitHub signs a
SLSA build-provenance statement binding every listed digest to this repository, the workflow file, the tag
and the run that built it (Sigstore, keyless). Verifying an artifact therefore proves *which commit and
which workflow produced these exact bytes* — nothing more.

**Not proven, and stated here so nobody assumes it:**

- **Release tags are signed with the real keys, or they stop (since 2026-10-26).** No signing key exists in
  this repository, and none is ever generated in CI. On a `v*` tag:
  - **Android:** the build and the signing are two jobs (since 2026-12-21, security analysis round 1). The
    `android` job always builds an **unsigned** release APK (`FUZZZY_UNSIGNED_RELEASE_PROOF=true`): it runs
    every `build.rs`, proc macro, Gradle plugin and Dart build hook of the project and its dependencies, so
    the release key never enters it. On a tag, the `android-sign` job then takes that APK from the run's
    artifacts and signs it. It has no checkout and runs no project or dependency code; the four secrets are
    in the environment of its one signing step only; the keystore is decoded into the runner's temporary
    folder with `umask 077` and deleted when the step ends, whatever happens; `apksigner` (from the runner's
    Android SDK) gets the passwords through its `env:` form, never on a command line. The job then runs
    `apksigner verify` and checks that the native libraries are still 16 KB aligned (`zipalign -c -P 16 4`).
    A missing secret stops the job, naming it. The attestation covers the **signed** APK
    (`android-apk-signed`), and `attest` checks that the crypto core inside it is the reproducibly built one.
    `build.gradle` still signs a local or Codemagic release build **only** from the four `ANDROID_KEYSTORE_*`
    environment variables (no `key.properties`, no fallback) and refuses a release build without them, naming
    the missing ones, unless the unsigned proof is asked for.
  - **macOS:** the build and the signing are two jobs as well (since 2026-12-22, security analysis round 2).
    The `macos` job always builds with Xcode signing off and uploads the app as a `ditto` zip
    (`macos-app-unsigned`). On a tag, the `macos-sign` job takes that zip, and
    `scripts/sign_macos_direct.sh` signs the app with a Developer ID certificate, the hardened runtime and
    `macos/Runner/Release.entitlements`, stops unless the signed app carries `com.apple.security.app-sandbox`
    and no network entitlement, then notarizes (status must be `Accepted`) and staples it. The job builds
    nothing and runs no dependency code: its checkout fetches only that script and the entitlements file
    (sparse checkout), and `codesign`, `security` and `notarytool` are the runner's own.
  - **Windows:** the same split. The `windows` job uploads the unsigned bundle (`windows-bundle-unsigned`); on
    a tag the `windows-sign` job checks out only `scripts/sign_windows_release.ps1`, which signs
    `fuzzzy_ink.exe` and `fuzzy_crypto_core.dll` with a code-signing certificate and verifies both. It is a
    **placeholder** until the owner chooses a certificate; a cloud or hardware-token service would replace it.

  Every other run (branches, pull requests) is a compile proof: the Android APK stays the **unsigned** release
  build that no device installs, and the macOS and Windows bundles are unsigned (the three signing jobs run on
  tags only). This workflow attests nothing on such a run. That is the workflow as committed, not a barrier:
  whoever can push a branch can push a changed workflow there that attests any file, since an attestation
  needs no secret. A release is therefore only what verifies **against the tag ref and its commit** (§3), and
  that rests on the tag rule of §2.1 step 6, which lets nobody but the owner create a `v*` tag.

  The secrets a release tag needs (names only; values exist only in GitHub's secret store) are **secrets of
  the GitHub environment `release`, not repository secrets** (§2.1):
  `ANDROID_RELEASE_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_ALIAS`, `ANDROID_KEYSTORE_PASSWORD`,
  `ANDROID_KEYSTORE_PRIVATE_KEY_PASSWORD` (read by `android-sign` only); `MACOS_DEVELOPER_ID_P12_BASE64`,
  `MACOS_DEVELOPER_ID_P12_PASSWORD`, `MACOS_DEVELOPER_ID_PROFILE_BASE64`, `APPLE_TEAM_ID`,
  `APP_STORE_CONNECT_PRIVATE_KEY_BASE64`, `APP_STORE_CONNECT_KEY_IDENTIFIER`, `APP_STORE_CONNECT_ISSUER_ID`
  (read by `macos-sign` only); `WINDOWS_SIGNING_PFX_BASE64`, `WINDOWS_SIGNING_PFX_PASSWORD` (read by
  `windows-sign` only). Which Android key signs the downloadable APK is an owner decision: a phone
  that installed the Play build accepts an update only from the same signing key, and Play App Signing keeps
  Google's app key, not the upload key. One condition on that decision: the key in
  `ANDROID_RELEASE_KEYSTORE_BASE64` must **not** be the Play upload key that Codemagic holds (`ink_upload`),
  and it is never uploaded to Codemagic (§2.2).
- **iOS is not built here.** There is no iOS job in this workflow; the signed IPA comes from Codemagic (§6),
  which sends it to TestFlight.
- **Provenance is not a review.** The attestation says who built the bytes, not that the code is correct.
  What the code does is documented in `PROTOCOL.md`; what it defends against, in `THREAT_MODEL.md`.

### 2.1 GitHub settings the owner creates once (signing secrets behind a protected environment)

Why: a repository secret is handed to any run of any workflow file pushed to any branch of the repository.
Whoever can push a branch (people and AI agents on `agent/**`) writes the workflow that runs, so a tag check
inside the workflow protects nothing. An environment's secrets are handed only to a job that names the
environment, and GitHub itself decides whether that job may run.

**What is true before these settings exist, stated plainly (corrected 2026-12-22, security analysis round
3).** The thirteen signing secrets were repository secrets up to now. While any of them still is one:

- every workflow pushed to any branch can read it, exactly as before the signing jobs were split off. The
  workflow change alone protects nothing; only step 5 below (delete them from the repository secrets) does;
- a job that names an environment also receives the repository secrets of the same names, and GitHub creates
  an environment that does not exist yet, with no rules, the first time a job names it. So "the tag stops
  until the environment exists" was **not** true of the signing jobs by themselves.

What makes a release tag stop is a separate job, `release-secrets-moved`, which every signing job needs. It
names no environment, so the only thing it can see under a secret's name is a repository (or organisation)
secret; it never receives a value, only "set" or "not set". It refuses the release, before any signing job
starts, when

1. any of the thirteen names is still set as a repository secret, or
2. the environment `release` does not exist, has no required reviewer, lets administrators bypass its rules,
   or allows anything other than the tag pattern `v*` (read from GitHub with the run's own read-only token).

So a release tag pushed before the owner has finished stops with a message naming what is missing, and
nothing is signed. This check guards the honest tag run against half-done settings. It is not what keeps the
secrets from a branch: a branch's own workflow simply would not run it. That protection is the environment
itself, once the secrets exist nowhere else.

The workflow's part is in `.github/workflows/main.yaml`: `android-sign`, `macos-sign` and `windows-sign`
each say `environment: release`, `if: startsWith(github.ref, 'refs/tags/v')` and
`needs: [..., release-secrets-moved]`, and `test/platform/ci_workflow_test.dart` fails if any job reads a
signing secret without the first two, if a signing job stops needing the check, or if the check stops
covering one of the thirteen names. **None of this has run on GitHub yet** (nothing was pushed): the first
tag, best a release candidate, is its first run. If the settings check itself cannot read the environment
(GitHub answers "not found" or "forbidden" although the environment exists), the release stops; that is the
safe side, and the fix is in the check, not in loosening the settings.

In the repository `fuzzzer/fuzzzy_ink` on GitHub, as an admin:

1. **Create the environment.** Settings → Environments → New environment → name it exactly `release`.
2. **Required reviewer.** In that environment: tick *Required reviewers*, add the owner's account (and at
   most one more trusted person), and tick *Prevent self-review* if a second reviewer exists. Every signing
   job then waits for a click on "Review deployments" in the run. Do not add a bot or agent account.
3. **Tag rule.** In that environment: *Deployment branches and tags* → *Selected branches and tags* → *Add
   deployment branch or tag rule* → Ref type **Tag**, name pattern `v*`. Add no branch rule. A run on any
   branch that names the environment is then refused by GitHub before a secret is read.
4. **Turn the administrator bypass off.** **Untick** *Allow administrators to bypass configured protection
   rules*. GitHub ticks it by default on a new environment, so leaving the page as found keeps the bypass;
   the settings check refuses the release while it is ticked.
5. **Move the secrets.** In the environment, *Add environment secret* for each of the thirteen names listed
   in §2 (four Android, seven macOS, two Windows), with the same values. Then delete every one of them under
   Settings → Secrets and variables → Actions → *Repository secrets*. Only `FUZZY_DESIGN_DEPLOY_KEY` (the
   read-only deploy key of the private design kit, which the build and check jobs need on every branch) stays
   a repository secret. `FUZZZY_HANDBOOK_DEPLOY_KEY` is read by nothing in this repository's workflow:
   delete it too, unless something outside this repository uses it (a secret nobody reads is still readable
   by any pushed workflow). Check afterwards that the repository-secret list shows only what you kept; the
   settings check does the same for the thirteen signing names at every release tag.
6. **Protect the tags.** Settings → Rules → Rulesets → New tag ruleset: name `release tags`, enforcement
   *Active*, target tags by pattern `v*`, tick *Restrict creations*, *Restrict updates* and *Restrict
   deletions*, and put only the owner (or the role that cuts releases) on the bypass list. Nobody else can
   then create, move or delete a `v*` tag.
7. **Protect the workflow on the release branches.** Settings → Rules → Rulesets → New branch ruleset for
   `main` and `dev`: *Require a pull request before merging* and *Require review from Code Owners*; add a
   `CODEOWNERS` line `/.github/ @<owner account>` and `/scripts/sign_* @<owner account>` so a change to the
   workflow or a signing script on those branches needs the owner's review. About the approval count: with
   *one approval* required, a pull request the owner opens themselves cannot be merged by the owner alone
   (GitHub does not count the author's own approval). Either put the owner on this ruleset's bypass list, or
   leave the count at zero and keep the code-owner review, which already demands the owner for the paths that
   matter. When agents open the pull requests and the owner approves, either setting works. (The environment
   is what keeps the secrets safe; this rule keeps the released workflow honest.)

**A condition all of this depends on: no credential an agent can use may be the reviewer's or an admin's.**
The required reviewer and the bypass lists are only as strong as the accounts on them. The accounts and
tokens that agents use (on the build Mac, in CI, anywhere) must have at most *write* access to the
repository, must not be the required reviewer, and must be on no bypass list (tag ruleset, branch ruleset).
A token of the reviewer's own account, or of any repository admin, could approve the waiting signing jobs or
change the environment's rules. If the owner's own account is the one signed in on a machine where agents
run, the approval click must be given from another device, and that machine's credential should be replaced
by a separate account with write access only. Whether that holds today was not checked (it would mean
reading credentials).

Check twice after setting up, both with throwaway branches that are deleted afterwards. Name each branch
`agent/...` (for example `agent/check-release-settings`): the workflow runs only for `main`, `dev`,
`agent/**`, tags and pull requests, so a branch with any other name starts no run at all.

1. **The tag rule holds.** Push a branch whose workflow copy removes the `if:` from `android-sign` (and its
   `needs:`), keeping `environment: release`. The job must end as "not allowed to deploy to release", with no
   secret read.
2. **Nothing is left outside the environment.** Push a branch whose workflow copy removes only the `if:`
   from `release-secrets-moved` and changes nothing else. That job then runs on the branch. Its first step
   must end with "no signing secret is a repository secret"; if one of the thirteen is left, the step fails
   and names it: delete it (step 5). Its second step must end with "the release environment is protected".
   The signing jobs keep their `if:` and are skipped. The first check cannot see a leftover, because the tag
   rule refuses that job whatever secrets are left. (Taking `environment:`, `if:` and `needs:` off
   `android-sign` instead proves nothing: the job then starts before the APK is built and stops at the
   download, with or without a leftover secret.)

### 2.2 What stays where third-party build code has run

- **GitHub:** nothing. The three signing jobs take finished artifacts; the read-only deploy key for the
  private design kit is deleted in every job right after `flutter pub get` and before the first build
  command, the test job's `cargo build` included (since 2026-12-22).
- **Codemagic (§6): accepted, documented risk.** Codemagic hands a workflow its keystore, its App Store
  Connect key and its variable groups for the whole build; this is set in the Codemagic UI and cannot be
  split from `codemagic.yaml` the way the GitHub jobs are. A malicious locked dependency could therefore read
  the Play upload key or the App Store Connect key during a Codemagic build. What limits it: every dependency
  is pinned by `Cargo.lock` and `pubspec.lock` with `--locked` / `--enforce-lockfile`; the upload key can be
  replaced through Play Console support and the App Store Connect key revoked in App Store Connect; and the
  key Google signs the Play app with never leaves Google. Three conditions keep the risk at that size:
  - **Two different Android keys.** The key that signs the downloadable APK on GitHub
    (`ANDROID_RELEASE_KEYSTORE_BASE64`, in the `release` environment) and the Play upload key on Codemagic
    (`ink_upload`) must be two different keys, and the GitHub one is never uploaded to Codemagic. If they
    were the same key, the key the GitHub split keeps away from build code would sit in front of every
    dependency on each Codemagic production build, and a key that signs a sideloaded APK cannot be replaced
    by a store: every installed copy trusts it for good.
  - **Which commit a production build is.** Builds are started by hand (`codemagic.yaml` has no
    `triggering:` since 2026-10-18), and a hand-started build uses the `codemagic.yaml` of the branch or tag
    chosen at that moment. The production workflows (`android-production`, `ios-production`,
    `macos-production`) are started only by the owner and only on a reviewed `v*` tag, never on a branch: a
    branch's `codemagic.yaml` could do anything with the production signing material.
  - **The Play publishing credential is in the test builds too.** The variable group `fuzzzycore_play` (a
    service account with release permission in the Play Console) is given to `android-development` and
    `android-staging` as well as to `android-production`. Either give those two workflows a separate service
    account limited to the `.dev` and `.stg` records, or accept that a development or staging build can
    publish to every Fuzzzy Ink record's testing tracks; until the owner changes it, it is part of this
    accepted risk.

  To narrow it further in the Codemagic UI: keep the production keystore and the App Store Connect
  integration out of the development and staging workflows' variable groups (they already use the separate
  `ink_internal` keystore), restrict who may start builds and edit variables (Team settings), and mark every
  variable *Secret*. A stricter setup, building unsigned on Codemagic and signing on a clean machine, is
  possible for Android only and is not done yet.

### 2.3 Tester devices that ran an earlier build of this branch

Applies to devices that ran a test build of the post-quantum branch before the release (never to the
published 1.1.7 or older, whose chats, messages and files keep opening; the fixture tests pin that). The
saved state changed between those builds and there is no compatibility code for them:

- a protected chat saved by an earlier build of this branch does not load any more, and such a chat reads as
  damaged with no words of its own (`PQ_LAYER.md`, release condition);
- a chat that holds the key of a damaged received file, saved by an earlier build of this branch, does not
  load either: the field that keeps that key changed.

Before a tester device gets the release build, remove those chats or the app's data on it. This is a
condition of the release, checked by hand; nothing in the app does it.

## 3. Verifying a release

Needs a `gh` whose `gh attestation verify --help` lists `--source-ref` and `--source-digest` (checked with
2.93.0; the first versions with `gh attestation` do not have them) and `sha256sum` (macOS:
`shasum -a 256 -c`).

```sh
tag=v1.2.3
commit="$(git rev-parse "$tag^{commit}")"                        # from your own clone, after `git fetch --tags`
gh run download <run-id> -R fuzzzer/fuzzzy_ink -D rel        # or download the files from the Release page
cd rel
sha256sum -c sha256sums/SHA256SUMS                               # every line must print OK
gh attestation verify android-apk-signed/app-production-release.apk -R fuzzzer/fuzzzy_ink --source-ref "refs/tags/$tag" --source-digest "$commit" --signer-workflow fuzzzer/fuzzzy_ink/.github/workflows/main.yaml
gh attestation verify linux-bundle/fuzzzy_ink -R fuzzzer/fuzzzy_ink --source-ref "refs/tags/$tag" --source-digest "$commit" --signer-workflow fuzzzer/fuzzzy_ink/.github/workflows/main.yaml
```

The APK to verify is the **signed** one, in `android-apk-signed/`. The file of the same name in
`android-apk/` is the unsigned build; it is not in `SHA256SUMS`, has no attestation, and verifying it fails.

`gh attestation verify` fetches the attestation for the file's digest from GitHub, checks the Sigstore
signature and that the signer is a workflow of `fuzzzer/fuzzzy_ink` (the app's repository since the move;
releases built before the move were attested in `fuzzzy-bot/fuzzy_chat` — verify those with `-R fuzzzy-bot/fuzzy_chat`,
and the run and attestation links recorded in §5 keep that name), and prints the workflow, the ref
and the commit it was built from.

**Always give the tag and the commit.** With `-R` alone the command accepts an attestation made by any
workflow run of the repository, a run on a branch with a changed workflow included (§2). `--source-ref`
demands that the run was on that tag, `--source-digest` that it built that commit, and `--signer-workflow`
that the signing workflow file is `main.yaml`. The tag is trustworthy because the tag rule of §2.1 step 6
lets nobody but the owner create, move or delete a `v*` tag; without that rule the check proves less. Any
file listed in `SHA256SUMS` can be verified the same way; the two crate libraries inside the bundles are
listed so that the Rust core can be checked on its own (§4).

## 4. Reproducibility — honest status

**The Rust core (`rust/fuzzy_crypto_core`) is reproducible; the Flutter app around it is not.** Exactly
what we promise:

1. **Pinned toolchains.** Flutter 3.41.7 (`.fvmrc`, `FLUTTER_VERSION` in the workflow), Rust 1.98.1
   (`rust-toolchain.toml`), `Cargo.lock` and `pubspec.lock` committed and built with `--locked`,
   NDK 28.2.13676358, `cargo-ndk` 4.1.2.
2. **The Rust core builds bit-for-bit identically on two independent machines.** `rust-repro` builds the
   crate twice, on two separate runners with no shared cache, for the host (`x86_64-unknown-linux-gnu`,
   the linux-bundle target) and for `aarch64-linux-android` (the Android target), `--release --locked`;
   `rust-repro-compare` prints both runs' SHA-256 of `libfuzzy_crypto_core.so` and `.a` and **fails the
   workflow if any pair differs**. It also fails if a runner path survives in the binary (below).
3. **The hashes do not depend on the build machine.** With `strip = true` and no debuginfo, the only
   machine path a release library embeds is `CARGO_HOME` in the panic-location strings of registry crates
   (measured: the crate's own paths are relative, std's are `/rustc/<commit>/…`). `.cargo/config.toml`
   remaps the GitHub hosted-runner homes to `/cargo/registry/src`, so a CI build carries no runner path.
   To reproduce a published hash on your own machine, supply your own mapping (it replaces the config's,
   which is a no-op off the runners) with the pinned toolchain:
   ```sh
   cd rust/fuzzy_crypto_core
   export RUSTFLAGS="--remap-path-prefix=$HOME/.cargo/registry/src=/cargo/registry/src"
   cargo build --release --locked --target x86_64-unknown-linux-gnu             # the linux-bundle core
   RUSTFLAGS="$RUSTFLAGS -C link-arg=-Wl,--hash-style=both -C link-arg=-Wl,-z,max-page-size=16384" \
     cargo ndk -t arm64-v8a -P 24 build --release --locked                       # the Android core, NDK 28.2.13676358
   $ANDROID_NDK_HOME/toolchains/llvm/prebuilt/linux-x86_64/bin/llvm-strip --strip-debug \
     target/aarch64-linux-android/release/libfuzzy_crypto_core.so                # what AGP does before packaging
   sha256sum target/x86_64-unknown-linux-gnu/release/libfuzzy_crypto_core.so \
             target/aarch64-linux-android/release/libfuzzy_crypto_core.so
   ```
   and compare with the `rust-repro-1` artifact's `SHA256SUMS` of the tag run — and directly with the cores
   inside the release: `linux-bundle/lib/libfuzzy_crypto_core.so` and the APK's
   `lib/arm64-v8a/libfuzzy_crypto_core.so` (`unzip` it) are the same bytes. (`-P 24` is Flutter's default
   `minSdkVersion`, which cargokit passes — cargo-ndk alone would default to 21 and link `pthread_atfork`
   instead of `__register_atfork`; the two `link-arg`s are cargokit's Android link flags, which cargo-ndk
   4.1.2 does not add on NDK 28; the `llvm-strip --strip-debug` is the Android Gradle plugin's packaging
   strip, which only rewrites the section-name table.) (Cargo's portable `[profile.release] trim-paths` would replace the
   remap; it is nightly-only on 1.98.1.)
   Known limits, both measured: **the host matters** — rebuilding the Android core from a macOS host with the
   same NDK, cargo-ndk and rustc gives a different binary (§5), so reproduce on a Linux x86_64 host, which is
   what CI uses; and a macOS `.dylib` additionally embeds the linker's `LC_UUID`, which changes with the
   *target directory path* (two builds into different `--target-dir`s differ in the UUID and the ad-hoc
   signature only; same path → identical).
4. **`SHA256SUMS` + attestations per release** (§2, §3), and the Android release built with
   `--split-debug-info`.

**What we do not promise:** the Flutter AOT output (`libapp.so`, the desktop executables, the app
bundles) is not bit-for-bit reproducible today — it embeds build paths and ids
(dart-lang/sdk#52506; F-Droid rebuilds Flutter apps only by pinning the exact absolute build path). The
Rust core *inside* the shipped Linux bundle and the APK **is** the `rust-repro` build: the `attest` job
extracts both and fails the tag run unless their SHA-256 appear in `rust-repro-1/SHA256SUMS` (the Windows
and macOS cores are attested and path-clean but not gated against a rebuild). The measured relation for
each release is recorded in §5.

The measured result for the first attested tag, `v1.0.0-rc.1`, is in §5.

## 5. Measurements per release

### v1.1.0 (tag → `ec321ed`, 2026-09-13)
Tag run <https://github.com/fuzzzy-bot/fuzzy_chat/actions/runs/34764915646> — ten jobs green, `attest` included;
attestation <https://github.com/fuzzzy-bot/fuzzy_chat/attestations/47176151> (SLSA provenance v1, six subjects,
`sourceRepositoryRef=refs/tags/v1.1.0`, `sourceRepositoryDigest=ec321ed3eb86c4ae70cdc8caf3d4221b4786ffe2`).
Verified once from a fresh download by the publisher: `shasum -a 256 -c SHA256SUMS` six `OK`; `gh attestation verify`
passed on the APK, the Linux `libfuzzy_crypto_core.so` and the macOS zip; `rust-repro-1` = `rust-repro-2`; and the
`attest` job's own gate printed `shipped linux + android cores == rust-repro` — the first tag on which that gate ran live.

`SHA256SUMS`:
```
71d26717c56ac1cb9d0f8c1218293b2d3f8f74c7405b39d49721bd05d9d19f70  android-apk/app-production-release.apk
27c978a4a55c00af4dcc6426bcc9525a108888e63b51663fdd52139b674980fe  windows-bundle/fuzzzy_ink.exe
f2974a8419a0d8a522e9197f27f29ce27481ee0d758b1a8bfc8bdf15432dc2d4  linux-bundle/fuzzzy_ink
79a3f94819633ce84435f89f049c02bdda54c5d8c77f3f59cc76b83a31cfaec6  macos-app/fuzzzy_ink-macos.zip
ff7131a3dc277d6a4e201283d7b7d803d6b16d251e49deffd0fd45dd93d151ff  linux-bundle/lib/libfuzzy_crypto_core.so
254940d3eac469cfb8ecb1fb93993e6ff442b60257d2454c09cfbdbb00bb8f61  windows-bundle/fuzzy_crypto_core.dll
```

Rust core, rebuilt on two runners (identical), and the shipped cores:

| Target | File | SHA-256 (runner 1 = runner 2) | Shipped |
|---|---|---|---|
| `x86_64-unknown-linux-gnu` | `libfuzzy_crypto_core.so` | `ff7131a3dc277d6a4e201283d7b7d803d6b16d251e49deffd0fd45dd93d151ff` | **= `linux-bundle/lib/libfuzzy_crypto_core.so`** |
| `x86_64-unknown-linux-gnu` | `libfuzzy_crypto_core.a` | `124874111bab4503540c9e65e9d3a747f4c79bb475cb19eae76822dc517549f0` | — |
| `aarch64-linux-android` (API 24, `llvm-strip --strip-debug`) | `libfuzzy_crypto_core.so` | `e7b3ffa3a2ee57ad132b95b6c1d0c7b65da6fef9d564746f75ee91d46e7a8d31` | **= the APK's `lib/arm64-v8a/libfuzzy_crypto_core.so`** |
| `aarch64-linux-android` (API 24) | `libfuzzy_crypto_core.a` | `5b5a7b284b620ac0a1cc83f3c5231bb02629f512c227d45a04bdfb6043c9400c` | — |

The core hashes differ from rc.1's because the crate changed between the tags (per-chat history key, `hkdf` dropped),
not because the build stopped being reproducible. The Linux `fuzzzy_ink` executable hash is unchanged from rc.1
(`f2974a84…`): the Flutter AOT snapshot lives in `data/`, not in the launcher binary.

### v1.0.0-rc.1
Rust core at this tag (unchanged since the measurement run
<https://github.com/fuzzzy-bot/fuzzy_chat/actions/runs/34719697155>; the tag run re-proves the same values):

| Target | File | SHA-256 (runner 1 = runner 2) |
|---|---|---|
| `x86_64-unknown-linux-gnu` | `libfuzzy_crypto_core.so` | `b13462d86d7ebc7abe435dc7fe1ac0938d1f1fd64a6e9adcf59e57e947ea02f6` |
| `x86_64-unknown-linux-gnu` | `libfuzzy_crypto_core.a` | `985795c287f030744259b05ca6c75088792789c9c33f1170e476f61942f96ea3` |
| `aarch64-linux-android` (API 24) | `libfuzzy_crypto_core.so` | `b8e30d0cfada0e6e55f7b9a37ad960a70fa597918b6b7d126f6523e2d98d6c3a` |
| `aarch64-linux-android` (API 24) | `libfuzzy_crypto_core.a` | `7aa7442eb0caad6688e152af583f09b046c98381d86b13397b4e88d56325a46c` |

- **Linux: the shipped core is the reproducible core.** `linux-bundle/lib/libfuzzy_crypto_core.so`, built by
  cargokit inside `flutter build linux`, is byte-identical to the standalone rebuild above
  (`b13462d8…`), and was already that hash on the previous commit's run — so the attested Linux bundle
  carries a core anyone can rebuild and match.
- **Android: the shipped core is the reproducible core too — established after the tag.** At the tag the
  APK's `lib/arm64-v8a/libfuzzy_crypto_core.so` (`ad625a3a876d1cd3b76d19d368827b0309e12f1fe9f3b28a5f380346d80f2dd3`,
  1,394,568 B) differed from the `rust-repro` rebuild (`b8e30d0c…`, 1,393,664 B) only by a SysV `.hash` section
  (0x340 B) plus its `DT_HASH` entry — cargokit links with `--hash-style=both`, cargo-ndk 4.1.2 does not; `.text`,
  `.rodata`, both relocation tables, `.dynsym`, imports and `.comment` were otherwise equal. With cargokit's link
  flags the rebuild (`626b7041a645beb5317f04c521d227eda5fc97b206508b81d7fa2b84fcb9a85a`, 1,394,576 B) matched the
  APK core in every loaded byte and differed only in the non-loaded section-name table (`.shstrtab` 0xff vs
  0xf4 B, and the section-header offset that follows it): the Android Gradle plugin passes every packaged `.so`
  through `llvm-strip --strip-debug`, which rewrites that table. `llvm-strip --strip-debug` on the rebuild →
  **`ad625a3a…` — byte-identical to the APK core** (verified on run
  <https://github.com/fuzzzy-bot/fuzzy_chat/actions/runs/34721691080>, the first commit after the tag; the
  `rust-repro` job now applies the same strip, and `attest` gates both shipped cores against the rebuild from
  the next tag on).
- **rc.1 evidence caveat.** On the tag run the `rust-repro-compare` step's `diff` was `&&`-chained to an `echo`, which
  exempts it from `set -e` — the step could not have failed on a mismatch. The rc.1 hashes above are therefore
  established by the two `rust-repro-1` / `rust-repro-2` artifacts of the tag run (identical `SHA256SUMS`, `cmp` of the
  Android `.so` = 0 bytes), re-verified by an independent reviewer, not by the gate; the gate is fixed on the commit
  after the tag (`echo` on its own line; mismatch → exit 1 verified with the step script).
- **No runner path in any shipped core**: 0 occurrences of `/home/runner`, `/Users/runner` or `runneradmin`
  in the Android, Linux, Windows and macOS cores of the run; the remapped `/cargo/registry/src` prefix
  appears 88 / 87 / 89 / 334 times respectively (`strings -a`).
- **Host dependence (measured):** the same Android build from a macOS arm64 host (same NDK 28.2.13676358,
  cargo-ndk 4.1.2, rustc 1.98.1, same `RUSTFLAGS` remap) differed from the CI binary in 17,159 bytes
  spread over `.text`/`.rodata`/`.eh_frame`/`.gcc_except_table` at identical section sizes, plus an extra
  `.comment` line from the darwin-hosted NDK clang (`-bolt, -mlgo` build of the same LLVM commit), which is
  what compiles `dart-sys`'s `dart_api_dl.c` — the only C in the crate. Two builds on the same Mac were
  identical. Reproduce on a Linux x86_64 host.

## 6. Codemagic — signed store builds (D-3 / D-6)

GitHub Actions stays the CI (tests, 16 KB gate, reproducibility, provenance). The **signed** artefacts —
Play-signable Android builds, an App Store IPA, a Mac App Store package — come from `codemagic.yaml` at the
repo root: **seven workflows**, development / staging / production on Android and on iOS plus production on
macOS, each pinned to Flutter 3.41.7 and Rust 1.98.1 (installed per build; the images ship none). **Nothing
secret is in the file**: it names two keystore references, one App Store Connect integration and four variable
groups, all of which exist only in the Codemagic vault. The file parses (Ruby Psych, PyYAML) and validates
against Codemagic's own JSON schema (<https://codemagic.io/codemagic-schema.json>, 0 errors); it has **not been
run** — Codemagic has no account for this app yet, so the first build is the owner's, after the steps below.

Where each build goes and what signs it — read straight off `codemagic.yaml`. **Every build is started by
hand** in the Codemagic UI: the file has no `triggering:` section (removed 2026-10-18), so no push and no tag
starts anything. The last column is the ref each workflow is meant to be started on:

| Workflow | Builds | Signed with | Goes to | Started |
|---|---|---|---|---|
| `android-development` | `development` flavor, `com.fuzzzycore.ink.dev` | keystore `ink_internal` | Firebase App Distribution (group `testers`) **and** the Play Console record for `.dev`, internal testing track | by hand, on `production-preparation` |
| `android-staging` | `staging` flavor, `com.fuzzzycore.ink.stg` | keystore `ink_internal` | Firebase App Distribution (group `testers`) **and** the Play Console record for `.stg`, internal testing track | by hand, on a `staging-*` tag |
| `android-production` | `production` flavor, `com.fuzzzycore.ink` | keystore `ink_upload` | Play internal testing track only — promotion to production is done by hand in the Play Console | by hand, by the owner, on a reviewed `v*` tag only |
| `ios-development` | `development` flavor, `com.fuzzzycore.ink.dev`, ad-hoc signed | App Store Connect integration (automatic signing) | Firebase App Distribution (group `testers`) | by hand, on `production-preparation` |
| `ios-staging` | `staging` flavor, `com.fuzzzycore.ink.stg`, ad-hoc signed | App Store Connect integration (automatic signing) | Firebase App Distribution (group `testers`) | by hand, on a `staging-*` tag |
| `ios-production` | `production` flavor, `com.fuzzzycore.ink`, App Store signed | App Store Connect integration (automatic signing) | TestFlight, beta group `Internal testers` — submission to App Store review stays manual | by hand, by the owner, on a reviewed `v*` tag only |
| `macos-production` | `production` flavor, `com.fuzzzycore.ink`, signed `.pkg` | App Store Connect integration + group `ink_macos_signing` | Mac App Store (App Store Connect) | by hand, by the owner, on a reviewed `v*` tag only |

There is deliberately no development or staging macOS workflow: macOS ships through the store alone.

**The publishing trunk on the owner's repository is `production-preparation`, not `main`.** That is the branch
the two development workflows are started on, and it is the branch to scan when adding the app to Codemagic.
A hand-started build uses the `codemagic.yaml` of the ref chosen when it is started, so a production
workflow is started on a reviewed `v*` tag and nowhere else (§2.2).

⚠️ **The first build of every publishing workflow will fail at the publish step, and that is expected — not a
broken configuration.** Codemagic cannot upload the *first* version of an app to a brand-new App Store Connect
or Play Console record; Apple and Google both require that first binary to be uploaded by hand. So for each
store record — the Play records for `com.fuzzzycore.ink`, `.stg` and `.dev`, the App Store Connect records for
iOS and for macOS — the very first build has to be built here, downloaded from the Codemagic build page (or
from the email it sends), and uploaded manually once. Every build after that publishes automatically. Expect
the build itself to go green and the last step to go red until that has been done.

### 6.1 What the owner enters in the Codemagic UI (once)

1. **Add the app** — Applications → *Add application* → GitHub → `fuzzzer/fuzzzy_ink` (project type
   Flutter). `codemagic.yaml` is detected from the branch you scan. No webhook is needed and none should be
   added: every build is started by hand from the UI, choosing the workflow and the ref.
2. **Android keystores — there are two of them** — Team settings → *codemagic.yaml settings* →
   *Code signing identities* → *Android keystores*. Upload each `.jks`/`.keystore`, enter its **keystore
   password**, **key alias** and **key password**, and give it the reference name `codemagic.yaml` lists under
   `android_signing`:
   - **`ink_upload`** — the Play upload key. Used by `android-production` only.
   - **`ink_internal`** — used by `android-development` and `android-staging`. A `--release` build of the
     development flavor still needs a key (the gradle file has no usable fallback, below), and it must not be
     the upload key.

   Keep an independent copy of **both** keystores before uploading them. Codemagic never lets a keystore be
   downloaded again, and every later Play release must be signed with the same upload key.

   **The keystore is mapped declaratively; no `CM_*` variable is involved.** Each `android_signing` entry in
   `codemagic.yaml` names the four environment variables Codemagic must export:

   ```yaml
   android_signing:
     - keystore: ink_upload            # or ink_internal
       keystore_environment_variable: ANDROID_KEYSTORE_PATH
       keystore_password_environment_variable: ANDROID_KEYSTORE_PASSWORD
       key_alias_environment_variable: ANDROID_KEYSTORE_ALIAS
       key_password_environment_variable: ANDROID_KEYSTORE_PRIVATE_KEY_PASSWORD
   ```

   Those are exactly the names `android/app/build.gradle` reads in `signingConfigs.release` —
   `ANDROID_KEYSTORE_PATH` (store file), `ANDROID_KEYSTORE_ALIAS`, `ANDROID_KEYSTORE_PRIVATE_KEY_PASSWORD`
   (key password) and `ANDROID_KEYSTORE_PASSWORD` (store password). Nothing key-shaped is ever handled in a
   script. The gradle file has no other source (the old `key.properties` branch is gone): if any of the four is
   unset, a release build stops before building, naming the missing ones.
3. **App Store Connect API key** — App Store Connect → Users and Access → Integrations → App Store Connect API →
   *Generate API key* (role **App Manager**), download the `.p8` (one-time download), note the **Key ID** and
   the **Issuer ID**. Then Codemagic Team settings → *Team integrations* → *Developer Portal* → *Connect*: name
   **`fuzzzycore_appstore_codemagic_key`** (the name under `integrations.app_store_connect`), Issuer ID, Key ID, upload the `.p8`.
   Team: **`7W88HRQFXP`**.
4. **Variable group `ink_macos_signing`** (app or team *Environment variables*, every value marked *Secret*):
   - `CERTIFICATE_PRIVATE_KEY` — an RSA-2048 private key in PEM (`ssh-keygen -t rsa -b 2048 -m PEM -f mac_distribution_private_key -q -N ""`,
     paste the file's content including the `-----BEGIN/END RSA PRIVATE KEY-----` lines). `app-store-connect
     fetch-signing-files … --create` creates the *Mac App Distribution* / *Apple Distribution* certificates from
     it in the developer account (or reuses the ones already made from this key), and `certificates create --type
     MAC_INSTALLER_DISTRIBUTION` the installer certificate. To reuse an existing certificate instead, export its
     private key from Keychain Access as described in Codemagic's macOS signing guide and paste that.
   - `CERTIFICATE_PRIVATE_KEY_PASSWORD` — only if that key is encrypted.
5. **Variable group `fuzzzycore_deps`** — create it at **team** level, not on the app. It holds a single
   value that every Fuzzzy app needs identically (Fuzzzy Music uses the same one), so it is company-wide rather
   than app-scoped. `FUZZY_DESIGN_SSH_KEY` (*Secret*): the private half of a **new**, passphrase-less deploy
   key whose public half is added read-only to `fuzzzy-bot/fuzzy_design` (Settings → Deploy keys).
   `fuzzzy_ui_kit` is a git dependency on that private repo; Codemagic adds every `*_SSH_KEY` variable to the
   SSH agent and the workflow routes exactly that URL over SSH. **All seven workflows** include the group and
   the rewrite step, which must run before `flutter pub get`. The GitHub Actions deploy key cannot be reused —
   its private half exists only as the Actions secret `FUZZY_DESIGN_DEPLOY_KEY`.
   Alternative: make `fuzzy_design` public, then drop the group and the "Route the private fuzzzy_ui_kit
   dependency over SSH" step from all seven workflows here — and from Fuzzzy Music's workflows too, since the
   group is shared with that app.
6. **Variable group `fuzzzycore_firebase`** — team level as well; Firebase App Distribution is shared across
   the apps. Used by `android-development`, `android-staging`, `ios-development` and `ios-staging`:
   - `FIREBASE_SERVICE_ACCOUNT` (*Secret*) — the JSON key of a Google service account holding the Firebase App
     Distribution Admin role. One value serves all four workflows.
   - `FIREBASE_APP_ID_SEAL_ANDROID_DEV`, `FIREBASE_APP_ID_SEAL_ANDROID_STG`, `FIREBASE_APP_ID_SEAL_IOS_DEV`,
     `FIREBASE_APP_ID_SEAL_IOS_STG` — one Firebase application id per workflow, spelled exactly as written
     here. Production distributes through the stores, not Firebase, and has no id.

   All four push to the tester group `testers`, which must exist in Firebase App Distribution; the two Android
   workflows upload the **APK** (`artifact_type: apk`), so testers install directly.
   ⚠️ **These four Firebase applications do not exist yet** (as of 2026-09-22 the Firebase project has no apps
   registered). Until they are created the ids cannot be filled in, and the four development/staging workflows
   will build but fail to distribute.
7. **Variable group `fuzzzycore_play`** — team level. `GCLOUD_SERVICE_ACCOUNT_CREDENTIALS` (*Secret*): the JSON
   key of a Google Cloud service account that has been invited into the Play Console and granted release
   permission on the Fuzzzy Ink records. Used by all three Android workflows, as
   `publishing.google_play.credentials`. **Mind the name** — it is `GCLOUD_SERVICE_ACCOUNT_CREDENTIALS`;
   there is no `GOOGLE_PLAY_*` variable anywhere in this configuration.
   ⚠️ Inviting the service account and accepting Google's developer agreement are acts only the owner can
   perform — an agent must not sign in to the console or accept an agreement.
8. **Store records** must exist before a build can be uploaded (Codemagic's note: upload the very first version
   by hand): an App Store Connect app for the macOS bundle id and one for iOS, a Play Console app for the
   Android application id — see the table.

| Platform | Flavor | Identifier (as committed) | Source |
|---|---|---|---|
| Android | production | `com.fuzzzycore.ink` | `android/app/build.gradle` `applicationId` + `applicationIdSuffix ""` |
| Android | staging / development | `com.fuzzzycore.ink.stg` / `com.fuzzzycore.ink.dev` | same file, suffixes |
| macOS | production | `com.fuzzzycore.ink` | `macos/Runner.xcodeproj` (`Release-production`); `Configs/AppInfo.xcconfig` carries the same id as the default |
| macOS | staging / development | `com.fuzzzycore.ink.stg` / `com.fuzzzycore.ink.dev` | same project |
| iOS | production | `com.fuzzzycore.ink` | `ios/Runner.xcodeproj` (`Release-production`) |
| iOS | staging / development | `com.fuzzzycore.ink.stg` / `com.fuzzzycore.ink.dev` | same project |

### 6.2 What a signed macOS build needs

1. **`com.apple.security.files.user-selected.read-write`** — added to both `macos/Runner/DebugProfile.entitlements`
   and `macos/Runner/Release.entitlements` (D-3 addendum). The app is sandboxed (`com.apple.security.app-sandbox`,
   required by the Mac App Store); without this entitlement a signed, sandboxed build cannot open the file picker
   (`pickFiles`, vault / basics / chat files) or the archive save panel (`saveFile`, F2-10). `network.client` is
   deliberately absent — the app never fetches anything. `keychain-access-groups` (empty, pre-existing) is a
   *restricted* entitlement: it is fine under an Apple-issued certificate, but an ad-hoc-signed local build carrying
   it is killed by AMFI. It is therefore no longer in `DebugProfile.entitlements` (an empty array granted nothing
   anyway); `Release.entitlements`, which the store build signs against, still carries it. The `Debug-*` and
   `Profile-*` configurations sign ad-hoc (`CODE_SIGN_IDENTITY[sdk=macosx*] = "-"`, manual style, no profile), so
   `flutter run -d macos` works on a machine with no certificate and no provisioning profile. The `Release-*`
   configurations are untouched: automatic style, `Apple Development`, signed by the workflow below.
2. **Provisioning + distribution certificate** — automatic in the workflow: `app-store-connect fetch-signing-files
   "$BUNDLE_ID" --platform MAC_OS --type MAC_APP_STORE --create` (Mac App Store profile + Mac App Distribution
   certificate), `keychain add-certificates`, `xcode-project use-profiles`. **Default: Mac App Store** — no
   notarization step, no hardened runtime needed; the build is packaged as a `.pkg` signed with the Mac Installer
   Distribution certificate, which is what App Store Connect accepts.
   **Alternative: distribution outside the store (Developer ID).** Change `--type MAC_APP_STORE` to
   `--type MAC_APP_DIRECT` (fetches a Developer ID Application certificate), drop the installer-certificate and
   `.pkg` steps, set `ENABLE_HARDENED_RUNTIME = YES` on the Runner target (hardened runtime is mandatory for
   notarization; the project does not set it today), then notarize and staple with the same API key:
   ```sh
   ditto -c -k --keepParent "build/macos/Build/Products/Release-production/Fuzzzy Ink.app" fuzzzy_ink-macos.zip
   xcrun notarytool submit fuzzzy_ink-macos.zip --key "$APP_STORE_CONNECT_PRIVATE_KEY_PATH" \
     --key-id "$APP_STORE_CONNECT_KEY_IDENTIFIER" --issuer "$APP_STORE_CONNECT_ISSUER_ID" --wait
   xcrun stapler staple "build/macos/Build/Products/Release-production/Fuzzzy Ink.app"
   ```
   (`notarytool` wants the `.p8` as a file; write `$APP_STORE_CONNECT_PRIVATE_KEY` to one first.) Both paths
   need the sandbox entitlement above; only Developer ID needs the hardened runtime.

### 6.3 Publishing — what is wired, and what is deliberately left manual

- **Store upload IS automated — every workflow publishes.** Read straight off `publishing:` in
  `codemagic.yaml`:
  - **Google Play** — `android-development`, `android-staging` and `android-production`, each with
    `credentials: $GCLOUD_SERVICE_ACCOUNT_CREDENTIALS`, `track: internal`, `submit_as_draft: false`. All three
    land on the **internal testing track** of their own Play record (`.dev`, `.stg`, and the production id);
    promotion to any wider track is a deliberate act in the Play Console.
  - **App Store Connect** — `ios-production` with `auth: integration` and `submit_to_testflight: true` to the
    beta group `Internal testers`; `macos-production` with `auth: integration` alone (no TestFlight group — it
    goes to App Store Connect for the Mac App Store). Submission to App Store review stays manual in both.
  - **Firebase App Distribution** — `android-development`, `android-staging`, `ios-development` and
    `ios-staging`, each with `firebase_service_account: $FIREBASE_SERVICE_ACCOUNT` and its own
    `FIREBASE_APP_ID_SEAL_*` id, to the tester group `testers`. `android-production` and the two production
    Apple workflows do not distribute through Firebase.
  - **Email** — every one of the seven workflows notifies `contact@fuzzzycore.com` on success and on failure.

  None of this has ever run: see the first-upload warning at the top of §6, and the variable groups in §6.1
  that must be filled first.
- iOS has no entitlements file and needs none: `file_picker` and `share_plus` use the system document picker and
  share sheet. The Rust core is built by cargokit for `aarch64-apple-ios` inside `flutter build ipa`.
- The Android job runs the same 16 KB page-size gate as GitHub and seeds the `CARGO_ENCODED_RUSTFLAGS` path
  remap with Codemagic's home (`/home/builder`), so no builder path is embedded in the core. Whether the
  Codemagic-built core hashes identically to the tag's `rust-repro` core (same Linux x86_64 + NDK + rustc, so it
  should) is not gated — compare `unzip -p app-production-release.apk lib/arm64-v8a/libfuzzy_crypto_core.so | sha256sum`
  with the tag run's `rust-repro-1/SHA256SUMS` by hand.
- `xcode: 26.5` is pinned to the Xcode this repo was last built with locally (F1-3); move it deliberately.

### 6.4 Export compliance (iOS / macOS) — answered 2026-10-07

Both `ios/Runner/Info.plist` and `macos/Runner/Info.plist` set **`ITSAppUsesNonExemptEncryption` to `false`**.
That is not a claim that the app has no encryption. It is the value App Store Connect itself prescribes for the
answers the owner gave in **App Information → App Encryption Documentation**, filed for each of the three App
Store Connect apps (`com.fuzzzycore.ink.dev`, `.stg`, and `com.fuzzzycore.ink`, which the Mac app shares):

1. **App purpose:** offline encryption tool; two users pair by exchanging invitation codes, then encrypt text and
   files on-device and share them through any channel; no servers; local data protected by a user password.
2. **Algorithms:** *standard encryption algorithms instead of, or in addition to, the encryption within Apple's
   operating system* — only. Not the proprietary / non-standard option.
3. **Available in France:** **No.** The production app must have France unticked in Pricing and Availability.

With those answers Apple requires no documents, issues no compliance code, and tells the developer to mark the
app as not using non-exempt encryption in `Info.plist`.

**Why the algorithms answer is "standard".** Every primitive in `rust/fuzzy_crypto_core` is published and in
wide use: X25519 (RFC 7748), Ed25519 (RFC 8032), AES-256, HMAC-SHA-256 (RFC 2104), HKDF (RFC 5869) inside
vodozemac's Olm; ChaCha20-Poly1305 (RFC 8439); Argon2id (RFC 9106); SHA-2. Nothing is home-made. The one
judgment call, for whoever reviews this: three constructions are built entirely from those primitives but were
never adopted by IETF / IEEE / ITU themselves — the **XChaCha20** extended nonce (an IETF CFRG draft that never
became an RFC), the **STREAM** chunked-AEAD construction used for files (academic), and the **Double Ratchet**
protocol behind Olm (published by Signal). Read strictly, Apple's proprietary option could be argued to cover
them; the owner chose the standard reading.

**What would change the answer:**

- **Distributing in France.** Requires a declaration to ANSSI first. Then file new App Encryption Documentation
  answering *Yes* to France, attach ANSSI's acknowledgment, and set the plist key and the code Apple issues.
- **A reviewer deciding the constructions above are non-standard.** That answer leads to a CCATS from BIS and an
  issued compliance code; the plist key then becomes `true` with `ITSEncryptionExportComplianceCode` beside it.
- **Setting the key `true` without an issued code** fails every upload with error 90592 ("export compliance key
  value [] … doesn't match"). That is what broke the first TestFlight upload of 1.1.3 (5).

Obligations outside Apple's form are not settled by any of this — US export-control filings, if any apply, are
the reviewer's call. Record that outcome here and in FuzzyCore HQ's `playbooks/codemagic.md` §8.
