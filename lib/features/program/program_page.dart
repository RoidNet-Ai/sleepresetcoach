import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads/rewarded_ad.dart';
import '../../core/billing/billing.dart';
import '../../core/billing/gating.dart';
import '../../core/data/facts.dart';
import '../../core/data/lessons.dart';
import '../../core/l10n/strings.dart';
import '../../core/data/counts.dart';
import '../../core/state/app_state.dart';

/// The programme, in order, with the two tools that do the work away from the
/// lesson: the wind-down builder and the thought record.
class ProgramPage extends ConsumerWidget {
  const ProgramPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final state = ref.watch(sleepProvider);
    final billing = ref.watch(billingProvider);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final open = unlockedLessonsFor(lessonCount,
        pro: billing.pro, rewardedExtra: state.rewardedExtra);
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('programTitle'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(context.tr('programSub', copyCounts), style: theme.textTheme.bodyMedium),
          const SizedBox(height: 6),
          Text(
            context.tr('programFree', {
              'a': '${open > lessonCount ? lessonCount : open}',
              'b': '$lessonCount',
            }),
            style: theme.textTheme.bodyMedium
                ?.copyWith(color: theme.colorScheme.primary),
          ),
          const SizedBox(height: 16),
          for (final stage in stages) ...[
            Padding(
              padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(ar ? stage.titleAr : stage.titleEn,
                      style: theme.textTheme.titleLarge),
                  const SizedBox(height: 2),
                  Text(ar ? stage.subAr : stage.subEn,
                      style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
            for (final lesson in lessons.where((l) => l.stage == stage.number))
              _LessonRow(
                lesson: lesson,
                unlocked: isLessonUnlocked(lesson.index - 1, lessonCount,
                    pro: billing.pro,
                    rewardedExtra: state.rewardedExtra),
                read: state.readLessons.contains(lesson.index),
                arabic: ar,
                onLocked: () => _showUnlock(context, ref),
              ),
            const SizedBox(height: 10),
          ],
          const SizedBox(height: 8),
          Text(context.tr('toolsTitle'), style: theme.textTheme.titleLarge),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const Icon(Icons.nightlight_outlined),
              title: Text(context.tr('windTitle'),
                  style: theme.textTheme.titleMedium),
              subtitle: Text(context.tr('windSub'),
                  style: theme.textTheme.bodyMedium),
              trailing: Text(
                context.d('${state.windSteps.length}'),
                style: theme.textTheme.titleMedium,
              ),
              onTap: () => _showWindDown(context, ref),
            ),
          ),
          const SizedBox(height: 10),
          Card(
            child: ListTile(
              leading: const Icon(Icons.edit_note_outlined),
              title: Text(context.tr('thoughtTitle'),
                  style: theme.textTheme.titleMedium),
              subtitle: Text(context.tr('thoughtSub'),
                  style: theme.textTheme.bodyMedium),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => _showThoughtRecord(context, ref),
            ),
          ),
          const SizedBox(height: 20),
          Text(context.tr('tonightTip'), style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          for (final fact in facts.take(5))
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(ar ? fact.ar : fact.en,
                    style: theme.textTheme.bodyMedium),
              ),
            ),
          Card(
            child: ListTile(
              leading: const Icon(Icons.menu_book_outlined),
              title: Text(context.tr('factsAll'),
                  style: theme.textTheme.titleMedium),
              subtitle: Text(context.tr('factsAllSub'),
                  style: theme.textTheme.bodyMedium),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => context.push('/facts'),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showUnlock(BuildContext context, WidgetRef ref) async {
    final theme = Theme.of(context);
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.tr('lessonLocked'),
                style: theme.textTheme.titleLarge),
            const SizedBox(height: 10),
            Text(context.tr('lessonLockedBody'),
                style: theme.textTheme.bodyMedium,
                textAlign: TextAlign.center),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () async {
                final earned =
                    await ref.read(rewardedAdRunnerProvider)();
                if (earned) {
                  await ref.read(sleepProvider.notifier).addRewardedLesson();
                }
                if (sheetContext.mounted) Navigator.pop(sheetContext);
              },
              child: Text(context.tr('lessonUnlockAd')),
            ),
            const SizedBox(height: 10),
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
    );
  }

  Future<void> _showWindDown(BuildContext context, WidgetRef ref) async {
    final theme = Theme.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => Consumer(
        builder: (context, ref2, _) {
          final picked = ref2.watch(sleepProvider).windSteps;
          return Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.tr('windTitle'),
                    style: theme.textTheme.titleLarge),
                const SizedBox(height: 4),
                Text(context.tr('windPick'),
                    style: theme.textTheme.bodyMedium),
                const SizedBox(height: 12),
                SizedBox(
                  height: 360,
                  child: ListView(
                    children: [
                      for (var i = 0; i < windSteps.length; i++)
                        CheckboxListTile(
                          value: picked.contains(i),
                          onChanged: (_) => ref2
                              .read(sleepProvider.notifier)
                              .toggleWindStep(i),
                          title: Text(
                              ar ? windSteps[i].ar : windSteps[i].en),
                          subtitle: Text(
                            context.d('${windSteps[i].minutes} min'),
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(context.tr('windSaved'))),
                    );
                    Navigator.pop(sheetContext);
                  },
                  child: Text(context.tr('done')),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<void> _showThoughtRecord(BuildContext context, WidgetRef ref) async {
    final theme = Theme.of(context);
    final controllers = List.generate(5, (_) => TextEditingController());
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: EdgeInsets.fromLTRB(
            20, 0, 20, MediaQuery.of(sheetContext).viewInsets.bottom + 24),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(context.tr('thoughtTitle'),
                  style: theme.textTheme.titleLarge),
              const SizedBox(height: 4),
              Text(context.tr('thoughtSub'),
                  style: theme.textTheme.bodyMedium),
              const SizedBox(height: 12),
              for (final (i, key) in const [
                'thoughtSituation',
                'thoughtFeeling',
                'thoughtFor',
                'thoughtAgainst',
                'thoughtAlt',
              ].indexed) ...[
                TextField(
                  controller: controllers[i],
                  minLines: 1,
                  maxLines: 4,
                  decoration: InputDecoration(
                    labelText: context.tr(key),
                    border: const OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
              ],
              FilledButton(
                onPressed: () async {
                  final values = controllers.map((c) => c.text.trim()).toList();
                  if (values.first.isEmpty && values[1].isEmpty) {
                    Navigator.pop(sheetContext);
                    return;
                  }
                  await ref.read(sleepProvider.notifier).addThought({
                    'date': dayKey(DateTime.now()),
                    'situation': values[0],
                    'thought': values[1],
                    'for': values[2],
                    'against': values[3],
                    'alt': values[4],
                  });
                  if (!sheetContext.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(context.tr('thoughtSaved'))),
                  );
                  Navigator.pop(sheetContext);
                },
                child: Text(context.tr('thoughtSave')),
              ),
            ],
          ),
        ),
      ),
    );
    for (final c in controllers) {
      c.dispose();
    }
  }
}

class _LessonRow extends StatelessWidget {
  const _LessonRow({
    required this.lesson,
    required this.unlocked,
    required this.read,
    required this.arabic,
    required this.onLocked,
  });

  final Lesson lesson;
  final bool unlocked;
  final bool read;
  final bool arabic;
  final VoidCallback onLocked;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        onTap: unlocked
            ? () => context.push('/lesson', extra: lesson.index)
            : onLocked,
        leading: CircleAvatar(
          backgroundColor: read
              ? theme.colorScheme.primary
              : theme.colorScheme.primary.withValues(alpha: 0.14),
          foregroundColor:
              read ? theme.colorScheme.onPrimary : theme.colorScheme.primary,
          child: read
              ? const Icon(Icons.check, size: 20)
              : Text(context.d('${lesson.index}')),
        ),
        title: Text(lesson.title(arabic),
            style: theme.textTheme.titleMedium),
        subtitle: Text(
          context.tr('lessonNumber', {'n': '${lesson.index}'}),
          style: theme.textTheme.bodyMedium,
        ),
        trailing: unlocked
            ? const Icon(Icons.chevron_right)
            : const Icon(Icons.lock_outline),
      ),
    );
  }
}
