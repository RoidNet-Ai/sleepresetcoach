// Depth is a number here, and every number is read from the data.
//
// A lesson that lost its Arabic, a stage that quietly dropped a lesson, or a
// fact with an empty sentence is the kind of gap a reader finds and a test
// should. Nothing in this file types a count: they all come from the lists.
import 'package:flutter_test/flutter_test.dart';
import 'package:sleepresetcoach/core/billing/gating.dart';
import 'package:sleepresetcoach/core/data/facts.dart';
import 'package:sleepresetcoach/core/data/lessons.dart';

void main() {
  test('every stage carries the same number of lessons', () {
    final perStage = {
      for (var s = 1; s <= stages.length; s++) s: lessonsInStage(s).length,
    };
    expect(perStage.values.toSet().length, 1,
        reason: 'stages have different lesson counts: $perStage');
    expect(perStage.values.first, greaterThanOrEqualTo(12));
  });

  test('every lesson is complete in both languages', () {
    for (final lesson in lessons) {
      final where = 'lesson ${lesson.index}';
      expect(lesson.titleEn.trim(), isNotEmpty, reason: '$where has no English title');
      expect(lesson.titleAr.trim(), isNotEmpty, reason: '$where has no Arabic title');
      expect(lesson.actionEn.trim(), isNotEmpty, reason: '$where has no English action');
      expect(lesson.actionAr.trim(), isNotEmpty, reason: '$where has no Arabic action');
      for (final ar in [false, true]) {
        final steps = lesson.steps(ar);
        expect(steps.length, greaterThanOrEqualTo(2),
            reason: '$where has fewer than two paragraphs (ar: $ar)');
        for (final step in steps) {
          expect(step.trim(), isNotEmpty,
              reason: '$where has an empty paragraph (ar: $ar)');
        }
        // The lesson as a whole has to be worth a night's reading. Arabic says
        // more per character, so it gets its own floor.
        final total = steps.join(' ').length;
        expect(total, greaterThanOrEqualTo(ar ? 200 : 300),
            reason: '$where is too thin to be a lesson (ar: $ar)');
      }
      expect(lesson.stage, inInclusiveRange(1, stages.length));
    }
  });

  test('the program is longer than the free tier, and the free tier is real', () {
    final free = freeStepsFor(lessons.length);
    expect(free, greaterThan(0));
    expect(free, lessThan(lessons.length));
  });

  test('every fact is complete in both languages', () {
    for (final fact in facts) {
      expect(fact.en.trim(), isNotEmpty);
      expect(fact.ar.trim(), isNotEmpty);
      expect(fact.en.trim().length, greaterThanOrEqualTo(60));
    }
    // Every filter on the facts page has something behind it.
    for (final kind in FactKind.values) {
      expect(factsOf(kind), isNotEmpty, reason: 'no facts of kind $kind');
    }
  });

  test('the wind-down list is long enough to fill an evening', () {
    final total = windSteps.fold<int>(0, (sum, s) => sum + s.minutes);
    expect(windSteps.length, greaterThanOrEqualTo(20));
    expect(total, greaterThanOrEqualTo(60));
    for (final step in windSteps) {
      expect(step.en.trim(), isNotEmpty);
      expect(step.ar.trim(), isNotEmpty);
    }
  });
}
