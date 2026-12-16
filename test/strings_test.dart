import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sleepresetcoach/core/l10n/strings.dart';

/// A missing string key fails silently in the app: the raw key is drawn on the
/// screen, which is how "reviewTarget" once shipped. This test reads the code
/// and checks every key it asks for exists in both tables.
void main() {
  test('every key used in the app exists in both languages', () {
    final keys = <String>{};
    final call = RegExp(r"""\btr\(\s*'([^']+)'""");
    for (final entity in Directory('lib').listSync(recursive: true)) {
      if (entity is! File || !entity.path.endsWith('.dart')) continue;
      for (final m in call.allMatches(entity.readAsStringSync())) {
        keys.add(m.group(1)!);
      }
    }
    expect(keys.length, greaterThan(100));
    final english = Strings('en');
    final arabic = Strings('ar');
    final missing = <String>[];
    for (final key in keys) {
      if (english.t(key) == key) missing.add('en:$key');
      if (arabic.t(key) == key) missing.add('ar:$key');
    }
    expect(missing, isEmpty, reason: 'missing string keys: $missing');
  });
}
