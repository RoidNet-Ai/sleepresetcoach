# Sleep Reset: Insomnia Coach

A self-guided CBT-I programme for chronic insomnia. Flutter, Riverpod,
GoRouter, English and Arabic (RTL, Latin digits in both).

## What it does
- Sleep window built from the sleep a person actually gets (`lib/core/models/sleep.dart`).
- Two-minute diary, one row per night, stored on the device.
- Weekly review: 85/90 sleep-efficiency rule, fifteen-minute change, with the reason.
- 21 lessons in five stages (`lib/core/data/lessons.dart`), 20 sleep facts
  (`lib/core/data/facts.dart`), a wind-down builder and a thought record.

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
2. **RevenueCat**: `BillingConfig` reads `RC_ANDROID_KEY` / `RC_IOS_KEY` from
   `--dart-define`; without them billing fails closed (free tier stays open,
   paid lessons stay locked). Products: `pro_lifetime`, `pro_lifetime_discount`,
   entitlement `pro`.
3. **Signing secrets** are the owner's to upload; this repo has none.
4. **`flutter analyze` / `flutter test` have not been run here**: this
   environment has no Flutter SDK. The Dart parses clean (checked with
   `dart format`), and `test/sleep_math_test.dart` covers the maths, but the
   build has not been executed.

## Store art
`python3 store/make_art.py` writes every frame in both locales, using the
approved template in `store/artkit.py`. Copy and keywords: `store/listing.md`.
Research numbers: `docs/store/research.md`.
