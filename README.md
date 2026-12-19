# Bedtime Window: Sleep Diary

A self-guided CBT-I program for chronic insomnia. Flutter, Riverpod,
GoRouter, English and Arabic (RTL, Latin digits in both).

## What it does
- Sleep window built from the sleep a person actually gets (`lib/core/models/sleep.dart`).
- Two-minute diary, one row per night, stored on the device.
- Weekly review: 85/90 sleep-efficiency rule, fifteen-minute change, with the reason.
- 78 lessons in six stages (`lib/core/data/lessons*.dart`): how sleep works,
  taking the bed back, the sleep window, the 3 a.m. mind, the day around the
  night, and keeping it.
- 111 sleep facts with six kinds and filters (`lib/core/data/facts*.dart`), 21
  wind-down steps, a thought record with a library of night sentences, an
  "Awake now" protocol for a night that has already gone wrong, and a caffeine
  cutoff calculator.
- One drawn style for every screen (`lib/core/art/scene_art.dart`, 38 scenes)
  and live figures in the same hand (`lib/core/art/figures.dart`).

## Run it
```
flutter pub get
flutter test
flutter run
```

## What is not wired yet (nothing here is published)
1. **AdMob**: `lib/core/ads/ad_config.dart` has empty ids, so
   `AdConfig.isConfigured` is false and the app runs with ads off. When this
   app gets its own AdMob record, put the app id in
   `android/gradle.properties` (`ADMOB_APP_ID_ANDROID`) and the five unit ids
   in `ad_config.dart`.
2. **RevenueCat**: public SDK keys are built into `BillingConfig` (they are
   made to ship in the app); `--dart-define=RC_ANDROID_KEY=...` /
   `RC_IOS_KEY=...` overrides them for a test-store build. Billing failure
   fails closed (free tier stays open, paid lessons stay locked).
   Products: `pro_lifetime`, `pro_lifetime_discount`, entitlement `pro`.
   Closing the first paywall shows the discount product; closing that
   goes home.
3. **Signing secrets** are the owner's to upload; this repo has none.
4. **Checks that do run**: `dart analyze` and `flutter test`, including
   `test/owner_rules_guard_test.dart` (Latin digits, WhatsApp wording,
   slim bottom bar, native-ad MediaView factories, discount flow,
   rewarded entry, lesson gate).
   `test/capture_screens_test.dart` renders every screen in both languages with
   the real fonts and writes the store screenshots, `test/strings_test.dart`
   fails on any string key that is used but missing, and `test/counts_test.dart`
   keeps the copy honest about the lesson count.

## Store art and icons
`python3 store/make_art.py` writes every frame in both locales (12 per
language), using the shared sheet kit in RoidNet-Ai/roidnet-workflows under
`store-sheet` (set `STORE_SHEET_PATH` if it is not checked out beside this repo).
This repo supplies only its palette names, copy and captures, in
`store/sheet_config.py`. `python3 store/make_icon.py`
draws the launcher icons for Android and iOS and the store icon, all from the
app palette. Copy and keywords: `store/listing.md`. Research numbers:
`docs/store/research.md`.
