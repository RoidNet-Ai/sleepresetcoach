import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:purchases_flutter/purchases_flutter.dart';

import '../../core/art/scene_art.dart';
import '../../core/billing/billing.dart';
import '../../core/data/counts.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';

/// One plan on a paywall page: which product it sells and the plain words
/// that name it and say how long it lasts. The price is never written
/// here; it comes from the store package at runtime.
class _Plan {
  const _Plan(this.productId, this.titleKey, this.periodKey,
      {this.bestValue = false});

  final String productId;
  final String titleKey;
  final String periodKey;
  final bool bestValue;
}

/// First paywall (unified model, owner decision 2026-12-18): weekly,
/// monthly and yearly subscriptions plus a one-time lifetime plan. The
/// yearly plan is marked best value and starts selected. The paywall
/// never blocks the diary, the window, the review, or the first lessons:
/// those are the programme.
///
/// Discount flow (owner rule 2026-12-15): closing the first paywall — the
/// X, "Not now", or the system back gesture — immediately shows the
/// discount offer with the two real discount products
/// (`pro_yearly_discount` and `pro_lifetime_discount`) at their store
/// prices, the full price struck through beside each. Closing the
/// discount offer goes home. This applies wherever the first paywall was
/// opened from (after onboarding, Settings, the programme, a locked
/// lesson), and it cannot loop: the discount page never leads back to
/// the first paywall, and buying or restoring Pro on either page leaves
/// the flow entirely.
///
/// A plan whose store price has not loaded is simply not shown; no price
/// is ever invented. When no plan has a price yet, the page says so and
/// offers a retry, exactly as before.
class PaywallPage extends ConsumerStatefulWidget {
  const PaywallPage({super.key, this.discount = false});

  /// True on the second page: the two discount products only, never a
  /// fallback to a full-price product dressed as an offer.
  final bool discount;

