// Capture test: renders the app's own screens with the real widget tree and
// writes them to fastlane/screenshots/<locale>/raw/. The store frames in
// store/make_art.py paste these PNGs, so the art can never drift from the UI.
//
//   flutter test test/capture_screens_test.dart
import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sleepresetcoach/core/l10n/dates.dart';
import 'package:sleepresetcoach/core/state/app_state.dart';
import 'package:sleepresetcoach/core/theme/app_theme.dart';
import 'package:sleepresetcoach/features/about/disclaimer_page.dart';
import 'package:sleepresetcoach/features/diary/diary_page.dart';
import 'package:sleepresetcoach/features/home/home_page.dart';
import 'package:sleepresetcoach/features/lesson/lesson_page.dart';
import 'package:sleepresetcoach/features/onboarding/onboarding_page.dart';
import 'package:sleepresetcoach/features/program/facts_page.dart';
import 'package:sleepresetcoach/features/awake/awake_page.dart';
import 'package:sleepresetcoach/features/tools/caffeine_page.dart';
import 'package:sleepresetcoach/features/tools/sleep_visit_page.dart';
import 'package:sleepresetcoach/features/tools/thoughts_page.dart';
import 'package:sleepresetcoach/features/program/program_page.dart';
import 'package:sleepresetcoach/features/progress/progress_page.dart';
import 'package:sleepresetcoach/features/review/review_page.dart';
import 'package:sleepresetcoach/features/settings/settings_page.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const double _width = 1080;
const double _height = 2290;

/// A run can be pointed at the light theme and at another folder, so the same
/// widget tree proves both themes. Defaults are the dark store frames.
final String _shotDir = Platform.environment['SHOT_DIR'] ?? 'fastlane/screenshots';
final String _shotTheme = Platform.environment['SHOT_THEME'] ?? 'dark';
final Brightness _brightness =
    _shotTheme == 'light' ? Brightness.light : Brightness.dark;

/// A used app, so the screens show real content instead of empty states.
String _seed() => jsonEncode({
      'themeCode': _shotTheme,
      'localeCode': 'system',
      'onboarded': true,
      'disclaimerAccepted': true,
      'paywallShown': true,
      // A believable week on the programme: lights out just after 23:00, up
      // just after 07:00, latency and waking falling night by night.
      'wakeAnchor': '07:05',
      'windowMinutes': 480,
      'nights': [{"date": "2026-12-09", "bed": "23:40", "wake": "06:55", "latency": 34, "awakeMinutes": 40, "quality": 2, "napMinutes": 0}, {"date": "2026-12-10", "bed": "23:30", "wake": "06:50", "latency": 28, "awakeMinutes": 35, "quality": 3, "napMinutes": 0}, {"date": "2026-12-11", "bed": "23:20", "wake": "07:00", "latency": 22, "awakeMinutes": 30, "quality": 3, "napMinutes": 0}, {"date": "2026-12-12", "bed": "23:15", "wake": "07:05", "latency": 19, "awakeMinutes": 25, "quality": 4, "napMinutes": 0}, {"date": "2026-12-13", "bed": "23:10", "wake": "07:05", "latency": 16, "awakeMinutes": 20, "quality": 4, "napMinutes": 0}, {"date": "2026-12-14", "bed": "23:10", "wake": "07:10", "latency": 14, "awakeMinutes": 18, "quality": 4, "napMinutes": 0}, {"date": "2026-12-15", "bed": "23:05", "wake": "07:05", "latency": 12, "awakeMinutes": 15, "quality": 5, "napMinutes": 0}],
      'readLessons': [1, 2, 3, 4],
      'rewardedExtra': 0,
      'windSteps': [1, 3],
      'thoughts': [],
      'windowHistory': [],
      // Captures show the screens, not first-entry explanation dialogs.
      'seenHelp': ['diary', 'program', 'thoughts'],
    });

