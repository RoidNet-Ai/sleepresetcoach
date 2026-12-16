import 'package:material_ui/material_ui.dart';

import '../../core/art/scene_art.dart';
import '../../core/data/tools_content.dart';
import '../../core/l10n/strings.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/step_deck.dart';

/// The page for a night that has already gone wrong. It opens with the thing a
/// person needs to hear first, then walks the protocol one step at a time, with
/// a drawing for each step so it can be read with one eye at 3 a.m.
class AwakePage extends StatelessWidget {
  const AwakePage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = Palette.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('awakeTitle'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        children: [
          Text(
            context.tr('awakeLead'),
            style: AppTheme.display(28, arabic: ar, color: p.ink, height: 1.16),
          ),
          const SizedBox(height: 16),
          StepDeck(
            steps: [
              for (final step in awakeSteps)
                StepItem(
                  text: ar ? step.ar : step.en,
                  art: SceneArt(scene: step.scene, height: 176),
                ),
            ],
            stepLabel: (a, b) => context.tr('stepOf', {'a': '$a', 'b': '$b'}),
            backLabel: context.tr('back'),
            nextLabel: context.tr('next'),
            doneLabel: context.tr('done'),
          ),
          const SizedBox(height: 24),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SceneMark(scene: Scene.shield, size: 40),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      context.tr('awakeRedFlag'),
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.tr('awakeDone')),
          ),
        ],
      ),
    );
  }
}
