// Guard for the unified product model (owner decision 2026-12-18):
// weekly/monthly/yearly subscriptions plus lifetime on the first paywall,
// yearly/lifetime discounts on the discount page, and no copy anywhere a
// buyer can read that still claims there is no subscription. Do not
// weaken it to pass; fix the app or the copy instead.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sleepresetcoach/core/billing/billing.dart';
import 'package:sleepresetcoach/core/l10n/strings.dart';

void main() {
  String read(String path) => File(path).readAsStringSync();

  test('the six unified products exist in BillingConfig', () {
    expect(BillingConfig.weekly, 'pro_weekly');
    expect(BillingConfig.monthly, 'pro_monthly');
    expect(BillingConfig.yearly, 'pro_yearly');
    expect(BillingConfig.yearlyDiscount, 'pro_yearly_discount');
    expect(BillingConfig.lifetime, 'pro_lifetime');
    expect(BillingConfig.lifetimeDiscount, 'pro_lifetime_discount');
    // Apple aliases: the lifetime discount id is burned on App Store
    // Connect, and the yearly discount has the same backup pattern.
    expect(BillingConfig.lifetimeDiscountApple, 'pro_lifetime_offer');
    expect(BillingConfig.yearlyDiscountApple, 'pro_yearly_offer');
    expect(
        BillingConfig.aliasFor(BillingConfig.lifetimeDiscount),
        BillingConfig.lifetimeDiscountApple);
    expect(BillingConfig.aliasFor(BillingConfig.yearlyDiscount),
        BillingConfig.yearlyDiscountApple);
    expect(BillingConfig.defaultProducts, [
      BillingConfig.yearly,
      BillingConfig.monthly,
      BillingConfig.weekly,
      BillingConfig.lifetime,
    ]);
    expect(BillingConfig.discountProducts, [
      BillingConfig.yearlyDiscount,
      BillingConfig.lifetimeDiscount,
    ]);
    expect(BillingConfig.fullPriceFor(BillingConfig.yearlyDiscount),
        BillingConfig.yearly);
    expect(BillingConfig.fullPriceFor(BillingConfig.lifetimeDiscount),
        BillingConfig.lifetime);
    expect(BillingConfig.defaultOffering, 'default');
    expect(BillingConfig.discountOffering, 'discount');
    // The old discount offering name stays accepted as a fallback.
    final billing = read('lib/core/billing/billing.dart');
    expect(billing, contains('BillingConfig.welcomeOffering'));
  });

  test('plan copy exists in both languages, with renewal terms', () {
    const keys = [
      'planWeekly',
      'planWeeklyPeriod',
      'planMonthly',
      'planMonthlyPeriod',
      'planYearly',
      'planYearlyPeriod',
      'planLifetime',
      'planLifetimePeriod',
      'planYearlyDiscount',
      'planLifetimeDiscount',
      'planBestValue',
      'paywallTerms',
    ];
    for (final key in keys) {
      expect(Strings('en').t(key), isNot(key), reason: 'en:$key missing');
      expect(Strings('ar').t(key), isNot(key), reason: 'ar:$key missing');
    }
    expect(Strings('en').t('paywallTerms'), contains('renew automatically'));
    expect(Strings('en').t('paywallTerms'), contains('Cancel any time'));
    expect(Strings('ar').t('paywallTerms'), contains('تتجدد تلقائيًا'));
    expect(Strings('ar').t('paywallTerms'), contains('الإلغاء في أي وقت'));
  });

  test('no copy still claims there is no subscription', () {
    const forbidden = [
      'no subscription',
      'nothing renews',
      'no renewal',
      'بلا اشتراك',
      'لا اشتراك',
      'لا شيء يتجدد',
      'بلا تجديد',
    ];
    const files = [
      'lib/core/billing/billing.dart',
      'lib/features/paywall/paywall_page.dart',
      'lib/core/l10n/strings.dart',
      'docs/store/research.md',
      'docs/store/app-review-notes.txt',
      'fastlane/metadata/android/en-US/full_description.txt',
      'fastlane/metadata/android/ar/full_description.txt',
      'fastlane/metadata/ios/en-US/description.txt',
      'fastlane/metadata/ios/ar-SA/description.txt',
      'fastlane/metadata/ios/en-US/promotional_text.txt',
      'fastlane/metadata/ios/ar-SA/promotional_text.txt',
    ];
    for (final path in files) {
      final text = read(path).toLowerCase();
      for (final phrase in forbidden) {
        expect(text.contains(phrase), isFalse,
            reason: '$path still says "$phrase", which contradicts the '
                'subscription plans');
      }
    }
  });

  test('the paywall sells the plans, with no brand or phone number', () {
    final paywall = read('lib/features/paywall/paywall_page.dart');
    for (final product in [
      'BillingConfig.weekly',
      'BillingConfig.monthly',
      'BillingConfig.yearly',
      'BillingConfig.lifetime',
      'BillingConfig.yearlyDiscount',
      'BillingConfig.lifetimeDiscount',
    ]) {
      expect(paywall, contains(product), reason: 'paywall misses $product');
    }
    expect(paywall, contains('priceString'),
        reason: 'prices must come from the store, never be written in');
    expect(paywall.contains('RoidNet'), isFalse);
    expect(RegExp(r'\+\d{7,}').hasMatch(paywall), isFalse,
        reason: 'no phone number on the paywall');
  });
}
