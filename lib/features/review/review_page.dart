import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/models/sleep.dart';
import '../../core/state/app_state.dart';

/// The weekly review. One number decides one change, and the change is
/// fifteen minutes in either direction.
class ReviewPage extends ConsumerWidget {
  const ReviewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final state = ref.watch(sleepProvider);
    final review = state.review;
    final change = review.changeFor(state.windowMinutes);
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('reviewTitle'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(context.tr('reviewSub'), style: theme.textTheme.bodyMedium),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.tr('reviewNow'),
                      style: theme.textTheme.labelLarge
                          ?.copyWith(color: theme.colorScheme.primary)),
                  const SizedBox(height: 6),
                  Text(
                    '${context.d(state.bedtimeClock)} - '
                    '${context.d(state.wakeAnchor)} · '
                    '${context.duration(state.windowMinutes)}',
                    style: theme.textTheme.titleLarge,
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
                  _row(context, 'reviewEfficiency',
                      context.d('${review.averageEfficiency}%')),
                  _row(context, 'reviewAsleep',
                      context.duration(review.averageAsleep)),
                  _row(context, 'reviewTib',
                      context.duration(review.averageTimeInBed)),
                  _row(context, 'reviewLatency',
                      context.d('${review.averageLatency}')),
                  const SizedBox(height: 6),
                  Text(
                    review.enough
                        ? context.tr('effSub', {'n': '${review.nights}'})
                        : context.tr('reviewNeed', {
                            'n': '${5 - review.nights}',
                          }),
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Card(
            color: theme.colorScheme.primary.withValues(alpha: 0.10),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    switch (change) {
                      WindowChange.extend => context.tr('reviewExtend'),
                      WindowChange.shrink => context.tr('reviewShrink'),
                      WindowChange.hold => context.tr('reviewHold'),
                    },
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    !review.enough
                        ? context.tr('reviewNeedMore')
                        : switch (change) {
                            WindowChange.extend =>
                              context.tr('reviewWhyExtend'),
                            WindowChange.shrink =>
                              context.tr('reviewWhyShrink'),
                            WindowChange.hold => context.tr('reviewWhyHold'),
                          },
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 14),
                  if (change != WindowChange.hold)
                    FilledButton(
                      onPressed: () async {
                        final delta =
                            change == WindowChange.extend ? 15 : -15;
                        await ref.read(sleepProvider.notifier).setWindow(
                              state.windowMinutes + delta,
                              today: dayKey(DateTime.now()),
                              why: change == WindowChange.extend
                                  ? 'extend'
                                  : 'shrink',
                            );
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                            content: Text(context.tr('reviewApplied'))));
                      },
                      child: Text(context.tr('reviewApply')),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(context.tr('reviewHistory'),
              style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          if (state.windowHistory.isEmpty)
            Text(context.tr('diaryEmpty'), style: theme.textTheme.bodyMedium)
          else
            for (final row in state.windowHistory.reversed)
              ListTile(
                dense: true,
                leading: const Icon(Icons.swap_vert),
                title: Text(context.duration(
                    (row['minutes'] as num?)?.toInt() ?? 0)),
                subtitle: Text(context.d('${row['date']}')),
              ),
        ],
      ),
    );
  }

  Widget _row(BuildContext context, String key, String value) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
              child:
                  Text(context.tr(key), style: theme.textTheme.bodyMedium)),
          Text(value, style: theme.textTheme.titleMedium),
        ],
      ),
    );
  }
}
