import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/sleep.dart';

final prefsProvider = Provider<SharedPreferences>(
    (_) => throw UnimplementedError('override in main()'));

/// Everything the app remembers. The diary and the window are the two things
/// that must survive a reinstall of the screen, so both are stored as JSON.
class SleepState {
  const SleepState({
    this.themeCode = 'system',
    this.localeCode = 'system',
    this.onboarded = false,
    this.disclaimerAccepted = false,
    this.paywallShown = false,
    this.wakeAnchor = '07:00',
    this.windowMinutes = 0,
    this.nights = const <SleepNight>[],
    this.readLessons = const <int>[],
    this.rewardedExtra = 0,
    this.windSteps = const <int>[],
    this.thoughts = const <Map<String, String>>[],
    this.windowHistory = const <Map<String, dynamic>>[],
    this.seenHelp = const <String>[],
  });

  final String themeCode; // system | light | dark
  final String localeCode; // system | en | ar
  final bool onboarded;
  final bool disclaimerAccepted;
  final bool paywallShown;

  /// The fixed wake time. The window is measured backwards from here.
  final String wakeAnchor;

  /// The current sleep window, in minutes. Zero means not set up yet.
  final int windowMinutes;

  final List<SleepNight> nights;
  final List<int> readLessons;
  final int rewardedExtra;
  final List<int> windSteps;
  final List<Map<String, String>> thoughts;
  final List<Map<String, dynamic>> windowHistory;

  /// First-entry explanations already shown (owner rule 2026-12-15):
  /// each non-obvious feature explains itself once, then stays quiet.
  final List<String> seenHelp;

  bool get hasWindow => windowMinutes > 0;

  /// The bedtime the window prescribes for the anchor wake time.
  String get bedtimeClock {
    final anchor = clockToMinutes(wakeAnchor) ?? 7 * 60;
    return minutesToClock(bedtimeMinutes(anchor, windowMinutes));
  }

  SleepNight? get lastNight => nights.isEmpty ? null : nights.last;

  /// The last seven nights, oldest first.
  List<SleepNight> get lastSeven {
    if (nights.length <= 7) return nights;
    return nights.sublist(nights.length - 7);
  }

  WeekReview get review => WeekReview.fromNights(lastSeven);

  bool loggedOn(String date) => nights.any((n) => n.date == date);

  SleepState copyWith({
    String? themeCode,
    String? localeCode,
    bool? onboarded,
    bool? disclaimerAccepted,
    bool? paywallShown,
    String? wakeAnchor,
    int? windowMinutes,
    List<SleepNight>? nights,
    List<int>? readLessons,
    int? rewardedExtra,
    List<int>? windSteps,
    List<Map<String, String>>? thoughts,
    List<Map<String, dynamic>>? windowHistory,
    List<String>? seenHelp,
  }) =>
      SleepState(
        themeCode: themeCode ?? this.themeCode,
        localeCode: localeCode ?? this.localeCode,
        onboarded: onboarded ?? this.onboarded,
        disclaimerAccepted: disclaimerAccepted ?? this.disclaimerAccepted,
        paywallShown: paywallShown ?? this.paywallShown,
        wakeAnchor: wakeAnchor ?? this.wakeAnchor,
        windowMinutes: windowMinutes ?? this.windowMinutes,
        nights: nights ?? this.nights,
        readLessons: readLessons ?? this.readLessons,
        rewardedExtra: rewardedExtra ?? this.rewardedExtra,
        windSteps: windSteps ?? this.windSteps,
        thoughts: thoughts ?? this.thoughts,
        windowHistory: windowHistory ?? this.windowHistory,
        seenHelp: seenHelp ?? this.seenHelp,
      );

  Map<String, dynamic> toJson() => {
        'themeCode': themeCode,
        'localeCode': localeCode,
        'onboarded': onboarded,
        'disclaimerAccepted': disclaimerAccepted,
        'paywallShown': paywallShown,
        'wakeAnchor': wakeAnchor,
        'windowMinutes': windowMinutes,
        'nights': nights.map((n) => n.toJson()).toList(),
        'readLessons': readLessons,
        'rewardedExtra': rewardedExtra,
        'windSteps': windSteps,
        'thoughts': thoughts,
        'windowHistory': windowHistory,
        'seenHelp': seenHelp,
      };

  static SleepState fromJson(Map<String, dynamic> j) => SleepState(
        themeCode: j['themeCode'] as String? ?? 'system',
        localeCode: j['localeCode'] as String? ?? 'system',
        onboarded: j['onboarded'] as bool? ?? false,
        disclaimerAccepted: j['disclaimerAccepted'] as bool? ?? false,
        paywallShown: j['paywallShown'] as bool? ?? false,
        wakeAnchor: j['wakeAnchor'] as String? ?? '07:00',
        windowMinutes: (j['windowMinutes'] as num?)?.toInt() ?? 0,
        nights: ((j['nights'] as List?) ?? const [])
            .map((e) => SleepNight.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
        readLessons: ((j['readLessons'] as List?) ?? const [])
            .map((e) => (e as num).toInt())
            .toList(),
        rewardedExtra: (j['rewardedExtra'] as num?)?.toInt() ?? 0,
        windSteps: ((j['windSteps'] as List?) ?? const [])
            .map((e) => (e as num).toInt())
            .toList(),
        thoughts: ((j['thoughts'] as List?) ?? const [])
            .map((e) => Map<String, String>.from(e as Map))
            .toList(),
        windowHistory: ((j['windowHistory'] as List?) ?? const [])
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList(),
        seenHelp: ((j['seenHelp'] as List?) ?? const [])
            .map((e) => e.toString())
            .toList(),
      );
}

class SleepNotifier extends Notifier<SleepState> {
  static const _key = 'sleepreset_state_v1';

