// The window line on the review and onboarding screens reads two times and a
// length. A reader subtracts the times, so the length has to be the answer to
// that subtraction. This test does the subtraction back from the words on
// screen, in both locales, and fails when they disagree.
import 'package:flutter_test/flutter_test.dart';
import 'package:sleepresetcoach/core/l10n/dates.dart';
import 'package:sleepresetcoach/core/models/sleep.dart';

/// Minutes since midnight for a clock label a person reads: "11:05 PM".
int? minutesFromLabel(String label) {
  final m = RegExp(r'^(\d{1,2}):(\d{2})\s*(AM|PM|ص|م)$').firstMatch(label);
  if (m == null) return null;
  var h = int.parse(m.group(1)!) % 12;
  final mm = int.parse(m.group(2)!);
  final marker = m.group(3)!;
  if (marker == 'PM' || marker == 'م') h += 12;
  return h * 60 + mm;
}

/// Minutes for a duration the way it is printed: "8h 15m", "8 س 15 د".
int? minutesFromDuration(String text) {
  final m = RegExp(r'(\d+)\s*(?:h|س)(?:\s*(\d+)\s*(?:m|د))?').firstMatch(text);
  if (m == null) {
    final only = RegExp(r'^(\d+)\s*(?:m|د)$').firstMatch(text.trim());
    if (only == null) return null;
    return int.parse(only.group(1)!);
  }
  final h = int.parse(m.group(1)!);
  final mm = m.group(2) == null ? 0 : int.parse(m.group(2)!);
  return h * 60 + mm;
}

void main() {
  test('the printed length is the distance between the printed times', () {
    const anchor = '07:05';
    for (final arabic in [false, true]) {
      for (final window in [300, 435, 465, 480, 495, 510, 570]) {
        final r = windowReading(anchor, window);
        final bed = minutesFromLabel(clockLabel(r.bed, arabic: arabic))!;
        final wake = minutesFromLabel(clockLabel(r.wake, arabic: arabic))!;
        final printed = (wake - bed) % (24 * 60);
        expect(r.minutes, printed,
            reason: '${arabic ? "ar" : "en"} $window: '
                '${clockLabel(r.bed, arabic: arabic)} to '
                '${clockLabel(r.wake, arabic: arabic)} is $printed minutes, '
                'but the line would print ${r.minutes}');
      }
    }
  });

  test('the review line agrees with the diary times it sits beside', () {
    // The diary shows 11:05 PM to 7:05 AM as eight hours in bed. A review that
    // offers the same window must print 8h, not 8h 15m.
    final r = windowReading('07:05', 480);
    expect(clockLabel(r.bed, arabic: false), '11:05 PM');
    expect(clockLabel(r.wake, arabic: false), '7:05 AM');
    expect(minutesFromDuration('8h'), 480);
    expect(r.minutes, 480);
    // The offer to add fifteen minutes moves the bedtime, not the wake time,
    // and the length follows the same reading.
    final next = windowReading('07:05', 495);
    expect(clockLabel(next.bed, arabic: false), '10:50 PM');
    expect(clockLabel(next.wake, arabic: false), '7:05 AM');
    expect(next.minutes, 495);
    expect(minutesFromDuration('8h 15m'), 495);
  });
}
