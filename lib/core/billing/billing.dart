import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../state/app_state.dart';

/// RevenueCat public SDK keys. They ship in the app (see below); a build can
/// still override them with `--dart-define=RC_ANDROID_KEY=goog_xxx`.
/// Fail-closed: when RevenueCat init fails the free tier stays open and paid
/// lessons stay locked for non-subscribers. A cached entitlement still unlocks.
/// Billing failure must never unlock everything.
class BillingConfig {
  BillingConfig._();

  /// This app's own RevenueCat project (RoidNet, read 2026-12-17). A public
  /// SDK key is made to ship inside the app: it can only read this project's
  /// offerings, never the account. So a build needs no extra input and no
  /// secret, and `--dart-define` still overrides it for a test-store build.
  static const String _androidDefine = String.fromEnvironment('RC_ANDROID_KEY');
  static const String _iosDefine = String.fromEnvironment('RC_IOS_KEY');
  static const String _androidBuiltIn = 'goog_YAugLNHCdOEKcoNejloWaVHOBWy';
  static const String _iosBuiltIn = 'appl_wewtvmGQzBnUQPeKimEtcCXioBt';

  /// An empty `--dart-define` (a workflow passing an unset secret) must not
  /// blank the key: it falls back to the built-in one.
  static const String androidKey =
      _androidDefine == '' ? _androidBuiltIn : _androidDefine;
  static const String iosKey = _iosDefine == '' ? _iosBuiltIn : _iosDefine;

  /// Entitlement identifier configured in RevenueCat.
  static const String entitlement = 'pro';

  /// Offering identifier of the one-time welcome offer (optional).
  static const String welcomeOffering = 'welcome';

  static String get apiKey {
    if (kIsWeb) return '';
    return defaultTargetPlatform == TargetPlatform.iOS ? iosKey : androidKey;
  }

  /// This app sells one thing: a one-time unlock of every lesson
  /// (and removal of all ads).
  /// Product id (Play, App Store and RevenueCat must match):
  static const String lifetime = 'pro_lifetime';

  /// The discount product shown when the first paywall is closed
  /// (owner rule 2026-12-15). Same unlock, lower one-time price.
  static const String lifetimeDiscount = 'pro_lifetime_discount';

  /// Apple product id for the same discount unlock. The plain
  /// pro_lifetime_discount id was already used (and removed) on App Store
  /// Connect, so Apple carries it as pro_lifetime_offer; Play keeps
  /// pro_lifetime_discount. packageFor matches both.
  static const String lifetimeDiscountApple = 'pro_lifetime_offer';
}

class BillingState {
  const BillingState({
    this.configured = false,
    this.pro = false,
    this.current,
    this.welcome,
    this.allPackages = const [],
    this.loading = false,
    this.error,
  });

  final bool configured;
  final bool pro;
  final Offering? current;
  final Offering? welcome;

  /// Every package in every offering, so a product is found wherever the
  /// store setup placed it (current, welcome, or a later offering).
  final List<Package> allPackages;
  final bool loading;
  final String? error;

  /// True when free-tier limits and paywalls apply. Fail-closed: gating
  /// does not depend on RevenueCat being configured or reachable.
  bool get gating => !pro;

  /// The package selling [productId], searched in the current and the
  /// welcome offerings so the discount product is found wherever the
  /// store setup placed it. Null means the price is not available yet.
  Package? packageFor(String productId) {
    final pools = <List<Package>>[
      current?.availablePackages ?? const [],
      welcome?.availablePackages ?? const [],
      allPackages,
    ];
    for (final pool in pools) {
      for (final pkg in pool) {
        final id = pkg.storeProduct.identifier;
        // Apple identifiers carry the bundle prefix
        // (com.roidnet.sleepresetcoach.pro_lifetime); Play ones do not.
        final alias = productId == BillingConfig.lifetimeDiscount
            ? BillingConfig.lifetimeDiscountApple
            : null;
        if (id == productId ||
            id.startsWith('$productId:') ||
            id.endsWith('.$productId') ||
            (alias != null &&
                (id == alias || id.endsWith('.$alias')))) {
          return pkg;
        }
      }
    }
    return null;
  }

