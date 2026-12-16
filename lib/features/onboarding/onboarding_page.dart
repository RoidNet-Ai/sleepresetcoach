import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/l10n/strings.dart';
import '../../core/data/counts.dart';
import '../../core/models/sleep.dart';
import '../../core/state/app_state.dart';

/// First run: what the programme is, then the four answers that build the
/// first sleep window. No sign-up, no email, nothing leaves the device.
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
  String get _windowBed =>
      minutesToClock(bedtimeMinutes(_wakeMinutes, _window));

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
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
                children: _step == 0
                    ? _welcome(theme)
                    : _intake(theme),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
              child: FilledButton(
                onPressed: _submit,
                child: Text(context.tr(
                    _step == 0 ? 'onboardingDone' : 'intakeStart')),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (_step == 0) {
      setState(() => _step = 1);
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

  List<Widget> _welcome(ThemeData theme) => [
        Icon(Icons.nightlight_round,
            size: 72, color: theme.colorScheme.primary),
        const SizedBox(height: 24),
        Text(context.tr('welcomeTitle'), style: theme.textTheme.headlineMedium),
        const SizedBox(height: 12),
        Text(context.tr('welcomeSub'), style: theme.textTheme.bodyLarge),
        const SizedBox(height: 28),
        for (final k in const ['welcomeB1', 'welcomeB2', 'welcomeB3'])
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Icons.check_circle,
                    color: theme.colorScheme.primary, size: 28),
                const SizedBox(width: 12),
                Expanded(
                    child:
                        Text(context.tr(k, copyCounts), style: theme.textTheme.bodyLarge)),
              ],
            ),
          ),
      ];

  List<Widget> _intake(ThemeData theme) => [
        Text(context.tr('intakeTitle'), style: theme.textTheme.headlineMedium),
        const SizedBox(height: 10),
        Text(context.tr('intakeSub'), style: theme.textTheme.bodyLarge),
        const SizedBox(height: 20),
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
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${context.tr('intakeLatency')}: '
                  '${context.d(_latency.round().toString())}',
                  style: theme.textTheme.titleMedium,
                ),
                Slider(
                  value: _latency,
                  min: 0,
                  max: 180,
                  divisions: 36,
                  label: context.d('${_latency.round()}'),
                  onChanged: (v) => setState(() => _latency = v),
                ),
                Text(
                  '${context.tr('intakeAwake')}: '
                  '${context.d(_awake.round().toString())}',
                  style: theme.textTheme.titleMedium,
                ),
                Slider(
                  value: _awake,
                  min: 0,
                  max: 240,
                  divisions: 48,
                  label: context.d('${_awake.round()}'),
                  onChanged: (v) => setState(() => _awake = v),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.tr('intakeResultTitle'),
                    style: theme.textTheme.titleLarge),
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
        title: Text(label, style: theme.textTheme.titleMedium),
        trailing: Text(
          context.d(value),
          style: theme.textTheme.headlineSmall
              ?.copyWith(color: theme.colorScheme.primary),
        ),
      );
}
