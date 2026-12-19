import 'package:material_ui/material_ui.dart';

import '../models/sleep.dart';
import 'dates.dart';
import 'digits.dart';

/// String table. All user-facing text goes through here so a locale can be
/// added later by adding one more map. Arabic is written as Arabic, not as a
/// translation of English word order.
class Strings {
  Strings(this.code);
  final String code;

  static Strings of(BuildContext context) =>
      Strings(Localizations.localeOf(context).languageCode);

  String t(String key, [Map<String, String> args = const {}]) {
    var value = (_table[code] ?? _table['en']!)[key] ?? _table['en']![key] ?? key;
    args.forEach((k, v) => value = value.replaceAll('{$k}', v));
    return d(value);
  }

  /// A numeral the user will read: Latin digits 0-9 in every language,
  /// Arabic included (owner rule 2026-12-15).
  String d(String value) => latinDigits(value);

  /// Arabic counts take six shapes, English two. Rows are looked up as
  /// `<key>_<form>`; a key with no row for a form falls back to the plain key.
  static String _arabicForm(int n) {
    if (n == 0) return 'zero';
    if (n == 1) return 'one';
    if (n == 2) return 'two';
    final rest = n % 100;
    if (rest >= 3 && rest <= 10) return 'few';
    if (rest >= 11 && rest <= 99) return 'many';
    return 'other';
  }

  String plural(String key, int n, [Map<String, String> args = const {}]) {
    final form = code == 'ar' ? _arabicForm(n) : (n == 1 ? 'one' : 'other');
    final table = _table[code] ?? _table['en']!;
    final candidate = '${key}_$form';
    return t(table.containsKey(candidate) ? candidate : key,
        {...args, 'n': '$n'});
  }

  /// "6 h 30 m" from a minute count, in either language.
  String duration(int minutes) {
    final h = minutes ~/ 60;
    final m = minutes % 60;
    if (code == 'ar') {
      if (h == 0) return d('$m دقيقة');
      if (m == 0) return d('$h ساعات');
      return d('$h ساعات $m دقيقة');
    }
    if (h == 0) return d('${m}m');
    if (m == 0) return d('${h}h');
    return d('${h}h ${m}m');
  }

  /// The Arabic table, for the guard test that keeps Arabic-Indic digits out.
  static Map<String, String> get arabicTable => _table['ar']!;

  /// Every key any locale table carries, for the font-coverage test.
  static Iterable<String> get debugKeys =>
      _table.values.expand((m) => m.keys).toSet();