/// Material icons are not in the test bundle, so a capture without this draws
/// empty squares where every icon should be. The font ships with the SDK.
Future<void> _loadIconFont() async {
  var dir = Directory(Platform.resolvedExecutable).parent;
  while (dir.path != dir.parent.path) {
    final file = File(
        '${dir.path}/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
    if (file.existsSync()) {
      final loader = FontLoader('MaterialIcons')
        ..addFont(Future.value(ByteData.sublistView(file.readAsBytesSync())));
      await loader.load();
      return;
    }
    dir = dir.parent;
  }
  // Walking off the top of the tree without finding the font used to mean the
  // capture carried on and drew an empty box where every icon should be, and
  // passed. The frames are the product, so this is an error.
  throw StateError(
      'MaterialIcons font not found above ${Platform.resolvedExecutable}');
}

Future<void> _loadFonts() async {
  const families = {
    // The display face is variable, so one file carries every weight.
    'Fraunces': ['assets/fonts/fraunces/Fraunces.ttf'],
    'Noto Sans': [
      'assets/fonts/noto/NotoSans-Regular.ttf',
      'assets/fonts/noto/NotoSans-Bold.ttf',
    ],
    'Almarai': [
      'assets/fonts/almarai/Almarai-Regular.ttf',
      'assets/fonts/almarai/Almarai-Bold.ttf',
      'assets/fonts/almarai/Almarai-ExtraBold.ttf',
    ],
  };
  for (final entry in families.entries) {
    final loader = FontLoader(entry.key);
    for (final path in entry.value) {
      loader.addFont(rootBundle.load(path));
    }
    await loader.load();
    _expectFaceLoaded(entry.key);
  }
}

/// A face that did not load draws blocks where the words should be, and every
/// frame still passes: the capture reports a full set of unreadable pictures.
/// The icon font already fails loudly; the text faces get the same treatment by
/// measuring a string in the family against a family that cannot exist. A face
/// that resolved measures its own width, a missing one measures the fallback.
void _expectFaceLoaded(String family) {
  double width(String f) =>
      (TextPainter(
        text: TextSpan(
          text: 'Bedtime 11:05 PM',
          style: TextStyle(fontFamily: f, fontSize: 32),
        ),
        textDirection: TextDirection.ltr,
      )..layout())
          .width;
  final real = width(family);
  final missing = width('NoSuchFaceAtAll');
  if ((real - missing).abs() < 1) {
    throw StateError('the "$family" face did not load: text in it measures '
        '${real.toStringAsFixed(1)}px, the same as a family that does not '
        'exist (${missing.toStringAsFixed(1)}px), so every frame would show '
        'blocks instead of words');
  }
}

Future<void> _capture(
  WidgetTester tester, {
  required String path,
  required bool arabic,
  required Widget page,
}) async {
  final key = GlobalKey();
  final prefs = await SharedPreferences.getInstance();
  tester.view.physicalSize = const Size(_width, _height);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [prefsProvider.overrideWithValue(prefs)],
      child: RepaintBoundary(
        key: key,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.build(_brightness, arabic: arabic),
          locale: Locale(arabic ? 'ar' : 'en'),
          supportedLocales: const [Locale('en'), Locale('ar')],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: page,
        ),
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 200));
  await tester.pump(const Duration(milliseconds: 600));

  final boundary =
      tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
  final file = File(path);
  await tester.runAsync(() async {
    final image = await boundary.toImage(pixelRatio: 3.0);
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    expect(bytes, isNotNull);
    final rendered = bytes!.buffer.asUint8List();
    // A plain test run must never re-baseline a tracked frame. Writing here by
    // default meant anyone who ran the suite silently refreshed the set, so the
    // committed frames could not be trusted as a baseline.
    if (Platform.environment['SHOT_WRITE'] == '1') {
      file.parent.createSync(recursive: true);
      file.writeAsBytesSync(rendered);
    } else if (!file.existsSync()) {
      fail('$path is missing. Create the set deliberately with: '
          'SHOT_WRITE=1 flutter test test/capture_screens_test.dart');
    } else if (!_sameBytes(file.readAsBytesSync(), rendered)) {
      fail('$path no longer matches the app. If the frame should change, '
          're-shoot it deliberately with: '
          'SHOT_WRITE=1 flutter test test/capture_screens_test.dart');
    }
    image.dispose();
  });
  expect(file.lengthSync(), greaterThan(20000), reason: path);
}

/// Byte-for-byte comparison, so a run that changes nothing writes nothing.
bool _sameBytes(List<int> a, List<int> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await _loadIconFont();
    await _loadFonts();
  });

  testWidgets('the frames and their clock times come from one source', (tester) async {
    // Printed with the frames: if a fixed format creeps back in, it shows here
    // and in the PNGs in the same run.
    for (final arabic in [false, true]) {
      final labels = ['23:05', '07:05', '00:00', '12:00']
          .map((t) => clockLabel(t, arabic: arabic))
          .join('   ');
      // ignore: avoid_print
      print('${arabic ? 'ar-SA' : 'en-US'} clocks: $labels');
      for (final t in ['23:05', '07:05', '00:00', '12:00']) {
        final label = clockLabel(t, arabic: arabic);
        expect(RegExp(r'^\d{1,2}:\d{2} (AM|PM|ص|م)$').hasMatch(label), isTrue,
            reason: '$t rendered as "$label"');
      }
    }
  });

  for (final arabic in [false, true]) {
    final loc = arabic ? 'ar-SA' : 'en-US';
    final screens = <(String, Widget Function())>[
      ('01', () => const HomePage()),
      ('02', () => const DiaryPage()),
      ('03', () => const ReviewPage()),
      ('04', () => const ProgramPage()),
      ('05', () => const OnboardingPage()),
      ('06', () => const LessonPage(index: 6)),
      ('07', () => const ProgressPage()),
      ('08', () => const SettingsPage()),
      ('09', () => const DisclaimerPage()),
      ('10', () => const FactsPage()),
      ('11', () => const AwakePage()),
      ('12', () => const CaffeinePage()),
      ('13', () => const ThoughtsPage()),
      ('14', () => const SleepVisitPage()),
    ];

    for (final (index, build) in screens) {
      testWidgets('capture $loc $index', (tester) async {
        SharedPreferences.setMockInitialValues({
          'sleepreset_state_v1': _seed(),
        });
        await _capture(
          tester,
          path: '$_shotDir/$loc/raw/$index.png',
          arabic: arabic,
          page: build(),
        );
      });
    }
  }
}
