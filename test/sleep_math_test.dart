import 'package:flutter_test/flutter_test.dart';
import 'package:sleepresetcoach/core/billing/gating.dart';
import 'package:sleepresetcoach/core/models/sleep.dart';

void main() {
  group('time in bed and efficiency', () {
    test('a night that crosses midnight is measured correctly', () {
      const night = SleepNight(
        date: '2026-12-16',
        bed: '23:30',
        wake: '07:00',
        latency: 30,
        awakeMinutes: 30,
        quality: 3,
      );
      expect(night.timeInBed, 450);
      expect(night.timeAsleep, 390);
      expect(night.efficiency, 87);
    });

    test('time asleep never goes below zero', () {
      const night = SleepNight(
        date: '2026-12-16',
        bed: '01:00',
        wake: '03:00',
        latency: 180,
        awakeMinutes: 60,
        quality: 1,
      );
      expect(night.timeAsleep, 0);
      expect(night.efficiency, 0);
    });
  });

  group('the window', () {
    test('starts at the sleep a person gets, plus 30 minutes', () {
      expect(startingWindowMinutes(390), 420);
    });

    test('is never below five hours or above eight', () {
      expect(startingWindowMinutes(120), 300);
      expect(startingWindowMinutes(600), 480);
    });

    test('bedtime is measured back from the fixed wake time', () {
      expect(bedtimeMinutes(7 * 60, 420), 0);
      expect(minutesToClock(bedtimeMinutes(7 * 60, 420)), '00:00');
    });
  });

  group('the weekly change', () {
    WeekReview reviewWith(int efficiency, {int nights = 7}) => WeekReview(
          nights: nights,
          averageEfficiency: efficiency,
          averageAsleep: 400,
          averageLatency: 25,
          averageTimeInBed: 450,
        );

    test('90 or better extends the window', () {
      expect(reviewWith(92).changeFor(420), WindowChange.extend);
    });

    test('under 85 shrinks it', () {
      expect(reviewWith(80).changeFor(420), WindowChange.shrink);
    });

    test('between the two holds', () {
      expect(reviewWith(87).changeFor(420), WindowChange.hold);
    });

    test('four nights is not enough to move anything', () {
      expect(reviewWith(95, nights: 4).changeFor(420), WindowChange.hold);
    });

    test('the floor holds at five hours', () {
      expect(reviewWith(70).changeFor(300), WindowChange.hold);
    });
  });

  group('free tier', () {
    test('35% of 21 lessons, rounded up, is 8', () {
      expect(freeStepsFor(21), 8);
      expect(unlockedLessonsFor(21, pro: false, rewardedExtra: 0), 8);
    });

    test('pro unlocks everything, a rewarded ad unlocks one more', () {
      expect(unlockedLessonsFor(21, pro: true, rewardedExtra: 0), 21);
      expect(unlockedLessonsFor(21, pro: false, rewardedExtra: 1), 9);
      expect(isLessonUnlocked(8, 21, pro: false, rewardedExtra: 1), true);
      expect(isLessonUnlocked(9, 21, pro: false, rewardedExtra: 1), false);
    });
  });

  test('average efficiency and the best night come from the nights given', () {
    const nights = [
      SleepNight(
          date: '2026-12-01',
          bed: '23:00',
          wake: '07:00',
          latency: 30,
          awakeMinutes: 30,
          quality: 3),
      SleepNight(
          date: '2026-12-02',
          bed: '23:00',
          wake: '07:00',
          latency: 10,
          awakeMinutes: 10,
          quality: 4),
    ];
    // 420/480 = 88% and 460/480 = 96%.
    expect(averageEfficiency(nights), 92);
    expect(bestNight(nights)?.date, '2026-12-02');
    expect(averageEfficiency(const []), 0);
    expect(bestNight(const []), isNull);
  });

  test('bedtime spread is measured across midnight, not on the clock face', () {
    SleepNight night(String bed) => SleepNight(
        date: '2026-12-01',
        bed: bed,
        wake: '07:00',
        latency: 10,
        awakeMinutes: 10,
        quality: 3);
    expect(bedtimeSpread([night('23:40'), night('00:20')]), 40);
    expect(bedtimeSpread([night('23:00'), night('23:45')]), 45);
    expect(bedtimeSpread([night('22:30'), night('22:30')]), 0);
    expect(bedtimeSpread([night('22:30')]), 0);
  });
}
