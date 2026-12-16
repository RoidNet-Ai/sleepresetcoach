import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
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
}
