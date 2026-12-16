import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/art/scene_art.dart';
import '../../core/data/tools_content.dart';
import '../../core/l10n/strings.dart';
import '../../core/models/sleep.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';

/// The caffeine tool: pick the drinks you actually had, say when the last one
/// was, and see roughly how much is still in you at lights out. The number is
/// an estimate from a half-life, not a measurement, and the page says so.
class CaffeinePage extends ConsumerStatefulWidget {
  const CaffeinePage({super.key});

  @override
  ConsumerState<CaffeinePage> createState() => _CaffeinePageState();
}

class _CaffeinePageState extends ConsumerState<CaffeinePage> {
  final Map<int, int> _counts = {1: 1};
  double _halfLife = 5.5;
  TimeOfDay _lastCup = const TimeOfDay(hour: 15, minute: 0);

  int get _totalMg {
    var total = 0;
    _counts.forEach((i, n) => total += caffeineDrinks[i].mg * n);
    return total;
  }

  /// Hours between the last cup and lights out, wrapped into a day.
  double _hoursToBed(int bedMinutes) {
    var diff = bedMinutes - (_lastCup.hour * 60 + _lastCup.minute);
    if (diff < 0) diff += 24 * 60;
    return diff / 60;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = Palette.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final state = ref.watch(sleepProvider);
    final bedMinutes = clockToMinutes(state.bedtimeClock) ?? 23 * 60;
    final hours = _hoursToBed(bedMinutes);
    final remaining =
        (_totalMg * math.pow(0.5, hours / _halfLife)).round();
    final advice = remaining < 20
        ? context.tr('caffeineOk')
        : remaining < 50
            ? context.tr('caffeineWatch')
            : context.tr('caffeineMove');

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('caffeineTitle'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          const SceneArt(scene: Scene.coffee, height: 150),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.tr('caffeineResult'),
                      style: theme.textTheme.bodySmall),
                  const SizedBox(height: 4),
                  Text(
                    context.tr('caffeineMg', {'n': context.d('$remaining')}),
                    style: AppTheme.display(34, arabic: ar, color: p.lamp),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.tr('caffeineAt', {'t': context.clock(state.bedtimeClock)}),
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: (remaining / 200).clamp(0.0, 1.0),
                      minHeight: 8,
                      backgroundColor: p.line,
                      color: remaining < 20
                          ? p.mint
                          : remaining < 50
                              ? p.lamp
                              : p.dawn,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(advice, style: theme.textTheme.bodyMedium),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          Text(context.tr('caffeineDrinks'),
              style: AppTheme.display(20, arabic: ar, color: p.ink)),
          const SizedBox(height: 8),
          for (var i = 0; i < caffeineDrinks.length; i++)
            _DrinkRow(
              name: ar ? caffeineDrinks[i].ar : caffeineDrinks[i].en,
              size: caffeineDrinks[i].size,
              grams: caffeineDrinks[i].grams,
              mg: caffeineDrinks[i].mg,
              count: _counts[i] ?? 0,
              onChanged: (n) => setState(() {
                if (n <= 0) {
                  _counts.remove(i);
                } else {
                  _counts[i] = n;
                }
              }),
            ),
          const SizedBox(height: 18),
          Text(context.tr('caffeineWhen'),
              style: AppTheme.display(20, arabic: ar, color: p.ink)),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(context.tr('caffeineLastCup'),
                        style: theme.textTheme.bodyLarge),
                    trailing: Text(
                      _lastCup.format(context),
                      style: theme.textTheme.titleMedium
                          ?.copyWith(color: p.lamp),
                    ),
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: _lastCup,
                      );
                      if (picked != null) setState(() => _lastCup = picked);
                    },
                  ),
                  const Divider(),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: Text(context.tr('caffeineHalfLife'),
                        style: theme.textTheme.bodyLarge),
                    subtitle: Text(
                      context.tr('caffeineHalfLifeValue',
                          {'n': _halfLife.toStringAsFixed(1)}),
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                  Slider(
                    value: _halfLife,
                    min: 3.5,
                    max: 7,
                    divisions: 7,
                    label: _halfLife.toStringAsFixed(1),
                    onChanged: (v) => setState(() => _halfLife = v),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(context.tr('caffeineNote'), style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _DrinkRow extends StatelessWidget {
  const _DrinkRow({
    required this.name,
    required this.size,
    required this.grams,
    required this.mg,
    required this.count,
    required this.onChanged,
  });
  final String name;
  final int size;
  final bool grams;
  final int mg;
  final int count;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = Palette.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: theme.textTheme.bodyLarge),
                Text(
                  context.tr(grams ? 'servingLineG' : 'servingLineMl',
                      {'mg': '$mg', 'size': '$size'}),
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => onChanged(count - 1),
            icon: const Icon(Icons.remove_circle_outline_rounded),
            color: p.muted,
          ),
          SizedBox(
            width: 24,
            child: Text(
              context.d('$count'),
              textAlign: TextAlign.center,
              style: theme.textTheme.titleSmall,
            ),
          ),
          IconButton(
            onPressed: () => onChanged(count + 1),
            icon: const Icon(Icons.add_circle_outline_rounded),
            color: p.lamp,
          ),
        ],
      ),
    );
  }
}
