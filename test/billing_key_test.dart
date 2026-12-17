import 'package:flutter_test/flutter_test.dart';
import 'package:sleepresetcoach/core/billing/billing.dart';

/// The paywall is dead without a RevenueCat key in the build: the SDK never
/// configures, no offering loads, and the paywall falls back to its
/// "store is not reachable" line. These are this app's own public keys, read
/// from the RevenueCat project (RoidNet) on 2026-12-17. A public SDK key can
/// only read this app's offerings, so shipping it is what it is for.
void main() {
  test('the build carries this app\'s RevenueCat public keys', () {
    expect(BillingConfig.androidKey, 'goog_YAugLNHCdOEKcoNejloWaVHOBWy');
    expect(BillingConfig.iosKey, 'appl_wewtvmGQzBnUQPeKimEtcCXioBt');
  });
}
