# QA: CI + emulator proof

Two workflows, one shared build script. Everything builds on GitHub Actions
only; nothing here needs a local Flutter/Android setup.

| File | What it does |
|---|---|
| `.github/workflows/ci.yml` | push/PR/dispatch: `flutter analyze`, `flutter test` (see capture note), then the signed arm64 release APK as artifact `sleepresetcoach-<version>-arm64-release` |
| `.github/workflows/emulator_proof.yml` | dispatch only: builds the signed release APK and drives the first-run flow on an emulator; evidence artifact `sleepresetcoach-<version>-emulator-proof` |
| `tools/qa/build_release_apk.sh` | fail-closed signed release build + APK verification (package, version, ABIs, non-debug signer, icon resource) |
| `tools/qa/emulator_proof.sh` | the adb/uiautomator proof run itself |
| `tools/qa/TELEGRAM.md` | exact Telegram send/cleanup/verify route |

## Signing (fail-closed)

Same org secrets as `android_release.yml`: `KEYSTORE_BASE64`,
`KEYSTORE_STORE_PASSWORD`, `KEYSTORE_KEY_ALIAS`, and
`KEYSTORE_KEY_PASSWORD` (optional; PKCS12 falls back to the store
password). `RC_ANDROID_KEY` and `ADMOB_APP_ID_ANDROID` are passed through
when set; when unset, the built-in RevenueCat public key and the committed
`android/gradle.properties` AdMob app id are used (an empty
`ORG_GRADLE_PROJECT_ADMOB_APP_ID_ANDROID` would blank the committed id, so
the script only exports it when non-empty).

`android/app/build.gradle.kts` falls back to **debug signing** when
`android/key.properties` is absent. The build script therefore refuses to
build without the keystore secrets and, after building, verifies with
`apksigner` that the signer is not the Android Debug certificate. Secret
values are never printed; a missing secret is reported by name only.
Fork PRs get no secrets, so CI's build job fails there by design (the
analyze/test job still reports).

## Why capture_screens_test is excluded from CI tests

`test/capture_screens_test.dart` is the store-art capture job: it renders
screens and **writes PNGs** into `fastlane/screenshots/<locale>/raw/`
(`SHOT_DIR`/`SHOT_THEME`). It is not a unit test, so CI runs every other
`test/*_test.dart` explicitly (new test files are picked up automatically)
and the capture test stays a deliberate, separate run.

## Emulator proof: what is proved, and how to read it

The proof APK is the same signed release build (same version, signing and
dart-defines) carrying **arm64-v8a + x86_64**, because an arm64-only APK
cannot install on the x86_64 emulator image. CI's artifact is arm64-only.

Flow, all by uiautomator text matching (no fixed coordinates):
clean install -> launcher label/icon screenshot -> onboarding (welcome,
intake, window result) -> disclaimer -> paywall -> close -> discount
offer -> close -> home (banner position vs bottom bar, rewarded entry) ->
program (help dialog, free count, lesson 1 opens, interstitial at the
finished-lesson break, native ad with `Ad` label, lesson 29 locked with
rewarded entry) -> settings English -> Arabic -> English -> HOME 20s ->
warm resume (app-open) -> final pid/FATAL/ANR checks.

Verdicts in `proof-output/summary.txt` (also the run's step summary):

- **PASS** — proved on screen or in logcat.
- **NOTE** — not shown, but the reason is documented from evidence: an ad
  format no-filled (logcat `AdsInit: banner/native/interstitial/appOpen
  <code> ...`, placement collapsed with no placeholder), or the paywall
  showed the explicit in-app store-unreachable state instead of a price
  (normal on an emulator with no Play account/products).
- **FAIL** — not proved and no documented reason, a silent ads path (no
  `AdsInit` log line at all), a loaded ad that never rendered, or any
  FATAL/ANR. Any FAIL fails the workflow; install/launch failure exits
  immediately.

Dispatch input `strict_ads=true` turns ad no-fill NOTEs into FAILs (use it
once the AdMob app is linked/published and fill is expected).

Evidence artifact: `screenshots/` (numbered, in flow order), `ui/`
(uiautomator dumps), `logs/` (logcat + AdsInit excerpts with ad-unit/SDK
keys redacted, dumpsys package/activity, install output, device info),
`summary.txt`, and the proof APK itself.

Ads are never tapped, and the rewarded button is proved **visible**, not
clicked — clicking real ads from CI would be invalid traffic. The
launcher icon's distinctness is a visual check on `screenshots/01*.png`;
automation proves the label is on the launcher and the icon resource is in
the APK.

## Reading a first-run failure

1. **Build step, `Missing required signing secret(s): ...`** — the named
   org/repo secret is not available to this repo (or this is a fork PR).
   Nothing was built; there is no debug-signed fallback to clean up.
2. **`APK is DEBUG-signed`** — signing material existed but Gradle used the
   debug config; check `key.properties` generation in the build log above
   it. Do not ship that artifact.
3. **Emulator boot timeout / KVM** — runner/image issue, not the app;
   re-dispatch. The summary step says no `summary.txt` was produced.
4. **`[FAIL] launch`** — open `screenshots/02-launch-failure.png` and
   `logs/logcat-launch-failure.txt` (FATAL lines first).
5. **A `[FAIL]` mid-flow** — the matching numbered screenshot + `ui/*.xml`
   show what was actually on screen; usually a copy change in
   `lib/core/l10n/strings.dart` (the script matches exact EN/AR strings:
   e.g. `Sleep can be rebuilt`, `Watch an ad, open lesson 29`,
   `28 of 78 lessons free`) or a consent/store dialog in the way.
6. **Ad NOTEs** — read the quoted `AdsInit` line: code 3 is no-fill
   (new/unlinked AdMob app, emulator traffic), `unconfigured` means the
   AdMob app id did not reach the build, `consentDenied` means the UMP
   form was refused. A silent ads path (no line at all) is a FAIL, by
   design.
7. **Paywall NOTE** — store-unreachable on the emulator; a real price
   needs Play products reachable from a signed-in device. A paywall FAIL
   means neither price nor the explicit error state appeared.
