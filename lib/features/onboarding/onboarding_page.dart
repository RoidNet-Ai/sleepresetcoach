import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/art/figures.dart';
import '../../core/art/scene_art.dart';
import '../../core/data/counts.dart';
import '../../core/l10n/strings.dart';
import '../../core/models/sleep.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';

/// First run: what the programme is, then the four answers that build the first
/// sleep window, then the window drawn as a dial. No sign-up, no email, and
/// nothing leaves the device.
class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  int _step = 0;
  TimeOfDay _wake = const TimeOfDay(hour: 7, minute: 0);
  TimeOfDay _bed = const TimeOfDay(hour: 23, minute: 0);
  double _latency = 30;
  double _awake = 45;

  int get _wakeMinutes => _wake.hour * 60 + _wake.minute;
  int get _bedMinutes => _bed.hour * 60 + _bed.minute;

  int get _timeInBed {
    var span = _wakeMinutes - _bedMinutes;
    if (span <= 0) span += 24 * 60;
    return span;
  }

  int get _timeAsleep {
    final t = _timeInBed - _latency.round() - _awake.round();
    return t < 0 ? 0 : t;
  }

  int get _window => startingWindowMinutes(_timeAsleep);
  String get _windowBed => minutesToClock(bedtimeMinutes(_wakeMinutes, _window));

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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final p = Palette.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 0),
              child: Row(
                children: [
                  for (var i = 0; i < 3; i++)
                    Container(
                      width: i == _step ? 22 : 7,
                      height: 7,
                      margin: const EdgeInsetsDirectional.only(end: 6),
                      decoration: BoxDecoration(
                        color: i == _step
                            ? p.lamp
                            : i < _step
                                ? p.lamp.withValues(alpha: 0.4)
                                : p.line,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  const Spacer(),
                  if (_step < 2)
                    TextButton(
                      onPressed: _submit,
                      child: Text(context.tr('next')),
                    ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                // The action sits outside the scroll view, so the body keeps clear of it.
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 120),
                children: switch (_step) {
                  0 => _welcome(theme, ar),
                  1 => _intake(theme, ar),
                  _ => _result(theme, ar),
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: Column(
                children: [
                  FilledButton(
                    onPressed: _submit,
                    child: Text(context.tr(_step == 2
                        ? 'intakeStart'
                        : _step == 1
                            ? 'intakeSeeWindow'
                            : 'continue')),
                  ),
                  if (_step > 0)
                    TextButton(
                      onPressed: () => setState(() => _step -= 1),
                      child: Text(context.tr('back')),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (_step < 2) {
      setState(() => _step += 1);
      return;
    }
    final notifier = ref.read(sleepProvider.notifier);
    await notifier.setupWindow(
      wakeAnchor: minutesToClock(_wakeMinutes),
      windowMinutes: _window,
      today: dayKey(DateTime.now()),
    );
    await notifier.setOnboarded();
    if (!mounted) return;
    context.go('/disclaimer');
  }

  List<Widget> _welcome(ThemeData theme, bool ar) => [
        const SceneArt(scene: Scene.moonrise, height: 172),
        const SizedBox(height: 16),
        Text(
          context.tr('welcomeTitle'),
          style: AppTheme.display(34, arabic: ar, height: 1.1),
        ),
        const SizedBox(height: 10),
        Text(context.tr('welcomeSub', copyCounts),
            style: theme.textTheme.bodyMedium),
        const SizedBox(height: 16),
        for (final k in const ['welcomeB1', 'welcomeB2', 'welcomeB3'])
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SceneMark(
                  scene: k == 'welcomeB1'
                      ? Scene.windowNight
                      : k == 'welcomeB2'
                          ? Scene.calendar
                          : Scene.clockThree,
                  size: 40,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(context.tr(k, copyCounts),
                      style: theme.textTheme.bodyLarge),
                ),
              ],
            ),
          ),
      ];

  List<Widget> _intake(ThemeData theme, bool ar) => [
        const SceneArt(scene: Scene.nightstand, height: 150),
        const SizedBox(height: 18),
        Text(context.tr('intakeTitle'),
            style: AppTheme.display(28, arabic: ar, height: 1.15)),
        const SizedBox(height: 8),
        Text(context.tr('intakeSub'), style: theme.textTheme.bodyMedium),
        const SizedBox(height: 18),
        Card(
          child: Column(
            children: [
              _timeTile(
                theme,
                label: context.tr('intakeWake'),
                value: minutesToClock(_wakeMinutes),
                onTap: () => _pickTime(true),
              ),
              const Divider(height: 1),
              _timeTile(
                theme,
                label: context.tr('intakeBed'),
                value: minutesToClock(_bedMinutes),
                onTap: () => _pickTime(false),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${context.tr('intakeLatency')} · '
                  '${context.d('${_latency.round()}')}',
                  style: theme.textTheme.titleSmall,
                ),
                Slider(
                  value: _latency,
                  min: 0,
                  max: 180,
                  divisions: 36,
                  onChanged: (v) => setState(() => _latency = v),
                ),
                Text(
                  '${context.tr('intakeAwake')} · '
                  '${context.d('${_awake.round()}')}',
                  style: theme.textTheme.titleSmall,
                ),
                Slider(
                  value: _awake,
                  min: 0,
                  max: 240,
                  divisions: 48,
                  onChanged: (v) => setState(() => _awake = v),
                ),
              ],
            ),
          ),
        ),
      ];

  List<Widget> _result(ThemeData theme, bool ar) => [
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              const SceneArt(scene: Scene.dawn, height: 140, radius: 0),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 16, 18, 6),
                child: Text(
                  context.tr('intakeResultTitle'),
                  style: AppTheme.display(26, arabic: ar, height: 1.15),
                ),
              ),
              WindowDial(
                bedMinutes: _wakeMinutes - _window,
                windowMinutes: _window,
                height: 180,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${context.clock(_windowBed)} – ${context.clock(minutesToClock(_wakeMinutes))} · ${context.duration(_window)}',
                      style: AppTheme.display(20, arabic: ar, color: Palette.of(context).lamp),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      context.tr('intakeResultBody', {
                        'tib': context.duration(_timeInBed),
                        'tst': context.duration(_timeAsleep),
                        'win': context.duration(_window),
                        'bed': _windowBed,
                        'wake': minutesToClock(_wakeMinutes),
                      }),
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ];

  Widget _timeTile(
    ThemeData theme, {
    required String label,
    required String value,
    required VoidCallback onTap,
  }) =>
      ListTile(
        onTap: onTap,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        title: Text(label, style: theme.textTheme.bodyLarge),
        trailing: Text(
          context.clock(value),
          style: AppTheme.display(
            22,
            arabic: Localizations.localeOf(context).languageCode == 'ar',
            color: Palette.of(context).lamp,
          ),
        ),
      );
}
