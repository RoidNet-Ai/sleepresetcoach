import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/billing/billing.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';

class DisclaimerPage extends ConsumerWidget {
  const DisclaimerPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final accepted = ref.watch(sleepProvider).disclaimerAccepted;
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('disclaimerTitle'))),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Icon(Icons.health_and_safety_outlined,
              size: 64, color: theme.colorScheme.primary),
          const SizedBox(height: 18),
          Text(context.tr('disclaimerBody'),
              style: theme.textTheme.bodyLarge),
          const SizedBox(height: 24),
          if (!accepted)
            FilledButton(
              onPressed: () async {
                final router = GoRouter.of(context);
                final pro = ref.read(billingProvider).pro;
                final shown = ref.read(sleepProvider).paywallShown;
                await ref.read(sleepProvider.notifier).acceptDisclaimer();
                router.go('/home');
                // Last step of the intro: the unlock, exactly once, after
                // onboarding (never during it), never for subscribers,
                // always with a way past it.
                if (!pro && !shown) {
                  await ref.read(sleepProvider.notifier).markPaywallShown();
                  await router.push('/paywall');
                }
              },
              child: Text(context.tr('disclaimerAccept')),
            ),
        ],
      ),
    );
  }
}
