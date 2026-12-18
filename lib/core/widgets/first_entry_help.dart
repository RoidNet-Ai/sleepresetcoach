import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/strings.dart';
import '../state/app_state.dart';

/// First-entry explanation for a non-obvious feature (owner rule
/// 2026-12-15): shown once, in simple language with one concrete example,
/// dismissed with a clear "Got it", and reachable again any time through
/// the "How it works" text button. Returning users are never blocked.
class FirstEntryHelp extends ConsumerStatefulWidget {
  const FirstEntryHelp({
    super.key,
    required this.helpKey,
    required this.titleKey,
    required this.bodyKey,
    this.bodyArgs = const {},
  });

  final String helpKey;
  final String titleKey;
  final String bodyKey;
  final Map<String, String> bodyArgs;

  @override
  ConsumerState<FirstEntryHelp> createState() => _FirstEntryHelpState();
}

class _FirstEntryHelpState extends ConsumerState<FirstEntryHelp> {
  bool _asked = false;

  Future<void> _show() async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(context.tr(widget.titleKey)),
        content: SingleChildScrollView(
          child: Text(
            context.tr(widget.bodyKey, widget.bodyArgs),
            style: Theme.of(dialogContext).textTheme.bodyLarge,
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(context.tr('gotIt')),
          ),
        ],
      ),
    );
    await ref.read(sleepProvider.notifier).markHelpSeen(widget.helpKey);
  }

  @override
  Widget build(BuildContext context) {
    final seen = ref.watch(sleepProvider).seenHelp.contains(widget.helpKey);
    if (!seen && !_asked) {
      _asked = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _show();
      });
    }
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton(
        onPressed: _show,
        child: Text(context.tr('howItWorks')),
      ),
    );
  }
}