  @override
  SleepState build() {
    final prefs = ref.watch(prefsProvider);
    final raw = prefs.getString(_key);
    if (raw == null) return const SleepState();
    try {
      return SleepState.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } catch (_) {
      return const SleepState();
    }
  }

  Future<void> _save() async {
    await ref.read(prefsProvider).setString(_key, jsonEncode(state.toJson()));
  }

  Future<void> setTheme(String code) async {
    state = state.copyWith(themeCode: code);
    await _save();
  }

  Future<void> setLocale(String code) async {
    state = state.copyWith(localeCode: code);
    await _save();
  }

  Future<void> setOnboarded() async {
    state = state.copyWith(onboarded: true);
    await _save();
  }

  Future<void> acceptDisclaimer() async {
    state = state.copyWith(disclaimerAccepted: true);
    await _save();
  }

  Future<void> markPaywallShown() async {
    state = state.copyWith(paywallShown: true);
    await _save();
  }

  /// The intake: a wake time and a first window, and the change is recorded so
  /// the review can show where the window started.
  Future<void> setupWindow({
    required String wakeAnchor,
    required int windowMinutes,
    required String today,
  }) async {
    final history = List<Map<String, dynamic>>.from(state.windowHistory)
      ..add({'date': today, 'minutes': windowMinutes, 'why': 'start'});
    state = state.copyWith(
      wakeAnchor: wakeAnchor,
      windowMinutes: windowMinutes,
      windowHistory: history,
    );
    await _save();
  }

  Future<void> setWindow(int minutes, {required String today, required String why}) async {
    final clamped = minutes < 300 ? 300 : (minutes > 570 ? 570 : minutes);
    final history = List<Map<String, dynamic>>.from(state.windowHistory)
      ..add({'date': today, 'minutes': clamped, 'why': why});
    state = state.copyWith(windowMinutes: clamped, windowHistory: history);
    await _save();
  }

  Future<void> setWakeAnchor(String hhmm) async {
    state = state.copyWith(wakeAnchor: hhmm);
    await _save();
  }

  /// One night per date: saving the same date again replaces it, so a typo is
  /// fixable without a second row.
  Future<void> saveNight(SleepNight night) async {
    final list = List<SleepNight>.from(state.nights)
      ..removeWhere((n) => n.date == night.date)
      ..add(night);
    list.sort((a, b) => a.date.compareTo(b.date));
    state = state.copyWith(nights: list);
    await _save();
  }

  Future<void> removeNight(String date) async {
    final list = List<SleepNight>.from(state.nights)
      ..removeWhere((n) => n.date == date);
    state = state.copyWith(nights: list);
    await _save();
  }

  Future<void> markLessonRead(int index) async {
    if (state.readLessons.contains(index)) return;
    final list = List<int>.from(state.readLessons)..add(index);
    state = state.copyWith(readLessons: list);
    await _save();
  }

  /// A rewarded ad earned one more lesson.
  Future<void> addRewardedLesson() async {
    state = state.copyWith(rewardedExtra: state.rewardedExtra + 1);
    await _save();
  }

  Future<void> toggleWindStep(int index) async {
    final list = List<int>.from(state.windSteps);
    if (list.contains(index)) {
      list.remove(index);
    } else {
      list.add(index);
    }
    list.sort();
    state = state.copyWith(windSteps: list);
    await _save();
  }

  Future<void> addThought(Map<String, String> thought) async {
    final list = List<Map<String, String>>.from(state.thoughts)..add(thought);
    state = state.copyWith(thoughts: list);
    await _save();
  }

  /// Edit preserves the record's place; only its fields change.
  Future<void> updateThought(int index, Map<String, String> thought) async {
    if (index < 0 || index >= state.thoughts.length) return;
    final list = List<Map<String, String>>.from(state.thoughts);
    list[index] = thought;
    state = state.copyWith(thoughts: list);
    await _save();
  }

  /// Delete removes exactly one record and nothing else.
  Future<void> removeThought(int index) async {
    if (index < 0 || index >= state.thoughts.length) return;
    final list = List<Map<String, String>>.from(state.thoughts)
      ..removeAt(index);
    state = state.copyWith(thoughts: list);
    await _save();
  }

  Future<void> markHelpSeen(String key) async {
    if (state.seenHelp.contains(key)) return;
    state = state.copyWith(seenHelp: [...state.seenHelp, key]);
    await _save();
  }

  Future<void> resetAll() async {
    // The once-only paywall flag and earned rewarded lessons survive a reset:
    // resetting the diary must not re-show the paywall or take back a lesson
    // the user already watched an ad for.
    state = SleepState(
      paywallShown: state.paywallShown,
      rewardedExtra: state.rewardedExtra,
      seenHelp: state.seenHelp,
    );
    await _save();
  }
}

final sleepProvider =
    NotifierProvider<SleepNotifier, SleepState>(SleepNotifier.new);

/// Today's date as yyyy-MM-dd, the key every night is stored under.
String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
