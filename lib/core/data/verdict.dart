import '../l10n/dates.dart';
import '../models/sleep.dart';

/// What the numbers on the progress card add up to, in one sentence. The page
/// exists to say this, so the sentence is derived here, in one place, and
/// tested, rather than written by hand in the widget.
enum Verdict {
  /// Fewer than five nights: not enough to say anything.
  needMore,

  /// Efficiency is low: the bed holds too much waking time.
  low,

  /// Efficiency is fine but lights-out moves around too much.
  drift,

  /// Efficiency is fine and the bedtime is steady.
  steady,
}

Verdict progressVerdict({
  required int nights,
  required int efficiency,
  required int spreadMinutes,
}) {
  if (nights < 5) return Verdict.needMore;
  if (efficiency < 85) return Verdict.low;
  if (spreadMinutes > 30) return Verdict.drift;
  return Verdict.steady;
}

/// How steady the bedtime is, as a band the copy can name.
enum Steadiness { steady, close, unsteady }

Steadiness steadiness(int spreadMinutes) {
  if (spreadMinutes <= 30) return Steadiness.steady;
  if (spreadMinutes <= 45) return Steadiness.close;
  return Steadiness.unsteady;
}

/// Whether the second half of the nights is better than the first, by at least
/// three points of efficiency. Null when there is nothing to compare.
bool? improving(List<SleepNight> nights) {
  if (nights.length < 6) return null;
  final half = nights.length ~/ 2;
  final first = averageEfficiency(nights.sublist(0, half));
  final second = averageEfficiency(nights.sublist(nights.length - half));
  if (second - first >= 3) return true;
  if (first - second >= 3) return false;
  return null;
}

/// The key for the verdict sentence.
String verdictKey(Verdict v) => switch (v) {
      Verdict.needMore => 'verdictNeedMore',
      Verdict.low => 'verdictLow',
      Verdict.drift => 'verdictDrift',
      Verdict.steady => 'verdictSteady',
    };

/// The key for the steadiness note beside the bedtime spread.
String steadinessKey(Steadiness s) => switch (s) {
      Steadiness.steady => 'spreadSteady',
      Steadiness.close => 'spreadClose',
      Steadiness.unsteady => 'spreadUnsteady',
    };

/// The sentence at the top of the page: a key, plus the numbers it cites when
/// it makes a comparison, so the reader can judge the claim rather than trust
/// it.
class VerdictSentence {
  const VerdictSentence(
    this.key, {
    this.recentMinutes,
    this.earlierMinutes,
    this.nightsCompared,
  });

  final String key;
  final int? recentMinutes;
  final int? earlierMinutes;
  final int? nightsCompared;
}

/// Average time asleep across a run of nights, in minutes.
int _averageAsleep(List<SleepNight> nights) {
  if (nights.isEmpty) return 0;
  var total = 0;
  for (final n in nights) {
    total += n.timeAsleep;
  }
  return (total / nights.length).round();
}

VerdictSentence? progressSentence(List<SleepNight> nights, int spreadMinutes) {
  if (nights.isEmpty) return null;
  final window = nights.length <= 7
      ? nights
      : nights.sublist(nights.length - 7);
  final review = WeekReview.fromNights(window);
  final verdict = progressVerdict(
    nights: review.nights,
    efficiency: review.averageEfficiency,
    spreadMinutes: spreadMinutes,
  );
  if (improving(nights) == true) {
    final half = nights.length ~/ 2;
    return VerdictSentence(
      'verdictImproving',
      recentMinutes: _averageAsleep(nights.sublist(nights.length - half)),
      earlierMinutes: _averageAsleep(nights.sublist(0, half)),
      nightsCompared: half,
    );
  }
  return VerdictSentence(verdictKey(verdict));
}

/// A date as a person says it: "Tue 15 Dec", or the Arabic equivalent.
String friendlyDate(String iso, {required bool arabic}) => shortDate(iso, arabic: arabic);
