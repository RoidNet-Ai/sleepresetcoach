import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/models/sleep.dart';
import '../../core/state/app_state.dart';

/// Every night in one place: the efficiency of the last fourteen as bars
/// against the 85% line, the best night, and how far bedtime drifted. The
/// review decides one change a week; this shows what the change did.
class ProgressPage extends ConsumerWidget {
  const ProgressPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final state = ref.watch(sleepProvider);
    final nights = state.nights;
    final shown = nights.length > 14 ? nights.sublist(nights.length - 14) : nights;
    final week = state.lastSeven;
    final best = bestNight(nights);
    final weekEfficiency = averageEfficiency(week);
    final spread = bedtimeSpread(week);

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('progressTitle'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(context.tr('progressSub'), style: theme.textTheme.bodyMedium),
          const SizedBox(height: 14),
          if (nights.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Text(context.tr('progressEmpty'),
                    style: theme.textTheme.bodyLarge),
              ),
            )
          else ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                              context.tr(nights.length >= 14
                                  ? 'progressLast14'
                                  : 'progressLast'),
                              style: theme.textTheme.titleMedium),
                        ),
                        Text(context.tr('progressTarget'),
                            style: theme.textTheme.bodyMedium?.copyWith(
                                color: theme.colorScheme.primary)),
                      ],
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      height: 160,
                      child: _Bars(nights: shown, arabic: _ar(context)),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    _Stat(
                      label: context.tr('nightsLogged'),
                      value: context.d('${nights.length}'),
                    ),
                    _Stat(
                      label: context.tr('reviewEfficiency'),
                      value: context.d('$weekEfficiency%'),
                    ),
                    if (best != null)
                      _Stat(
                        label: context.tr('progressBest'),
                        value: context.d('${best.efficiency}%'),
                      ),
                    _Stat(
                      label: context.tr('progressSpread'),
                      value: context.duration(spread),
                    ),
                    const SizedBox(height: 6),
                    Text(context.tr('progressSpreadSub'),
                        style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  bool _ar(BuildContext context) =>
      Localizations.localeOf(context).languageCode == 'ar';
}

class _Bars extends StatelessWidget {
  const _Bars({required this.nights, required this.arabic});
  final List<SleepNight> nights;
  final bool arabic;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return LayoutBuilder(builder: (context, box) {
      final target = 0.85;
      return Stack(
        children: [
          // The 85% line, the number the programme steers by.
          Positioned(
            left: 0,
            right: 0,
            top: box.maxHeight * (1 - target),
            child: Container(
              height: 1,
              color: theme.colorScheme.primary.withValues(alpha: 0.35),
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              for (final n in nights)
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 2),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          context.d('${n.efficiency}'),
                          style: theme.textTheme.labelSmall,
                        ),
                        const SizedBox(height: 2),
                        Container(
                          height: (box.maxHeight - 26) *
                              (n.efficiency.clamp(0, 100) / 100),
                          decoration: BoxDecoration(
                            color: n.efficiency >= 85
                                ? theme.colorScheme.primary
                                : theme.colorScheme.primary
                                    .withValues(alpha: 0.45),
                            borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(4)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ],
      );
    });
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
              child: Text(label, style: theme.textTheme.bodyMedium)),
          Text(value, style: theme.textTheme.titleMedium),
        ],
      ),
    );
  }
}
