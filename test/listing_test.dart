// The store text is checked against the app's own data.
//
// A listing is written once and then never read again, which is how an app with
// sixty lessons in six stages came to be sold as twenty-one lessons in five.
// Every number a description claims is computed here from the same lists the
// app draws, so a change to the program fails this test until the listing is
// rewritten. Nothing in a description is allowed to be typed by hand.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sleepresetcoach/core/ads/ad_config.dart';
import 'package:sleepresetcoach/core/billing/gating.dart';
import 'package:sleepresetcoach/core/data/facts.dart';
import 'package:sleepresetcoach/core/data/lessons.dart';

const Map<int, String> _en = {
  1: 'one',
  2: 'two',
  3: 'three',
  4: 'four',
  5: 'five',
  6: 'six',
  7: 'seven',
  8: 'eight',
  9: 'nine',
  10: 'ten',
  20: 'twenty',
  21: 'twenty-one',
  28: 'twenty-eight',
  30: 'thirty',
  40: 'forty',
  50: 'fifty',
  60: 'sixty',
  70: 'seventy',
  80: 'eighty',
  90: 'ninety',
};

/// Arabic counting words for the stage count, which the Arabic listing writes
/// as a word rather than a digit.
const Map<int, String> _arStages = {
  1: 'مرحلة',
  2: 'مرحلتين',
  3: 'ثلاث',
  4: 'أربع',
  5: 'خمس',
  6: 'ست',
  7: 'سبع',
  8: 'ثماني',
  9: 'تسع',
  10: 'عشر',
};

/// The ordinal the Arabic listing uses for the free-lesson count.
const Map<int, String> _arFree = {28: 'الثامنة والعشرين'};

String _word(int n) {
  final w = _en[n];
  if (w == null) {
    fail('no English word for $n: add one here and to the listing');
  }
  return w;
}

void main() {
  final lessonsTotal = lessonCount;
  final stagesTotal = stages.length;
  final freeTotal = freeStepsFor(lessonsTotal);
  final factsTotal = facts.length;
  final windTotal = windSteps.length;

  String read(String path) => File(path).readAsStringSync();

  test('the numbers the app shows are the numbers the listing claims', () {
    expect(lessonsTotal, 78, reason: 'the program changed; the listings below');
    expect(stagesTotal, 6);
    expect(freeTotal, 28);
    expect(factsTotal, 111);
    expect(windTotal, 21);
  });

  test('Google Play, English', () {
    final t = read('fastlane/metadata/android/en-US/full_description.txt');
    expect(t, contains('$lessonsTotal CBT-I lessons in ${_word(stagesTotal)} stages'));
    expect(t, contains('$freeTotal of the $lessonsTotal lessons'));
    expect(t, contains('$factsTotal facts'));
    expect(t, contains('$windTotal steps'));
  });

  test('Google Play, Arabic', () {
    final t = read('fastlane/metadata/android/ar/full_description.txt');
    final stagesWord = _arStages[stagesTotal];
    final freeWord = _arFree[freeTotal];
    expect(stagesWord, isNotNull, reason: 'add the word to _arStages');
    expect(freeWord, isNotNull, reason: 'add the ordinal to _arFree');
    expect(t, contains('$lessonsTotal درسًا بمنهج CBT-I في $stagesWord مراحل'));
    expect(t, contains('$freeTotal درسًا من $lessonsTotal'));
  });

  test('App Store, English', () {
    final t = read('fastlane/metadata/ios/en-US/description.txt');
    expect(
        t,
        contains(
            '$lessonsTotal LESSONS IN ${_word(stagesTotal).toUpperCase()} STAGES'));
    expect(t, contains('$freeTotal of the $lessonsTotal lessons'));
  });

  test('App Store, Arabic', () {
    final t = read('fastlane/metadata/ios/ar-SA/description.txt');
    final stagesWord = _arStages[stagesTotal];
    final freeWord = _arFree[freeTotal];
    expect(stagesWord, isNotNull);
    expect(freeWord, isNotNull);
    expect(t, contains('$lessonsTotal درسًا بمنهج CBT-I في $stagesWord مراحل'));
    expect(t, contains('$freeTotal درسًا من $lessonsTotal'));
  });

  // Ads: a promise that the unlock removes ads is only allowed once an ad unit
  // exists. Until then nothing a buyer can read may make it, in either language.
  const promises = [
    'removes every ad',
    'No ads, ever',
    'no ads',
    'تزيل كل الإعلانات',
    'بلا إعلانات',
  ];

  test('no ad-free promise while no ad unit exists', () {
    if (AdConfig.isConfigured) {
      // An ad record exists, so the listings may promise the ad-free unlock.
      return;
    }
    final files = [
      'fastlane/metadata/android/en-US/full_description.txt',
      'fastlane/metadata/android/ar/full_description.txt',
      'fastlane/metadata/ios/en-US/description.txt',
      'fastlane/metadata/ios/ar-SA/description.txt',
      'lib/core/l10n/strings.dart',
    ];
    for (final path in files) {
      final t = read(path).toLowerCase();
      for (final p in promises) {
        expect(t.contains(p.toLowerCase()), isFalse,
            reason: '$path still promises "$p" and no ad unit exists');
      }
    }
  });
}
