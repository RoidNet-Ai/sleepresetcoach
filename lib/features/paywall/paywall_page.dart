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
class PaywallPage extends ConsumerStatefulWidget {
  const PaywallPage({super.key});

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = Palette.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final billing = ref.watch(billingProvider);
    final package = billing.packageFor(BillingConfig.lifetime) ??
        billing.packageFor(BillingConfig.lifetimeDiscount);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          const SceneArt(scene: Scene.key, height: 170),
          const SizedBox(height: 18),
          Text(
            context.tr('paywallTitle'),
            style: AppTheme.display(30, arabic: ar, height: 1.12),
          ),
          const SizedBox(height: 10),
          Text(context.tr('paywallSub'), style: theme.textTheme.bodyLarge),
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
          if (package == null)
            Text(
              billing.loading
                  ? context.tr('paywallLoading')
                  : context.tr('paywallError'),
              style: theme.textTheme.bodyMedium?.copyWith(color: p.muted),
            )
          else
            FilledButton(
              onPressed: _busy
                  ? null
                  : () async {
                      final navigator = Navigator.of(context);
                      setState(() => _busy = true);
                      final ok =
                          await ref.read(billingProvider.notifier).buy(package);
                      if (!mounted) return;
                      setState(() => _busy = false);
                      if (ok) navigator.pop();
                    },
              child: Text(
                '${context.tr('paywallCta')} · '
                '${context.d(package.storeProduct.priceString)}',
              ),
            ),
          const SizedBox(height: 6),
          TextButton(
            onPressed: _busy
                ? null
                : () async {
                    await ref.read(billingProvider.notifier).restore();
                    if (context.mounted && ref.read(billingProvider).pro) {
                      Navigator.pop(context);
                    }
                  },
            child: Text(context.tr('paywallRestore')),
          ),
          TextButton(
            onPressed: () => context.go('/home'),
            child: Text(context.tr('paywallLater')),
          ),
        ],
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
