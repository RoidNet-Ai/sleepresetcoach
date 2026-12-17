// The paywall's failure mode, pinned: with a package from the store the sheet
// shows the Pro button and its price, and with nothing from the store it shows
// the "store is not reachable" line instead. The second half is the control:
// it proves this test would have caught the dead paywall.
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sleepresetcoach/core/billing/billing.dart';
import 'package:sleepresetcoach/core/state/app_state.dart';
import 'package:sleepresetcoach/core/theme/app_theme.dart';
import 'package:sleepresetcoach/features/paywall/paywall_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A package shaped exactly like the one RevenueCat hands the app, with the
/// identifiers this app's RevenueCat project actually serves.
Package _lifetime({
  String identifier = 'pro_lifetime',
  String price = r'$49.99',
}) =>
    Package.fromJson({
      'identifier': r'$rc_lifetime',
      'packageType': 'LIFETIME',
      'product': {
        'identifier': identifier,
        'description': 'Every lesson, every tool',
        'title': 'Pro Lifetime',
        'price': 49.99,
        'priceString': price,
        'currencyCode': 'USD',
        'productCategory': 'NON_SUBSCRIPTION',
      },
      'presentedOfferingContext': {'offeringIdentifier': 'default'},
    });

Offering _defaultOffering(Package package) =>
    Offering('default', 'Default', const {}, [package], lifetime: package);

class _StubBilling extends BillingNotifier {
  _StubBilling(this.stub);
  final BillingState stub;

  @override
  BillingState build() => stub;

  /// The sheet asks for fresh offerings when it opens. A test has no store to
  /// ask, and the state it was handed is the answer.
  @override
  Future<void> refreshOfferings() async {}
}

Future<void> _pump(WidgetTester tester, BillingState state) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = const Size(1080, 4200);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        prefsProvider.overrideWithValue(prefs),
        billingProvider.overrideWith(() => _StubBilling(state)),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.build(Brightness.light, arabic: false),
        locale: const Locale('en'),
        supportedLocales: const [Locale('en'), Locale('ar')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: const PaywallPage(),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  testWidgets('with a store package the paywall sells, and never says the '
      'store is unreachable', (tester) async {
    await _pump(
      tester,
      BillingState(
        configured: true,
        current: _defaultOffering(_lifetime()),
      ),
    );
    expect(find.textContaining('49.99'), findsOneWidget);
    expect(find.textContaining('not reachable'), findsNothing);
  });

  testWidgets('the App Store product id is matched too', (tester) async {
    await _pump(
      tester,
      BillingState(
        configured: true,
        current: _defaultOffering(
            _lifetime(identifier: 'com.roidnet.sleepresetcoach.pro_lifetime')),
      ),
    );
    expect(find.textContaining('49.99'), findsOneWidget);
    expect(find.textContaining('not reachable'), findsNothing);
  });

  testWidgets('a long price in a wide currency still fits the button', (
    tester,
  ) async {
    await _pump(
      tester,
      BillingState(
        configured: true,
        current: _defaultOffering(_lifetime(price: 'SAR 1,234.00')),
      ),
    );
    expect(find.textContaining('1,234.00'), findsOneWidget);
    expect(find.textContaining('not reachable'), findsNothing);
  });

  testWidgets('with nothing from the store the paywall says so', (tester) async {
    await _pump(tester, const BillingState(configured: true));
    expect(find.textContaining('not reachable'), findsOneWidget);
    expect(find.textContaining('49.99'), findsNothing);
  });
}