  BillingState copyWith({
    bool? configured,
    bool? pro,
    Offering? current,
    Offering? welcome,
    List<Package>? allPackages,
    bool? loading,
    String? error,
    bool clearError = false,
  }) =>
      BillingState(
        configured: configured ?? this.configured,
        pro: pro ?? this.pro,
        current: current ?? this.current,
        welcome: welcome ?? this.welcome,
        allPackages: allPackages ?? this.allPackages,
        loading: loading ?? this.loading,
        error: clearError ? null : (error ?? this.error),
      );
}

class BillingNotifier extends Notifier<BillingState> {
  static const _proKey = 'pro_cached';

  @override
  BillingState build() {
    final prefs = ref.watch(prefsProvider);
    Future.microtask(_init);
    return BillingState(pro: prefs.getBool(_proKey) ?? false);
  }

  Future<void> _init() async {
    final key = BillingConfig.apiKey;
    if (key.isEmpty) return;
    try {
      await Purchases.setLogLevel(kDebugMode ? LogLevel.debug : LogLevel.warn);
      await Purchases.configure(PurchasesConfiguration(key));
      debugPrint('Billing: configured keyPrefix=${key.substring(0, 5)}');
      state = state.copyWith(configured: true);
      Purchases.addCustomerInfoUpdateListener(_apply);
      _apply(await Purchases.getCustomerInfo());
      await refreshOfferings();
    } catch (_) {
      state = state.copyWith(error: 'init');
    }
  }

  /// One RevenueCat entitlement covers subscriptions and lifetime.
  void _apply(CustomerInfo info) {
    final pro = info.entitlements.active.containsKey(BillingConfig.entitlement);
    ref.read(prefsProvider).setBool(_proKey, pro);
    state = state.copyWith(pro: pro);
  }

  Future<void> refreshOfferings() async {
    if (!state.configured) return;
    state = state.copyWith(loading: true, clearError: true);
    try {
      final offerings = await Purchases.getOfferings();
      for (final o in offerings.all.values) {
        for (final pkg in o.availablePackages) {
          debugPrint('Billing: offering=${o.identifier} '
              'product=${pkg.storeProduct.identifier} '
              'price=${pkg.storeProduct.priceString}');
        }
      }
      if (offerings.all.isEmpty) {
        debugPrint('Billing: offerings EMPTY (no packages from store)');
      }
      state = state.copyWith(
        current: offerings.current,
        welcome: offerings.all[BillingConfig.welcomeOffering],
        allPackages: [
          for (final o in offerings.all.values) ...o.availablePackages,
        ],
        loading: false,
      );
    } catch (e) {
      debugPrint('Billing: offerings failed $e');
      state = state.copyWith(loading: false, error: 'offerings');
    }
  }

  /// Returns true when the purchase unlocked pro.
  Future<bool> buy(Package package) async {
    state = state.copyWith(loading: true, clearError: true);
    try {
      final result = await Purchases.purchase(PurchaseParams.package(package));
      _apply(result.customerInfo);
      state = state.copyWith(loading: false);
      return state.pro;
    } on PlatformException catch (e) {
      final code = PurchasesErrorHelper.getErrorCode(e);
      state = state.copyWith(
        loading: false,
        error: code == PurchasesErrorCode.purchaseCancelledError
            ? null
            : 'purchase',
      );
      return false;
    } catch (_) {
      state = state.copyWith(loading: false, error: 'purchase');
      return false;
    }
  }

  Future<bool> restore() async {
    if (!state.configured) return false;
    state = state.copyWith(loading: true, clearError: true);
    try {
      _apply(await Purchases.restorePurchases());
      state = state.copyWith(loading: false);
      return state.pro;
    } catch (_) {
      state = state.copyWith(loading: false, error: 'restore');
      return false;
    }
  }
}

final billingProvider =
    NotifierProvider<BillingNotifier, BillingState>(BillingNotifier.new);
