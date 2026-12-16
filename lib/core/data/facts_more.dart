import 'facts.dart';

/// Twenty more statements, in the same voice as the rest: each one says
/// something that can be checked, and the ones that carry a referral say so
/// plainly rather than hinting.
const List<SleepFact> factsMore = [
  SleepFact(
    'Sleeping tablets of the Z-drug and benzodiazepine families shorten the time to fall asleep by minutes rather than hours, and lose most of that effect within a few weeks.',
    'حبوب النوم من عائلتي Z-drug والبنزوديازيبين تقصّر زمن الدخول في النوم بدقائق لا بساعات، وتفقد معظم ذلك الأثر خلال أسابيع.',
    kind: FactKind.caution,
  ),
  SleepFact(
    'Waking with a dry mouth, a headache, or a bed partner who has heard you stop breathing are reasons to ask a doctor about sleep apnea before treating insomnia.',
    'الاستيقاظ بفم جاف أو صداع، أو شريك سمعك تتوقف عن التنفس، أسباب لسؤال الطبيب عن انقطاع النفس النومي قبل علاج الأرق.',
    kind: FactKind.caution,
  ),
  SleepFact(
    'An irresistible urge to move the legs in the evening, worse at rest, is restless legs syndrome, and it has its own treatment. It is not insomnia and this program does not fix it.',
    'الحاجة القهرية لتحريك الساقين مساءً، وتزداد عند الراحة، هي متلازمة تململ الساقين ولها علاجها الخاص. ليست أرقًا، وهذا البرنامج لا يعالجها.',
    kind: FactKind.caution,
  ),
  SleepFact(
    'Loud snoring with pauses in breathing and daytime sleepiness together are the classic picture of sleep apnea, which needs a clinician and a sleep study, not a habit change.',
    'الشخير العالي مع توقفات في التنفس ونعاس نهاري معًا هي الصورة الكلاسيكية لانقطاع النفس النومي، وتحتاج طبيبًا ودراسة نوم، لا تغيير عادات.',
    kind: FactKind.caution,
  ),
  SleepFact(
    'Low mood and insomnia travel together, and treating one usually helps the other. If the low mood is the larger problem, that is what to bring to a clinician first.',
    'المزاج المنخفض والأرق يسافران معًا، وعلاج أحدهما يساعد الآخر عادة. وإن كان المزاج هو المشكلة الأكبر، فهو ما تعرضه على الطبيب أولًا.',
    kind: FactKind.caution,
  ),
  SleepFact(
    'Alcohol reduces the time to fall asleep and then fragments the second half of the night, so a nightcap buys the first hour with the last three.',
    'الكحول تقصّر زمن الدخول في النوم ثم تمزّق نصف الليل الثاني، فالكأس قبل النوم تشتري الساعة الأولى بالثلاث الأخيرة.',
    kind: FactKind.day,
  ),
  SleepFact(
    'A heavy meal within two hours of bed increases reflux and broken sleep in people prone to it; a light snack does not.',
    'الوجبة الثقيلة قبل النوم بساعتين تزيد الارتجاع وتقطّع النوم عند من يستعدّ له؛ أما الوجبة الخفيفة فلا.',
    kind: FactKind.day,
  ),
  SleepFact(
    'Regular moderate exercise improves sleep quality in adults with insomnia, and it does not need to be in the evening to help.',
    'الحركة المعتدلة المنتظمة تحسّن جودة النوم عند البالغين المصابين بالأرق، ولا يشترط أن تكون في المساء لتساعد.',
    kind: FactKind.habit,
  ),
  SleepFact(
    'A bedroom around 18 to 19 degrees Celsius suits most adults; a warm room raises the number of awakenings even when the total hours stay the same.',
    'حرارة غرفة النوم حول 18 إلى 19 درجة مئوية تناسب معظم البالغين؛ والغرفة الدافئة ترفع عدد مرات الاستيقاظ حتى لو بقيت الساعات نفسها.',
    kind: FactKind.habit,
  ),
  SleepFact(
    'Going to bed at the same time every night matters less than getting up at the same time every morning, because the wake time is what sets the clock.',
    'الذهاب إلى السرير في الوقت نفسه كل ليلة أقل أهمية من الاستيقاظ في الوقت نفسه كل صباح، لأن وقت الاستيقاظ هو ما يضبط الساعة.',
    kind: FactKind.science,
  ),
  SleepFact(
    'Sleep need is stable in an adult and cannot be trained down. What can be trained is the time spent in bed, which is what this program changes.',
    'حاجة النوم ثابتة عند البالغ ولا يمكن تعويدها على الانخفاض. الذي يمكن ضبطه هو الوقت الذي تمضيه في السرير، وهو ما يغيّره هذا البرنامج.',
    kind: FactKind.science,
  ),
  SleepFact(
    'The urge to sleep in the afternoon is built into the body clock and appears in most adults somewhere between one and four o\'clock.',
    'الرغبة في النوم بعد الظهر جزء من ساعة الجسم، وتظهر عند معظم البالغين بين الواحدة والرابعة.',
    kind: FactKind.science,
  ),
  SleepFact(
    'Waking at three in the morning and feeling alert is common in insomnia and is not a sign of a serious illness on its own.',
    'الاستيقاظ في الثالثة فجرًا مع شعور بالتنبه شائع في الأرق، وليس بذاته علامة على مرض خطير.',
    kind: FactKind.mind,
  ),
  SleepFact(
    'Checking the clock during the night makes the waking longer, because the calculation of hours left is itself a small alarm.',
    'النظر إلى الساعة في الليل يطيل الاستيقاظ، لأن حساب الساعات المتبقية إنذار صغير في حد ذاته.',
    kind: FactKind.mind,
  ),
  SleepFact(
    'A thought written down at night loses much of its power by morning; a thought rehearsed in the dark gains it.',
    'الفكرة المكتوبة في الليل تفقد كثيرًا من قوتها في الصباح؛ والفكرة التي تُراجع في الظلام تكتسبها.',
    kind: FactKind.mind,
  ),
  SleepFact(
    'Worrying about sleep is the single most reliable way to keep it away, which is why every stage of this program aims at the worry as well as the habit.',
    'القلق بشأن النوم أضمن طريقة لإبعاده، ولهذا تستهدف كل مرحلة في هذا البرنامج القلق كما تستهدف العادة.',
    kind: FactKind.mind,
  ),
  SleepFact(
    'Napping in the late afternoon takes sleep pressure away from the coming night, even when the nap is short.',
    'القيلولة في آخر العصر تأخذ من ضغط النوم الذي تحتاجه الليلة القادمة، حتى لو كانت قصيرة.',
    kind: FactKind.day,
  ),
  SleepFact(
    'Bright light in the last hour before bed delays sleep onset for most people; a dim room is the cheapest sleep aid there is.',
    'الضوء الساطع في الساعة الأخيرة قبل النوم يؤخر الدخول في النوم عند معظم الناس؛ والغرفة الخافتة أرخص مساعد للنوم.',
    kind: FactKind.habit,
  ),
  SleepFact(
    'A warm shower an hour or two before bed helps because the skin cools afterwards, and the drop in temperature is part of the signal for sleep.',
    'الحمام الدافئ قبل النوم بساعة أو ساعتين يساعد لأن الجلد يبرد بعده، وانخفاض الحرارة جزء من إشارة النوم.',
    kind: FactKind.habit,
  ),
  SleepFact(
    'People who recover from insomnia usually keep two habits for years: a fixed wake time and leaving the bed when they are awake. Both cost nothing.',
    'من يتعافون من الأرق يحفظون عادتين لسنوات: وقت استيقاظ ثابت وترك السرير عند الاستيقاظ. كلتاهما بلا تكلفة.',
    kind: FactKind.habit,
  ),
];
