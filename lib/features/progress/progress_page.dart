import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/art/figures.dart';
import '../../core/art/scene_art.dart';
import '../../core/data/verdict.dart';
import '../../core/l10n/dates.dart';
import '../../core/l10n/strings.dart';
import '../../core/models/sleep.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';

/// Every night, charted. The bars are the diary itself: sleep below, awake time
/// above, and the 85% line the review steers by.
class ProgressPage extends ConsumerWidget {
  const ProgressPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final p = Palette.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final state = ref.watch(sleepProvider);
    final nights = state.nights;
    final last14 = nights.length <= 14 ? nights : nights.sublist(nights.length - 14);
    final best = bestNight(nights);
    final spread = bedtimeSpread(state.lastSeven);
    final verdict = progressVerdict(
      nights: state.review.nights,
      efficiency: state.review.averageEfficiency,
      spreadMinutes: spread,
    );
    final sentence = progressSentence(nights, spread);

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('progressTitle'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          Text(context.tr('progressSub'), style: theme.textTheme.bodyMedium),
          const SizedBox(height: 14),
          if (nights.isNotEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SceneMark(
                      scene: verdict == Verdict.needMore
                          ? Scene.calendar
                          : verdict == Verdict.low
                              ? Scene.curtain
                              : verdict == Verdict.drift
                                  ? Scene.alarm
                                  : Scene.dawn,
                      size: 44,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        context.tr(
                          sentence?.key ?? 'verdictNeedMore',
                          {
                            's': context.duration(spread),
                            'n': '${sentence?.nightsCompared ?? 0}',
                            'a': context.duration(sentence?.recentMinutes ?? 0),
                            'b': context.duration(sentence?.earlierMinutes ?? 0),
                          },
                        ),
                        style: theme.textTheme.bodyLarge,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (nights.isNotEmpty) const SizedBox(height: 14),
          if (nights.isEmpty)
            Text(context.tr('progressEmpty'), style: theme.textTheme.bodyLarge)
          else ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 14, 14, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      context.tr('progressChartTitle',
                          {'n': context.plural('nights', last14.length)}),
                      style: theme.textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    NightChart(
                      nights: last14,
                      height: 190,
                      averageMinutes: _averageAsleep(last14),
                      averageLabel: context.tr('progressAverageLine',
                          {'d': context.duration(_averageAsleep(last14))}),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      context.tr('progressChartNote'),
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: p.dawn,
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            context.tr('progressLegendRose'),
                            style: theme.textTheme.bodySmall,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _Stat(
                    scene: Scene.gauge,
                    label: context.tr('reviewEfficiency'),
                    value: context.d('${state.review.averageEfficiency}%'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _Stat(
                    scene: Scene.bed,
                    label: context.tr('progressBest'),
                    value: best == null
                        ? '-'
                        : context.d('${best.efficiency}%'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SceneMark(scene: Scene.alarm, size: 40),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${context.tr('progressSpread')}: ${context.duration(spread)}',
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${context.tr(steadinessKey(steadiness(spread)))} '
                            '${context.tr('progressSpreadSub')}',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(context.tr('progressLast'),
                style: AppTheme.display(20, arabic: ar, color: p.ink)),
            const SizedBox(height: 8),
            for (final n in nights.reversed)
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Row(
                  children: [
                    SceneMark(scene: Scene.curtain, size: 32),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        shortDate(n.date, arabic: ar),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: p.muted,
                        ),
                      ),
                    ),
                    Text(
                      '${context.duration(n.timeAsleep)} · ${context.d('${n.efficiency}%')}',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// The average time asleep across the nights shown, in minutes.
int _averageAsleep(List<SleepNight> nights) {
  if (nights.isEmpty) return 0;
  var total = 0;
  for (final n in nights) {
    total += n.timeAsleep;
  }
  return (total / nights.length).round();
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.scene,
    required this.label,
    required this.value,
  });
  final Scene scene;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SceneMark(scene: scene, size: 38),
            const SizedBox(height: 10),
            Text(value, style: theme.textTheme.titleLarge),
            const SizedBox(height: 2),
            Text(label, style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
