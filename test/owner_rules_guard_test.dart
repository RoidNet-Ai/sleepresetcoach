// Owner-rules guard test (Muhammad, 2026-12-15) — keep green in CI.
// Do not weaken it to pass; fix the app instead. Fails on Arabic-Indic
// digits in lib/, a Turkish (+90) number, a phone number rendered as
// text, the wrong WhatsApp message, a fat bottom bar, icon-only
// edit/delete, a missing native-ad MediaView factory, a paywall with
// no discount flow, no rewarded entry before free exhaustion, or a
// lesson page that does not enforce the gate itself.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sleepresetcoach/core/config/app_config.dart';
import 'package:sleepresetcoach/core/l10n/digits.dart';

void main() {
  final files = Directory('lib')
      .listSync(recursive: true)
      .whereType<File>()
      .where((f) => f.path.endsWith('.dart'))
      .toList();
  String read(String path) => File(path).readAsStringSync();

  test('Latin digits only, Arabic included', () {
    expect(latinDigits('0123456789'), '0123456789');
    for (final f in files) {
      // digits.dart holds the conversion table itself.
      if (f.path.endsWith('digits.dart')) continue;
      for (final rune in f.readAsStringSync().runes) {
        final eastern =
            (rune >= 0x0660 && rune <= 0x0669) ||
            (rune >= 0x06F0 && rune <= 0x06F9);
        expect(
          eastern,
          isFalse,
          reason: '${f.path} contains Arabic-Indic digits; use 0-9',
        );
      }
    }
    final arabicFormat = RegExp(r"NumberFormat[^;]*'ar");
    for (final f in files) {
      expect(
        arabicFormat.hasMatch(f.readAsStringSync()),
        isFalse,
        reason: '${f.path} formats numbers with an Arabic locale',
      );
    }
  });

  test('WhatsApp is the Syrian number, button only, approved message', () {
    expect(AppConfig.whatsappNumber, '963933025098');
    final ar = Uri.decodeComponent(AppConfig.getWhatsappUrl('ar'));
    expect(ar, contains('wa.me/963933025098'));
    expect(
      ar,
      contains(
        'أنا قادم من تطبيق (${AppConfig.appNameAr}) وأرغب في الاستفسار عن خدمات تطوير التطبيقات مخصصة.',
      ),
    );
    final en = Uri.decodeComponent(AppConfig.getWhatsappUrl('en'));
    expect(en, contains('I need help with the (${AppConfig.appNameEn}) app.'));
    expect(
      en,
      isNot(contains('development services')),
      reason: 'English WhatsApp is app support only (owner rule 2026-12-18)',
    );
    final turkish = RegExp(r'\+90[\s\-]?5|9055\d|0090');
    final rendered = RegExp(r'Text\([^)]*(whatsappNumber|contactPhone)');
    for (final f in files) {
      final src = f.readAsStringSync();
      expect(
        turkish.hasMatch(src),
        isFalse,
        reason: '${f.path} contains a Turkish (+90) number',
      );
      expect(
        rendered.hasMatch(src),
        isFalse,
        reason: '${f.path} renders a phone number as text',
      );
      expect(
        src.contains('ملاحظات تطبيق'),
        isFalse,
        reason: '${f.path} uses the forbidden app-notes WhatsApp text',
      );
      if (!f.path.endsWith('app_config.dart')) {
        expect(
          src.contains('963933025098'),
          isFalse,
          reason: '${f.path} hardcodes the WhatsApp number',
        );
      }
    }
  });

  test('banner above a slim bottom bar, collapsing when unfilled', () {
    final app = read('lib/app.dart');
    expect(app.indexOf('BannerAdBar'), lessThan(app.indexOf('NavigationBar(')));
    expect(app, contains('height: 60'));
    expect(
      read('lib/core/ads/banner_ad_bar.dart'),
      contains('SizedBox.shrink()'),
    );
  });

  test('native ad factory with real MediaView on Android and iOS', () {
    final android = read(
      'android/app/src/main/kotlin/com/roidnet/sleepresetcoach/ListTileNativeAdFactory.kt',
    );
    expect(android, contains('MediaView'));
    expect(android, contains('mediaContent'));
    final layout = read(
      'android/app/src/main/res/layout/native_ad_list_tile.xml',
    );
    expect(layout, contains('com.google.android.gms.ads.nativead.MediaView'));
    expect(layout, contains('android:text="Ad"'));
    final main = read(
      'android/app/src/main/kotlin/com/roidnet/sleepresetcoach/MainActivity.kt',
    );
    expect(main, contains('registerNativeAdFactory'));
    final ios = read('ios/Runner/AppDelegate.swift');
    expect(ios, contains('MediaView()'));
    expect(ios, contains('mediaContent'));
    expect(ios, contains('registerNativeAdFactory'));
    final card = read('lib/core/ads/native_ad_card.dart');
    expect(card, contains("factoryId: 'listTile'"));
    expect(
      card.contains('NativeTemplateStyle'),
      isFalse,
      reason: 'native must use the MediaView factory, not a template',
    );
    expect(
      read('lib/features/program/program_page.dart'),
      contains('NativeAdCard'),
    );
  });

  test('closing first paywall shows discount, closing that goes home', () {
    final paywall = read('lib/features/paywall/paywall_page.dart');
    expect(paywall, contains("pushReplacement('/paywall', extra: true)"));
    expect(paywall, contains("context.go('/home')"));
    expect(paywall, contains('BillingConfig.lifetimeDiscount'));
    final billing = read('lib/core/billing/billing.dart');
    expect(billing, contains("'pro_lifetime'"));
    expect(billing, contains("'pro_lifetime_discount'"));
    expect(billing, contains("entitlement = 'pro'"));
  });

  test('rewarded entry visible before free exhaustion', () {
    expect(
      read('lib/features/home/home_page.dart'),
      contains('RewardedUnlockCard'),
    );
    expect(
      read('lib/features/program/program_page.dart'),
      contains('RewardedUnlockCard'),
    );
  });

  test('lesson page enforces the gate itself', () {
    final lesson = read('lib/features/lesson/lesson_page.dart');
    expect(lesson, contains('isLessonUnlocked'));
    expect(lesson, contains('_LockedLesson'));
  });

  test('edit/delete are clear text actions, not icon-only', () {
    // A per-file regex cannot see the widget tree. It catches an obvious
    // icon-only action, and it cannot prove that a file which passes has a label
    // on the widget that matters: it reads green on the strength of any 'delete'
    // or 'edit' anywhere in the file, including the icon's own name, which is why
    // settings_page.dart passes on Icons.delete_forever alone. Treat a pass as
    // "nothing obvious", never as proof.
    //
    // Exact identifiers, not substrings: 'Icons.edit' matched Icons.edit_note (a
    // category glyph) and 'Icons.remove_circle' matched a stepper's minus, so two
    // apps failed on pictures rather than on actions.
    final actionIcon = RegExp(
        r'Icons\.(edit|edit_outlined|delete|delete_outline|delete_forever|'
        r'remove_circle|remove_circle_outline)\b');
    for (final f in files) {
      final src = f.readAsStringSync();
      if (actionIcon.hasMatch(src)) {
        expect(
          src.contains("'edit'") ||
              src.contains("'delete'") ||
              src.contains('تعديل') ||
              src.contains('حذف'),
          isTrue,
          reason: '${f.path} has icon-only edit/delete',
        );
      }
    }
    expect(
      read('lib/features/diary/diary_page.dart'),
      contains('diaryDeleteConfirm'),
    );
    expect(
      read('lib/features/tools/thoughts_page.dart'),
      contains('thoughtDeleteConfirm'),
    );
  });

  test('rating only after a value moment, never at launch', () {
    final main = read('lib/main.dart');
    expect(
      main.contains('open_count'),
      isFalse,
      reason: 'second-launch rating prompt is a fleet defect',
    );
    expect(main.contains('requestReview'), isFalse);
    final prompt = read('lib/core/review_prompt.dart');
    expect(prompt, contains('Duration(days: 90)'));
    expect(prompt, contains('maxAsks = 3'));
    expect(prompt, contains('Duration(seconds: 3)'));
    expect(
      read('lib/features/lesson/lesson_page.dart'),
      contains('maybeAskAfterValueMoment'),
    );
  });

  test('rate button responds on every press', () {
    final section = read('lib/core/widgets/roidnet_settings_section.dart');
    expect(section, contains('_reviewSheetTried'));
    expect(section, contains('openStoreListing'));
    expect(section, contains('Duration(seconds: 3)'));
  });

  test('paywall Retry re-runs billing init', () {
    final billing = read('lib/core/billing/billing.dart');
    expect(
      billing,
      contains('await _init();'),
      reason: 'Retry must re-init, not return silently',
    );
    expect(
      billing,
      contains('_androidBuiltIn = '),
      reason: 'RevenueCat public key ships built in',
    );
    expect(billing, contains('.timeout('));
  });

  test('no foreign-app residue ships in assets', () {
    expect(
      File('assets/plan/plans.json').existsSync(),
      isFalse,
      reason: 'walking-plan asset from a sibling app',
    );
  });

  test('iOS tracking, AdMob id key and manual signing are consistent', () {
    final plist = read('ios/Runner/Info.plist');
    // ATT was removed fleet-wide: no prompt, no usage description. This used to
    // assert the key was present, which made it the second test in this repo to
    // disagree with test/compliance_test.dart about the same string.
    expect(plist, isNot(contains('NSUserTrackingUsageDescription')));
    expect(plist, contains('GADApplicationIdentifier'));
    expect(plist, contains('SKAdNetworkItems'));
    for (final lang in ['en', 'ar']) {
      expect(
        read('ios/Runner/$lang.lproj/InfoPlist.strings'),
        isNot(contains('NSUserTrackingUsageDescription')),
        reason: '$lang.lproj still declares a tracking purpose',
      );
    }
    expect(
      read('pubspec.yaml').contains('app_tracking_transparency'),
      isFalse,
      reason: 'the ATT package is unused and must not be a dependency',
    );
    final pbx = read('ios/Runner.xcodeproj/project.pbxproj');
    expect(
      pbx.contains('CODE_SIGN_STYLE = Automatic'),
      isFalse,
      reason: 'automatic/cloud signing is forbidden (2026-12-16)',
    );
  });
}
