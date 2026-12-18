import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads/fullscreen_ads.dart';
import '../../core/art/scene_art.dart';
import '../../core/l10n/dates.dart';
import '../../core/l10n/strings.dart';
import '../../core/models/sleep.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/first_entry_help.dart';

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

  /// The night being edited, if any. Saving replaces exactly that night.
  String? _editingDate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = Palette.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    final state = ref.watch(sleepProvider);
    final bed = _bed ?? _fromClock(state.bedtimeClock);
    final wake = _wake ?? _fromClock(state.wakeAnchor);
    final night = SleepNight(
      date: _editingDate ?? dayKey(DateTime.now()),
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
          const FirstEntryHelp(
            helpKey: 'diary',
            titleKey: 'diaryHelpTitle',
            bodyKey: 'diaryHelpBody',
          ),
          if (_editingDate != null)
            Text(
              context.tr('diaryEditing', {
                'd': shortDate(_editingDate!, arabic: ar),
              }),
              style: theme.textTheme.bodyMedium?.copyWith(color: p.lamp),
            ),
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
                      final wasEditing = _editingDate != null;
                      await ref.read(sleepProvider.notifier).saveNight(night);
                      if (!mounted) return;
                      setState(() {
                        _saved = true;
                        _editingDate = null;
                      });
                      // Natural break: a saved night (not an edit fix).
                      if (!wasEditing) {
                        FullscreenAds.maybeShowInterstitial();
                      }
                    },
                    child: Text(context.tr('diarySave')),
                  ),
                  if (_editingDate != null)
                    TextButton(
                      onPressed: () => setState(() {
                        _editingDate = null;
                        _bed = null;
                        _wake = null;
                        _saved = false;
                      }),
                      child: Text(context.tr('diaryCancelEdit')),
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
                                shortDate(n.date, arabic: ar),
                                style: theme.textTheme.titleSmall,
                              ),
                              Text(
                                '${context.clock(n.bed)} – ${context.clock(n.wake)}',
                                style: theme.textTheme.bodySmall,
                              ),
                              Text(
                                '${context.duration(n.timeAsleep)} · ${context.d('${n.efficiency}%')}',
                                style: theme.textTheme.bodySmall,
                              ),
                              // Clear text actions (owner rule 2026-12-15),
                              // never icon-only.
                              Row(
                                children: [
                                  TextButton(
                                    onPressed: () => setState(() {
                                      _editingDate = n.date;
                                      _bed = _fromClock(n.bed);
                                      _wake = _fromClock(n.wake);
                                      _latency = n.latency;
                                      _awake = n.awakeMinutes;
                                      _nap = n.napMinutes;
                                      _quality = n.quality;
                                      _saved = false;
                                    }),
                                    child: Text(context.tr('edit')),
                                  ),
                                  TextButton(
                                    onPressed: () =>
                                        _confirmDelete(context, n, ar),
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
                      ],
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }

  /// Delete asks first and names the night; only that night is removed.
  Future<void> _confirmDelete(
      BuildContext context, SleepNight n, bool ar) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('diaryDelete')),
        content: Text(context.tr('diaryDeleteConfirm', {
          'd': shortDate(n.date, arabic: ar),
        })),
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
      if (_editingDate == n.date && mounted) {
        setState(() => _editingDate = null);
      }
      await ref.read(sleepProvider.notifier).removeNight(n.date);
    }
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
