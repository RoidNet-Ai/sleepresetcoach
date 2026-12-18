import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads/ad_config.dart';
import '../../core/ads/fullscreen_ads.dart';
import '../../core/ads/rewarded_ad.dart';
import '../../core/art/scene_art.dart';
import '../../core/billing/billing.dart';
import '../../core/billing/gating.dart';
import '../../core/data/lessons.dart';
import '../../core/l10n/strings.dart';
import '../../core/review_prompt.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/step_deck.dart';

/// One lesson: the idea, then the one thing to do tonight. Every step has a
/// picture above it, and the steps are short, because this is read in bed.
///
/// The gate is checked here, on the page itself, so no entry point can
/// bypass it: the programme list, Home's next-lesson card, prev/next
/// buttons and a direct /lesson route (deep link) all land on the locked
/// screen for a paid lesson. Fail-closed: [BillingState.pro] is the cached
/// or verified entitlement only, so a RevenueCat failure keeps paid
/// lessons locked while the free tier stays open.
class LessonPage extends ConsumerWidget {
  const LessonPage({super.key, required this.index});
  final int index;

  /// The drawing that comes back between the lesson's own scenes: a place, not
  /// an idea, so the eye rests.
  static Scene companion(int stage) => switch (stage) {
        1 => Scene.moonrise,
        2 => Scene.nightstand,
        3 => Scene.windowNight,
        4 => Scene.lamp,
        5 => Scene.morningLight,
        _ => Scene.sunrise,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final p = Palette.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final lesson = lessons.firstWhere(
      (l) => l.index == index,
      orElse: () => lessons.first,
    );
    final state = ref.watch(sleepProvider);
    final pro = ref.watch(billingProvider).pro;
    final unlocked = isLessonUnlocked(
      lesson.index - 1,
      lessonCount,
      pro: pro,
      rewardedExtra: state.rewardedExtra,
    );
    if (!unlocked) {
      return _LockedLesson(lesson: lesson, openCount: unlockedLessonsFor(
        lessonCount,
        pro: pro,
        rewardedExtra: state.rewardedExtra,
      ));
    }
    final read = state.readLessons.contains(lesson.index);
    final steps = lesson.steps(ar);

    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('lessonNumber', {'n': '${lesson.index}'})),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Text(
            ar
                ? stages[lesson.stage - 1].titleAr
                : stages[lesson.stage - 1].titleEn,
            style: theme.textTheme.bodySmall?.copyWith(color: p.lamp),
          ),
          const SizedBox(height: 6),
          Text(
            lesson.title(ar),
            style: AppTheme.display(30, arabic: ar, color: p.ink, height: 1.14),
          ),
          const SizedBox(height: 18),
          StepDeck(
            steps: [
              for (var i = 0; i < steps.length; i++)
                StepItem(
                  text: steps[i],
                  art: SceneArt(
                    scene: i.isEven ? lesson.scene : companion(lesson.stage),
                    height: 186,
                  ),
                ),
              StepItem(
                label: context.tr('lessonAction'),
                text: lesson.action(ar),
                art: const SceneArt(scene: Scene.dawn, height: 186),
              ),
            ],
            stepLabel: (a, b) => context.tr('stepOf', {'a': '$a', 'b': '$b'}),
            backLabel: context.tr('back'),
            nextLabel: context.tr('next'),
            doneLabel: context.tr('done'),
          ),
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: read
                ? null
                : () async {
                    await ref
                        .read(sleepProvider.notifier)
                        .markLessonRead(lesson.index);
                    // Value moment: a finished lesson. The rating
                    // prompt (90-day interval, cap 3) gets this break;
                    // otherwise the interstitial does. Never both.
                    final asked = await ReviewPrompt
                        .maybeAskAfterValueMoment(ref.read(prefsProvider),
                            finishedLessons:
                                ref.read(sleepProvider).readLessons.length);
                    if (!asked) {
                      // Natural break: a finished lesson.
                      // Frequency-capped inside FullscreenAds,
                      // never for Pro.
                      FullscreenAds.maybeShowInterstitial();
                    }
                    if (context.mounted) Navigator.pop(context);
                  },
            icon: Icon(read
                ? Icons.check_circle_rounded
                : Icons.check_rounded),
            label: Text(context.tr(read ? 'lessonRead' : 'lessonDone')),
          ),
          const SizedBox(height: 10),
          // Prev/next go through this same page, so the gate above decides
          // what a locked next lesson shows.
          Row(
            children: [
              if (lesson.index > 1)
                Expanded(
                  child: TextButton(
                    onPressed: () => context.pushReplacement('/lesson',
                        extra: lesson.index - 1),
                    child: Text(context.tr('lessonPrev')),
                  ),
                ),
              if (lesson.index < lessonCount)
                Expanded(
                  child: TextButton(
                    onPressed: () => context.pushReplacement('/lesson',
                        extra: lesson.index + 1),
                    child: Text(context.tr('lessonNext')),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// What a paid lesson shows instead of its content. A rewarded ad opens
/// exactly one lesson: the next locked one ([openCount] + 1), which is
/// named on screen so the promise is never wider than the reward.
class _LockedLesson extends ConsumerStatefulWidget {
  const _LockedLesson({required this.lesson, required this.openCount});
  final Lesson lesson;
  final int openCount;

  @override
  ConsumerState<_LockedLesson> createState() => _LockedLessonState();
}

class _LockedLessonState extends ConsumerState<_LockedLesson> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final next = widget.openCount + 1;
    return Scaffold(
      appBar: AppBar(
        title: Text(
            context.tr('lessonNumber', {'n': '${widget.lesson.index}'})),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          const SceneArt(scene: Scene.key, height: 150),
          const SizedBox(height: 16),
          Text(context.tr('lessonLocked'),
              style: theme.textTheme.headlineSmall),
          const SizedBox(height: 8),
          Text(
            context.tr('lessonLockedNext', {'n': '$next'}),
            style: theme.textTheme.bodyLarge,
          ),
          const SizedBox(height: 20),
          FilledButton(
            onPressed: (_busy || !AdConfig.isConfigured)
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
                    if (!earned) {
                      messenger.showSnackBar(
                        SnackBar(content: Text(context.tr('rewardedFailed'))),
                      );
                    }
                    // On success this page rebuilds: if the earned lesson
                    // is this one it opens in place.
                  },
            child: Text(
              _busy
                  ? context.tr('rewardedLoading')
                  : context.tr('rewardedButton', {'n': '$next'}),
            ),
          ),
          if (!AdConfig.isConfigured) ...[
            const SizedBox(height: 8),
            Text(context.tr('rewardedUnavailable'),
                style: theme.textTheme.bodySmall),
          ],
          const SizedBox(height: 8),
          TextButton(
            onPressed: () => context.push('/paywall'),
            child: Text(context.tr('lessonUnlockPro')),
          ),
        ],
      ),
    );
  }
}
