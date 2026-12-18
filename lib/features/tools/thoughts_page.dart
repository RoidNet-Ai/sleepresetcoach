import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/art/scene_art.dart';
import '../../core/data/tools_content.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/first_entry_help.dart';

/// The thought record, with a library in front of it. At 3 a.m. nobody can
/// invent a fairer sentence, so the page offers the ones that usually help, and
/// keeps the records a person wrote in daylight.
class ThoughtsPage extends ConsumerWidget {
  const ThoughtsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final p = Palette.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final records = ref.watch(sleepProvider).thoughts;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('thoughtTitle'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          const SceneArt(scene: Scene.worryLoop, height: 148),
          const SizedBox(height: 14),
          Text(context.tr('thoughtLead'), style: theme.textTheme.bodyMedium),
          const FirstEntryHelp(
            helpKey: 'thoughts',
            titleKey: 'thoughtHelpTitle',
            bodyKey: 'thoughtHelpBody',
          ),
          const SizedBox(height: 16),
          Text(context.tr('thoughtLibrary'),
              style: AppTheme.display(20, arabic: ar, color: p.ink)),
          const SizedBox(height: 6),
          for (final line in thoughtLibrary)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: Theme(
                  data: theme.copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(horizontal: 14),
                    childrenPadding:
                        const EdgeInsets.fromLTRB(14, 0, 14, 14),
                    iconColor: p.lamp,
                    collapsedIconColor: p.muted,
                    leading: SceneMark(scene: Scene.storm, size: 38),
                    title: Text(
                      ar ? line.ar : line.en,
                      style: theme.textTheme.bodyLarge,
                    ),
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SceneMark(scene: Scene.dawn, size: 38),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              ar ? line.answerAr : line.answerEn,
                              style: theme.textTheme.bodyLarge
                                  ?.copyWith(color: p.ink),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 12),
          Text(context.tr('thoughtMine'),
              style: AppTheme.display(20, arabic: ar, color: p.ink)),
          const SizedBox(height: 6),
          if (records.isEmpty)
            Text(context.tr('thoughtEmpty'), style: theme.textTheme.bodyMedium)
          else
            for (var i = records.length - 1; i >= 0; i--)
              Builder(builder: (context) {
                final r = records[i];
                return
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          r['thought'] ?? r['feeling'] ?? '',
                          style: theme.textTheme.bodyLarge,
                        ),
                        if ((r['alt'] ?? '').isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            r['alt']!,
                            style: theme.textTheme.bodyMedium
                                ?.copyWith(color: p.mint),
                          ),
                        ],
                        // Clear text actions (owner rule 2026-12-15).
                        Row(
                          children: [
                            TextButton(
                              onPressed: () => _add(context, ref,
                                  existing: r, index: i),
                              child: Text(context.tr('edit')),
                            ),
                            TextButton(
                              onPressed: () =>
                                  _confirmDelete(context, ref, i),
                              child: Text(
                                context.tr('delete'),
                                style: TextStyle(color: p.dawn),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              );
              }),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: () => _add(context, ref),
            icon: const Icon(Icons.edit_note_rounded),
            label: Text(context.tr('thoughtSave')),
          ),
        ],
      ),
    );
  }

  /// Delete asks first; only that record is removed.
  Future<void> _confirmDelete(
      BuildContext context, WidgetRef ref, int index) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('thoughtEdit')),
        content: Text(context.tr('thoughtDeleteConfirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.tr('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(context.tr('delete')),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(sleepProvider.notifier).removeThought(index);
    }
  }

  /// Add a record, or edit [existing] in place when [index] is given
  /// (edit preserves the saved values and the record's place).
  Future<void> _add(BuildContext context, WidgetRef ref,
      {Map<String, String>? existing, int? index}) async {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final keys = ['situation', 'thought', 'for', 'against', 'alt'];
    final labels = [
      'thoughtSituation',
      'thoughtFeeling',
      'thoughtFor',
      'thoughtAgainst',
      'thoughtAlt',
    ];
    final controllers = [
      for (final k in keys) TextEditingController(text: existing?[k] ?? '')
    ];
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        final theme = Theme.of(sheetContext);
        return Padding(
          padding: EdgeInsets.fromLTRB(
              20, 0, 20, MediaQuery.of(sheetContext).viewInsets.bottom + 24),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.tr('thoughtTitle'),
                    style: theme.textTheme.headlineSmall),
                const SizedBox(height: 4),
                Text(
                  ar ? thoughtLibrary.first.answerAr : thoughtLibrary.first.answerEn,
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                for (var i = 0; i < keys.length; i++) ...[
                  TextField(
                    controller: controllers[i],
                    minLines: 1,
                    maxLines: 3,
                    decoration: InputDecoration(labelText: context.tr(labels[i])),
                  ),
                  const SizedBox(height: 12),
                ],
                FilledButton(
                  onPressed: () async {
                    final map = <String, String>{};
                    for (var i = 0; i < keys.length; i++) {
                      final text = controllers[i].text.trim();
                      if (text.isNotEmpty) map[keys[i]] = text;
                    }
                    if (map.isNotEmpty) {
                      final notifier = ref.read(sleepProvider.notifier);
                      if (index != null) {
                        await notifier.updateThought(index, map);
                      } else {
                        await notifier.addThought(map);
                      }
                    }
                    if (sheetContext.mounted) Navigator.pop(sheetContext);
                  },
                  child: Text(context.tr('save')),
                ),
                const SizedBox(height: 8),
                Text(context.tr('thoughtSaved'),
                    style: theme.textTheme.bodySmall),
              ],
            ),
          ),
        );
      },
    );
    for (final c in controllers) {
      c.dispose();
    }
  }
}
