import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/ads/ad_config.dart';
import '../../core/art/scene_art.dart';
import '../../core/billing/billing.dart';
import '../../core/l10n/strings.dart';
import '../../core/models/sleep.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/roidnet_settings_section.dart';

/// Settings, in the order people change them: language, appearance, the window,
/// then the app itself.
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final p = Palette.of(context);
    final state = ref.watch(sleepProvider);
    final pro = ref.watch(billingProvider).pro;

    return Scaffold(
      appBar: AppBar(title: Text(context.tr('settingsTitle'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 32),
        children: [
          const SceneArt(scene: Scene.lamp, height: 132),
          const SizedBox(height: 16),
          if (!pro)
            Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => context.push('/paywall'),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      SceneMark(scene: Scene.key, size: 54),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(context.tr('paywallTitle'),
                                style: theme.textTheme.titleSmall),
                            const SizedBox(height: 2),
                            Text(context.tr('paywallSub'),
                                style: theme.textTheme.bodySmall),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded, color: p.muted),
                    ],
                  ),
                ),
              ),
            ),
          const SizedBox(height: 14),
          _Section(
            title: context.tr('settingsLanguage'),
            child: Column(
              children: [
                _Choice(
                  label: context.tr('langSystem'),
                  selected: state.localeCode == 'system',
                  onTap: () => ref
                      .read(sleepProvider.notifier)
                      .setLocale('system'),
                ),
                _Choice(
                  label: 'English',
                  selected: state.localeCode == 'en',
                  onTap: () =>
                      ref.read(sleepProvider.notifier).setLocale('en'),
                ),
                _Choice(
                  label: 'العربية',
                  selected: state.localeCode == 'ar',
                  onTap: () =>
                      ref.read(sleepProvider.notifier).setLocale('ar'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _Section(
            title: context.tr('settingsTheme'),
            child: Column(
              children: [
                _Choice(
                  label: context.tr('themeSystem'),
                  selected: state.themeCode == 'system',
                  onTap: () =>
                      ref.read(sleepProvider.notifier).setTheme('system'),
                ),
                _Choice(
                  label: context.tr('themeLight'),
                  selected: state.themeCode == 'light',
                  onTap: () =>
                      ref.read(sleepProvider.notifier).setTheme('light'),
                ),
                _Choice(
                  label: context.tr('themeDark'),
                  selected: state.themeCode == 'dark',
                  onTap: () =>
                      ref.read(sleepProvider.notifier).setTheme('dark'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _Section(
            title: context.tr('windowTitle'),
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.tr('wakeAt'),
                      style: theme.textTheme.bodyLarge),
                  trailing: Text(
                    context.clock(state.wakeAnchor),
                    style: theme.textTheme.titleMedium
                        ?.copyWith(color: p.lamp),
                  ),
                  onTap: () => _pickWake(context, ref, state.wakeAnchor),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.tr('changeWindow'),
                      style: theme.textTheme.bodyLarge),
                  subtitle: Text(context.tr('changeWindowBody'),
                      style: theme.textTheme.bodySmall),
                  trailing: Text(
                    context.duration(state.windowMinutes),
                    style: theme.textTheme.titleMedium
                        ?.copyWith(color: p.lamp),
                  ),
                  onTap: () => _pickWindow(context, ref, state.windowMinutes),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          _Section(
            title: context.tr('settingsAbout'),
            child: Column(
              children: [
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.health_and_safety_outlined),
                  title: Text(context.tr('disclaimerTitle')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/disclaimer'),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: Text(context.tr('settingsPrivacy')),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _privacy(context),
                ),
                const RoidnetSettingsSection(),
              ],
            ),
          ),
          const SizedBox(height: 14),
          TextButton.icon(
            onPressed: () => _reset(context, ref),
            icon: Icon(Icons.restart_alt_rounded, color: p.dawn),
            label: Text(context.tr('settingsReset'),
                style: TextStyle(color: p.dawn)),
          ),
          const _ConsentOptionsTile(),
        ],
      ),
    );
  }

  Future<void> _pickWake(
      BuildContext context, WidgetRef ref, String current) async {
    final minutes = clockToMinutes(current) ?? 7 * 60;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: minutes ~/ 60, minute: minutes % 60),
    );
    if (picked != null) {
      await ref.read(sleepProvider.notifier).setWakeAnchor(
            '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}',
          );
    }
  }

  Future<void> _pickWindow(
      BuildContext context, WidgetRef ref, int current) async {
    var value = current;
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (dialogContext, setState) {
          final ar = Localizations.localeOf(dialogContext).languageCode == 'ar';
          return AlertDialog(
            title: Text(context.tr('changeWindow')),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  context.duration(value),
                  style: AppTheme.display(30, arabic: ar),
                ),
                Slider(
                  value: value.toDouble(),
                  min: 300,
                  max: 570,
                  divisions: 18,
                  onChanged: (v) => setState(() => value = v.round()),
                ),
                Text(context.tr('changeWindowBody'),
                    style: Theme.of(dialogContext).textTheme.bodySmall),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(context.tr('cancel')),
              ),
              FilledButton(
                onPressed: () async {
                  await ref.read(sleepProvider.notifier).setWindow(
                        value,
                        today: dayKey(DateTime.now()),
                        why: 'manual',
                      );
                  if (dialogContext.mounted) Navigator.pop(dialogContext);
                },
                child: Text(context.tr('save')),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _privacy(BuildContext context) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('settingsPrivacy')),
        content: Text(context.tr('settingsPrivacyBody')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(context.tr('close')),
          ),
        ],
      ),
    );
  }

  Future<void> _reset(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr('settingsReset')),
        content: Text(context.tr('settingsResetConfirm')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(context.tr('cancel')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(context.tr('settingsResetYes')),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(sleepProvider.notifier).resetAll();
    }
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title,
                style: AppTheme.display(19, arabic: ar, color: p.ink)),
            const SizedBox(height: 6),
            child,
            const SizedBox(height: 6),
          ],
        ),
      ),
    );
  }
}

class _Choice extends StatelessWidget {
  const _Choice({
    required this.label,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: selected ? p.ink : p.muted,
                    ),
              ),
            ),
            Icon(
              selected
                  ? Icons.radio_button_checked_rounded
                  : Icons.radio_button_unchecked_rounded,
              size: 20,
              color: selected ? p.lamp : p.line,
            ),
          ],
        ),
      ),
    );
  }
}

/// UMP privacy options (ads skill): shown only when ads are configured
/// and the consent SDK says a privacy-options entry is required, so the
/// user can change or withdraw ad consent after first launch.
class _ConsentOptionsTile extends StatefulWidget {
  const _ConsentOptionsTile();

  @override
  State<_ConsentOptionsTile> createState() => _ConsentOptionsTileState();
}

class _ConsentOptionsTileState extends State<_ConsentOptionsTile> {
  bool _required = false;

  @override
  void initState() {
    super.initState();
    if (!AdConfig.isConfigured) return;
    ConsentInformation.instance
        .getPrivacyOptionsRequirementStatus()
        .then((status) {
      if (mounted) {
        setState(() =>
            _required = status == PrivacyOptionsRequirementStatus.required);
      }
    }).catchError((_) {});
  }

  @override
  Widget build(BuildContext context) {
    if (!_required) return const SizedBox.shrink();
    return Card(
      child: ListTile(
        leading: const Icon(Icons.privacy_tip_outlined),
        title: Text(context.tr('consentOptions')),
        subtitle: Text(context.tr('consentOptionsSub')),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () => ConsentForm.showPrivacyOptionsForm((_) {}),
      ),
    );
  }
}
