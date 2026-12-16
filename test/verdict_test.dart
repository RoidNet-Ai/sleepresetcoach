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

/// The seven nights the store capture uses: lights out just after 23:00, up
/// just after 07:00, latency and waking falling night by night.
const List<(String, String, String, int, int)> _seedNights = [
  ('2026-12-09', '23:40', '06:55', 34, 40),
  ('2026-12-10', '23:30', '06:50', 28, 35),
  ('2026-12-11', '23:20', '07:00', 22, 30),
  ('2026-12-12', '23:15', '07:05', 19, 25),
  ('2026-12-13', '23:10', '07:05', 16, 20),
  ('2026-12-14', '23:10', '07:10', 14, 18),
  ('2026-12-15', '23:05', '07:05', 12, 15),
];

List<SleepNight> _seed() => [
      for (final (date, bed, wake, latency, awake) in _seedNights)
        SleepNight(
          date: date,
          bed: bed,
          wake: wake,
          latency: latency,
          awakeMinutes: awake,
          quality: 3,
        ),
    ];

void main() {
  test('the card, the chip and the trend are the same seven nights', () {
    final nights = _seed();
    final sentence = progressSentence(nights, 35)!;
    final allSeven = (nights.fold<int>(0, (a, n) => a + n.timeAsleep) /
            nights.length)
        .round();
    final recent = sentence.recentMinutes!;
    final earlier = sentence.earlierMinutes!;

    // Printed so the arithmetic can be read, not eyeballed.
    for (final n in nights) {
      // ignore: avoid_print
      print('${n.date}  in bed ${n.timeInBed}m  asleep ${n.timeAsleep}m  '
          'efficiency ${n.efficiency}%');
    }
    // ignore: avoid_print
    print('average of all ${nights.length}: $allSeven m');
    // ignore: avoid_print
    print('first ${sentence.nightsCompared}: $earlier m, '
        'last ${sentence.nightsCompared}: $recent m');

    expect(sentence.key, 'verdictImproving');
    expect(sentence.nightsCompared, 3);
    expect(recent, greaterThan(earlier));
    // The chip averages every night shown, so it has to sit between the two
    // halves. If it ever falls outside them, it is averaging something else.
    expect(allSeven, greaterThan(earlier));
    expect(allSeven, lessThan(recent));
  });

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
