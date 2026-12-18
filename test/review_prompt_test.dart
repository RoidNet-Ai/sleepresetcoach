import 'package:flutter_test/flutter_test.dart';
import 'package:sleepresetcoach/core/review_prompt.dart';

void main() {
  final now = DateTime(2026, 12, 18);

  test('first value moment may ask', () {
    expect(
        ReviewPrompt.eligible(askCount: 0, lastAsk: null, now: now), isTrue);
  });

  test('never again within 90 days', () {
    expect(
        ReviewPrompt.eligible(
            askCount: 1,
            lastAsk: now.subtract(const Duration(days: 89)),
            now: now),
        isFalse);
    expect(
        ReviewPrompt.eligible(
            askCount: 1,
            lastAsk: now.subtract(const Duration(days: 90)),
            now: now),
        isTrue);
  });

  test('not before 3 finished lessons', () {
    expect(
        ReviewPrompt.eligible(
            askCount: 0, lastAsk: null, now: now, finishedLessons: 2),
        isFalse);
  });

  test('hard cap of 3 asks ever', () {
    expect(
        ReviewPrompt.eligible(
            askCount: 3,
            lastAsk: now.subtract(const Duration(days: 365)),
            now: now),
        isFalse);
  });
}
