import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/art/scene_art.dart';
import '../../core/billing/billing.dart';
import '../../core/data/counts.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';

/// One payment, no subscription. The paywall never blocks the diary, the
/// window, the review, or the first lessons: those are the programme.
///
/// Discount flow (owner rule 2026-12-15): closing the first paywall — the
/// X, "Not now", or the system back gesture — immediately shows the
/// discount offer selling the real `pro_lifetime_discount` product at its
/// store price. Closing the discount offer goes home. This applies
/// wherever the first paywall was opened from (after onboarding, Settings,
/// the programme, a locked lesson), and it cannot loop: the discount page
/// never leads back to the first paywall, and buying or restoring Pro on
/// either page leaves the flow entirely.
class PaywallPage extends ConsumerStatefulWidget {
  const PaywallPage({super.key, this.discount = false});

  /// True on the second page: the discount product only, never a fallback
  /// to the full-price product dressed as an offer.
  final bool discount;

  @override
  ConsumerState<PaywallPage> createState() => _PaywallPageState();
}

class _PaywallPageState extends ConsumerState<PaywallPage> {
  bool _busy = false;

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = Palette.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final billing = ref.watch(billingProvider);
    final package = billing.packageFor(widget.discount
        ? BillingConfig.lifetimeDiscount
        : BillingConfig.lifetime);
    final fullPrice = widget.discount
        ? billing.packageFor(BillingConfig.lifetime)
        : null;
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
            if (package == null) ...[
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
              if (fullPrice != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    context.d(fullPrice.storeProduct.priceString),
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: p.muted,
                      decoration: TextDecoration.lineThrough,
                    ),
                  ),
                ),
              FilledButton(
                onPressed: _busy
                    ? null
                    : () async {
                        setState(() => _busy = true);
                        final ok = await ref
                            .read(billingProvider.notifier)
                            .buy(package);
                        if (!context.mounted) return;
                        setState(() => _busy = false);
                        if (ok) context.go('/home');
                      },
                child: Text(
                  '${context.tr(widget.discount ? 'paywallDiscountCta' : 'paywallCta')} · '
                  '${context.d(package.storeProduct.priceString)}',
                ),
              ),
            ],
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