  @override
  ConsumerState<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends ConsumerState<PaywallPage> {
  bool _busy = false;

  /// The plan the user tapped. Null until they tap one, so the first
  /// available plan (yearly, the best value) starts selected.
  String? _selectedId;

  static const List<_Plan> _defaultPlans = [
    _Plan(BillingConfig.yearly, 'planYearly', 'planYearlyPeriod',
        bestValue: true),
    _Plan(BillingConfig.monthly, 'planMonthly', 'planMonthlyPeriod'),
    _Plan(BillingConfig.weekly, 'planWeekly', 'planWeeklyPeriod'),
    _Plan(BillingConfig.lifetime, 'planLifetime', 'planLifetimePeriod'),
  ];

  static const List<_Plan> _discountPlans = [
    _Plan(BillingConfig.yearlyDiscount, 'planYearlyDiscount',
        'planYearlyPeriod'),
    _Plan(BillingConfig.lifetimeDiscount, 'planLifetimeDiscount',
        'planLifetimePeriod'),
  ];

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      final billing = ref.read(billingProvider.notifier);
      if (!ref.read(billingProvider).configured) return;
      billing.refreshOfferings();
    });
  }

  /// The one close path for X, "Not now" and system back.
  void _close() {
    if (widget.discount) {
      context.go('/home');
    } else {
      context.pushReplacement('/paywall', extra: true);
    }
  }

  Widget _planCard(
    BuildContext context,
    _Plan plan,
    Package package, {
    required bool selected,
    Package? fullPrice,
  }) {
    final theme = Theme.of(context);
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: selected ? p.raised : p.surface,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: _busy
              ? null
              : () => setState(() => _selectedId = plan.productId),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: selected ? p.primary : p.line,
                width: selected ? 2 : 1,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_unchecked_rounded,
                  color: selected ? p.primary : p.muted,
                  size: 26,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              context.tr(plan.titleKey),
                              style: theme.textTheme.titleLarge
                                  ?.copyWith(fontWeight: FontWeight.w700),
                            ),
                          ),
                          if (plan.bestValue) ...[
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: p.primary,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                context.tr('planBestValue'),
                                style: theme.textTheme.labelMedium?.copyWith(
                                  color: p.onPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.tr(plan.periodKey),
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(color: p.muted),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (fullPrice != null)
                      Text(
                        context.d(fullPrice.storeProduct.priceString),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: p.muted,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                    Text(
                      context.d(package.storeProduct.priceString),
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = Palette.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final billing = ref.watch(billingProvider);
    final plans = widget.discount ? _discountPlans : _defaultPlans;
    // Only plans the store actually priced are shown, at the store price.
    final available = <(_Plan, Package)>[
      for (final plan in plans)
        if (billing.packageFor(plan.productId) != null)
          (plan, billing.packageFor(plan.productId)!),
    ];
    final selected = available.isEmpty
        ? null
        : available.firstWhere(
            (entry) => entry.$1.productId == _selectedId,
            orElse: () => available.first,
          );
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && !_busy) _close();
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: _busy ? null : _close,
          ),
        ),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
          children: [
            const SceneArt(scene: Scene.key, height: 170),
            const SizedBox(height: 18),
            Text(
              context.tr(
                  widget.discount ? 'paywallDiscountTitle' : 'paywallTitle'),
              style: AppTheme.display(30, arabic: ar, height: 1.12),
            ),
            const SizedBox(height: 10),
            Text(
              context
                  .tr(widget.discount ? 'paywallDiscountSub' : 'paywallSub'),
              style: theme.textTheme.bodyLarge,
            ),
            const SizedBox(height: 20),
            for (final k in const [
              'paywallBullet1',
              'paywallBullet2',
              'paywallBullet3',
            ])
              Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SceneMark(
                      scene: k == 'paywallBullet1'
                          ? Scene.book
                          : k == 'paywallBullet2'
                              ? Scene.gauge
                              : Scene.shield,
                      size: 40,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(context.tr(k, copyCounts),
                          style: theme.textTheme.bodyLarge),
                    ),
                  ],
                ),
              ),
            const SizedBox(height: 10),
            if (selected == null) ...[
              Text(
                billing.loading
                    ? context.tr('paywallLoading')
                    : context.tr('paywallError'),
                style: theme.textTheme.bodyMedium?.copyWith(color: p.muted),
              ),
              if (!billing.loading)
                TextButton(
                  onPressed: () =>
                      ref.read(billingProvider.notifier).refreshOfferings(),
                  child: Text(context.tr('paywallRetry')),
                ),
            ] else ...[
              for (final entry in available)
                _planCard(
                  context,
                  entry.$1,
                  entry.$2,
                  selected: entry.$1.productId == selected.$1.productId,
                  fullPrice: widget.discount
                      ? billing.packageFor(
                          BillingConfig.fullPriceFor(entry.$1.productId) ??
                              '')
                      : null,
                ),
              const SizedBox(height: 4),
              FilledButton(
                onPressed: _busy
                    ? null
                    : () async {
                        setState(() => _busy = true);
                        final ok = await ref
                            .read(billingProvider.notifier)
                            .buy(selected.$2);
                        if (!context.mounted) return;
                        setState(() => _busy = false);
                        if (ok) context.go('/home');
                      },
                child: Text(
                  '${context.tr(widget.discount ? 'paywallDiscountCta' : 'paywallCta')} · '
                  '${context.d(selected.$2.storeProduct.priceString)}',
                ),
              ),
            ],
            const SizedBox(height: 12),
            Text(
              context.tr('paywallTerms'),
              style: theme.textTheme.bodySmall?.copyWith(color: p.muted),
            ),
            const SizedBox(height: 6),
            TextButton(
              onPressed: _busy
                  ? null
                  : () async {
                      await ref.read(billingProvider.notifier).restore();
                      if (context.mounted &&
                          ref.read(billingProvider).pro) {
                        context.go('/home');
                      }
                    },
              child: Text(context.tr('paywallRestore')),
            ),
            TextButton(
              onPressed: _busy ? null : _close,
              child: Text(context.tr('paywallLater')),
            ),
          ],
        ),
      ),
    );
  }
}

/// Kept for routes that push the paywall with arguments.
class PaywallArgs {
  const PaywallArgs({this.source = 'program'});
  final String source;
}

/// Used by the window editor in settings.
int clampWindow(int minutes) =>
    minutes < 300 ? 300 : (minutes > 570 ? 570 : minutes);

/// Exposed so the settings screen can show the same window text.
String windowText(BuildContext context, SleepState state) =>
    '${context.clock(state.bedtimeClock)} - ${context.clock(state.wakeAnchor)}';
