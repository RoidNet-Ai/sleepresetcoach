import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/art/sleep_art.dart';
import '../../core/data/lessons.dart';
import '../../core/widgets/step_deck.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';

/// One lesson: the idea, then the one thing to do tonight.
class LessonPage extends ConsumerWidget {
  const LessonPage({super.key, required this.index});
  final int index;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final lesson = lessons.firstWhere(
      (l) => l.index == index,
      orElse: () => lessons.first,
    );
    final read = ref.watch(sleepProvider).readLessons.contains(lesson.index);
    return Scaffold(
      appBar: AppBar(
        title: Text(context.tr('lessonNumber', {'n': '${lesson.index}'})),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          Text(
            ar ? stages[lesson.stage - 1].titleAr : stages[lesson.stage - 1].titleEn,
            style: theme.textTheme.labelLarge
                ?.copyWith(color: theme.colorScheme.primary),
          ),
          const SizedBox(height: 6),
          Text(lesson.title(ar), style: theme.textTheme.headlineMedium),
          const SizedBox(height: 16),
          StepDeck(
            steps: [
              for (final paragraph in lesson.body(ar).split('\n\n'))
                StepItem(text: paragraph),
              StepItem(
                label: context.tr('lessonAction'),
                text: lesson.action(ar),
              ),
            ],
            stepLabel: (a, b) => context.tr('stepOf', {'a': '$a', 'b': '$b'}),
            backLabel: context.tr('back'),
            nextLabel: context.tr('next'),
            doneLabel: context.tr('done'),
            artFor: (i) => SleepArt(
              figure: figureForStage(lesson.stage),
              height: 130,
            ),
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: read
                ? null
                : () async {
                    await ref
                        .read(sleepProvider.notifier)
                        .markLessonRead(lesson.index);
                    if (context.mounted) Navigator.pop(context);
                  },
            icon: Icon(read ? Icons.check_circle : Icons.done),
            label: Text(context.tr(read ? 'lessonRead' : 'lessonDone')),
          ),
        ],
      ),
    );
  }
}
