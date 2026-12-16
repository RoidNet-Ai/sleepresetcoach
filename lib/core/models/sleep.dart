// Sleep maths for a CBT-I programme. Every number the app shows a user comes
// from here, so the arithmetic lives in one place and can be tested.

/// Minutes since midnight for a "HH:mm" clock string. Returns null on junk.
int? clockToMinutes(String hhmm) {
  final parts = hhmm.split(':');
  if (parts.length != 2) return null;
  final h = int.tryParse(parts[0]);
  final m = int.tryParse(parts[1]);
  if (h == null || m == null) return null;
  if (h < 0 || h > 23 || m < 0 || m > 59) return null;
  return h * 60 + m;
}

/// "HH:mm" for minutes since midnight, wrapped into a day.
String minutesToClock(int minutes) {
  var m = minutes % (24 * 60);
  if (m < 0) m += 24 * 60;
  final h = m ~/ 60;
  final mm = m % 60;
  return '${h.toString().padLeft(2, '0')}:${mm.toString().padLeft(2, '0')}';
}

/// One night in the diary. Times are clock strings, so the user's own phone
/// shows what they typed.
class SleepNight {
  const SleepNight({
    required this.date,
    required this.bed,
    required this.wake,
    required this.latency,
    required this.awakeMinutes,
    required this.quality,
    this.napMinutes = 0,
  });

  /// The morning the night ended, yyyy-MM-dd.
  final String date;
  final String bed;
  final String wake;
  final int latency;
  final int awakeMinutes;
  final int quality; // 1..5
  final int napMinutes;

  /// Time in bed, in minutes. Handles a bedtime after midnight.
  int get timeInBed {
    final b = clockToMinutes(bed) ?? 0;
    final w = clockToMinutes(wake) ?? 0;
    var span = w - b;
    if (span <= 0) span += 24 * 60;
    return span;
  }

  /// Time asleep: time in bed, minus how long it took to fall asleep and the
  /// minutes spent awake in the night. Never below zero.
  int get timeAsleep {
    final t = timeInBed - latency - awakeMinutes;
    return t < 0 ? 0 : t;
  }

  /// Sleep efficiency as a percentage of time in bed.
  int get efficiency {
    final tib = timeInBed;
    if (tib <= 0) return 0;
    return (timeAsleep * 100 / tib).round();
  }

  Map<String, dynamic> toJson() => {
        'date': date,
        'bed': bed,
        'wake': wake,
        'latency': latency,
        'awakeMinutes': awakeMinutes,
        'quality': quality,
        'napMinutes': napMinutes,
      };

  static SleepNight fromJson(Map<String, dynamic> j) => SleepNight(
        date: j['date'] as String? ?? '',
        bed: j['bed'] as String? ?? '23:00',
        wake: j['wake'] as String? ?? '07:00',
        latency: (j['latency'] as num?)?.toInt() ?? 0,
        awakeMinutes: (j['awakeMinutes'] as num?)?.toInt() ?? 0,
        quality: (j['quality'] as num?)?.toInt() ?? 3,
        napMinutes: (j['napMinutes'] as num?)?.toInt() ?? 0,
      );
}

/// A week's numbers, and the one change the programme asks for next.
class WeekReview {
  const WeekReview({
    required this.nights,
    required this.averageEfficiency,
    required this.averageAsleep,
    required this.averageLatency,
    required this.averageTimeInBed,
  });

  final int nights;
  final int averageEfficiency;
  final int averageAsleep;
  final int averageLatency;
  final int averageTimeInBed;

  bool get enough => nights >= 5;

  /// The programme's rule, applied to the window the user is on now.
  ///
  /// 90% or better: the bed is earning its keep, add 15 minutes.
  /// Under 85%: the bed is being used for time awake, take 15 minutes away.
  /// Between the two: hold, and let another week decide.
  WindowChange changeFor(int windowMinutes) {
    if (!enough) return WindowChange.hold;
    if (averageEfficiency >= 90) {
      if (windowMinutes >= 570) return WindowChange.hold;
      return WindowChange.extend;
    }
    if (averageEfficiency < 85) {
      if (windowMinutes <= 300) return WindowChange.hold;
      return WindowChange.shrink;
    }
    return WindowChange.hold;
  }

