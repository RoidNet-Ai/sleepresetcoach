import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/models/sleep.dart';
import '../../core/state/app_state.dart';

/// The diary: one screen, five answers, saved per night. It is the input the
/// weekly review reads, so it has to be faster than writing it on paper.
class DiaryPage extends ConsumerStatefulWidget {
  const DiaryPage({super.key});

  @override
  ConsumerState<DiaryPage> createState() => _DiaryPageState();
}

class _DiaryPageState extends ConsumerState<DiaryPage> {
  String? _date;
  TimeOfDay _bed = const TimeOfDay(hour: 23, minute: 0);
  TimeOfDay _wake = const TimeOfDay(hour: 7, minute: 0);
  double _latency = 30;
  double _awake = 30;
  double _nap = 0;
  int _quality = 3;

  @override
  void initState() {
    super.initState();
    // Default to the night that just ended, and to the window the programme
    // prescribed, so the common case is one tap.
    _date = dayKey(DateTime.now());
    final state = ref.read(sleepProvider);
    final bed = clockToMinutes(state.bedtimeClock);
    final wake = clockToMinutes(state.wakeAnchor);
    if (bed != null) {
      _bed = TimeOfDay(hour: bed ~/ 60, minute: bed % 60);
    }
    if (wake != null) {
      _wake = TimeOfDay(hour: wake ~/ 60, minute: wake % 60);
    }
  }

  int get _bedMinutes => _bed.hour * 60 + _bed.minute;
  int get _wakeMinutes => _wake.hour * 60 + _wake.minute;

  Future<void> _pickTime(bool wake) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: wake ? _wake : _bed,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child ?? const SizedBox.shrink(),
      ),
    );
    if (picked == null) return;
    setState(() {
      if (wake) {
        _wake = picked;
      } else {
        _bed = picked;
      }
    });
  }

  Future<void> _save() async {
    final night = SleepNight(
      date: _date ?? dayKey(DateTime.now()),
      bed: minutesToClock(_bedMinutes),
      wake: minutesToClock(_wakeMinutes),
      latency: _latency.round(),
      awakeMinutes: _awake.round(),
      quality: _quality,
      napMinutes: _nap.round(),
    );
    await ref.read(sleepProvider.notifier).saveNight(night);
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(context.tr('diarySaved'))));
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = ref.watch(sleepProvider);
    final nights = state.lastSeven.reversed.toList();
    final preview = SleepNight(
      date: _date ?? dayKey(DateTime.now()),
      bed: minutesToClock(_bedMinutes),
      wake: minutesToClock(_wakeMinutes),
      latency: _latency.round(),
      awakeMinutes: _awake.round(),
      quality: _quality,
    );
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('diaryTitle'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        children: [
          Text(context.tr('diarySub'), style: theme.textTheme.bodyMedium),
          const SizedBox(height: 14),
          Card(
            child: Column(
              children: [
                ListTile(
                  title: Text(context.tr('diaryBed'),
                      style: theme.textTheme.titleMedium),
                  trailing: Text(context.d(minutesToClock(_bedMinutes)),
                      style: theme.textTheme.headlineSmall),
                  onTap: () => _pickTime(false),
                ),
                const Divider(height: 1),
                ListTile(
                  title: Text(context.tr('diaryWake'),
                      style: theme.textTheme.titleMedium),
                  trailing: Text(context.d(minutesToClock(_wakeMinutes)),
                      style: theme.textTheme.headlineSmall),
                  onTap: () => _pickTime(true),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _sliderCard(
            theme,
            label: context.tr('diaryLatency'),
            value: _latency,
            max: 180,
            divisions: 36,
            onChanged: (v) => setState(() => _latency = v),
          ),
          const SizedBox(height: 12),
          _sliderCard(
            theme,
            label: context.tr('diaryAwake'),
            value: _awake,
            max: 240,
            divisions: 48,
            onChanged: (v) => setState(() => _awake = v),
          ),
          const SizedBox(height: 12),
          _sliderCard(
            theme,
            label: context.tr('diaryNap'),
            value: _nap,
            max: 120,
            divisions: 24,
            onChanged: (v) => setState(() => _nap = v),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(context.tr('diaryQuality'),
                      style: theme.textTheme.titleMedium),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (var q = 1; q <= 5; q++)
                        ChoiceChip(
                          label: Text(_qualityLabel(context, q)),
                          selected: _quality == q,
                          showCheckmark: false,
                          onSelected: (_) => setState(() => _quality = q),
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            color: theme.colorScheme.primary.withValues(alpha: 0.10),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(context.tr('diaryTimeInBed'),
                          style: theme.textTheme.bodyMedium),
                      Text(context.duration(preview.timeInBed),
                          style: theme.textTheme.titleMedium),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(context.tr('diaryTimeAsleep'),
                          style: theme.textTheme.bodyMedium),
                      Text(context.duration(preview.timeAsleep),
                          style: theme.textTheme.titleMedium),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(context.tr('efficiency'),
                          style: theme.textTheme.bodyMedium),
                      Text(context.d('${preview.efficiency}%'),
                          style: theme.textTheme.titleMedium),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (state.loggedOn(_date ?? dayKey(DateTime.now())))
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(context.tr('diaryReplace'),
                  style: theme.textTheme.bodyMedium),
            ),
          FilledButton(
            onPressed: _save,
            child: Text(context.tr('diarySave')),
          ),
          const SizedBox(height: 24),
          Text(context.tr('diaryLast7'), style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          if (nights.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Text(context.tr('diaryEmpty'),
                  style: theme.textTheme.bodyMedium),
            ),
          for (final n in nights)
            Card(
              margin: const EdgeInsets.only(bottom: 10),
              child: ListTile(
                title: Text(context.d(n.date),
                    style: theme.textTheme.titleMedium),
                subtitle: Text(
                  '${context.d(n.bed)} - ${context.d(n.wake)} · '
                  '${context.duration(n.timeAsleep)} · '
                  '${context.d('${n.efficiency}%')}',
                  style: theme.textTheme.bodyMedium,
                ),
                trailing: IconButton(
                  tooltip: context.tr('diaryDelete'),
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () =>
                      ref.read(sleepProvider.notifier).removeNight(n.date),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _sliderCard(
    ThemeData theme, {
    required String label,
    required double value,
    required int max,
    required int divisions,
    required ValueChanged<double> onChanged,
  }) =>
      Card(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('$label: ${context.d('${value.round()}')}',
                  style: theme.textTheme.titleMedium),
              Slider(
                value: value,
                min: 0,
                max: max.toDouble(),
                divisions: divisions,
                label: context.d('${value.round()}'),
                onChanged: onChanged,
              ),
            ],
          ),
        ),
      );

  static String _qualityLabel(BuildContext context, int q) => switch (q) {
        1 => context.tr('qualityAwful'),
        2 => context.tr('qualityPoor'),
        3 => context.tr('qualityOk'),
        4 => context.tr('qualityGood'),
        _ => context.tr('qualityGreat'),
      };
}
