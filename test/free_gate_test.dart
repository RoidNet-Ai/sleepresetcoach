import 'package:flutter_test/flutter_test.dart';
import 'package:sleepresetcoach/core/billing/gating.dart';
import 'package:sleepresetcoach/core/data/lessons.dart';

/// The programme screen passes each lesson's 0-based position into the gate,
/// because the gate tests `index < open`. Keeping the screen's arithmetic here
/// means an off-by-one fails the suite instead of quietly taking one lesson
/// away from every free user while the listing still promises twenty-eight.
bool _openOnScreen(int oneBasedIndex, {bool pro = false, int rewardedExtra = 0}) =>
    isLessonUnlocked(oneBasedIndex - 1, lessonCount,
        pro: pro, rewardedExtra: rewardedExtra);

void main() {
  group('the free tier as the programme screen applies it', () {
    test('exactly twenty-eight of the seventy-eight lessons are free', () {
      expect(lessonCount, 78, reason: 'the programme changed; recheck the listing');
      final open = lessons.where((l) => _openOnScreen(l.index)).length;
      expect(open, 28, reason: '35% of 78, rounded up');
    });

    test('the free run is the first twenty-eight, not twenty-seven', () {
      expect(_openOnScreen(1), true);
      expect(_openOnScreen(28), true, reason: 'lesson 28 is the last free one');
      expect(_openOnScreen(29), false, reason: 'lesson 29 is the first paid one');
    });

    test('a rewarded ad opens one more, pro opens all of them', () {
      final withAd = lessons.where((l) => _openOnScreen(l.index, rewardedExtra: 1)).length;
      expect(withAd, 29);
      final withPro = lessons.where((l) => _openOnScreen(l.index, pro: true)).length;
      expect(withPro, 78);
    });
  });
}