  static const Map<String, Map<String, String>> _table = {
    'en': {
      'appName': 'Bedtime Window',
      'tabTonight': 'Tonight',
      'tabDiary': 'Diary',
      'tabProgram': 'Program',
      'tabSettings': 'Settings',
      'pressBackAgain': 'Press back again to exit',
      'back': 'Back',
      'next': 'Next',
      'cancel': 'Cancel',
      'ok': 'OK',
      'close': 'Close',
      'save': 'Save',
      'continue': 'Continue',
      'done': 'Done',
      'delete': 'Delete',
      'add': 'Add',
      // onboarding
      'welcomeTitle': 'Sleep can be rebuilt',
      'welcomeSub':
          'A {n}-lesson program built on CBT‑I, the first-line treatment in clinical guidelines for chronic insomnia. No pills, and you can start free.',
      'welcomeB1': 'A sleep window built from the sleep you actually get',
      'welcomeB2': 'A two-minute diary that decides the next change',
      'welcomeB3': 'Lessons for the 3 a.m. mind, not just for bedtime',
      'onboardingDone': 'Set up my window',
      // intake
      'intakeTitle': 'Four questions',
      'intakeSub':
          'These build your first sleep window. Rough answers are fine, and you can change them later.',
      'intakeWake': 'What time do you need to get up?',
      'intakeBed': 'When do you usually go to bed?',
      'intakeLatency': 'Minutes until you fall asleep',
      'intakeAwake': 'Minutes awake during the night',
      'intakeResultTitle': 'Your first sleep window',
      'intakeResultBody':
          'You are in bed {tib}, and asleep for about {tst}. Your window starts at {win}, from {bed} to {wake}.\n\nIt is shorter than the time you spend in bed now, on purpose: a bed that is used for sleeping is what this program rebuilds first.',
      'intakeStart': 'Start the program',
      'intakeHours': '{n} hours',
      // tonight
      'adLabel': 'Ad',
      'tonightKicker': 'Tonight',
      'windowTitle': 'Your sleep window',
      'bedAt': 'Lights out',
      'wakeAt': 'Wake',
      'windowLength': 'in bed',
      'tonightLesson': 'Tonight\'s lesson',
      'startLesson': 'Read it',
      'openLesson': 'Open',
      'diaryCta': 'Log last night',
      'diaryDone': 'Last night is logged',
      'efficiency': 'Sleep efficiency',
      'effSub': 'From your last {n} nights',
      'programProgress': '{a} of {b} lessons done',
      'tonightTip': 'Tip',
      'factsAll': 'All facts',
      'factsAllSub': 'Every statement, in one list',
      'factsTitle': 'Sleep facts',
      'factsSub': '{f} short statements, each one checkable',
      'tonightTipBody':
          'Go to bed at the window time, not before. If you are awake and frustrated for about 20 minutes, get up and sit somewhere dim until you are sleepy.',
      'windTitle': 'Wind-down',
      'windSub': 'A fixed 45 minutes before the window opens',
      'windPick': 'Pick three to five steps',
      'windSaved': 'Your wind-down is saved',
      'toolsTitle': 'Tools',
      'thoughtTitle': 'Thought record',
      'thoughtSub': 'For the sentence that arrives at 3 a.m.',
      'thoughtSituation': 'What happened, or what was I doing?',
      'thoughtFeeling': 'The thought, in one sentence',
      'thoughtFor': 'Evidence for it',
      'thoughtAgainst': 'Evidence against it',
      'thoughtAlt': 'A fairer sentence',
      'thoughtSave': 'Save this record',
      'thoughtSaved': 'Saved. You can read it back in daylight.',
      'thoughtEmpty': 'No records yet',
      // diary
      'diaryTitle': 'Sleep diary',
      'diarySub':
          'Two minutes in the morning. Five nights is enough for a review.',
      'diaryBed': 'Bedtime',
      'diaryWake': 'Got up',
      'diaryLatency': 'Minutes to fall asleep',
      'diaryAwake': 'Minutes awake in the night',
      'diaryQuality': 'How did it feel?',
      'diaryNap': 'Nap minutes (yesterday)',
      'diarySave': 'Save last night',
      'diarySaved': 'Saved',
      'diaryEmpty': 'Nothing logged yet. The first night is tonight.',
      'diaryTimeInBed': 'Time in bed',
      'diaryTimeAsleep': 'Time asleep',
      'diaryDelete': 'Delete this night',
      'diaryLast7': 'Last seven nights',
      'diaryReplace': 'You already logged this night. Saving replaces it.',
      'qualityAwful': 'Awful',
      'qualityPoor': 'Poor',
      'qualityOk': 'Okay',
      'qualityGood': 'Good',
      'qualityGreat': 'Slept well',
      // review
      'reviewTitle': 'Weekly review',
      'progressTitle': 'Your progress',
      'progressSub': 'Every night you logged, and what the pattern says.',
      'progressEmpty': 'Log a few nights and the pattern shows here.',
      'progressTarget': 'Target 85%',
      'progressBest': 'Best night',
      'progressSpread': 'Bedtime spread',
      'progressSpreadSub':
          'How far lights-out moved across the last week. Under 30 minutes is steady.',
      'progressLast14': 'The last fourteen nights',
      'progressLast': 'Every night so far',
      'progressOpen': 'Every night, charted',
      'reviewSub': 'One change a week, from your own numbers.',
      'reviewNeed':
          'Log {n} more nights and the review can move your window.',
      'reviewEfficiency': 'Average efficiency',
      'reviewAsleep': 'Average time asleep',
      'reviewLatency': 'Average minutes to fall asleep',
      'reviewTib': 'Average time in bed',
      'reviewExtend': 'Add 15 minutes to the window',
      'reviewShrink': 'Take 15 minutes away',
      'reviewHold': 'Hold this window another week',
      'reviewApply': 'Apply',
      'reviewApplied': 'Window updated',
      'reviewWhyExtend':
          'At 90% or better, nine of every ten minutes in bed are spent asleep. The window has earned 15 more minutes, added at the bedtime end; the wake time does not move.',
      'reviewWhyShrink':
          'Under 85%, too much of the bed is time awake. Fifteen minutes come off the bedtime end, so sleep pressure concentrates; the wake time does not move.',
      'reviewWhyHold':
          'Between 85% and 90%: hold, and let another week of numbers decide.',
      'reviewNeedMore':
          'Fewer than five nights logged. The program will not move a window on two nights.',
      'reviewNow': 'Your window now',
      'reviewHistory': 'Window changes',
      // program
      'programTitle': 'The program',
      'programSub':
          '{n} lessons in {s} stages. One lesson a night is enough.',
      'programFree': '{a} of {b} lessons free',
      'lessonLocked': 'Locked',
      'lessonLockedBody':
          'This lesson is part of Pro. Any plan opens it, and every lesson after it.',
      'lessonUnlockAd': 'Watch an ad to open this lesson',
      'lessonUnlockPro': 'See the plans',
      'lessonAction': 'Tonight',
      'stepOf': 'Step {a} of {b}',
      'lessonDone': 'Mark as read',
      'lessonRead': 'Read',
      'lessonNumber': 'Lesson {n}',
      'stageNumber': 'Stage {n}',
      // settings
      'settingsTitle': 'Settings',
      'settingsTheme': 'Appearance',
      'themeSystem': 'System',
      'themeLight': 'Light',
      'themeDark': 'Dark',
      'settingsLanguage': 'Language',
      'langSystem': 'Device language',
      'settingsAbout': 'About & health note',
      'settingsPrivacy': 'Privacy',
      'settingsPrivacyBody':
          'Your diary, window and progress stay on this device. No account, no server copy. The services the app talks to are the optional Pro plans, subscription or lifetime (RevenueCat and your store) and, in builds where ads are enabled, Google AdMob, which may use a device advertising identifier to show and measure ads. You can decline tracking on iOS and still use every part of the app.',
      'settingsReset': 'Reset everything',
      'settingsResetConfirm':
          'This clears your diary, your window and your settings on this device. Continue?',
      'settingsResetYes': 'Reset',
      'developedBy': 'Developed by RoidNet',
      'website': 'Website',
      'contactWhatsapp': 'Contact us on WhatsApp',
      'share': 'Share the app',
      'rate': 'Rate the app',
      'privacyPolicy': 'Privacy policy',
      'termsOfUse': 'Terms of use',
      'changeWindow': 'Change my sleep window',
      'changeWindowBody':
          'Set the window yourself. The weekly review will still suggest the change its numbers point to.',
      'windowSaved': 'Window saved',
      'nightsLogged': 'Nights logged',
      'lessonsDone': 'Lessons read',
      // paywall
      'paywallTitle': 'Unlock the whole program',
      'paywallSub':
          'Pick the plan that fits you. Every plan opens all lessons.',
      'paywallBullet1': 'All {n} lessons, including the cognitive work',
      'paywallBullet2': 'The window work, the 3 a.m. mind, and the plan for keeping it',
      'paywallBullet3': 'Restore your purchase from your store account',
      'planWeekly': 'Weekly',
      'planWeeklyPeriod': '1 week. Renews every week.',
      'planMonthly': 'Monthly',
      'planMonthlyPeriod': '1 month. Renews every month.',
      'planYearly': 'Yearly',
      'planYearlyPeriod': '1 year. Renews every year.',
      'planLifetime': 'Lifetime',
      'planLifetimePeriod': 'One payment. Yours for good.',
      'planYearlyDiscount': 'Yearly, special price',
      'planLifetimeDiscount': 'Lifetime, special price',
      'planBestValue': 'Best value',
      'paywallTerms':
          'Subscriptions renew automatically until you cancel. Cancel any time in your store settings. The lifetime plan is one payment and does not renew.',
      'paywallCta': 'Unlock now',
      'paywallRestore': 'Restore a purchase',
      'paywallLater': 'Not now',
      'paywallLoading': 'Loading the store...',
      'paywallError': 'The store is not reachable right now. Your free lessons still work.',
      'paywallRetry': 'Try again',
      'paywallDiscountTitle': 'A smaller price, same unlock',
      'paywallDiscountSub':
          'This is the last offer. Two lower prices, and each one opens every lesson.',
      'paywallDiscountCta': 'Unlock at this price',
      'edit': 'Edit',
      'howItWorks': 'How it works',
      'gotIt': 'Got it',
      'rewardedTitle': 'Open one more lesson free',
      'rewardedBody':
          'Watch one short ad and lesson {n} opens. No payment, and the lesson stays open.',
      'rewardedButton': 'Watch an ad, open lesson {n}',
      'rewardedLoading': 'Loading the ad...',
      'rewardedFailed':
          'The ad did not load, so nothing was opened. Check your connection and try again.',
      'rewardedUnavailable':
          'Ads are not available in this build yet, so this cannot open a lesson right now.',
      'rewardedDone': 'Lesson {n} is open now.',
      'lessonNext': 'Next lesson',
      'lessonPrev': 'Previous lesson',
      'lessonLockedNext':
          'Watch one ad to open lesson {n}, the next locked lesson, or unlock the whole program with a Pro plan.',
      'diaryEdit': 'Edit this night',
      'diaryDeleteConfirm': 'Delete the night of {d}? Only this night is removed.',
      'diaryEditing': 'Editing the night of {d}. Saving replaces that night.',
      'diaryCancelEdit': 'Cancel editing',
      'diaryHelpTitle': 'How the diary works',
      'diaryHelpBody':
          'Each morning, write last night in about two minutes: when you went to bed, when you got up, and roughly how long you were awake. Rough numbers are fine. Example: in bed at 11:00 PM, up at 7:00 AM, awake 40 minutes in the night. After 5 nights, the weekly review uses these numbers to move your sleep window. You can edit or delete any night below with the Edit and Delete buttons.',
      'thoughtHelpTitle': 'How the thought record works',
      'thoughtHelpBody':
          'When a hard sentence comes at night, like "I will never sleep again", write it down here in the daytime and add a fairer sentence, like "I have slept badly before and still got through the day". At night you read the fairer sentence instead of inventing one. Your records are yours: edit or delete any of them with the buttons under it.',
      'thoughtDeleteConfirm': 'Delete this record? Only this record is removed.',
      'thoughtEdit': 'Edit this record',
      'programHelpTitle': 'How the program works',
      'programHelpBody':
          'Read one lesson a night, in order. The first {a} of {b} lessons are free. A locked lesson can open one at a time by watching an ad, or all at once with a Pro plan. Example: finish lesson 1 tonight, lesson 2 tomorrow.',
      'consentOptions': 'Ad privacy choices',
      'consentOptionsSub': 'Change your ad consent choices',
      // disclaimer
      'disclaimerTitle': 'Before you start',
      'disclaimerLead': 'Read this once before your first night.',
      'disclaimerBody':
          'This app is an educational CBT-I program, not medical advice, and it does not diagnose or treat any condition. It is not a substitute for care from a doctor or a sleep specialist.\n\nDo not drive or operate machinery when you are drowsy. If you are pregnant, take medication, have a heart condition, a seizure disorder, bipolar disorder or sleep apnoea, or if your mood has been low for weeks, talk to a doctor before you restrict your sleep.\n\nSeek medical help for loud snoring with pauses in breathing, waking gasping, or falling asleep without warning during the day.',
      'disclaimerAccept': 'I understand',
      'tonightSub': 'One window, one lesson, one page of diary.',
      'diarySubShort': 'Two minutes in the morning',
      'awakeTitle': 'Awake now',
      'visitTitle': 'Prepare for a sleep visit',
      'visitSubtitle': 'What to note and what to ask',
      'visitNightTitle': 'Describe a typical night',
      'visitNight': 'Bring your sleep diary if you have one. Estimate when you fell asleep, when you woke, and how often you woke at night. Do not wait to ask for help just to finish the diary.',
      'visitDayTitle': 'Say how your days are affected',
      'visitDay': 'Think of one example, such as nodding off during a conversation or struggling to stay alert at work. Mention naps and any medicines or supplements you take. Do not drive when drowsy.',
      'visitQuestionTitle': 'Take one question',
      'visitQuestion': 'If someone has noticed breathing pauses or gasping while you sleep, tell the clinician. You could ask: Do I need a sleep assessment, and what should I track before the next visit?',
      'visitDiaryOpen': 'Open sleep diary',
      'nightHelpLink': 'Snoring, breathing pauses or daytime sleepiness?',
      'nightQuick': 'One quiet step at a time',
      'awakeSubShort': 'What to do at 3 a.m.',
      'awakeSub': 'The protocol for a night that has gone wrong, step by step',
      'awakeLead': 'Seven steps. Read one line, do it, then read the next.',
      'awakeRedFlag': 'If you snore loudly with pauses in breathing, wake gasping, or often feel very sleepy during the day, speak with a clinician. An app cannot tell you what is causing it.',
      'awakeDone': 'Back to tonight',
      'caffeineTitle': 'Caffeine cutoff',
      'caffeineSub': 'See what is still in you at lights out',
      'caffeineSubShort': 'What is still in you at bed',
      'caffeineResult': 'Estimated caffeine still in your body at lights out',
      'caffeineMg': '{n} mg',
      'servingLineMl': '{mg} mg · {size} ml',
      'servingLineG': '{mg} mg · {size} g',
      'caffeineAt': 'Lights out {t}',
      'caffeineOk': 'Low enough that it is unlikely to hold you up. Keep the last cup where it is.',
      'caffeineWatch': 'Enough to matter for a sensitive sleeper. Try moving the last cup an hour earlier.',
      'caffeineMove': 'Still high at bedtime. Move the last cup earlier, or make the afternoon one decaf, for one week.',
      'caffeineDrinks': 'What you had today',
      'caffeineWhen': 'When you had the last one',
      'caffeineLastCup': 'Last cup',
      'caffeineHalfLife': 'How fast your body clears it',
      'caffeineHalfLifeValue': '{n} hours, half-life',
      'caffeineNote': 'This is arithmetic on a population average, not a measurement. Half-life varies with genetics, smoking, pregnancy, some medicines, and oral contraceptives. If you feel a late coffee at midnight, your own number is the one that matters.',
      'thoughtLead': 'A sentence that arrives at night, and a fairer one to read beside it. At 3 a.m. nobody can invent the fairer one, so the page offers them.',
      'thoughtLibrary': 'Sentences that come at night',
      'thoughtMine': 'Your records',
      'programNote': 'Nothing here is medical advice, and none of it diagnoses a condition. If you snore with pauses, wake gasping, or fall asleep in the day without warning, see a doctor before you change anything.',
      'factsNote': 'Every statement here is drawn from clinical guidance or published sleep research. None of them promises an outcome for one person.',
      'factKindAll': 'All',
      'factKindScience': 'How it works',
      'factKindBody': 'Body',
      'factKindHabit': 'Habits',
      'factKindMind': 'Mind',
      'factKindDay': 'Daylight & food',
      'factKindCaution': 'See a doctor',
      'reviewNote': 'The review moves the window by fifteen minutes at a time, and never on fewer than five nights. One change a week is the whole method.',
      'intakeSeeWindow': 'See my window',
      'disclaimerFootnote': 'This note stays in Settings, under About, so you can read it again at any time.',
      'reviewTargetBand': 'Target 85 to 90%',
      'verdictNeedMore': 'Log five nights and this page will tell you what the pattern is.',
      'verdictLow': 'Too much of your bed is awake time. The weekly review will bring the window in fifteen minutes.',
      'verdictDrift': 'Your sleep is steady but your bedtime drifts. Pick one lights-out time and hold it for a week.',
      'verdictSteady': 'Your sleep is steady: most of your time in bed is spent asleep. Hold this window another week.',
      'verdictImproving': 'The last {n} nights beat the first {n}: {a} asleep against {b}.',
      'spreadSteady': 'Steady.',
      'spreadClose': 'Close to steady.',
      'spreadUnsteady': 'A little unsteady.',
      'progressChartNote': 'Each bar is one night in bed. The lit part is the sleep inside it.',
      'progressChartTitle': 'Your last {n}',
      'progressAverageLine': 'Average {d}',
      'progressLegendRose': 'Rose means sleep efficiency under 85% that night.',
      'windSubShort': 'Forty-five minutes before the window',
      'thoughtSubShort': 'For the sentence at 3 a.m.',
      // plural rows
      'nights_one': '{n} night',
      'nights_other': '{n} nights',
      'nights_zero': 'No nights',
      'nights_two': 'Two nights',
      'nights_few': '{n} nights',
      'nights_many': '{n} nights',
      'lessons_one': '{n} lesson',
      'lessons_other': '{n} lessons',
      'lessons_zero': 'No lessons',
      'lessons_two': 'Two lessons',
      'lessons_few': '{n} lessons',
      'lessons_many': '{n} lessons',
    },
    'ar': {
      'appName': 'نافذة النوم',
      'tabTonight': 'الليلة',
      'tabDiary': 'المفكرة',
      'tabProgram': 'البرنامج',
      'tabSettings': 'الإعدادات',
      'pressBackAgain': 'اضغط رجوع مرة أخرى للخروج',
      'back': 'رجوع',
      'next': 'التالي',
      'cancel': 'إلغاء',
      'ok': 'حسنًا',
      'close': 'إغلاق',
      'save': 'حفظ',
      'continue': 'متابعة',
      'done': 'تم',
      'delete': 'حذف',
      'add': 'إضافة',
      'welcomeTitle': 'النوم يمكن أن يُعاد بناؤه',
      'welcomeSub':
          'برنامج من {n} درسًا مبني على العلاج المعرفي السلوكي للأرق، وهو العلاج الذي تضعه الأدلة الإكلينيكية أولًا للأرق المزمن. بلا حبوب، ويمكنك البدء مجانًا.',
      'welcomeB1': 'نافذة نوم مبنية على النوم الذي تحصل عليه فعلًا',
      'welcomeB2': 'مفكرة بدقيقتين هي التي تقرر التغيير القادم',
      'welcomeB3': 'دروس لعقل الثالثة فجرًا، لا لوقت النوم فقط',
      'onboardingDone': 'جهّز نافذتي',
      'intakeTitle': 'أربعة أسئلة',
      'intakeSub':
          'هذه تبني نافذة نومك الأولى. الإجابات التقريبية كافية، ويمكنك تغييرها لاحقًا.',
      'intakeWake': 'في أي ساعة تحتاج أن تستيقظ؟',
      'intakeBed': 'متى تذهب إلى السرير عادةً؟',
      'intakeLatency': 'كم دقيقة حتى تنام؟',
      'intakeAwake': 'كم دقيقة تبقى مستيقظًا في الليل؟',
      'intakeResultTitle': 'نافذة نومك الأولى',
      'intakeResultBody':
          'أنت في السرير {tib}، وتنام نحو {tst}. تبدأ نافذتك بطول {win}، من {bed} إلى {wake}.\n\nإنها أقصر من وقتك الحالي في السرير، وهذا مقصود: السرير الذي يُستخدم للنوم هو أول ما يعيده هذا البرنامج.',
      'intakeStart': 'ابدأ البرنامج',
      'intakeHours': '{n} ساعات',
      'adLabel': 'إعلان',
      'tonightKicker': 'الليلة',
      'windowTitle': 'نافذة نومك',
      'bedAt': 'إطفاء الضوء',
      'wakeAt': 'الاستيقاظ',
      'windowLength': 'في السرير',
      'tonightLesson': 'درس الليلة',
      'startLesson': 'اقرأه',
      'openLesson': 'افتح',
      'diaryCta': 'سجّل ليلة أمس',
      'diaryDone': 'ليلة أمس مسجّلة',
      'efficiency': 'كفاءة النوم',
      'effSub': 'من آخر {n} ليالٍ',
      'programProgress': '{a} من {b} درسًا مكتمل',
      'tonightTip': 'نصيحة',
      'factsAll': 'كل الحقائق',
      'factsAllSub': 'كل العبارات في قائمة واحدة',
      'factsTitle': 'حقائق عن النوم',
      'factsSub': '{f} عبارة قصيرة، كل واحدة قابلة للتحقق',
      'tonightTipBody':
          'ادخل السرير في وقت النافذة، لا قبله. وإن بقيت مستيقظًا ومحبَطًا نحو 20 دقيقة، فانهض واجلس في مكان خفيف الضوء حتى تصير نعسانًا.',
      'windTitle': 'التهيئة للنوم',
      'windSub': 'خمس وأربعون دقيقة ثابتة قبل فتح النافذة',
      'windPick': 'اختر من ثلاث إلى خمس خطوات',
      'windSaved': 'تم حفظ تهيئتك',
      'toolsTitle': 'أدوات',
      'thoughtTitle': 'سجل الأفكار',
      'thoughtSub': 'للجملة التي تأتي في الثالثة فجرًا',
      'thoughtSituation': 'ماذا حدث، أو ماذا كنت أفعل؟',
      'thoughtFeeling': 'الفكرة، في جملة واحدة',
      'thoughtFor': 'ما يدعمها',
      'thoughtAgainst': 'ما يعارضها',
      'thoughtAlt': 'جملة أعدل',
      'thoughtSave': 'احفظ السجل',
      'thoughtSaved': 'حُفظ. يمكنك قراءته في النهار.',
      'thoughtEmpty': 'لا سجلات بعد',
      'diaryTitle': 'مفكرة النوم',
      'diarySub': 'دقيقتان في الصباح. خمس ليالٍ تكفي لمراجعة.',
      'diaryBed': 'وقت النوم',
      'diaryWake': 'وقت النهوض',
      'diaryLatency': 'دقائق حتى النوم',
      'diaryAwake': 'دقائق مستيقظًا في الليل',
      'diaryQuality': 'كيف كانت الليلة؟',
      'diaryNap': 'دقائق القيلولة (أمس)',
      'diarySave': 'احفظ ليلة أمس',
      'diarySaved': 'حُفظت',
      'diaryEmpty': 'لا شيء مسجّل بعد. أول ليلة هي الليلة.',
      'diaryTimeInBed': 'الوقت في السرير',
      'diaryTimeAsleep': 'وقت النوم',
      'diaryDelete': 'احذف هذه الليلة',
      'diaryLast7': 'آخر سبع ليالٍ',
      'diaryReplace': 'سجّلت هذه الليلة سابقًا. الحفظ يستبدلها.',
      'qualityAwful': 'سيئة جدًا',
      'qualityPoor': 'ضعيفة',
      'qualityOk': 'مقبولة',
      'qualityGood': 'جيدة',
      'qualityGreat': 'نمت جيدًا',
      'reviewTitle': 'المراجعة الأسبوعية',
      'progressTitle': 'تقدّمك',
      'progressSub': 'كل ليلة سجّلتها، وما يقوله النمط.',
      'progressEmpty': 'سجّل بضع ليالٍ ليظهر النمط هنا.',
      'progressTarget': 'الهدف 85%',
      'progressBest': 'أفضل ليلة',
      'progressSpread': 'تفاوت وقت النوم',
      'progressSpreadSub':
          'كم تحرّك وقت إطفاء الضوء خلال الأسبوع الماضي. أقل من 30 دقيقة منتظم.',
      'progressLast14': 'الليالي الأربع عشرة الأخيرة',
      'progressLast': 'كل ليلة حتى الآن',
      'progressOpen': 'كل ليلة في رسم واحد',
      'reviewSub': 'تغيير واحد في الأسبوع، من أرقامك أنت.',
      'reviewNeed': 'سجّل {n} ليالٍ أخرى حتى تستطيع المراجعة تحريك نافذتك.',
      'reviewEfficiency': 'متوسط الكفاءة',
      'reviewAsleep': 'متوسط وقت النوم',
      'reviewLatency': 'متوسط دقائق الدخول في النوم',
      'reviewTib': 'متوسط الوقت في السرير',
      'reviewExtend': 'أضف 15 دقيقة إلى النافذة',
      'reviewShrink': 'اطرح 15 دقيقة',
      'reviewHold': 'أبقِ النافذة أسبوعًا آخر',
      'reviewApply': 'نفّذ',
      'reviewApplied': 'تم تحديث النافذة',
      'reviewWhyExtend':
          'عند 90 بالمئة أو أكثر، تسع دقائق من كل عشر في السرير نوم. استحقّت النافذة 15 دقيقة إضافية تُضاف عند وقت النوم؛ وقت الاستيقاظ لا يتحرك.',
      'reviewWhyShrink':
          'أقل من 85 بالمئة: جزء كبير من السرير يقظة. تُطرح 15 دقيقة من عند وقت النوم فيتركّز ضغط النوم؛ وقت الاستيقاظ لا يتحرك.',
      'reviewWhyHold':
          'بين 85 و90 بالمئة: انتظر، ودع أسبوعًا آخر من الأرقام يقرر.',
      'reviewNeedMore':
          'أقل من خمس ليالٍ مسجّلة. البرنامج لا يحرّك نافذة بناءً على ليلتين.',
      'reviewNow': 'نافذتك الآن',
      'reviewHistory': 'تغييرات النافذة',
      'programTitle': 'البرنامج',
      'programSub': '{n} درسًا في {s} مراحل. درس واحد في الليلة يكفي.',
      'programFree': '{a} من {b} درسًا مجانًا',
      'lessonLocked': 'مقفل',
      'lessonLockedBody':
          'هذا الدرس جزء من Pro. أي خطة تفتحه، وكل درس بعده.',
      'lessonUnlockAd': 'شاهد إعلانًا لفتح هذا الدرس',
      'lessonUnlockPro': 'اطّلع على الخطط',
      'lessonAction': 'الليلة',
      'stepOf': 'الخطوة {a} من {b}',
      'lessonDone': 'ضع علامة مقروء',
      'lessonRead': 'مقروء',
      'lessonNumber': 'الدرس {n}',
      'stageNumber': 'المرحلة {n}',
      'settingsTitle': 'الإعدادات',
      'settingsTheme': 'المظهر',
      'themeSystem': 'النظام',
      'themeLight': 'فاتح',
      'themeDark': 'داكن',
      'settingsLanguage': 'اللغة',
      'langSystem': 'لغة الجهاز',
      'settingsAbout': 'عن التطبيق وملاحظة صحية',
      'settingsPrivacy': 'الخصوصية',
      'settingsPrivacyBody':
          'مفكرتك ونافذتك وتقدمك تبقى على هذا الجهاز. لا حساب ولا نسخة على خادم. الخدمات التي يتصل بها التطبيق هي خطط Pro الاختيارية، اشتراكًا أو مدى الحياة (RevenueCat ومتجرك)، وفي الإصدارات التي تعمل فيها الإعلانات، Google AdMob الذي قد يستخدم معرّف إعلانات الجهاز لعرض الإعلانات وقياسها. يمكنك رفض التتبع على iOS وتبقى كل أجزاء التطبيق تعمل.',
      'settingsReset': 'إعادة ضبط كل شيء',
      'settingsResetConfirm':
          'هذا يمسح مفكرتك ونافذتك وإعداداتك على هذا الجهاز. هل تريد المتابعة؟',
      'settingsResetYes': 'إعادة الضبط',
      'developedBy': 'تطوير RoidNet',
      'website': 'الموقع',
      'contactWhatsapp': 'تواصل معنا على واتساب',
      'share': 'شارك التطبيق',
      'rate': 'قيّم التطبيق',
      'privacyPolicy': 'سياسة الخصوصية',
      'termsOfUse': 'شروط الاستخدام',
      'changeWindow': 'غيّر نافذة نومي',
      'changeWindowBody':
          'اضبط النافذة بنفسك. وستبقى المراجعة الأسبوعية تقترح التغيير الذي تشير إليه أرقامك.',
      'windowSaved': 'حُفظت النافذة',
      'nightsLogged': 'الليالي المسجّلة',
      'lessonsDone': 'الدروس المقروءة',
      'paywallTitle': 'افتح البرنامج كاملًا',
      'paywallSub': 'اختر الخطة التي تناسبك. كل خطة تفتح كل الدروس.',
      'paywallBullet1': 'كل الدروس الـ{n}، بما فيها العمل المعرفي',
      'paywallBullet2': 'عمل النافذة، وعقل الثالثة فجرًا، وخطة الحفاظ عليه',
      'paywallBullet3': 'استعد عملية الشراء من حساب متجرك',
      'planWeekly': 'أسبوعي',
      'planWeeklyPeriod': 'أسبوع واحد، ويتجدد كل أسبوع.',
      'planMonthly': 'شهري',
      'planMonthlyPeriod': 'شهر واحد، ويتجدد كل شهر.',
      'planYearly': 'سنوي',
      'planYearlyPeriod': 'سنة واحدة، ويتجدد كل سنة.',
      'planLifetime': 'مدى الحياة',
      'planLifetimePeriod': 'دفعة واحدة، ويبقى لك دائمًا.',
      'planYearlyDiscount': 'سنوي بسعر خاص',
      'planLifetimeDiscount': 'مدى الحياة بسعر خاص',
      'planBestValue': 'أفضل قيمة',
      'paywallTerms':
          'الاشتراكات تتجدد تلقائيًا حتى تلغيها. يمكنك الإلغاء في أي وقت من إعدادات المتجر. خطة مدى الحياة دفعة واحدة ولا تتجدد.',
      'paywallCta': 'افتح الآن',
      'paywallRestore': 'استعادة عملية شراء',
      'paywallLater': 'ليس الآن',
      'paywallLoading': 'جارٍ تحميل المتجر...',
      'paywallError': 'المتجر غير متاح الآن. دروسك المجانية تعمل كما هي.',
      'paywallRetry': 'حاول مرة أخرى',
      'paywallDiscountTitle': 'سعر أصغر، والفتح نفسه',
      'paywallDiscountSub':
          'هذا آخر عرض. سعران أقل، وكل واحد منهما يفتح كل الدروس.',
      'paywallDiscountCta': 'افتح بهذا السعر',
      'edit': 'تعديل',
      'howItWorks': 'كيف يعمل؟',
      'gotIt': 'فهمت',
      'rewardedTitle': 'افتح درسًا آخر مجانًا',
      'rewardedBody':
          'شاهد إعلانًا قصيرًا واحدًا فيفتح الدرس {n}. بلا دفع، ويبقى الدرس مفتوحًا.',
      'rewardedButton': 'شاهد إعلانًا وافتح الدرس {n}',
      'rewardedLoading': 'جارٍ تحميل الإعلان...',
      'rewardedFailed':
          'لم يُحمّل الإعلان، فلم يُفتح شيء. تحقق من الاتصال وحاول مرة أخرى.',
      'rewardedUnavailable':
          'الإعلانات غير متاحة في هذا الإصدار بعد، فلا يمكن فتح درس بهذه الطريقة الآن.',
      'rewardedDone': 'الدرس {n} مفتوح الآن.',
      'lessonNext': 'الدرس التالي',
      'lessonPrev': 'الدرس السابق',
      'lessonLockedNext':
          'شاهد إعلانًا واحدًا لفتح الدرس {n}، وهو الدرس المقفل التالي، أو افتح البرنامج كاملًا بخطة Pro.',
      'diaryEdit': 'تعديل هذه الليلة',
      'diaryDeleteConfirm': 'حذف ليلة {d}؟ تُحذف هذه الليلة فقط.',
      'diaryEditing': 'أنت تعدّل ليلة {d}. الحفظ يستبدل تلك الليلة.',
      'diaryCancelEdit': 'إلغاء التعديل',
      'diaryHelpTitle': 'كيف تعمل المفكرة؟',
      'diaryHelpBody':
          'كل صباح اكتب ليلة أمس في نحو دقيقتين: متى ذهبت إلى السرير، ومتى نهضت، وكم بقيت مستيقظًا تقريبًا. الأرقام التقريبية كافية. مثال: في السرير 11:00 م، والنهوض 7:00 ص، واليقظة في الليل 40 دقيقة. بعد 5 ليالٍ تستخدم المراجعة الأسبوعية هذه الأرقام لتحريك نافذة نومك. يمكنك تعديل أو حذف أي ليلة في الأسفل بزرّي تعديل وحذف.',
      'thoughtHelpTitle': 'كيف يعمل سجل الأفكار؟',
      'thoughtHelpBody':
          'حين تأتي جملة صعبة في الليل، مثل «لن أنام أبدًا بعد اليوم»، اكتبها هنا في النهار وأضف جملة أعدل، مثل «نمت نومًا سيئًا من قبل وأكملت يومي». في الليل تقرأ الجملة الأعدل بدل اختراع واحدة. سجلاتك لك: عدّل أو احذف أي سجل بالأزرار التي تحته.',
      'thoughtDeleteConfirm': 'حذف هذا السجل؟ يُحذف هذا السجل فقط.',
      'thoughtEdit': 'تعديل هذا السجل',
      'programHelpTitle': 'كيف يعمل البرنامج؟',
      'programHelpBody':
          'اقرأ درسًا واحدًا كل ليلة، بالترتيب. أول {a} من {b} درسًا مجانًا. الدرس المقفل يمكن فتحه واحدًا واحدًا بمشاهدة إعلان، أو فتح الكل مرة واحدة بخطة Pro. مثال: أنهِ الدرس 1 الليلة، والدرس 2 غدًا.',
      'consentOptions': 'خيارات خصوصية الإعلانات',
      'consentOptionsSub': 'غيّر خيارات موافقتك على الإعلانات',
      'disclaimerTitle': 'قبل أن تبدأ',
      'disclaimerLead': 'اقرأ هذا مرة واحدة قبل ليلتك الأولى.',
      'disclaimerBody':
          'هذا التطبيق برنامج تعليمي قائم على العلاج المعرفي السلوكي للأرق، وليس نصيحة طبية، ولا يشخّص أي حالة ولا يعالجها. وهو ليس بديلًا عن رعاية طبيب أو مختص نوم.\n\nلا تقُد السيارة ولا تشغّل آلات وأنت نعسان. وإن كنت حاملًا، أو تتناول دواءً، أو لديك حالة قلبية أو اضطراب صرع أو اضطراب ثنائي القطب أو انقطاع نفس نومي، أو كان مزاجك منخفضًا منذ أسابيع، فاستشر طبيبًا قبل أن تضيّق نومك.\n\nاطلب مساعدة طبية عند الشخير العالي مع توقفات في التنفس، أو الاستيقاظ بلهاث، أو النوم نهارًا دون سابق إنذار.',
      'disclaimerAccept': 'أفهم ذلك',
      'tonightSub': 'نافذة واحدة، ودرس واحد، وصفحة من المفكرة.',
      'diarySubShort': 'دقيقتان في الصباح',
      'awakeTitle': 'مستيقظ الآن',
      'visitTitle': 'استعدّ لموعد عن نومك',
      'visitSubtitle': 'ما الذي تدوّنه وما الذي تسأل عنه؟',
      'visitNightTitle': 'صِف ليلة عادية',
      'visitNight': 'خذ مفكرة نومك إن كانت لديك. قدّر متى غفوت، ومتى استيقظت، وكم مرة صحوت ليلًا. لا تؤخّر طلب المساعدة من أجل إكمال المفكرة.',
      'visitDayTitle': 'اشرح كيف يتأثر نهارك',
      'visitDay': 'فكّر في مثال واحد، مثل الغفوة أثناء الحديث أو صعوبة البقاء منتبهًا في العمل. اذكر القيلولة وأي أدوية أو مكملات تتناولها. لا تقد السيارة وأنت نعسان.',
      'visitQuestionTitle': 'حضّر سؤالًا واحدًا',
      'visitQuestion': 'إن لاحظ أحد توقف تنفسك أو سماع لهاث أثناء نومك، فأخبر المختص. يمكنك أن تسأله: هل أحتاج إلى تقييم للنوم؟ وما الذي أدوّنه قبل الموعد القادم؟',
      'visitDiaryOpen': 'افتح مفكرة النوم',
      'nightHelpLink': 'هل لديك شخير أو توقف في التنفس أو نعاس نهارًا؟',
      'nightQuick': 'خطوة هادئة في كل مرة',
      'awakeSubShort': 'ماذا تفعل في الثالثة فجرًا',
      'awakeSub': 'خطة الليلة التي ساءت، خطوة بخطوة',
      'awakeLead': 'سبع خطوات. اقرأ سطرًا، وافعل ما فيه، ثم اقرأ التالي.',
      'awakeRedFlag': 'إذا كان الشخير عاليًا مع توقفات في التنفس، أو استيقظت وأنت تلهث، أو تكرر شعورك بنعاس شديد نهارًا، فتحدّث مع مختص. لا يستطيع التطبيق معرفة السبب.',
      'awakeDone': 'رجوع إلى الليلة',
      'caffeineTitle': 'حد الكافيين',
      'caffeineSub': 'اعرف ما يتبقى في جسمك عند النوم',
      'caffeineSubShort': 'ما يتبقى عند النوم',
      'caffeineResult': 'الكافيين المقدّر الباقي في جسمك عند إطفاء الضوء',
      'caffeineMg': '{n} ملغ',
      'servingLineMl': '{mg} ملغ · {size} مل',
      'servingLineG': '{mg} ملغ · {size} غ',
      'caffeineAt': 'إطفاء الضوء {t}',
      'caffeineOk': 'منخفض بما يكفي، ويبعد أن يبقيك مستيقظًا. أبقِ آخر كوب كما هو.',
      'caffeineWatch': 'رقم يستحق الانتباه لنوم حساس. جرّب تقديم آخر كوب ساعة.',
      'caffeineMove': 'لا يزال مرتفعًا عند النوم. قدّم آخر كوب، أو اجعل كوب العصر منزوع الكافيين، لأسبوع واحد.',
      'caffeineDrinks': 'ما شربته اليوم',
      'caffeineWhen': 'متى كان آخر كوب',
      'caffeineLastCup': 'آخر كوب',
      'caffeineHalfLife': 'كم يسرع جسمك في التخلص منه',
      'caffeineHalfLifeValue': '{n} ساعات، عمر النصف',
      'caffeineNote': 'هذا حساب على متوسط الناس، لا قياس. وعمر النصف يختلف بالوراثة والتدخين والحمل وبعض الأدوية وحبوب منع الحمل. وإن كنت تحسّ بقهوة العصر في منتصف الليل، فرقمك أنت هو المهم.',
      'thoughtLead': 'جملة تأتي في الليل، وأعدل منها تقرأها بجانبها. في الثالثة فجرًا لا يستطيع أحد اختراع الأعدل، فتعرض الصفحة ما ينفع.',
      'thoughtLibrary': 'جمل تأتي في الليل',
      'thoughtMine': 'سجلاتك',
      'programNote': 'لا شيء هنا نصيحة طبية، ولا شيء يشخّص حالة. وإن كنت تشخر مع توقفات، أو تستيقظ بلهاث، أو تنام في النهار دون إنذار، فراجع طبيبًا قبل أن تغيّر شيئًا.',
      'factsNote': 'كل عبارة هنا مأخوذة من إرشادات إكلينيكية أو بحث منشور عن النوم. ولا واحدة منها تعد بنتيجة لشخص بعينه.',
      'factKindAll': 'الكل',
      'factKindScience': 'كيف يعمل',
      'factKindBody': 'الجسم',
      'factKindHabit': 'العادات',
      'factKindMind': 'العقل',
      'factKindDay': 'الضوء والطعام',
      'factKindCaution': 'راجع طبيبًا',
      'reviewNote': 'تحرّك المراجعة النافذة خمس عشرة دقيقة في المرة، ولا تحرّكها أبدًا على أقل من خمس ليالٍ. تغيير واحد في الأسبوع هو المنهج كله.',
      'intakeSeeWindow': 'اعرض نافذتي',
      'disclaimerFootnote': 'تبقى هذه الملاحظة في الإعدادات، تحت «عن التطبيق»، لتقرأها متى شئت.',
      'reviewTargetBand': 'الهدف من 85 إلى 90 بالمئة',
      'verdictNeedMore': 'سجّل خمس ليالٍ وستخبرك هذه الصفحة ما النمط.',
      'verdictLow': 'جزء كبير من سريرك يقظة. ستنقص المراجعة الأسبوعية النافذة خمس عشرة دقيقة.',
      'verdictDrift': 'نومك مستقر لكن وقت نومك يتغير. اختر وقت إطفاء ضوء واحدًا والتزم به أسبوعًا.',
      'verdictSteady': 'نومك مستقر: معظم وقتك في السرير نوم. أبقِ هذه النافذة أسبوعًا آخر.',
      'verdictImproving': 'آخر {n} ليالٍ أفضل من أول {n}: {a} نومًا مقابل {b}.',
      'spreadSteady': 'منتظم.',
      'spreadClose': 'قريب من الانتظام.',
      'spreadUnsteady': 'غير منتظم قليلًا.',
      'progressChartNote': 'كل عمود ليلة في السرير، والجزء المضيء هو النوم داخلها.',
      'progressChartTitle': 'آخر {n}',
      'progressAverageLine': 'المتوسط {d}',
      'progressLegendRose': 'اللون الوردي يعني كفاءة نوم أقل من 85 بالمئة في تلك الليلة.',
      'windSubShort': 'خمس وأربعون دقيقة قبل النافذة',
      'thoughtSubShort': 'للجملة التي تأتي في الثالثة فجرًا',
      'nights_one': 'ليلة واحدة',
      'nights_other': '{n} ليلة',
      'nights_zero': 'لا ليالٍ',
      'nights_two': 'ليلتان',
      'nights_few': '{n} ليالٍ',
      'nights_many': '{n} ليلة',
      'lessons_one': 'درس واحد',
      'lessons_other': '{n} درسًا',
      'lessons_zero': 'لا دروس',
      'lessons_two': 'درسان',
      'lessons_few': '{n} دروس',
      'lessons_many': '{n} درسًا',
    },
  };
}

extension Tr on BuildContext {
  String tr(String key, [Map<String, String> args = const {}]) =>
      Strings.of(this).t(key, args);

  /// A numeral the user will read: Latin digits in every language.
  String d(String value) => latinDigits(value);

  /// A clock time the way a person reads it: "11:05 PM", "11:05 م".
  String clock(String hhmm) =>
      clockLabel(hhmm, arabic: Localizations.localeOf(this).languageCode == 'ar');

  /// "6 h 30 m" from a minute count.
  String duration(int minutes) => Strings.of(this).duration(minutes);

  /// A sleep window as one line: "11:05 PM – 7:05 AM · 8h 15m". The times and
  /// the length come from one reading, so they cannot disagree on screen.
  String windowLine(String wakeAnchor, int windowMinutes) {
    final r = windowReading(wakeAnchor, windowMinutes);
    return '${clock(r.bed)} – ${clock(r.wake)} · ${duration(r.minutes)}';
  }

  /// A count with its noun. See [Strings.plural].
  String plural(String key, int n, [Map<String, String> args = const {}]) =>
      Strings.of(this).plural(key, n, args);
}
