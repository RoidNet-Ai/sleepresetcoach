// Proof that this app's ads are wired to its own AdMob record: the banner
// issues a real request carrying the real unit id, and a failed load is
// swallowed instead of crashing the screen.
//
//   flutter test test/admob_wiring_proof_test.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:google_mobile_ads/src/ad_instance_manager.dart' show AdMessageCodec;
import 'package:sleepresetcoach/core/ads/ad_config.dart';
import 'package:sleepresetcoach/core/ads/ads_init.dart';
import 'package:sleepresetcoach/core/ads/banner_ad_bar.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final codec = StandardMethodCodec(AdMessageCodec());
  final channel =
      MethodChannel('plugins.flutter.io/google_mobile_ads', codec);
  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return null;
    });
    AdsInit.state = AdsState.ready;
    AdsInit.adsReady.value = true;
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test('every id is this app\'s own real AdMob id', () {
    debugPrint('AdMob ids in use:');
    for (final id in [
      AdConfig.androidAppId,
      AdConfig.iosAppId,
      AdConfig.androidBannerUnitId,
      AdConfig.iosBannerUnitId,
      AdConfig.androidRewardedUnitId,
      AdConfig.iosRewardedUnitId,
      AdConfig.androidInterstitialUnitId,
      AdConfig.iosInterstitialUnitId,
      AdConfig.androidAppOpenUnitId,
      AdConfig.iosAppOpenUnitId,
      AdConfig.androidNativeUnitId,
      AdConfig.iosNativeUnitId,
    ]) {
      debugPrint('  $id');
    }
    expect(AdConfig.isConfigured, isTrue);
    expect(AdConfig.androidAppId, startsWith('ca-app-pub-1953373847953177~'));
    expect(AdConfig.iosAppId, startsWith('ca-app-pub-1953373847953177~'));
    expect(AdConfig.isReal(AdConfig.bannerUnitId), isTrue);
    expect(AdConfig.bannerUnitId, isNot(startsWith(AdConfig.testPublisher)));
  });

  testWidgets('the banner requests its real unit id', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(bottomNavigationBar: BannerAdBar())),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));

    final loads =
        calls.where((c) => c.method == 'loadBannerAd').toList(growable: false);
    expect(loads, hasLength(1));
    final args = loads.single.arguments as Map<dynamic, dynamic>;
    debugPrint('banner request -> adUnitId=${args['adUnitId']} size=${args['size']}');
    expect(args['adUnitId'], AdConfig.bannerUnitId);
    expect(args['adUnitId'], startsWith('ca-app-pub-1953373847953177/'));
  });

  testWidgets('a failed load leaves no banner and does not crash',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(bottomNavigationBar: BannerAdBar())),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));

    final args = calls
        .firstWhere((c) => c.method == 'loadBannerAd')
        .arguments as Map<dynamic, dynamic>;
    final adId = args['adId'] as int;

    await TestDefaultBinaryMessengerBinding
        .instance.defaultBinaryMessenger
        .handlePlatformMessage(
      channel.name,
      codec.encodeMethodCall(MethodCall('onAdEvent', <dynamic, dynamic>{
        'adId': adId,
        'eventName': 'onAdFailedToLoad',
        'loadAdError':
            LoadAdError(3, 'com.google.android.gms.ads', 'No fill', null),
      })),
      (_) {},
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 10));

    expect(tester.takeException(), isNull);
    expect(find.byType(AdWidget), findsNothing);
    expect(find.bySemanticsLabel('banner-ad'), findsNothing);
    debugPrint('after a failed load: no ad widget, no exception');
  });
}
