import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/art/scene_art.dart';
import '../../core/data/lessons.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/step_deck.dart';

/// One lesson: the idea, then the one thing to do tonight. Every step has a
/// picture above it, and the steps are short, because this is read in bed.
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
    final read = ref.watch(sleepProvider).readLessons.contains(lesson.index);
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
                    if (context.mounted) Navigator.pop(context);
                  },
            icon: Icon(read
                ? Icons.check_circle_rounded
                : Icons.check_rounded),
            label: Text(context.tr(read ? 'lessonRead' : 'lessonDone')),
          ),
        ],
      ),
    );
  }
}
