import 'package:flutter/foundation.dart';

/// The AdMob identifiers this app is wired to.
///
/// They are committed here rather than passed in at build time, because the
/// fleet's silent failure was a build that fell back to Google's test
/// publisher: it looked wired, served nothing and earned nothing.
///
/// This app has no AdMob record yet, so every identifier below is empty and
/// [isConfigured] is false. That is the safe state: the SDK is never
/// initialised, no ad is requested, and every screen runs without ads. When
/// the app's own record exists, its app id and five unit ids go here, and the
/// Android application id goes in android/gradle.properties.
class AdConfig {
  AdConfig._();

  /// Google's test publisher. Nothing in this app may point at it.
  static const String testPublisher = 'ca-app-pub-3940256099942544';

  // App record: none yet.
  static const String androidAppId = '';
  static const String iosAppId = '';

  // Units: banner, rewarded (opens one more lesson), interstitial, app open
  // (warm resume only), native (inside the programme list, labelled Ad).
  static const String androidBannerUnitId = '';
  static const String iosBannerUnitId = '';
  static const String androidRewardedUnitId = '';
  static const String iosRewardedUnitId = '';
  static const String androidInterstitialUnitId = '';
  static const String iosInterstitialUnitId = '';
  static const String androidAppOpenUnitId = '';
  static const String iosAppOpenUnitId = '';
  static const String androidNativeUnitId = '';
  static const String iosNativeUnitId = '';

  /// Set by the ATT answer on iOS: authorised means personalised ads may
  /// be requested; anything else is non-personalised only.
  static bool nonPersonalized = false;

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
  /// Defaults to false, so only the screenshot job turns it on.
  static const bool captureMode = bool.fromEnvironment('CAPTURE_MODE');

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
