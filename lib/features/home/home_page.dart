import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/art/figures.dart';
import '../../core/billing/billing.dart';
import '../../core/billing/gating.dart';
import '../../core/art/scene_art.dart';
import '../../core/data/counts.dart';
import '../../core/data/lessons.dart';
import '../../core/models/sleep.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/rewarded_unlock_card.dart';

/// Tonight: the window as a picture, the lesson, the diary, and the way out of
/// a night that has gone wrong. The order a person needs them in at 11 p.m.
class HomePage extends ConsumerWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final p = Palette.of(context);
    final state = ref.watch(sleepProvider);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final today = dayKey(DateTime.now());
    final logged = state.loggedOn(today) || state.loggedOn(_yesterday());
    final next = _nextLesson(state.readLessons);
    final review = state.review;
    final hasWindow = state.hasWindow;

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('appName')),
        actions: [
          IconButton(
            tooltip: context.tr('progressOpen'),
            icon: const Icon(Icons.insights_rounded),
            onPressed: () => context.push('/progress'),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          if (!hasWindow) _SetUpCard(),
          if (hasWindow) ...[
            _WindowHero(
              bed: state.bedtimeClock,
              wake: state.wakeAnchor,
              minutes: state.windowMinutes,
              anchor: clockToMinutes(state.wakeAnchor) ?? 420,
            ),
            const SizedBox(height: 10),
            Text(
              context.tr('tonightSub'),
              style: theme.textTheme.bodyMedium?.copyWith(color: p.muted),
            ),
          ],
          const SizedBox(height: 16),
          const _NightEntry(),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton(
              onPressed: () => context.push('/sleep-visit'),
              child: Text(context.tr('nightHelpLink')),
            ),
          ),
          _ToolRow(
            scene: Scene.bed,
            title: context.tr('diaryCta'),
            sub: context.tr(logged ? 'diaryDone' : 'diarySubShort'),
            onTap: () => context.go('/diary'),
          ),
          const SizedBox(height: 22),
          _SectionTitle(
            title: context.tr('tonightLesson'),
            action: context.tr('programTitle'),
            onAction: () => context.go('/program'),
          ),
          const SizedBox(height: 10),
          _LessonCard(
            lesson: next,
            arabic: ar,
            locked: next != null &&
                !isLessonUnlocked(
                  next.index - 1,
                  lessonCount,
                  pro: ref.watch(billingProvider).pro,
                  rewardedExtra: state.rewardedExtra,
                ),
            onTap: () => next == null
                ? context.go('/program')
                : context.push('/lesson', extra: next.index),
          ),
          const SizedBox(height: 12),
          // Rewarded entry, visible before the free lessons run out.
          const RewardedUnlockCard(),
          if (state.nights.isNotEmpty) ...[
            const SizedBox(height: 22),
            _SectionTitle(
              title: context.tr('efficiency'),
              action: context.tr('reviewTitle'),
              onAction: () => context.push('/review'),
            ),
            const SizedBox(height: 10),
            Card(
              child: InkWell(
                borderRadius: BorderRadius.circular(18),
                onTap: () => context.push('/review'),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Column(
                    children: [
                      EfficiencyGauge(
                        value: review.averageEfficiency,
                        height: 132,
                        label: context
                            .tr('effSub', {'n': '${review.nights}'}),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        context.tr('reviewSub'),
                        style: theme.textTheme.bodySmall,
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
          const SizedBox(height: 22),
          _SectionTitle(title: context.tr('toolsTitle')),
          const SizedBox(height: 6),
          _ToolRow(
            scene: Scene.windDown,
            title: context.tr('windTitle'),
            sub: context.tr('windSubShort'),
            onTap: () => context.go('/program'),
          ),
          _ToolRow(
            scene: Scene.coffee,
            title: context.tr('caffeineTitle'),
            sub: context.tr('caffeineSubShort'),
            onTap: () => context.push('/caffeine'),
          ),
          _ToolRow(
            scene: Scene.worryLoop,
            title: context.tr('thoughtTitle'),
            sub: context.tr('thoughtSubShort'),
            onTap: () => context.push('/thoughts'),
          ),
          _ToolRow(
            scene: Scene.shield,
            title: context.tr('visitTitle'),
            sub: context.tr('visitSubtitle'),
            onTap: () => context.push('/sleep-visit'),
          ),
          _ToolRow(
            scene: Scene.moonPhases,
            title: context.tr('factsTitle'),
            sub: context.tr('factsSub', copyCounts),
            onTap: () => context.push('/facts'),
          ),
          const SizedBox(height: 18),
          Text(
            context.tr('programProgress', {
              'a': '${state.readLessons.length}',
              'b': '$lessonCount',
            }),
            style: theme.textTheme.bodySmall,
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

class _SetUpCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SceneArt(scene: Scene.moonrise, height: 170, radius: 0),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.tr('windowTitle'),
                    style: theme.textTheme.headlineSmall),
                const SizedBox(height: 6),
                Text(context.tr('welcomeSub', copyCounts),
                    style: theme.textTheme.bodyMedium),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: () => context.push('/onboarding'),
                  child: Text(context.tr('onboardingDone')),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// The window as the one picture on the screen: a 24-hour dial with the night
/// shaded on it, and the two times the app set in large type.
class _WindowHero extends StatelessWidget {
  const _WindowHero({
    required this.bed,
    required this.wake,
    required this.minutes,
    required this.anchor,
  });
  final String bed;
  final String wake;
  final int minutes;
  final int anchor;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = Palette.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
            child: Text(
              context.tr('windowTitle'),
              style: AppTheme.display(26, arabic: ar, color: p.ink),
            ),
          ),
          WindowDial(
            bedMinutes: anchor - minutes,
            windowMinutes: minutes,
            height: 196,
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Row(
              children: [
                Flexible(
                  child: _BigTime(
                      label: context.tr('bedAt'), value: bed, accent: false),
                ),
                Container(
                  width: 1,
                  height: 44,
                  margin: const EdgeInsets.symmetric(horizontal: 12),
                  color: p.line,
                ),
                Flexible(
                  child: _BigTime(
                      label: context.tr('wakeAt'), value: wake, accent: true),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 18),
            child: Row(
              children: [
                Text(
                  '${context.duration(minutes)} ${context.tr('windowLength')}',
                  style: theme.textTheme.bodySmall,
                ),
                const Spacer(),
                SceneMark(scene: Scene.moonPhases, size: 26),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BigTime extends StatelessWidget {
  const _BigTime({
    required this.label,
    required this.value,
    required this.accent,
  });
  final String label;
  final String value;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        Text(
          context.clock(value),
          style: AppTheme.display(
            30,
            arabic: ar,
            color: accent ? p.lamp : p.ink,
            height: 1.1,
          ),
        ),
      ],
    );
  }
}

/// An easy way to reach the night-time guide without hunting through tools.
class _NightEntry extends StatelessWidget {
  const _NightEntry();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = Palette.of(context);
    return Material(
      color: p.artGround,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/awake'),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              const SizedBox(
                width: 92,
                child: SceneArt(scene: Scene.clockThree, height: 82, radius: 10),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(context.tr('awakeTitle'), style: theme.textTheme.titleLarge),
                    const SizedBox(height: 4),
                    Text(context.tr('nightQuick'), style: theme.textTheme.bodySmall),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, color: p.ink, size: 15),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Text(
            title,
            style: AppTheme.display(21, arabic: ar, color: p.ink, height: 1.2),
          ),
        ),
        if (action != null)
          TextButton(
            onPressed: onAction,
            style: TextButton.styleFrom(
              minimumSize: const Size(0, 32),
              padding: const EdgeInsets.symmetric(horizontal: 8),
            ),
            child: Text(action!),
          ),
      ],
    );
  }
}

class _LessonCard extends StatelessWidget {
  const _LessonCard({
    required this.lesson,
    required this.arabic,
    required this.onTap,
    this.locked = false,
  });
  final Lesson? lesson;
  final bool arabic;
  final VoidCallback onTap;

  /// The next lesson is paid: say so on the card; tapping lands on the
  /// locked screen inside LessonPage, never on the content.
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = Palette.of(context);
    final l = lesson;
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SceneArt(
              scene: l?.scene ?? Scene.book,
              height: 156,
              radius: 0,
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l == null
                        ? context.tr('programTitle')
                        : context.tr('lessonNumber', {'n': '${l.index}'}),
                    style: theme.textTheme.bodySmall?.copyWith(color: p.lamp),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    l == null
                        ? context.tr('programSub', copyCounts)
                        : l.title(arabic),
                    style: theme.textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  FilledButton(
                    onPressed: onTap,
                    child: Text(context.tr(l == null
                        ? 'programTitle'
                        : locked
                            ? 'lessonLocked'
                            : 'startLesson')),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ToolRow extends StatelessWidget {
  const _ToolRow({
    required this.scene,
    required this.title,
    required this.sub,
    required this.onTap,
  });
  final Scene scene;
  final String title;
  final String sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = Palette.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            SceneMark(scene: scene, size: 48),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: theme.textTheme.titleSmall),
                  const SizedBox(height: 2),
                  Text(sub, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: p.muted),
          ],
        ),
      ),
    );
  }
}
