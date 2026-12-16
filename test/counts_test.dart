import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sleepresetcoach/core/data/lessons.dart';
import 'package:sleepresetcoach/core/data/counts.dart';

/// Writes store/counts.json, which the art script reads, so a count in a frame
/// or a store chip comes from the data instead of being typed a second time.
void main() {
  test('store counts are written from the data', () {
    final file = File('store/counts.json');
    file.parent.createSync(recursive: true);
    file.writeAsStringSync(
        const JsonEncoder.withIndent('  ').convert(copyCounts));
    expect(file.existsSync(), isTrue);
  });


  // The store copy is written by hand, so it is the one place a count can still
  // go stale. Each file that states a count must state the real one.
  test('store copy states the real lesson count', () {
    const files = [
      'fastlane/metadata/android/en-US/full_description.txt',
      'fastlane/metadata/android/ar/full_description.txt',
      'fastlane/metadata/ios/en-US/description.txt',
      'fastlane/metadata/ios/ar-SA/description.txt',
    ];
    final re = RegExp(r'(\d+)\s*(?:lessons|lesson|درسًا|دروس)');
    var stated = 0;
    for (final path in files) {
      final m = re.firstMatch(File(path).readAsStringSync());
      if (m == null) continue;
      stated++;
      expect(m.group(1), '$lessonCount', reason: path);
    }
    expect(stated, greaterThan(0), reason: 'no description states the count');
  });
}
