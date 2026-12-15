import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/lessons.dart';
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
          for (final paragraph in lesson.body(ar).split('\n\n'))
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Text(paragraph, style: theme.textTheme.bodyLarge),
            ),
          const SizedBox(height: 6),
          Card(
            color: theme.colorScheme.primary.withValues(alpha: 0.12),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.tr('lessonAction'),
                      style: theme.textTheme.labelLarge
                          ?.copyWith(color: theme.colorScheme.primary)),
                  const SizedBox(height: 8),
                  Text(lesson.action(ar), style: theme.textTheme.bodyLarge),
                ],
              ),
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
