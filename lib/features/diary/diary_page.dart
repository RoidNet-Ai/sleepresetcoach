import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/art/scene_art.dart';
import '../../core/l10n/strings.dart';
import '../../core/models/sleep.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';

/// Two minutes in the morning. The form is the whole page, and the last seven
/// nights sit under it so the numbers are visible while they are typed.
class DiaryPage extends ConsumerStatefulWidget {
  const DiaryPage({super.key});

  @override
  ConsumerState<DiaryPage> createState() => _DiaryPageState();
}

class _DiaryPageState extends ConsumerState<DiaryPage> {
  TimeOfDay? _bed;
  TimeOfDay? _wake;
  int _latency = 20;
  int _awake = 20;
  int _nap = 0;
  int _quality = 3;
  bool _saved = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = Palette.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final state = ref.watch(sleepProvider);
    final bed = _bed ?? _fromClock(state.bedtimeClock);
    final wake = _wake ?? _fromClock(state.wakeAnchor);
    final night = SleepNight(
      date: dayKey(DateTime.now()),
      bed: _clock(bed),
      wake: _clock(wake),
      latency: _latency,
      awakeMinutes: _awake,
      quality: _quality,
      napMinutes: _nap,
    );

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('diaryTitle'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          const SceneArt(scene: Scene.nightstand, height: 140),
          const SizedBox(height: 14),
          Text(context.tr('diarySub'), style: theme.textTheme.bodyMedium),
          const SizedBox(height: 14),
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Column(
                children: [
                  _TimeRow(
                    label: context.tr('diaryBed'),
                    value: bed,
                    onPick: (t) => setState(() => _bed = t),
                  ),
                  const Divider(),
                  _TimeRow(
                    label: context.tr('diaryWake'),
                    value: wake,
                    onPick: (t) => setState(() => _wake = t),
                  ),
                  const Divider(),
                  _StepperRow(
                    label: context.tr('diaryLatency'),
                    value: _latency,
                    step: 5,
                    max: 240,
                    onChanged: (v) => setState(() => _latency = v),
                  ),
                  _StepperRow(
                    label: context.tr('diaryAwake'),
                    value: _awake,
                    step: 5,
                    max: 480,
                    onChanged: (v) => setState(() => _awake = v),
                  ),
                  _StepperRow(
                    label: context.tr('diaryNap'),
                    value: _nap,
                    step: 10,
                    max: 240,
                    onChanged: (v) => setState(() => _nap = v),
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Text(context.tr('diaryQuality'),
                        style: theme.textTheme.bodyMedium),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      for (var q = 1; q <= 5; q++)
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 3),
                            child: GestureDetector(
                              onTap: () => setState(() => _quality = q),
                              child: Container(
                                height: 40,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: _quality == q
                                      ? p.lamp.withValues(alpha: 0.22)
                                      : p.raised,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(
                                    color: _quality == q ? p.lamp : p.line,
                                  ),
                                ),
                                child: Text(
                                  context.d('$q'),
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    color: _quality == q ? p.lamp : p.muted,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    [
                      context.tr('qualityAwful'),
                      context.tr('qualityPoor'),
                      context.tr('qualityOk'),
                      context.tr('qualityGood'),
                      context.tr('qualityGreat'),
                    ][_quality - 1],
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: _Metric(
                          label: context.tr('diaryTimeInBed'),
                          value: context.duration(night.timeInBed),
                        ),
                      ),
                      Expanded(
                        child: _Metric(
                          label: context.tr('diaryTimeAsleep'),
                          value: context.duration(night.timeAsleep),
                        ),
                      ),
                      Expanded(
                        child: _Metric(
                          label: context.tr('efficiency'),
                          value: context.d('${night.efficiency}%'),
                          accent: true,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  FilledButton(
                    onPressed: () async {
                      await ref.read(sleepProvider.notifier).saveNight(night);
                      if (mounted) setState(() => _saved = true);
                    },
                    child: Text(context.tr('diarySave')),
                  ),
                  if (_saved) ...[
                    const SizedBox(height: 8),
                    Text(context.tr('diarySaved'),
                        style: theme.textTheme.bodySmall?.copyWith(color: p.mint)),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Text(context.tr('diaryLast7'),
              style: AppTheme.display(20, arabic: ar, color: p.ink)),
          const SizedBox(height: 8),
          if (state.nights.isEmpty)
            Text(context.tr('diaryEmpty'), style: theme.textTheme.bodyMedium)
          else
            for (final n in state.lastSeven.reversed)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 10, 6, 10),
                    child: Row(
                      children: [
                        SceneMark(scene: Scene.curtain, size: 36),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${context.clock(n.bed)} – ${context.clock(n.wake)}',
                                style: theme.textTheme.titleSmall,
                              ),
                              Text(
                                '${context.duration(n.timeAsleep)} · ${context.d('${n.efficiency}%')}',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: context.tr('diaryDelete'),
                          onPressed: () => ref
                              .read(sleepProvider.notifier)
                              .removeNight(n.date),
                          icon: Icon(Icons.delete_outline_rounded,
                              size: 20, color: p.muted),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }

  static TimeOfDay _fromClock(String hhmm) {
    final minutes = clockToMinutes(hhmm) ?? 0;
    return TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60);
  }


}

String _clock(TimeOfDay t) =>
    '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

class _TimeRow extends StatelessWidget {
  const _TimeRow({
    required this.label,
    required this.value,
    required this.onPick,
  });
  final String label;
  final TimeOfDay value;
  final ValueChanged<TimeOfDay> onPick;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label, style: Theme.of(context).textTheme.bodyLarge),
      trailing: Text(
        context.clock(_clock(value)),
        style: Theme.of(context).textTheme.titleMedium?.copyWith(color: p.lamp),
      ),
      onTap: () async {
        final picked = await showTimePicker(
          context: context,
          initialTime: value,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
            child: child ?? const SizedBox.shrink(),
          ),
        );
        if (picked != null) onPick(picked);
      },
    );
  }
}

class _StepperRow extends StatelessWidget {
  const _StepperRow({
    required this.label,
    required this.value,
    required this.step,
    required this.max,
    required this.onChanged,
  });
  final String label;
  final int value;
  final int step;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = Palette.of(context);
    return Row(
      children: [
        Expanded(child: Text(label, style: theme.textTheme.bodyLarge)),
        IconButton(
          onPressed: () => onChanged((value - step).clamp(0, max)),
          icon: const Icon(Icons.remove_circle_outline_rounded),
          color: p.muted,
        ),
        SizedBox(
          width: 46,
          child: Text(
            context.d('$value'),
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall,
          ),
        ),
        IconButton(
          onPressed: () => onChanged((value + step).clamp(0, max)),
          icon: const Icon(Icons.add_circle_outline_rounded),
          color: p.lamp,
        ),
      ],
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric({
    required this.label,
    required this.value,
    this.accent = false,
  });
  final String label;
  final String value;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = Palette.of(context);
    return Column(
      children: [
        Text(value,
            style: theme.textTheme.titleMedium
                ?.copyWith(color: accent ? p.lamp : p.ink)),
        const SizedBox(height: 2),
        Text(label, style: theme.textTheme.bodySmall, textAlign: TextAlign.center),
      ],
    );
  }
}
