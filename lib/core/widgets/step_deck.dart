import 'package:material_ui/material_ui.dart';

/// One step per screen, with a visible line of progress. A lesson becomes a
/// short series of cards instead of a wall of paragraphs, so a tired person can
/// finish it without holding their place.
class StepItem {
  const StepItem({required this.text, this.label});
  final String text;
  final String? label;
}

class StepDeck extends StatefulWidget {
  const StepDeck({
    super.key,
    required this.steps,
    required this.stepLabel, // e.g. "Step {a} of {b}" already formatted
    required this.backLabel,
    required this.nextLabel,
    required this.doneLabel,
    this.artFor,
    this.onFinish,
    this.footer,
  });

  final List<StepItem> steps;
  final String Function(int a, int b) stepLabel;
  final String backLabel;
  final String nextLabel;
  final String doneLabel;
  final Widget? Function(int index)? artFor;
  final VoidCallback? onFinish;
  final Widget? footer;

  @override
  State<StepDeck> createState() => _StepDeckState();
}

class _StepDeckState extends State<StepDeck> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final total = widget.steps.length;
    final step = widget.steps[_index];
    final last = _index == total - 1;
    final art = widget.artFor?.call(_index);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.stepLabel(_index + 1, total),
          style: theme.textTheme.labelLarge
              ?.copyWith(color: theme.colorScheme.primary),
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(6),
          child: LinearProgressIndicator(
            value: (_index + 1) / total,
            minHeight: 8,
            backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.15),
          ),
        ),
        const SizedBox(height: 16),
        if (art != null) ...[art, const SizedBox(height: 14)],
        if (step.label != null) ...[
          Text(step.label!,
              style: theme.textTheme.titleMedium
                  ?.copyWith(color: theme.colorScheme.primary)),
          const SizedBox(height: 6),
        ],
        Text(step.text, style: theme.textTheme.bodyLarge),
        const SizedBox(height: 20),
        Row(
          children: [
            if (_index > 0) ...[
              Expanded(
                child: TextButton(
                  onPressed: () => setState(() => _index -= 1),
                  child: Text(widget.backLabel),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: FilledButton(
                onPressed: () {
                  if (last) {
                    widget.onFinish?.call();
                  } else {
                    setState(() => _index += 1);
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
