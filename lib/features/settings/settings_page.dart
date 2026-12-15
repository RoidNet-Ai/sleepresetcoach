import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/config/app_config.dart';
import '../../core/l10n/strings.dart';
import '../../core/models/sleep.dart';
import '../../core/state/app_state.dart';
import '../../core/widgets/roidnet_settings_section.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  Future<void> _openUrl(String url) async {
    final uri = Uri.parse(url);
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      // No handler available; ignore.
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(sleepProvider);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('settingsTitle'))),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
        children: [
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.brightness_6_outlined),
                  title: Text(context.tr('settingsTheme')),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
                  child: Row(
                    children: [
                      for (final (value, key) in const [
                        ('system', 'themeSystem'),
                        ('light', 'themeLight'),
                        ('dark', 'themeDark'),
                      ]) ...[
                        Expanded(
                          child: ChoiceChip(
                            label: SizedBox(
                              width: double.infinity,
                              child: Text(
                                context.tr(key),
                                maxLines: 1,
                                softWrap: false,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                    fontSize: 15, fontWeight: FontWeight.w700),
                              ),
                            ),
                            selected: state.themeCode == value,
                            showCheckmark: false,
                            onSelected: (_) => ref
                                .read(sleepProvider.notifier)
                                .setTheme(value),
                          ),
                        ),
                        if (value != 'dark') const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.language),
                  title: Text(context.tr('settingsLanguage')),
                  subtitle: DropdownButton<String>(
                    value: state.localeCode,
                    isExpanded: true,
                    underline: const SizedBox.shrink(),
                    items: [
                      DropdownMenuItem(
                          value: 'system',
                          child: Text(context.tr('langSystem'))),
                      const DropdownMenuItem(
                          value: 'en', child: Text('English')),
                      const DropdownMenuItem(
                          value: 'ar', child: Text('العربية')),
                    ],
                    onChanged: (v) {
                      if (v != null) {
                        ref.read(sleepProvider.notifier).setLocale(v);
                      }
                    },
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.bedtime_outlined),
                  title: Text(context.tr('changeWindow')),
                  subtitle: Text(
                    '${context.d(state.bedtimeClock)} - '
                    '${context.d(state.wakeAnchor)} · '
                    '${context.duration(state.windowMinutes)}',
                    style: theme.textTheme.bodyMedium,
                  ),
                  onTap: () => _editWindow(context, ref),
                ),
                ListTile(
                  leading: const Icon(Icons.event_note_outlined),
                  title: Text(context.tr('nightsLogged')),
                  trailing: Text(context.d('${state.nights.length}')),
                ),
                ListTile(
                  leading: const Icon(Icons.menu_book_outlined),
                  title: Text(context.tr('lessonsDone')),
                  trailing: Text(context.d('${state.readLessons.length}')),
                ),
                Builder(
                  builder: (tileContext) => ListTile(
                    leading: const Icon(Icons.share_outlined),
                    title: Text(context.tr('share')),
                    onTap: () {
                      final box =
                          tileContext.findRenderObject() as RenderBox?;
                      SharePlus.instance.share(ShareParams(
                        text: AppConfig.playStoreUrl,
                        sharePositionOrigin: box != null
                            ? box.localToGlobal(Offset.zero) & box.size
                            : null,
                      ));
                    },
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.star_outline),
                  title: Text(context.tr('rate')),
                  onTap: () async {
                    try {
                      final r = InAppReview.instance;
                      if (await r.isAvailable()) {
                        await r.requestReview();
                      } else {
                        await r.openStoreListing(
                            appStoreId: '', microsoftStoreId: '');
                      }
                    } catch (_) {
                      // Store not available yet.
                    }
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.verified_user_outlined),
                  title: Text(context.tr('settingsAbout')),
                  onTap: () => context.push('/disclaimer'),
                ),
                ListTile(
                  leading: const Icon(Icons.privacy_tip_outlined),
                  title: Text(context.tr('privacyPolicy')),
                  onTap: () => _openUrl(AppConfig.privacyPolicyUrl),
                ),
                ListTile(
                  leading: const Icon(Icons.description_outlined),
                  title: Text(context.tr('termsOfUse')),
                  onTap: () => _openUrl(AppConfig.termsOfUseUrl),
                ),
                ListTile(
                  leading: const Icon(Icons.lock_outline),
                  title: Text(context.tr('settingsPrivacy')),
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      title: Text(ctx.tr('settingsPrivacy')),
                      content: Text(ctx.tr('settingsPrivacyBody')),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: Text(ctx.tr('ok'))),
                      ],
                    ),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.delete_forever_outlined),
                  title: Text(context.tr('settingsReset')),
                  onTap: () => showDialog<void>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      content: Text(ctx.tr('settingsResetConfirm')),
                      actions: [
                        TextButton(
                            onPressed: () => Navigator.pop(ctx),
                            child: Text(ctx.tr('cancel'))),
                        FilledButton(
                          onPressed: () async {
                            Navigator.pop(ctx);
                            await ref.read(sleepProvider.notifier).resetAll();
                            if (context.mounted) context.go('/onboarding');
                          },
                          child: Text(ctx.tr('settingsResetYes')),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const RoidnetSettingsSection(
              skip: {'rate', 'share', 'privacy', 'terms'}),
        ],
      ),
    );
  }

  /// The window, set by hand. The review still suggests what its numbers point
  /// to, but a user who knows their own body is not locked out of their own
  /// window.
  Future<void> _editWindow(BuildContext context, WidgetRef ref) async {
    final state = ref.read(sleepProvider);
    var minutes = state.windowMinutes.toDouble();
    var anchor = state.wakeAnchor;
    await showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) {
          final anchorMinutes = clockToMinutes(anchor) ?? 7 * 60;
          final bed = minutesToClock(
              bedtimeMinutes(anchorMinutes, minutes.round()));
          return Padding(
            padding: EdgeInsets.fromLTRB(
                20, 0, 20, MediaQuery.of(sheetContext).viewInsets.bottom + 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.tr('changeWindow'),
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 6),
                Text(context.tr('changeWindowBody'),
                    style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 12),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(context.tr('wakeAt')),
                  trailing: Text(context.d(anchor),
                      style: Theme.of(context).textTheme.titleMedium),
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay(
                          hour: anchorMinutes ~/ 60,
                          minute: anchorMinutes % 60),
                      builder: (context, child) => MediaQuery(
                        data: MediaQuery.of(context)
                            .copyWith(alwaysUse24HourFormat: true),
                        child: child ?? const SizedBox.shrink(),
                      ),
                    );
                    if (picked != null) {
                      setSheetState(() => anchor =
                          minutesToClock(picked.hour * 60 + picked.minute));
                    }
                  },
                ),
                Text(
                  '${context.tr('windowTitle')}: '
                  '${context.duration(minutes.round())} · '
                  '${context.d(bed)}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                Slider(
                  value: minutes,
                  min: 300,
                  max: 570,
                  divisions: 18,
                  label: context.duration(minutes.round()),
                  onChanged: (v) => setSheetState(() => minutes = v),
                ),
                const SizedBox(height: 8),
                FilledButton(
                  onPressed: () async {
                    final notifier = ref.read(sleepProvider.notifier);
                    await notifier.setWakeAnchor(anchor);
                    await notifier.setWindow(
                      minutes.round(),
                      today: dayKey(DateTime.now()),
                      why: 'manual',
                    );
                    if (!sheetContext.mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(context.tr('windowSaved'))),
                    );
                    Navigator.pop(sheetContext);
                  },
                  child: Text(context.tr('save')),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
