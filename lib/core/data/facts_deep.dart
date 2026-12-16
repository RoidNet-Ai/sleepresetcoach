import 'facts.dart';

/// The rest of the fact list. Each one is a statement a person could check, and
/// none of them promises an outcome for an individual. Kept in its own file so
/// the first set stays readable.
const List<SleepFact> factsDeep = [
  // -------------------------------------------------------------- how it works
  SleepFact(
    'Sleep is governed by two systems: sleep pressure, which builds while you are awake, and the body clock, which decides when sleep is possible.',
    'ينظّم النوم جهازان: ضغط النوم الذي يتراكم وأنت مستيقظ، وساعة الجسم التي تقرر متى يكون النوم ممكنًا.',
    kind: FactKind.science,
  ),
  SleepFact(
    'Sleep pressure comes from a substance called adenosine that collects in the brain while you are awake. Caffeine blocks its receptor; it does not remove it.',
    'ضغط النوم يأتي من مادة تُسمى الأدينوزين تتراكم في الدماغ أثناء يقظتك. والكافيين يسد مستقبلها، ولا يزيلها.',
    kind: FactKind.science,
  ),
  SleepFact(
    'Deep sleep is concentrated in the first half of the night, and dream sleep in the second. Cutting a night short takes more from dreams than from deep sleep.',
    'النوم العميق يتركّز في النصف الأول من الليل، ونوم الأحلام في النصف الثاني. وقطع الليل من آخره يأخذ من الأحلام أكثر مما يأخذ من النوم العميق.',
    kind: FactKind.science,
  ),
  SleepFact(
    'Core body temperature falls before sleep begins and starts to rise about two hours before you wake. A cool room helps that fall happen.',
    'تنخفض حرارة الجسم الأساسية قبل بدء النوم، وتبدأ بالارتفاع قبل استيقاظك بنحو ساعتين. والغرفة الباردة تساعد هذا الانخفاض.',
    kind: FactKind.science,
  ),
  SleepFact(
    'A sleep cycle is about ninety minutes on average, but normal cycles range from roughly seventy to a hundred and twenty minutes, and they change across the night.',
    'دورة النوم نحو تسعين دقيقة في المتوسط، لكن الدورات الطبيعية تتراوح تقريبًا بين سبعين ومئة وعشرين دقيقة، وتتغير خلال الليل.',
    kind: FactKind.science,
  ),
  SleepFact(
    'Melatonin is a timing signal, not a sedative. It shifts the clock more than it makes you sleepy.',
    'الميلاتونين إشارة توقيت، لا مهدئ. وهو يحرّك الساعة أكثر مما يجعلك نعسانًا.',
    kind: FactKind.science,
  ),
  SleepFact(
    'Light in the morning moves the body clock earlier; bright light late at night moves it later.',
    'الضوء في الصباح يقدّم ساعة الجسم، والضوء القوي في آخر الليل يؤخرها.',
    kind: FactKind.science,
  ),
  SleepFact(
    'Falling asleep within thirty minutes is normal for adults. Needing an hour every night is the pattern worth changing.',
    'الدخول في النوم في غضون ثلاثين دقيقة طبيعي عند البالغين. أما احتياج ساعة كل ليلة فهو النمط الذي يستحق التغيير.',
    kind: FactKind.science,
  ),
  SleepFact(
    'Total sleep time tends to fall with age, and night wakings tend to increase. Both are common and neither is a disease on its own.',
    'إجمالي وقت النوم يميل إلى الانخفاض مع العمر، والاستيقاظات الليلية تميل إلى الزيادة. كلاهما شائع، وليس أي منهما مرضًا بحد ذاته.',
    kind: FactKind.science,
  ),
  SleepFact(
    'Healthy adults usually sleep 85% to 95% of the time they spend in bed.',
    'البالغون الأصحاء ينامون عادة من 85 إلى 95 بالمئة من الوقت الذي يقضونه في السرير.',
    kind: FactKind.science,
  ),
  SleepFact(
    'Alertness reaches its lowest point for most people between three and five in the morning, which is why that is the hour of waking.',
    'أدنى مستوى لليقظة عند معظم الناس بين الثالثة والخامسة فجرًا، ولهذا تكون تلك هي ساعة الاستيقاظ.',
    kind: FactKind.science,
  ),
  SleepFact(
    'One night of four hours is enough to slow reaction time the next day, even when the person feels fine.',
    'ليلة واحدة من أربع ساعات تكفي لإبطاء زمن ردّ الفعل في اليوم التالي، حتى إذا شعر الشخص أنه بخير.',
    kind: FactKind.science,
  ),

  // ------------------------------------------------------------------- body
  SleepFact(
    'Alcohol shortens the time it takes to fall asleep and then lightens and fragments the second half of the night.',
    'الكحول يقصّر وقت الدخول في النوم، ثم يجعل النصف الثاني من الليل أخفّ وأكثر تمزقًا.',
    kind: FactKind.body,
  ),
  SleepFact(
    'Untreated sleep apnoea is linked to higher blood pressure and higher cardiovascular risk, and treatment reduces both.',
    'انقطاع النفس النومي غير المعالَج مرتبط بارتفاع ضغط الدم وبارتفاع خطر القلب والأوعية، والعلاج يقلل الاثنين.',
    kind: FactKind.body,
  ),
  SleepFact(
    'Restless legs are usually worse in the evening and at rest. Clinicians often check iron status, because low iron can be part of it.',
    'تململ الساقين يكون عادة أسوأ في المساء وعند الراحة. والفحص الطبي يتحقق غالبًا من مخزون الحديد، لأن نقصه قد يكون جزءًا من الحالة.',
    kind: FactKind.body,
  ),
  SleepFact(
    'Insomnia and depression run together in both directions: poor sleep raises the risk of low mood, and low mood disturbs sleep.',
    'الأرق والاكتئاب يسيران معًا في الاتجاهين: النوم السيئ يرفع خطر المزاج المنخفض، والمزاج المنخفض يضطرب النوم.',
    kind: FactKind.body,
  ),
  SleepFact(
    'Thyroid problems, chronic pain, and the hot flushes of menopause can all disturb sleep, and all three are treatable.',
    'مشاكل الغدة الدرقية، والألم المزمن، والهبّات الساخنة في سن اليأس، كلها قد تضطرب النوم، وكلها قابلة للعلاج.',
    kind: FactKind.body,
  ),
  SleepFact(
    'A blocked nose and reflux are two common reasons for waking between two and four in the morning.',
    'انسداد الأنف والارتجاع سببان شائعان للاستيقاظ بين الثانية والرابعة فجرًا.',
    kind: FactKind.body,
  ),
  SleepFact(
    'Snoring with pauses in breathing is a reason to see a doctor, not a reason to buy earplugs.',
    'الشخير مع توقفات في التنفس سبب لزيارة طبيب، لا سبب لشراء سدادات أذن.',
    kind: FactKind.caution,
  ),
  SleepFact(
    'Pregnancy changes sleep from the first trimester, and sleep restriction should not be started on your own during it.',
    'الحمل يغيّر النوم من الثلث الأول، ولا ينبغي البدء بتضييق النوم بنفسك خلاله.',
    kind: FactKind.caution,
  ),
  SleepFact(
    'In older adults a long daytime nap can take away the pressure that the coming night needs.',
    'عند كبار السن، قد تسحب القيلولة الطويلة نهارًا الضغط الذي تحتاجه الليلة القادمة.',
    kind: FactKind.body,
  ),
  SleepFact(
    'Nicotine is a stimulant. A cigarette close to bedtime delays sleep, and withdrawal wakes smokers in the second half of the night.',
    'النيكوتين منبّه. والسيجارة قرب النوم تؤخر النوم، والانسحاب يوقظ المدخنين في النصف الثاني من الليل.',
    kind: FactKind.body,
  ),

  // ------------------------------------------------------------------ habits
  SleepFact(
    'Stimulus control means the bed is used for sleep and sex only, and you leave it when you are awake and frustrated.',
    'التحكم بالمثيرات يعني أن السرير للنوم والعلاقة الزوجية فقط، وأن تتركه حين تكون مستيقظًا ومحبَطًا.',
    kind: FactKind.habit,
  ),
  SleepFact(
    'The twenty-minute rule is a guide, not a clock reading. Return to bed when your eyelids are heavy, not when the time is up.',
    'قاعدة العشرين دقيقة دليل، لا قراءة ساعة. ارجع إلى السرير حين تثقل جفونك، لا حين ينتهي الوقت.',
    kind: FactKind.habit,
  ),
  SleepFact(
    'A fixed wake time does more for the clock than a fixed bedtime does.',
    'وقت استيقاظ ثابت يفعل للساعة أكثر مما يفعله وقت نوم ثابت.',
    kind: FactKind.habit,
  ),
  SleepFact(
    'A weekend lie-in of two hours or more works like a small westward flight: it delays the clock for the whole week.',
    'إطالة النوم في نهاية الأسبوع ساعتين أو أكثر تعمل كرحلة غربًا قصيرة: تؤخر الساعة للأسبوع كله.',
    kind: FactKind.habit,
  ),
  SleepFact(
    'A nap longer than thirty minutes takes pressure away from the coming night.',
    'القيلولة الأطول من ثلاثين دقيقة تسحب من ضغط الليلة القادمة.',
    kind: FactKind.habit,
  ),
  SleepFact(
    'A consistent routine in the thirty to forty-five minutes before bed is linked to falling asleep faster.',
    'روتين ثابت في الثلاثين إلى الخمس والأربعين دقيقة قبل النوم مرتبط بدخول أسرع في النوم.',
    kind: FactKind.habit,
  ),
  SleepFact(
    'Watching the clock at night raises arousal. Turning the clock away is a treatment step, not a superstition.',
    'مراقبة الساعة ليلًا ترفع التنبيه. وإدارة الساعة بعيدًا خطوة علاجية، لا خرافة.',
    kind: FactKind.habit,
  ),
  SleepFact(
    'Five nights of diary is the minimum before the window is changed. The programme will not move on two.',
    'خمس ليالٍ من المفكرة هي الحد الأدنى قبل تغيير النافذة. والبرنامج لا يحرّك شيئًا على ليلتين.',
    kind: FactKind.habit,
  ),
  SleepFact(
    'A cool, dark, quiet room is associated with better sleep. Cool here means roughly eighteen to twenty degrees.',
    'الغرفة الباردة والمظلمة والهادئة مرتبطة بنوم أفضل. والباردة هنا تعني نحو ثمانية عشر إلى عشرين درجة.',
    kind: FactKind.habit,
  ),
  SleepFact(
    'Going to bed earlier to catch up usually increases the time you spend awake in bed, because the pressure is not there yet.',
    'الذهاب إلى السرير أبكر للتعويض يزيد عادة الوقت الذي تقضيه مستيقظًا في السرير، لأن الضغط لم يبنَ بعد.',
    kind: FactKind.habit,
  ),
  SleepFact(
    'Reading in bed is fine only if you leave when your eyes are heavy. Staying awake there teaches the bed the wrong lesson.',
    'القراءة في السرير لا بأس بها فقط إن تركت السرير حين تثقل جفونك. أما البقاء مستيقظًا فيه فيعلّم السرير الدرس الخطأ.',
    kind: FactKind.habit,
  ),
  SleepFact(
    'Seven days of the same wake time is the fastest way to anchor the clock, and it works even after bad nights.',
    'سبعة أيام على وقت الاستيقاظ نفسه هي أسرع طريق لتثبيت الساعة، وتعمل حتى بعد الليالي السيئة.',
    kind: FactKind.habit,
  ),

  // -------------------------------------------------------------------- mind
  SleepFact(
    'Thoughts at three in the morning are predictions made by a tired brain, not evidence about tomorrow.',
    'أفكار الثالثة فجرًا تنبؤات يصنعها دماغ متعب، وليست دليلًا عن الغد.',
    kind: FactKind.mind,
  ),
  SleepFact(
    'A scheduled worry time in the early evening reduces night-time worry for many people, because the worry has somewhere to go.',
    'موعد قلق محدد في أول المساء يقلل القلق الليلي عند كثير من الناس، لأن القلق يجد مكانًا يذهب إليه.',
    kind: FactKind.mind,
  ),
  SleepFact(
    'Paradoxical intention, giving yourself permission to stay awake, is a standard part of CBT-I and lowers the effort that keeps the body alert.',
    'النية المعاكسة، أي السماح لنفسك بالبقاء مستيقظًا، جزء قياسي من العلاج المعرفي السلوكي للأرق، وتخفض الجهد الذي يبقي الجسم متنبهًا.',
    kind: FactKind.mind,
  ),
  SleepFact(
    'The more catastrophic a person\'s beliefs about a bad night are, the worse the following night tends to be.',
    'كلما كانت معتقدات الشخص عن الليلة السيئة أكثر كارثية، كانت الليلة التالية أسوأ عادة.',
    kind: FactKind.mind,
  ),
  SleepFact(
    'Many people with insomnia underestimate how long they slept, sometimes by an hour or more, when their report is compared with a sleep study.',
    'كثير من المصابين بالأرق يقللون من مدة نومهم، أحيانًا بساعة أو أكثر، حين تُقارن روايتهم بدراسة نوم.',
    kind: FactKind.mind,
  ),
  SleepFact(
    'Breathing out for longer than you breathe in lowers arousal within a few minutes. Ten slow rounds is a practical dose.',
    'الزفير الأطول من الشهيق يخفض التنبيه في دقائق. وعشر جولات بطيئة جرعة عملية.',
    kind: FactKind.mind,
  ),
  SleepFact(
    'Writing tomorrow\'s tasks down before bed reduces pre-sleep worry in studies, because the mind stops holding them.',
    'كتابة مهام الغد قبل النوم تقلل القلق قبل النوم في الدراسات، لأن العقل يتوقف عن حملها.',
    kind: FactKind.mind,
  ),
  SleepFact(
    'In trials, CBT-I roughly halves the time it takes to fall asleep and cuts time awake in the night by about an hour.',
    'في الدراسات، يخفض العلاج المعرفي السلوكي للأرق وقت الدخول في النوم إلى نحو النصف، ويقلل الوقت المستيقظ ليلًا نحو ساعة.',
    kind: FactKind.mind,
  ),
  SleepFact(
    'Behavioural changes usually take two to four weeks to show in the diary. A single night cannot confirm or deny them.',
    'التغييرات السلوكية تحتاج عادة أسبوعين إلى أربعة لتظهر في المفكرة. وليلة واحدة لا تؤكدها ولا تنفيها.',
    kind: FactKind.mind,
  ),
  SleepFact(
    'Reassurance on its own rarely changes insomnia. Changing what happens around the bed does.',
    'الطمأنة وحدها نادرًا ما تغيّر الأرق. الذي يغيّره هو ما يحدث حول السرير.',
    kind: FactKind.mind,
  ),

  // --------------------------------------------------------------------- day
  SleepFact(
    'Ten to thirty minutes outdoors in the morning gives far more light than any indoor lamp, even under cloud.',
    'عشر إلى ثلاثين دقيقة في الخارج صباحًا تعطي ضوءًا أكثر بكثير من أي مصباح داخلي، حتى تحت السحاب.',
    kind: FactKind.day,
  ),
  SleepFact(
    'Caffeine has a half-life of about five to six hours in most adults, so an afternoon coffee is still active at bedtime.',
    'عمر النصف للكافيين نحو خمس إلى ست ساعات عند معظم البالغين، فقهوة بعد الظهر لا تزال فعّالة عند النوم.',
    kind: FactKind.day,
  ),
  SleepFact(
    'Caffeine after two in the afternoon is linked to shorter sleep in people who are sensitive to it.',
    'الكافيين بعد الثانية بعد الظهر مرتبط بنوم أقصر عند الحساسين له.',
    kind: FactKind.day,
  ),
  SleepFact(
    'Bright light in the evening delays the clock and reduces melatonin. Dimming the last hour is the cheapest fix.',
    'الضوء القوي مساءً يؤخر الساعة ويقلل الميلاتونين. وتخفيف الإضاءة في الساعة الأخيرة أرخص حل.',
    kind: FactKind.day,
  ),
  SleepFact(
    'Regular moderate movement improves sleep quality modestly. The dose most studies describe is twenty to thirty minutes on most days.',
    'الحركة المعتدلة المنتظمة تحسّن جودة النوم تحسنًا معتدلًا. والجرعة التي تصفها معظم الدراسات عشرون إلى ثلاثون دقيقة في معظم الأيام.',
    kind: FactKind.day,
  ),
  SleepFact(
    'Vigorous exercise within an hour of bedtime leaves some people alert for longer. For most, earlier in the day is easier.',
    'التمرين الشديد في الساعة الأخيرة قبل النوم يترك بعض الناس متنبهين مدة أطول. ولأكثر الناس يكون النهار أسهل.',
    kind: FactKind.day,
  ),
  SleepFact(
    'Heavy meals close to bedtime and reflux are common causes of a two a.m. waking. Two to three hours of space helps.',
    'الوجبات الثقيلة قرب النوم والارتجاع سببان شائعان للاستيقاظ في الثانية فجرًا. وترك ساعتين إلى ثلاث يساعد.',
    kind: FactKind.day,
  ),
  SleepFact(
    'A warm shower one to two hours before bed helps some people because the cooling afterwards signals night to the body.',
    'الدش الدافئ قبل النوم بساعة إلى ساعتين يساعد بعض الناس، لأن البرودة بعده تشير إلى الليل للجسم.',
    kind: FactKind.day,
  ),

  // ----------------------------------------------------------------- caution
  SleepFact(
    'A short sleep window is not for everyone. Bipolar disorder, pregnancy, epilepsy, and work where drowsiness is dangerous need a doctor first.',
    'النافذة القصيرة ليست للجميع. الاضطراب ثنائي القطب، والحمل، والصرع، والأعمال التي يكون فيها النعاس خطرًا، تحتاج طبيبًا أولًا.',
    kind: FactKind.caution,
  ),
  SleepFact(
    'Sleeping tablets lose effect with nightly use, and stopping after long use can bring nights worse than before. That is rebound insomnia.',
    'الحبوب المنومة تفقد أثرها مع الاستخدام الليلي، والتوقف بعد استخدام طويل قد يجلب ليالٍ أسوأ مما قبل. وهذا هو الأرق الارتدادي.',
    kind: FactKind.caution,
  ),
  SleepFact(
    'Coming off a sedative is safest as a slow taper planned with the prescriber, not as a sudden stop.',
    'التوقف عن مهدئ يكون آمنًا أكثر بتخفيف بطيء مخطط مع الطبيب، لا بتوقف مفاجئ.',
    kind: FactKind.caution,
  ),
  SleepFact(
    'Loud snoring with pauses, waking with a gasp, or falling asleep without warning in the day needs medical assessment.',
    'الشخير العالي مع توقفات، أو الاستيقاظ بلهاث، أو النوم دون إنذار في النهار، يحتاج تقييمًا طبيًا.',
    kind: FactKind.caution,
  ),
  SleepFact(
    'A mood that has been low for weeks deserves medical attention at the same time as the sleep work, not after it.',
    'المزاج المنخفض منذ أسابيع يستحق عناية طبية مع العمل على النوم، لا بعده.',
    kind: FactKind.caution,
  ),
  SleepFact(
    'This programme is educational. It does not diagnose, and it does not replace a doctor or a sleep specialist.',
    'هذا البرنامج تعليمي. لا يشخّص، ولا يغني عن طبيب أو مختص نوم.',
    kind: FactKind.caution,
  ),
];
