import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// One step per screen, with a picture above it and a visible line of progress.
/// A lesson becomes a short series of cards instead of a wall of paragraphs, so
/// a tired person can finish it without holding their place. The picture is the
/// point: it gives the eye something to rest on before the sentence arrives.
class StepItem {
  const StepItem({required this.text, this.label, this.art});
  final String text;
  final String? label;

  /// The drawing for this step. Falls back to the deck's own art.
  final Widget? art;
}

class StepDeck extends StatefulWidget {
  const StepDeck({
    super.key,
    required this.steps,
    required this.stepLabel,
    required this.backLabel,
    required this.nextLabel,
    required this.doneLabel,
    this.artFor,
    this.onFinish,
    this.footer,
    this.onStep,
  });

  final List<StepItem> steps;
  final String Function(int a, int b) stepLabel;
  final String backLabel;
  final String nextLabel;
  final String doneLabel;
  final Widget? Function(int index)? artFor;
  final VoidCallback? onFinish;
  final Widget? footer;
  final void Function(int index)? onStep;

  @override
  State<StepDeck> createState() => _StepDeckState();
}

class _StepDeckState extends State<StepDeck> {
  int _index = 0;

  void _go(int next) {
    setState(() => _index = next);
    widget.onStep?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = Palette.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final total = widget.steps.length;
    final step = widget.steps[_index];
    final last = _index == total - 1;
    final art = step.art ?? widget.artFor?.call(_index);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              widget.stepLabel(_index + 1, total),
              style: theme.textTheme.labelMedium?.copyWith(color: p.lamp),
            ),
            const Spacer(),
            // One dot per step: a tired reader can see how much is left. The
            // row runs with the script, so in Arabic step one is on the right.
            Row(
              textDirection:
                  ar ? TextDirection.rtl : TextDirection.ltr,
              children: [
                for (var i = 0; i < total && i < 10; i++)
                  Container(
                    width: i == _index ? 16 : 6,
                    height: 6,
                    margin: EdgeInsets.only(left: ar ? 0 : 4, right: ar ? 4 : 0),
                    decoration: BoxDecoration(
                      color: i == _index
                          ? p.lamp
                          : i < _index
                              ? p.lamp.withValues(alpha: 0.45)
                              : p.line,
                      borderRadius: BorderRadius.circular(3),
                    ),
                  ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (art != null) ...[art, const SizedBox(height: 18)],
        if (step.label != null) ...[
          Text(
            step.label!,
            style: AppTheme.display(
              20,
              arabic: ar,
              color: p.lamp,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 8),
        ],
        Text(step.text, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 24),
        Row(
          children: [
            if (_index > 0) ...[
              Expanded(
                child: TextButton(
                  onPressed: () => _go(_index - 1),
                  child: Text(widget.backLabel),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              flex: 2,
              child: FilledButton(
                onPressed: () {
                  if (last) {
                    widget.onFinish?.call();
                  } else {
                    _go(_index + 1);
                  }
                },
                child: Text(last ? widget.doneLabel : widget.nextLabel),
              ),
            ),
          ],
        ),
        if (last && widget.footer != null) ...[
          const SizedBox(height: 16),
          widget.footer!,
        ],
      ],
    );
  }
}
