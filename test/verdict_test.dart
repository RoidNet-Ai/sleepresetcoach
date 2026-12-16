import 'package:flutter_test/flutter_test.dart';
import 'package:sleepresetcoach/core/data/verdict.dart';
import 'package:sleepresetcoach/core/l10n/dates.dart';
import 'package:sleepresetcoach/core/models/sleep.dart';

SleepNight _night(String date, {int latency = 15, int awake = 15}) => SleepNight(
      date: date,
      bed: '23:10',
      wake: '07:10',
      latency: latency,
      awakeMinutes: awake,
      quality: 3,
    );

void main() {
  test('the verdict needs five nights before it says anything', () {
    expect(
      progressVerdict(nights: 4, efficiency: 95, spreadMinutes: 10),
      Verdict.needMore,
    );
  });

  test('low efficiency wins over a steady bedtime', () {
    expect(
      progressVerdict(nights: 7, efficiency: 78, spreadMinutes: 5),
      Verdict.low,
    );
  });

  test('a drifting bedtime is named when the efficiency is fine', () {
    expect(
      progressVerdict(nights: 7, efficiency: 88, spreadMinutes: 75),
      Verdict.drift,
    );
    expect(
      progressVerdict(nights: 7, efficiency: 88, spreadMinutes: 20),
      Verdict.steady,
    );
  });

  test('steadiness bands follow the thirty-minute rule in the copy', () {
    expect(steadiness(12), Steadiness.steady);
    expect(steadiness(38), Steadiness.close);
    expect(steadiness(90), Steadiness.unsteady);
  });

  test('the improving sentence cites the two averages it compares', () {
    final rising = [
      for (var i = 0; i < 3; i++) _night('2026-12-0${i + 1}', latency: 60, awake: 60),
      for (var i = 0; i < 3; i++) _night('2026-12-1${i + 1}', latency: 10, awake: 10),
    ];
    final sentence = progressSentence(rising, 20);
    expect(sentence?.key, 'verdictImproving');
    expect(sentence?.nightsCompared, 3);
    expect(sentence!.recentMinutes! > sentence.earlierMinutes!, isTrue);
  });

  test('improving compares the two halves of the nights, not two nights', () {
    final rising = [
      for (var i = 0; i < 4; i++) _night('2026-12-0${i + 1}', latency: 60, awake: 60),
      for (var i = 0; i < 4; i++) _night('2026-12-1${i + 1}', latency: 10, awake: 10),
    ];
    expect(improving(rising), isTrue);
    expect(improving(rising.sublist(0, 4)), isNull);
  });

  test('a stored date is read as a person says it', () {
    expect(shortDate('2026-12-15', arabic: false), 'Tue 15 Dec');
    expect(shortDate('2026-12-15', arabic: true), 'الثلاثاء 15 ديسمبر');
    expect(shortDate('not-a-date', arabic: false), 'not-a-date');
  });
}
