import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/art/scene_art.dart';
import '../../core/billing/billing.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';

/// The health note, before the programme starts. It is the one screen in the
/// app that must be read rather than skimmed, so it is set in short paragraphs
/// with the red-flag line on its own card.
class DisclaimerPage extends ConsumerWidget {
  const DisclaimerPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final p = Palette.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final accepted = ref.watch(sleepProvider).disclaimerAccepted;
    final paragraphs = context
        .tr('disclaimerBody')
        .split('\n\n')
        .where((s) => s.trim().isNotEmpty)
        .toList();

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('disclaimerTitle'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          const SceneArt(scene: Scene.shield, height: 150),
          const SizedBox(height: 18),
          Text(
            context.tr('disclaimerTitle'),
            style: AppTheme.display(28, arabic: ar, height: 1.14),
          ),
          const SizedBox(height: 14),
          for (var i = 0; i < paragraphs.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: i == paragraphs.length - 1
                  ? Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SceneMark(scene: Scene.alarm, size: 36),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(paragraphs[i],
                                  style: theme.textTheme.bodyMedium),
                            ),
                          ],
                        ),
                      ),
                    )
                  : Text(paragraphs[i], style: theme.textTheme.bodyLarge),
            ),
          const SizedBox(height: 8),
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
          const SizedBox(height: 10),
          Text(
            context.tr('disclaimerFootnote'),
            style: theme.textTheme.bodySmall?.copyWith(color: p.muted),
          ),
        ],
      ),
    );
  }
}
