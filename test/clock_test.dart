// Clock times the way a person reads them. The diary stores "HH:mm" because
// that is what goes to disk; nothing on a screen may print that string.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sleepresetcoach/core/l10n/dates.dart';

void main() {
  test('English reads a twelve-hour clock with AM and PM', () {
    expect(clockLabel('23:05', arabic: false), '11:05 PM');
    expect(clockLabel('07:05', arabic: false), '7:05 AM');
    expect(clockLabel('00:00', arabic: false), '12:00 AM');
    expect(clockLabel('12:00', arabic: false), '12:00 PM');
    expect(clockLabel('13:30', arabic: false), '1:30 PM');
  });

  test('Arabic reads its own twelve-hour clock', () {
    expect(clockLabel('23:05', arabic: true), '11:05 م');
    expect(clockLabel('07:05', arabic: true), '7:05 ص');
    expect(clockLabel('12:00', arabic: true), '12:00 م');
  });

  test('a value that is not a clock is passed through, not guessed at', () {
    expect(clockLabel('', arabic: false), '');
    expect(clockLabel('late', arabic: false), 'late');
  });

  test('no screen prints a stored clock string directly', () {
    // A guard, not a style note: context.d() leaves "23:05" on the glass.
    final pattern = RegExp(
        r'context\.d\([^)]*(Clock|\.bed|\.wake|minutesToClock|_windowBed)');
    final offenders = <String>[];
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      final lines = entity.readAsLinesSync();
      for (var i = 0; i < lines.length; i++) {
        if (pattern.hasMatch(lines[i])) {
          offenders.add('${entity.path}:${i + 1}: ${lines[i].trim()}');
        }
      }
    }
    expect(offenders, isEmpty,
        reason: 'clock strings go through context.clock(): $offenders');
  });
}
