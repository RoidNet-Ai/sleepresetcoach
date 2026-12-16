import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/data/counts.dart';
import '../../core/data/facts.dart';
import '../../core/l10n/strings.dart';

/// The whole fact list, in one place. The programme tab shows a handful; this
/// page is where the rest live, so nothing in the data is unreachable.
class FactsPage extends ConsumerWidget {
  const FactsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final ar = Localizations.localeOf(context).languageCode == 'ar';
    return Scaffold(
      appBar: AppBar(title: Text(context.tr('factsTitle'))),
      body: ListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
        itemCount: facts.length + 1,
        itemBuilder: (context, i) {
          if (i == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(context.tr('factsSub', copyCounts),
                  style: theme.textTheme.bodyMedium),
            );
          }
          final fact = facts[i - 1];
          return Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('$i',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(color: theme.colorScheme.primary)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(ar ? fact.ar : fact.en,
                        style: theme.textTheme.bodyMedium),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
