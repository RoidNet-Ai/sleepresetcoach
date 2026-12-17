import '../art/scene_art.dart';
import 'facts.dart';
import 'lessons.dart';

/// Applied lessons follow the core course so stored completion IDs stay stable.
const practicalSleepLessons = <Lesson>[
  Lesson(
    index: 0,
    stage: 1,
    scene: Scene.notebook,
    titleEn: 'An estimate is enough',
    titleAr: 'التقدير يكفي',
    bodyEn: 'A sleep diary is useful even when you do not know exactly when you fell asleep. In the morning, write your best estimate. Note which parts you are unsure about instead of trying to reconstruct the whole night.\n\nIf one entry says about half an hour and another says much longer, that is already useful context. It is all right to leave a night blank when you cannot remember. Give a clinician your estimates as estimates, rather than treating your diary as a test.',
    bodyAr: 'تفيد مفكرة النوم حتى إن لم تعرف متى غفوت بالضبط. في الصباح، اكتب أفضل تقدير تستطيع تقديمه. دوّن ما لست متأكدًا منه بدل محاولة استعادة تفاصيل الليلة كلها.\n\nإذا سجّلت نحو نصف ساعة ليلة، ووقتًا أطول بكثير في ليلة أخرى، فهذه معلومة مفيدة. لا بأس بترك ليلة فارغة إذا لم تتذكرها. أخبر المختص أن الأوقات تقريبية، ولا تتعامل مع المفكرة كأنها اختبار.',
    actionEn: 'Tomorrow, make one diary entry from memory. Leave out any detail you cannot estimate.',
    actionAr:
        'غدًا، دوّن ليلة واحدة من الذاكرة واترك أي تفصيل لا تستطيع تقديره.',
  ),
  Lesson(
    index: 0,
    stage: 2,
    scene: Scene.nightstand,
    titleEn: 'A quiet option that fits your room',
    titleAr: 'خيار هادئ يناسب غرفتك',
    bodyEn: 'You may share a room, live in a small space or find it difficult to get out of bed safely. You do not need a separate room to plan a quiet night-time option. Choose a spot or a position you can reach without rushing, with enough light to move safely.\n\nPick one low-key thing to do, such as opening a familiar book or listening to a quiet recording. If getting up is not safe for you, stay where you are and ask a clinician how to adapt the routine.',
    bodyAr: 'قد تشارك الغرفة مع شخص آخر، أو تعيش في مساحة صغيرة، أو يصعب عليك النهوض بأمان. لا تحتاج إلى غرفة منفصلة كي تختار شيئًا هادئًا تفعله ليلًا. حدّد مكانًا أو وضعية تصل إليها بلا استعجال، مع إضاءة تكفي للتحرّك بأمان.\n\nاختر نشاطًا بسيطًا، مثل فتح كتاب مألوف أو سماع تسجيل هادئ. وإذا لم يكن النهوض آمنًا لك، فابقَ في مكانك واسأل مختصًا كيف تعدّل الروتين بما يناسبك.',
    actionEn: 'Choose one quiet option and set it within reach before bed.',
    actionAr: 'اختر نشاطًا هادئًا وضع ما تحتاجه في متناولك قبل النوم.',
  ),
  Lesson(
    index: 0,
    stage: 3,
    scene: Scene.shield,
    titleEn: 'Plan the morning after',
    titleAr: 'خطّط للصباح التالي',
    bodyEn: 'If you feel sleepy enough that you might doze while driving or using equipment, delay that activity and find a safer way to get where you need to go. Do not try to keep to a schedule at the expense of safety.\n\nBefore a busy day, think of one fallback you can arrange: a lift, public transport or moving a task that needs your full attention. If daytime sleepiness is persistent or you keep nodding off unexpectedly, talk to a clinician rather than tightening your sleep window.',
    bodyAr: 'إذا كنت تشعر بنعاس قد يجعلك تغفو أثناء القيادة أو استخدام معدات، فأجّل ذلك وابحث عن وسيلة أكثر أمانًا للوصول إلى وجهتك. لا تتمسك بجدول النوم على حساب سلامتك.\n\nقبل يوم مزدحم، فكّر في بديل تستطيع ترتيبه: أن يوصلك شخص، أو أن تستخدم النقل العام، أو تؤجل مهمة تحتاج إلى تركيز تام. إذا استمر النعاس نهارًا أو غفوت دون قصد مرارًا، فتحدّث مع مختص بدل تضييق نافذة النوم.',
    actionEn: 'Name one task you would postpone if you were too sleepy to do it safely.',
    actionAr: 'حدّد مهمة واحدة تؤجّلها إذا منعك النعاس من أدائها بأمان.',
  ),
  Lesson(
    index: 0,
    stage: 4,
    scene: Scene.worryLoop,
    titleEn: 'Park one unfinished task',
    titleAr: 'ضع مهمة واحدة جانبًا',
    bodyEn: 'You remember an unfinished task just as you turn out the light. You do not need to solve it in bed. Write what the next action is, where the task lives, and when you will look at it. For example: check the date in the appointment email after breakfast.\n\nIf the thought returns, remind yourself that you have captured the next action. You do not need to write it again or check the email tonight. Return to a quiet activity rather than trying to force sleep.',
    bodyAr: 'تتذكر مهمة لم تنتهِ منها لحظة إطفاء الضوء. لا يلزم حلّها في السرير. اكتب الخطوة التالية، وأين تجد ما تحتاجه، ومتى ستعود إليه. مثلًا: أراجع تاريخ الموعد في الرسالة بعد الفطور.\n\nإذا عادت الفكرة، تذكّر أنك دوّنت الخطوة التالية. لا حاجة إلى كتابتها مرة أخرى أو فتح الرسالة الليلة. عُد إلى نشاط هادئ بدل محاولة إجبار نفسك على النوم.',
    actionEn:
        'Write one line about a task you can safely leave until tomorrow.',
    actionAr: 'اكتب سطرًا عن مهمة يمكنك تأجيلها إلى الغد دون مشكلة.',
  ),
  Lesson(
    index: 0,
    stage: 5,
    scene: Scene.windDown,
    titleEn: 'A wind-down without a spare hour',
    titleAr: 'تهيّأ للنوم من دون ساعة فراغ',
    bodyEn: 'A caregiver or shift worker may not have a long evening routine. Give yourself a short version you can use on busy nights. Choose one thing that marks the end of the day for you, such as putting tomorrow’s bag by the door, then choose one quiet thing you like.\n\nYou do not have to carry out the whole routine. Try the shorter version tonight and notice if it was easy to repeat. Keep any duties and care needs that cannot wait. The routine should fit your evening, rather than become another task you have to finish.',
    bodyAr: 'قد لا يجد من يرعى شخصًا أو يعمل بنظام الورديات وقتًا لروتين مسائي طويل. اختر نسخة قصيرة لليالي المزدحمة. حدّد عملًا واحدًا يخبرك بأن اليوم انتهى، مثل وضع حقيبة الغد عند الباب، ثم اختر نشاطًا هادئًا تحبه.\n\nلا يلزم أن تنفّذ الروتين كله. جرّب النسخة القصيرة الليلة ولاحظ هل يسهل تكرارها. لا تؤجّل واجبًا أو حاجة للرعاية لا تحتمل الانتظار. اجعل الروتين مناسبًا لمساءك بدل أن يصبح مهمة إضافية عليك إنهاؤها.',
    actionEn: 'Pick one small preparation for tomorrow and one quiet thing to do afterwards.',
    actionAr: 'اختر أمرًا بسيطًا تحضّره للغد ونشاطًا هادئًا تفعله بعده.',
  ),
  Lesson(
    index: 0,
    stage: 6,
    scene: Scene.shield,
    titleEn: 'What to tell a sleep clinician',
    titleAr: 'ماذا تخبر المختص عن نومك؟',
    bodyEn: 'Bring one example of a typical night, one example of how you feel during the day, and anything another person noticed while you were asleep. A short diary may help, but you do not have to fill one out before asking for help.\n\nMention loud snoring with breathing pauses, gasping or persistent daytime sleepiness. An app or watch cannot confirm or rule out sleep apnea. A clinician can decide whether testing is appropriate. Keep any medication or treatment plan unchanged unless your clinician tells you otherwise.',
    bodyAr: 'حضّر مثالًا عن ليلة عادية، ومثالًا عن شعورك في النهار، وما لاحظه شخص آخر أثناء نومك. قد تفيد مفكرة قصيرة، لكن لا يلزم إكمالها قبل طلب المساعدة.\n\nاذكر الشخير العالي المصحوب بتوقف التنفس، أو اللهاث أثناء النوم، أو النعاس المستمر نهارًا. لا يستطيع تطبيق أو ساعة تأكيد انقطاع النفس أثناء النوم أو استبعاده. المختص يقرّر إن كنت تحتاج إلى فحص. لا تغيّر دواءك أو علاجك من دون الرجوع إليه.',
    actionEn: 'Write one sleep concern, one daytime example, and one question for a clinician.',
    actionAr:
        'اكتب مشكلة واحدة في نومك ومثالًا نهاريًا وسؤالًا تريد طرحه على مختص.',
  ),
];

