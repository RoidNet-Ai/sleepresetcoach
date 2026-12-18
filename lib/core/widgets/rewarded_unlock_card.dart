import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../ads/ad_config.dart';
import '../ads/rewarded_ad.dart';
import '../billing/billing.dart';
import '../billing/gating.dart';
import '../data/lessons.dart';
import '../l10n/strings.dart';
import '../state/app_state.dart';
import '../art/scene_art.dart';
import '../theme/app_theme.dart';

/// The rewarded entry point, visible before the free lessons run out
/// (owner rule 2026-12-15), on Home and on the programme. It names the
/// exact lesson one ad opens (the next locked one), shows a loading
/// state while the ad loads, and says plainly when the ad failed or when
/// this build has no ad record yet. Hidden for Pro and when every lesson
/// is already open.
class RewardedUnlockCard extends ConsumerStatefulWidget {
  const RewardedUnlockCard({super.key});

  @override
  ConsumerState<RewardedUnlockCard> createState() =>
      _RewardedUnlockCardState();
}

class _RewardedUnlockCardState extends ConsumerState<RewardedUnlockCard> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = Palette.of(context);
    final pro = ref.watch(billingProvider).pro;
    final state = ref.watch(sleepProvider);
    final open = unlockedLessonsFor(
      lessonCount,
      pro: pro,
      rewardedExtra: state.rewardedExtra,
    );
    if (pro || open >= lessonCount || AdConfig.captureMode) {
      return const SizedBox.shrink();
    }
    final next = open + 1; // 1-based number of the next locked lesson
    final configured = AdConfig.isConfigured;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                SceneMark(scene: Scene.key, size: 40),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    context.tr('rewardedTitle'),
                    style: theme.textTheme.titleSmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              context.tr('rewardedBody', {'n': '$next'}),
              style: theme.textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: (_busy || !configured)
                  ? null
                  : () async {
                      final messenger = ScaffoldMessenger.of(context);
                      setState(() => _busy = true);
                      final earned =
                          await ref.read(rewardedAdRunnerProvider)();
                      if (earned) {
                        await ref
                            .read(sleepProvider.notifier)
                            .addRewardedLesson();
                      }
                      if (!context.mounted) return;
                      setState(() => _busy = false);
                      messenger.showSnackBar(
                        SnackBar(
                          content: Text(
                            earned
                                ? context.tr('rewardedDone', {'n': '$next'})
                                : context.tr('rewardedFailed'),
                          ),
                        ),
                      );
                    },
              child: Text(
                _busy
                    ? context.tr('rewardedLoading')
                    : context.tr('rewardedButton', {'n': '$next'}),
              ),
            ),
            if (!configured) ...[
              const SizedBox(height: 8),
              Text(
                context.tr('rewardedUnavailable'),
                style: theme.textTheme.bodySmall?.copyWith(color: p.muted),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
