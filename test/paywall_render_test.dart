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
Package _pkg(
  String identifier,
  String price, {
  String packageType = 'LIFETIME',
  String category = 'NON_SUBSCRIPTION',
}) =>
    Package.fromJson({
      'identifier': '\$rc_${identifier.split('.').last}',
      'packageType': packageType,
      'product': {
        'identifier': identifier,
        'description': 'Every lesson, every tool',
        'title': identifier,
        'price': 49.99,
        'priceString': price,
        'currencyCode': 'USD',
        'productCategory': category,
      },
      'presentedOfferingContext': {'offeringIdentifier': 'default'},
    });

Package _lifetime({
  String identifier = 'pro_lifetime',
  String price = r'$49.99',
}) =>
    _pkg(identifier, price);

Offering _defaultOffering(Package package) =>
    Offering('default', 'Default', const {}, [package], lifetime: package);

Offering _offering(String id, List<Package> packages) =>
    Offering(id, id, const {}, packages);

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

Future<void> _pump(WidgetTester tester, BillingState state,
    {bool discount = false}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  // Tall enough that every plan card is built, not just the visible ones.
  tester.view.physicalSize = const Size(1080, 9000);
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
        home: PaywallPage(discount: discount),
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
    expect(find.textContaining('49.99'), findsWidgets);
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
    expect(find.textContaining('49.99'), findsWidgets);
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
    expect(find.textContaining('1,234.00'), findsWidgets);
    expect(find.textContaining('not reachable'), findsNothing);
  });

  testWidgets('with nothing from the store the paywall says so', (tester) async {
    await _pump(tester, const BillingState(configured: true));
    expect(find.textContaining('not reachable'), findsOneWidget);
    expect(find.textContaining('49.99'), findsNothing);
  });

  testWidgets('the first paywall offers weekly, monthly, yearly and '
      'lifetime at their store prices, yearly marked best value',
      (tester) async {
    final packages = [
      _pkg('pro_weekly', r'$4.99',
          packageType: 'WEEKLY', category: 'SUBSCRIPTION'),
      _pkg('pro_monthly', r'$12.99',
          packageType: 'MONTHLY', category: 'SUBSCRIPTION'),
      _pkg('pro_yearly', r'$39.99',
          packageType: 'ANNUAL', category: 'SUBSCRIPTION'),
      _lifetime(),
    ];
    await _pump(
      tester,
      BillingState(
        configured: true,
        current: _offering('default', packages),
        allPackages: packages,
      ),
    );
    for (final price in ['4.99', '12.99', '39.99', '49.99']) {
      expect(find.textContaining(price), findsWidgets, reason: price);
    }
    for (final plan in ['Weekly', 'Monthly', 'Yearly', 'Lifetime']) {
      expect(find.textContaining(plan), findsWidgets, reason: plan);
    }
    expect(find.text('Best value'), findsOneWidget);
    expect(find.textContaining('renew automatically'), findsOneWidget);
    expect(find.textContaining('not reachable'), findsNothing);
  });

  testWidgets('the discount page offers the two discounted plans with the '
      'full prices struck through', (tester) async {
    final full = [
      _pkg('pro_yearly', r'$39.99',
          packageType: 'ANNUAL', category: 'SUBSCRIPTION'),
      _lifetime(),
    ];
    final discounted = [
      _pkg('pro_yearly_discount', r'$24.99',
          packageType: 'ANNUAL', category: 'SUBSCRIPTION'),
      // Apple carries the lifetime discount under the offer id.
      _pkg('com.roidnet.sleepresetcoach.pro_lifetime_offer', r'$29.99'),
    ];
    await _pump(
      tester,
      BillingState(
        configured: true,
        current: _offering('default', full),
        discount: _offering('discount', discounted),
        allPackages: [...full, ...discounted],
      ),
      discount: true,
    );
    for (final price in ['24.99', '29.99', '39.99', '49.99']) {
      expect(find.textContaining(price), findsWidgets, reason: price);
    }
    expect(find.textContaining('special price'), findsNWidgets(2));
    expect(find.textContaining('renew automatically'), findsOneWidget);
    expect(find.textContaining('not reachable'), findsNothing);
  });
}
