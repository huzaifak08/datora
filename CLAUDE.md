# datora

<!-- flutter-play-release:cloud:start -->
## Google Play releases (works from a Claude cloud session)

Datora (`com.datora.app`) is built, signed and sent to Google Play by GitHub
Actions (`.github/workflows/android-release.yml`). The upload keystore and the
Play service-account key exist only as GitHub secrets, so this session never
needs them. You control Play by pushing a **command**, then reading the result
from the `ci-status` branch.

### Sending a command

Put the command in a commit message and push the branch you're on. An empty
commit is fine. This works from a cloud session, which may only push its own branch:

```bash
git commit --allow-empty -m "Release 1.2.3 to closed testing [play: release 1.2.3 alpha]"
git push origin HEAD
```

| Goal | Commit message contains | Or push a tag |
|---|---|---|
| Run analyze and tests in CI | `[play: test]` | `play-test-<n>` |
| Build, sign and upload a release | `[play: release 1.2.3 <track>]` | `v1.2.3` (internal), `v1.2.3-alpha` |
| Show what's on Play (tracks, versionCodes) | `[play: status]` | `play-status-<n>` |
| Upload listing text, icon, feature graphic, phone screenshots | `[play: listing]` | `play-listing-<n>` |
| Move the newest release to another track (no rebuild) | `[play: promote alpha production]` | `play-promote-alpha-production-<n>` |

- Tracks: `internal` (internal testing), `alpha` (closed testing), `beta` (open
  testing), `production`. Add `draft` to a release (`[play: release 1.2.3 internal draft]`)
  only while Play says the app is still a draft.
- The release builds the commit you pushed, so commit the code changes first,
  in the same push or an earlier one. Use a version name higher than the last
  one (see `[play: status]`). CI sets the versionCode itself. Never edit the
  `+build` part of `version:` in `pubspec.yaml` for a release.
- After a release from a branch other than `main`, CI fast-forwards `main` to it
  when it can. If `main` has moved on, the status says so: tell the user to
  merge the branch.
- **Ask the user first** before anything that reaches real users: a release to
  `beta` or `production`, or a `promote` to `production`. Internal and closed
  testing releases are fine when the user asked for a build.

### Reading the result

CI writes `STATUS.md` on the `ci-status` branch: `state: running` within about a
minute, then the final result. It lists the tests, the build, the Play upload,
the GitHub Release link for the `.aab`, the email, and the Play tracks. Wait for
the entry for the commit you pushed. Run this in the background, because
releases take 10–15 minutes and the other commands take 1–3:

```bash
sha=$(git rev-parse HEAD)
for i in $(seq 1 30); do
  git fetch -q origin ci-status 2>/dev/null && git show FETCH_HEAD:STATUS.md > /tmp/ci-status.md 2>/dev/null
  if grep -q "^commit: $sha" /tmp/ci-status.md && grep -q '^state: done' /tmp/ci-status.md; then break; fi
  sleep 60
done
cat /tmp/ci-status.md
```

`HISTORY.md` on the same branch keeps recent runs. If no `running` entry for your
commit shows up within 3 minutes, the workflow didn't start. The user should check
the repo's Actions tab, and that the Claude GitHub App has access to this repo.

Tell the user the outcome, the version and track, and the GitHub Release link. If
something failed, quote the error lines from `## Details`.

### Testing in this session

CI is what counts (`[play: test]`), but you can also test here. If `flutter`
isn't on PATH, run `bash tool/cloud/setup.sh`. It installs Flutter
3.47.2 in a few minutes. Then run
`export PATH="$HOME/flutter/bin:$PATH"`, `flutter analyze` and `flutter test`.
There's no Android SDK here, so the `.aab` is only built in CI.

### Store listing

Text is in `store/android/listing.json`: title ≤30, short description ≤80, full
description ≤4000, release notes ≤500 characters. Graphics are in
`store/android/` (icon-512.png, feature-graphic.png, phone/*.png). Every claim
must be true of the code. Commit the changes, then send `[play: listing]`.

These need the Play Console website, so tell the user to do them there:
foldable screenshots (`store/android/foldable/`), the App content forms (Data
safety, content rating, target audience, ads), countries, testers, and the
first-ever upload of a new app.

### Never

- Commit `android/key.properties`, `*.jks`, `.env` or any service-account JSON.
- Create a new upload keystore, or change `applicationId` (`com.datora.app`). Play
  would reject every update.
- Edit `.github/workflows/android-release.yml` or `tool/release/` unless the user asks.
<!-- flutter-play-release:cloud:end -->

<!-- digital-munshi:start -->
## Digital Munshi (closed testing releases)

Datora is tracked as a project in Digital Munshi, through the "Digital Munshi"
connector. It allows at most 3 closed testing releases: the 1st is the main one,
the 2nd and 3rd are updates.

- **Find the project** with `get_project` and the package name `com.datora.app`. If none
  or several match, ask the user. Never pick one yourself.
- **First release:** when the user says it was submitted and gives the testing
  day, record both in one call: `record_release` with number 1 and `testingDay`.
- **Before a closed testing upload** (`[play: release <version> alpha]`, or a promote
  to `alpha`), check the project: how many of the 3 releases are used, and which
  testing day the next one is planned for. If it would be earlier than planned, or
  all 3 are used, ask the user before you push the command.
- **After it succeeds**, record that release with its version name and versionCode.
  It succeeded only when `STATUS.md` on `ci-status` shows, for your commit,
  `outcome: success` and the Google Play upload to track `alpha`. Never record it
  before that, or when it failed, was a draft, or went to another track.
- If a planned release has `askOwnerForDay`, ask the user which testing day to use.
- Always tell the user what you changed in Digital Munshi. If the connector can't
  be reached, say that nothing was recorded.
<!-- digital-munshi:end -->