  static WeekReview fromNights(List<SleepNight> nights) {
    if (nights.isEmpty) {
      return const WeekReview(
        nights: 0,
        averageEfficiency: 0,
        averageAsleep: 0,
        averageLatency: 0,
        averageTimeInBed: 0,
      );
    }
    var eff = 0;
    var asleep = 0;
    var latency = 0;
    var tib = 0;
    for (final n in nights) {
      eff += n.efficiency;
      asleep += n.timeAsleep;
      latency += n.latency;
      tib += n.timeInBed;
    }
    final c = nights.length;
    return WeekReview(
      nights: c,
      averageEfficiency: (eff / c).round(),
      averageAsleep: (asleep / c).round(),
      averageLatency: (latency / c).round(),
      averageTimeInBed: (tib / c).round(),
    );
  }
}

enum WindowChange { extend, hold, shrink }

/// The starting sleep window: the time the person actually slept, plus 30
/// minutes, kept inside the range a CBT-I programme starts from (5 to 8
/// hours). Below 5 hours the sleep debt gets unsafe to carry alone; above 8
/// the window is not a restriction at all.
int startingWindowMinutes(int averageTimeAsleep) {
  final w = averageTimeAsleep + 30;
  if (w < 300) return 300;
  if (w > 480) return 480;
  return w;
}

/// Average sleep efficiency, 0 when there are no nights.
int averageEfficiency(List<SleepNight> nights) {
  if (nights.isEmpty) return 0;
  var total = 0;
  for (final n in nights) {
    total += n.efficiency;
  }
  return (total / nights.length).round();
}

/// The most efficient night, or null when the diary is empty.
SleepNight? bestNight(List<SleepNight> nights) {
  if (nights.isEmpty) return null;
  var best = nights.first;
  for (final n in nights) {
    if (n.efficiency > best.efficiency) best = n;
  }
  return best;
}

/// How far lights-out moved across a set of nights, in minutes. Bedtimes cross
/// midnight, so the spread is measured around the first bedtime rather than
/// on the clock face: 23:40 and 00:20 are 40 minutes apart, not 23 hours.
int bedtimeSpread(List<SleepNight> nights) {
  if (nights.length < 2) return 0;
  final ref = clockToMinutes(nights.first.bed) ?? 0;
  var lo = 0;
  var hi = 0;
  for (final n in nights) {
    final b = clockToMinutes(n.bed) ?? ref;
    var delta = (b - ref) % (24 * 60);
    if (delta > 12 * 60) delta -= 24 * 60;
    if (delta < -12 * 60) delta += 24 * 60;
    if (delta < lo) lo = delta;
    if (delta > hi) hi = delta;
  }
  return hi - lo;
}

/// Bedtime for a window that must end at the fixed wake time.
int bedtimeMinutes(int wakeAnchorMinutes, int windowMinutes) =>
    wakeAnchorMinutes - windowMinutes;

/// A window as the user reads it: the two clock times and the length between
/// them. All three come out of one computation, so a screen cannot show a
/// duration that its own two times contradict.
class WindowReading {
  const WindowReading(
      {required this.bed, required this.wake, required this.minutes});
  final String bed;
  final String wake;
  final int minutes;
}

WindowReading windowReading(String wakeAnchor, int windowMinutes) {
  final wake = clockToMinutes(wakeAnchor) ?? 7 * 60;
  final bed = bedtimeMinutes(wake, windowMinutes);
  final length = ((wake - bed) % (24 * 60) + 24 * 60) % (24 * 60);
  return WindowReading(
      bed: minutesToClock(bed), wake: minutesToClock(wake), minutes: length);
}
