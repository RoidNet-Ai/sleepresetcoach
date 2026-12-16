import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/art/scene_art.dart';
import '../../core/data/tools_content.dart';
import '../../core/l10n/strings.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';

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
            for (final r in records.reversed)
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
                      ],
                    ),
                  ),
                ),
              ),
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

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final keys = ['situation', 'thought', 'for', 'against', 'alt'];
    final labels = [
      'thoughtSituation',
      'thoughtFeeling',
      'thoughtFor',
      'thoughtAgainst',
      'thoughtAlt',
    ];
    final controllers = [for (final _ in keys) TextEditingController()];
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
                      await ref.read(sleepProvider.notifier).addThought(map);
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
