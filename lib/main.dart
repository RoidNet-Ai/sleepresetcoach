import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'core/state/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  // No rating request at launch (owner rule 2026-12-18): the prompt
  // fires only after a value moment, see core/review_prompt.dart.
  // Ads (consent, ATT, SDK) start from the app shell after onboarding and
  // the health note, never over the first run and never for Pro users.
  runApp(ProviderScope(
    overrides: [prefsProvider.overrideWithValue(prefs)],
    child: const SleepResetApp(),
  ));
}
