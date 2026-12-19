import 'package:flutter/foundation.dart';

/// The AdMob identifiers this app is wired to.
///
/// They are committed here rather than passed in at build time, because the
/// fleet's silent failure was a build that fell back to Google's test
/// publisher: it looked wired, served nothing and earned nothing.
///
/// This app's own AdMob records (Android + iOS, verified live 2026-12-18)
/// and their five unit ids per platform are wired below, so [isConfigured]
/// is true in release builds and every format can serve. Pro removes all.
class AdConfig {
  AdConfig._();

  /// Google's test publisher. Nothing in this app may point at it.
  static const String testPublisher = 'ca-app-pub-3940256099942544';

  // App records: this app's own, verified live 2026-12-18.
  static const String androidAppId = 'ca-app-pub-1953373847953177~1680996609';
  static const String iosAppId = 'ca-app-pub-1953373847953177~6449932542';

  // Units: banner, rewarded (opens one more lesson), interstitial, app open
  // (warm resume only), native (inside the programme list, labelled Ad).
  static const String androidBannerUnitId = 'ca-app-pub-1953373847953177/5519994259';
  static const String iosBannerUnitId = 'ca-app-pub-1953373847953177/2223601286';
  static const String androidRewardedUnitId = 'ca-app-pub-1953373847953177/7781527218';
  static const String iosRewardedUnitId = 'ca-app-pub-1953373847953177/5971274607';
  static const String androidInterstitialUnitId = 'ca-app-pub-1953373847953177/4167238347';
  static const String iosInterstitialUnitId = 'ca-app-pub-1953373847953177/9910519612';
  static const String androidAppOpenUnitId = 'ca-app-pub-1953373847953177/6641504231';
  static const String iosAppOpenUnitId = 'ca-app-pub-1953373847953177/7723339978';
  static const String androidNativeUnitId = 'ca-app-pub-1953373847953177/7954585901';
  static const String iosNativeUnitId = 'ca-app-pub-1953373847953177/4055557700';

  /// Set by the ATT answer on iOS: authorised means personalised ads may
  /// be requested; anything else is non-personalised only.
  static bool nonPersonalized = true;

  static bool get isIos => defaultTargetPlatform == TargetPlatform.iOS;

  static String get appId => isIos ? iosAppId : androidAppId;

  static String get bannerUnitId =>
      isIos ? iosBannerUnitId : androidBannerUnitId;
  static String get rewardedUnitId =>
      isIos ? iosRewardedUnitId : androidRewardedUnitId;
  static String get interstitialUnitId =>
      isIos ? iosInterstitialUnitId : androidInterstitialUnitId;
  static String get appOpenUnitId =>
      isIos ? iosAppOpenUnitId : androidAppOpenUnitId;
  static String get nativeUnitId =>
      isIos ? iosNativeUnitId : androidNativeUnitId;

  /// True only when every identifier this app uses is a real one.
  /// Capture builds run with ads off: a store screenshot may not carry an ad.
  /// Defaults to false, so only the screenshot job turns it on, and it can
  /// never be true in a release build: a shipped binary that unlocks the
  /// rewarded gate and disables ads is a store-compliance problem, so the
  /// flag is compiled out of release exactly as the proof flags are.
  static const bool captureMode =
      bool.fromEnvironment('CAPTURE_MODE') && !kReleaseMode;

  static bool get isConfigured =>
      !captureMode &&
      isReal(androidAppId) &&
      isReal(iosAppId) &&
      isReal(androidBannerUnitId) &&
      isReal(iosBannerUnitId) &&
      isReal(androidRewardedUnitId) &&
      isReal(iosRewardedUnitId) &&
      isReal(androidInterstitialUnitId) &&
      isReal(iosInterstitialUnitId) &&
      isReal(androidAppOpenUnitId) &&
      isReal(iosAppOpenUnitId) &&
      isReal(androidNativeUnitId) &&
      isReal(iosNativeUnitId);

  static final RegExp _shape = RegExp(r'^ca-app-pub-\d{16}[~/]\d+$');

  /// A real AdMob id: the publisher and unit shape, and not the test publisher.
  static bool isReal(String id) =>
      _shape.hasMatch(id) && !id.startsWith(testPublisher);
}
