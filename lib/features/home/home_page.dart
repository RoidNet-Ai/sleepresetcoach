import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/lessons.dart';
import '../../core/l10n/strings.dart';
import '../../core/data/counts.dart';
import '../../core/state/app_state.dart';

/// Tonight: the window, the lesson, and whether last night is logged. Three
/// things, in the order a person actually needs them at night.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final state = ref.watch(sleepProvider);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final today = dayKey(DateTime.now());
    final logged = state.loggedOn(today) || state.loggedOn(_yesterday());
    final next = _nextLesson(state.readLessons);
    final review = state.review;
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('appName')),
        actions: [
          IconButton(
            tooltip: context.tr('progressOpen'),
            icon: const Icon(Icons.insights),
            onPressed: () => context.push('/progress'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        children: [
          Text(context.tr('tonightKicker'),
              style: theme.textTheme.labelLarge
                  ?.copyWith(color: theme.colorScheme.primary)),
          const SizedBox(height: 6),
          Text(context.tr('windowTitle'), style: theme.textTheme.headlineMedium),
          const SizedBox(height: 14),
          _WindowCard(
            bed: state.bedtimeClock,
            wake: state.wakeAnchor,
            minutes: state.windowMinutes,
          ),
          const SizedBox(height: 14),
          if (state.nights.isNotEmpty)
            _EfficiencyCard(
              efficiency: review.averageEfficiency,
              nights: review.nights,
              onTap: () => context.push('/review'),
            ),
          if (state.nights.isNotEmpty) const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.tr('tonightLesson'),
                      style: theme.textTheme.labelLarge
                          ?.copyWith(color: theme.colorScheme.primary)),
                  const SizedBox(height: 8),
                  Text(
                    next == null
                        ? context.tr('programTitle')
                        : context.tr('lessonNumber', {'n': '${next.index}'}),
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    next == null
                        ? context.tr('programSub', copyCounts)
                        : next.title(ar),
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: () => next == null
                        ? context.go('/program')
                        : context.push('/lesson', extra: next.index),
                    child: Text(
                        context.tr(next == null ? 'programTitle' : 'startLesson')),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.tonal(
            onPressed: logged ? null : () => context.go('/diary'),
            child: Text(context.tr(logged ? 'diaryDone' : 'diaryCta')),
          ),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.lightbulb_outline,
                          color: theme.colorScheme.primary),
                      const SizedBox(width: 8),
                      Text(context.tr('tonightTip'),
                          style: theme.textTheme.titleMedium),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(context.tr('tonightTipBody'),
                      style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            context.tr('programProgress', {
              'a': '${state.readLessons.length}',
              'b': '$lessonCount',
            }),
            style: theme.textTheme.bodyMedium,
          ),
        ],
      ),
    );
  }

  static String _yesterday() =>
      dayKey(DateTime.now().subtract(const Duration(days: 1)));

  /// The first lesson not yet read, or null when the programme is finished.
  static Lesson? _nextLesson(List<int> read) {
    for (final lesson in lessons) {
      if (!read.contains(lesson.index)) return lesson;
    }
    return null;
  }
}

class _WindowCard extends StatelessWidget {
  const _WindowCard({
    required this.bed,
    required this.wake,
    required this.minutes,
  });
  final String bed;
  final String wake;
  final int minutes;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: _Clock(
                    label: context.tr('bedAt'),
                    value: bed,
                    icon: Icons.bedtime_outlined,
                  ),
                ),
                Container(
                  width: 2,
                  height: 46,
                  color: theme.colorScheme.primary.withValues(alpha: 0.25),
                ),
                Expanded(
                  child: _Clock(
                    label: context.tr('wakeAt'),
                    value: wake,
                    icon: Icons.wb_twilight,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '${context.duration(minutes)} ${context.tr('windowLength')}',
              style: theme.textTheme.bodyMedium,
            ),
          ],
        ),
      ),
    );
  }
}

class _Clock extends StatelessWidget {
  const _Clock({required this.label, required this.value, required this.icon});
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(icon, color: theme.colorScheme.primary),
        const SizedBox(height: 6),
        Text(label, style: theme.textTheme.bodyMedium),
        Text(context.d(value),
            style: theme.textTheme.headlineSmall
                ?.copyWith(color: theme.colorScheme.primary)),
      ],
    );
  }
}

class _EfficiencyCard extends StatelessWidget {
  const _EfficiencyCard({
    required this.efficiency,
    required this.nights,
    required this.onTap,
  });
  final int efficiency;
  final int nights;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(30),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              SizedBox(
                width: 64,
                height: 64,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    CircularProgressIndicator(
                      value: (efficiency / 100).clamp(0.0, 1.0),
                      strokeWidth: 7,
                      backgroundColor:
                          theme.colorScheme.primary.withValues(alpha: 0.15),
                    ),
                    Text(
                      context.d('$efficiency'),
                      style: theme.textTheme.titleMedium,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.tr('efficiency'),
                        style: theme.textTheme.titleMedium),
                    const SizedBox(height: 4),
                    Text(
                      context.tr('effSub', {'n': '$nights'}),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: theme.colorScheme.primary),
            ],
          ),
        ),
      ),
    );
  }
}