const practicalSleepFacts = <SleepFact>[
  SleepFact(
    'A diary records estimates and patterns. It does not measure sleep stages or diagnose a sleep disorder.',
    'تسجّل المفكرة تقديرات وأنماطًا، لكنها لا تقيس مراحل النوم ولا تشخّص اضطرابًا فيه.',
    kind: FactKind.science,
  ),
  SleepFact(
    'If you wake unsure how long you slept, a rough estimate is more useful than an exact time you had to guess.',
    'إذا استيقظت ولا تعرف كم نمت، فالتقدير التقريبي أنفع من رقم دقيق تخمّنه.',
    kind: FactKind.habit,
  ),
  SleepFact(
    'A sleep diary can include naps and daytime sleepiness as well as the hours you spent in bed.',
    'يمكن أن تشمل مفكرة النوم القيلولة والنعاس نهارًا، إلى جانب الوقت الذي قضيته في السرير.',
    kind: FactKind.day,
  ),
  SleepFact(
    'What another person sees or hears during your sleep can be useful to tell a clinician.',
    'قد يفيد إخبار المختص بما رآه أو سمعه شخص آخر أثناء نومك.',
    kind: FactKind.body,
  ),
  SleepFact(
    'Do not drive if you are too sleepy to stay alert. Delay the trip or arrange another way to travel.',
    'لا تقد السيارة إذا حال النعاس دون بقائك منتبهًا. أجّل الرحلة أو رتّب وسيلة أخرى للتنقّل.',
    kind: FactKind.caution,
  ),
  SleepFact(
    'A sleep study can help a clinician check for sleep apnea. A phone or watch cannot rule it out.',
    'تساعد دراسة النوم المختص على التحقق من انقطاع النفس أثناء النوم. لا يستطيع الهاتف أو الساعة استبعاده.',
    kind: FactKind.caution,
  ),
];
