import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads/ad_config.dart';
import '../../core/ads/native_ad_card.dart';
import '../../core/ads/rewarded_ad.dart';
import '../../core/art/scene_art.dart';
import '../../core/billing/billing.dart';
import '../../core/billing/gating.dart';
import '../../core/data/counts.dart';
import '../../core/data/facts.dart';
import '../../core/data/lessons.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/first_entry_help.dart';
import '../../core/widgets/rewarded_unlock_card.dart';

/// The programme: 78 lessons in six stages (13 per stage; the count is
/// read from the data, see counts.dart), then the tools that go with it.
/// Each stage opens with a drawing, and each lesson is a row with its own mark,
/// so the list reads as a course rather than a table of contents.
class ProgramPage extends ConsumerWidget {
  const ProgramPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final p = Palette.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final state = ref.watch(sleepProvider);
    final pro = ref.watch(billingProvider).pro;
    final read = state.readLessons;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('programTitle'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SceneArt(scene: Scene.map, height: 150, radius: 0),
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 14, 18, 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        context.tr('programSub', copyCounts),
                        style: theme.textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(4),
                        child: LinearProgressIndicator(
                          value: read.length / lessonCount,
                          minHeight: 8,
                          backgroundColor: p.line,
                          color: p.lamp,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        context.tr('programProgress', {
                          'a': '${read.length}',
                          'b': '$lessonCount',
                        }),
                        style: theme.textTheme.bodySmall,
                      ),
                      if (!pro) ...[
                        const SizedBox(height: 6),
                        Text(
                          context.tr('programFree', {
                            'a':
                                '${unlockedLessonsFor(lessonCount, pro: pro, rewardedExtra: state.rewardedExtra)}',
                            'b': '$lessonCount',
                          }),
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          FirstEntryHelp(
            helpKey: 'program',
            titleKey: 'programHelpTitle',
            bodyKey: 'programHelpBody',
            bodyArgs: {
              'a': '${freeStepsFor(lessonCount)}',
              'b': '$lessonCount',
            },
          ),
          // Rewarded entry, visible before the free lessons run out.
          const RewardedUnlockCard(),
          const SizedBox(height: 20),
          for (final stage in stages) ...[
            _StageHeader(stage: stage, arabic: ar),
            const SizedBox(height: 6),
            for (final lesson in lessonsInStage(stage.number))
              _LessonRow(
                lesson: lesson,
                arabic: ar,
                read: read.contains(lesson.index),
                unlocked: isLessonUnlocked(
                  lesson.index - 1,
                  lessonCount,
                  pro: pro,
                  rewardedExtra: state.rewardedExtra,
                ),
                onTap: () => context.push('/lesson', extra: lesson.index),
                onLocked: () => _showUnlock(context, ref, lesson),
              ),
            const SizedBox(height: 18),
            // Native ad in the list, labelled Ad; collapses when unfilled
            // or for Pro.
            if (stage.number == 1 && !pro) const NativeAdCard(),
          ],
          _StageHeader(
            stage: const Stage(7, 'Tools', 'الأدوات', 'The pages that are not lessons',
                'الصفحات التي ليست دروسًا'),
            arabic: ar,
            showNumber: false,
          ),
          const SizedBox(height: 6),
          _ToolRow(
            scene: Scene.windDown,
            title: context.tr('windTitle'),
            sub: context.tr('windSub'),
            onTap: () => _showWindDown(context, ref),
          ),
          _ToolRow(
            scene: Scene.clockThree,
            title: context.tr('awakeTitle'),
            sub: context.tr('awakeSub'),
            onTap: () => context.push('/awake'),
          ),
          _ToolRow(
            scene: Scene.coffee,
            title: context.tr('caffeineTitle'),
            sub: context.tr('caffeineSub'),
            onTap: () => context.push('/caffeine'),
          ),
          _ToolRow(
            scene: Scene.worryLoop,
            title: context.tr('thoughtTitle'),
            sub: context.tr('thoughtSub'),
            onTap: () => context.push('/thoughts'),
          ),
          _ToolRow(
            scene: Scene.moonPhases,
            title: context.tr('factsTitle'),
            sub: context.tr('factsSub', copyCounts),
            onTap: () => context.push('/facts'),
          ),
          const SizedBox(height: 18),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                context.tr('programNote'),
                style: theme.textTheme.bodySmall,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showUnlock(
      BuildContext context, WidgetRef ref, Lesson lesson) async {
    final theme = Theme.of(context);
    final state = ref.read(sleepProvider);
    final pro = ref.read(billingProvider).pro;
    final open = unlockedLessonsFor(lessonCount,
        pro: pro, rewardedExtra: state.rewardedExtra);
    final next = open + 1;
    var busy = false;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (sheetContext, setSheetState) => Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SceneArt(scene: Scene.key, height: 120),
              const SizedBox(height: 12),
              Text(context.tr('lessonLocked'),
                  style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              // One ad opens exactly one lesson: the next locked one,
              // named here. It does not open a later lesson directly.
              Text(
                context.tr('lessonLockedNext', {'n': '$next'}),
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: (busy || !AdConfig.isConfigured)
                    ? null
                    : () async {
                        final messenger = ScaffoldMessenger.of(context);
                        setSheetState(() => busy = true);
                        final earned =
                            await ref.read(rewardedAdRunnerProvider)();
                        if (earned) {
                          await ref
                              .read(sleepProvider.notifier)
                              .addRewardedLesson();
                        }
                        if (!sheetContext.mounted) return;
                        setSheetState(() => busy = false);
                        Navigator.pop(sheetContext);
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(
                              earned
                                  ? context
                                      .tr('rewardedDone', {'n': '$next'})
                                  : context.tr('rewardedFailed'),
                            ),
                          ),
                        );
                      },
                child: Text(
                  busy
                      ? context.tr('rewardedLoading')
                      : context.tr('rewardedButton', {'n': '$next'}),
                ),
              ),
              if (!AdConfig.isConfigured) ...[
                const SizedBox(height: 8),
                Text(
                  context.tr('rewardedUnavailable'),
                  style: theme.textTheme.bodySmall,
                  textAlign: TextAlign.center,
                ),
              ],
              const SizedBox(height: 8),
              TextButton(
                onPressed: () {
                  Navigator.pop(sheetContext);
                  context.push('/paywall');
                },
                child: Text(context.tr('lessonUnlockPro')),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showWindDown(BuildContext context, WidgetRef ref) async {
    final theme = Theme.of(context);
    final p = Palette.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => Consumer(
        builder: (context, ref2, _) {
          final picked = ref2.watch(sleepProvider).windSteps;
          return DraggableScrollableSheet(
            expand: false,
            initialChildSize: 0.85,
            builder: (context, controller) => ListView(
              controller: controller,
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
              children: [
                Text(context.tr('windTitle'),
                    style: theme.textTheme.headlineSmall),
                const SizedBox(height: 4),
                Text(context.tr('windPick'), style: theme.textTheme.bodyMedium),
                const SizedBox(height: 14),
                for (var i = 0; i < windSteps.length; i++)
                  CheckboxListTile(
                    value: picked.contains(i),
                    onChanged: (_) => ref2
                        .read(sleepProvider.notifier)
                        .toggleWindStep(i),
                    controlAffinity: ListTileControlAffinity.leading,
                    contentPadding: EdgeInsets.zero,
                    activeColor: p.lamp,
                    title: Text(
                      ar ? windSteps[i].ar : windSteps[i].en,
                      style: theme.textTheme.bodyLarge,
                    ),
                    subtitle: Text(
                      context.d('${windSteps[i].minutes} min'),
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                const SizedBox(height: 8),
                Text(context.tr('windSaved'), style: theme.textTheme.bodySmall),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StageHeader extends StatelessWidget {
  const _StageHeader({
    required this.stage,
    required this.arabic,
    this.showNumber = true,
  });
  final Stage stage;
  final bool arabic;
  final bool showNumber;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: 6, bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showNumber)
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: p.raised,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: p.line),
              ),
              child: Text(
                context.d('${stage.number}'),
                style: theme.textTheme.labelLarge?.copyWith(color: p.lamp),
              ),
            ),
          if (showNumber) const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  arabic ? stage.titleAr : stage.titleEn,
                  style: AppTheme.display(22, arabic: arabic, color: p.ink),
                ),
                const SizedBox(height: 2),
                Text(
                  arabic ? stage.subAr : stage.subEn,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _LessonRow extends StatelessWidget {
  const _LessonRow({
    required this.lesson,
    required this.arabic,
    required this.read,
    required this.unlocked,
    required this.onTap,
    required this.onLocked,
  });

  final Lesson lesson;
  final bool arabic;
  final bool read;
  final bool unlocked;
  final VoidCallback onTap;
  final VoidCallback onLocked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = Palette.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: unlocked ? onTap : onLocked,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            SceneMark(scene: lesson.scene, size: 46),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    context.tr('lessonNumber', {'n': '${lesson.index}'}),
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    lesson.title(arabic),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: unlocked ? p.ink : p.muted,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            if (read)
              Icon(Icons.check_circle_rounded, color: p.mint, size: 20)
            else if (!unlocked)
              Icon(Icons.lock_outline_rounded, color: p.muted, size: 20)
            else
              Icon(Icons.chevron_right_rounded, color: p.muted, size: 20),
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
            SceneMark(scene: scene, size: 46),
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
