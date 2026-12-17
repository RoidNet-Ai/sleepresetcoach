import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/art/scene_art.dart';
import '../../core/l10n/strings.dart';
import '../../core/widgets/step_deck.dart';

/// A free, private preparation guide. It cannot assess sleep apnea or send
/// any information to a clinician.
class SleepVisitPage extends StatelessWidget {
  const SleepVisitPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    const items = [
      (Scene.notebook, 'visitNightTitle', 'visitNight'),
      (Scene.morningLight, 'visitDayTitle', 'visitDay'),
      (Scene.shield, 'visitQuestionTitle', 'visitQuestion'),
    ];
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('visitTitle'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
        children: [
          Text(context.tr('awakeRedFlag'), style: theme.textTheme.bodyMedium),
          const SizedBox(height: 16),
          StepDeck(
            steps: [
              for (final (scene, title, text) in items)
                StepItem(
                  art: SceneArt(scene: scene, height: 160),
                  label: context.tr(title),
                  text: context.tr(text),
                ),
            ],
            stepLabel: (a, b) => context.tr('stepOf', {'a': '$a', 'b': '$b'}),
            backLabel: context.tr('back'),
            nextLabel: context.tr('next'),
            doneLabel: context.tr('done'),
            onFinish: () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(height: 16),
          TextButton(
            onPressed: () => context.go('/diary'),
            child: Text(context.tr('visitDiaryOpen')),
          ),
        ],
      ),
    );
  }
}
