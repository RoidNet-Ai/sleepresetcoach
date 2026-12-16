import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/art/figures.dart';
import '../../core/art/scene_art.dart';
import '../../core/l10n/strings.dart';
import '../../core/models/sleep.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';

/// The weekly review: one number, one change, once a week. The page shows the
/// four averages, then the single move the numbers point to, with the reason.
class ReviewPage extends ConsumerWidget {
  const ReviewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final p = Palette.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final state = ref.watch(sleepProvider);
    final review = state.review;
    final change = review.changeFor(state.windowMinutes);

    final (whyKey, ctaKey, nextWindow) = switch (change) {
      WindowChange.extend => (
          'reviewWhyExtend',
          'reviewExtend',
          state.windowMinutes + 15
        ),
      WindowChange.shrink => (
          'reviewWhyShrink',
          'reviewShrink',
          state.windowMinutes - 15
        ),
      WindowChange.hold => ('reviewWhyHold', 'reviewHold', state.windowMinutes),
    };

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('reviewTitle'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                children: [
                  EfficiencyGauge(
                    value: review.averageEfficiency,
                    height: 150,
                    label: context.tr('effSub', {'n': '${review.nights}'}),
                  ),
                  const SizedBox(height: 6),
                  Text(context.tr('reviewTargetBand'),
                      style: theme.textTheme.bodySmall),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          if (!review.enough)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    SceneMark(scene: Scene.calendar, size: 40),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        context.tr('reviewNeed',
                            {'n': '${5 - review.nights}'}),
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            )
          else ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        SceneMark(
                          scene: change == WindowChange.extend
                              ? Scene.dawn
                              : change == WindowChange.shrink
                                  ? Scene.curtain
                                  : Scene.anchor,
                          size: 40,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            context.tr(whyKey),
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Text(
                      context.tr('reviewNow'),
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      // Times and length from one reading, so this line
                      // cannot contradict the diary one screen away.
                      context.windowLine(state.wakeAnchor, nextWindow),
                      style: AppTheme.display(22, arabic: ar, color: p.lamp),
                    ),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: change == WindowChange.hold
                          ? null
                          : () async {
                              await ref.read(sleepProvider.notifier).setWindow(
                                    nextWindow,
                                    today: dayKey(DateTime.now()),
                                    why: change.name,
                                  );
                              if (context.mounted) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content:
                                        Text(context.tr('reviewApplied')),
                                  ),
                                );
                              }
                            },
                      child: Text(context.tr(ctaKey)),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    horizontal: 16, vertical: 8),
                child: Column(
                  children: [
                    _Row(
                      label: context.tr('reviewEfficiency'),
                      value: context.d('${review.averageEfficiency}%'),
                    ),
                    _Row(
                      label: context.tr('reviewAsleep'),
                      value: context.duration(review.averageAsleep),
                    ),
                    _Row(
                      label: context.tr('reviewLatency'),
                      value: context.d('${review.averageLatency}'),
                    ),
                    _Row(
                      label: context.tr('reviewTib'),
                      value: context.duration(review.averageTimeInBed),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (state.windowHistory.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(context.tr('reviewHistory'),
                style: AppTheme.display(20, arabic: ar, color: p.ink)),
            const SizedBox(height: 6),
            for (final h in state.windowHistory.reversed)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  children: [
                    Text(
                      '${h['date']}',
                      style: theme.textTheme.bodySmall,
                    ),
                    const Spacer(),
                    Text(
                      context.duration((h['minutes'] as num).toInt()),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
          ],
          const SizedBox(height: 10),
          Text(
            context.tr('reviewNote'),
            style: theme.textTheme.bodySmall?.copyWith(color: p.muted),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
          Text(value, style: theme.textTheme.titleSmall),
        ],
      ),
    );
  }
}
