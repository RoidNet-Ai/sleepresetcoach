import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/art/scene_art.dart';
import '../../core/data/counts.dart';
import '../../core/data/facts.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_theme.dart';

/// The whole fact list, filterable by what a fact is about. The programme shows
/// a handful; this page is where the rest live, so nothing in the data is
/// unreachable and every statement has a drawing beside it.
class FactsPage extends ConsumerStatefulWidget {
  const FactsPage({super.key});

  @override
  ConsumerState<FactsPage> createState() => _FactsPageState();
}

class _FactsPageState extends ConsumerState<FactsPage> {
  FactKind? _filter;

  static String _label(FactKind k) => switch (k) {
        FactKind.science => 'factKindScience',
        FactKind.body => 'factKindBody',
        FactKind.habit => 'factKindHabit',
        FactKind.mind => 'factKindMind',
        FactKind.day => 'factKindDay',
        FactKind.caution => 'factKindCaution',
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = Palette.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final shown = _filter == null ? facts : factsOf(_filter!);

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('factsTitle'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
        children: [
          const SceneArt(scene: Scene.moonPhases, height: 140),
          const SizedBox(height: 14),
          Text(context.tr('factsSub', copyCounts),
              style: theme.textTheme.bodyMedium),
          const SizedBox(height: 12),
          // Every filter is on screen. A row that scrolls sideways clips the
          // last chip, which reads as a broken layout rather than as a choice.
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _Chip(
                label: context.tr('factKindAll'),
                selected: _filter == null,
                onTap: () => setState(() => _filter = null),
              ),
              for (final k in FactKind.values)
                _Chip(
                  label: context.tr(_label(k)),
                  selected: _filter == k,
                  onTap: () => setState(() => _filter = k),
                ),
            ],
          ),
          const SizedBox(height: 14),
          for (final fact in shown)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SceneMark(scene: sceneForFact(fact.kind), size: 40),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          ar ? fact.ar : fact.en,
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 8),
          Text(
            context.tr('factsNote'),
            style: theme.textTheme.bodySmall?.copyWith(color: p.muted),
          ),
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        showCheckmark: false,
        backgroundColor: p.raised,
        selectedColor: p.lamp.withValues(alpha: 0.22),
        side: BorderSide(color: selected ? p.lamp : p.line),
        labelStyle: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: selected ? p.lamp : p.ink,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
