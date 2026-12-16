import '../art/scene_art.dart';
import 'lessons.dart';

/// The second half of the program: nine more lessons written after the first
/// the extra lessons, so the course is a month of reading rather than three weeks, and
/// so the hard parts (the first week of restriction, a 4 a.m. waking, travel)
/// each get their own lesson instead of a paragraph.
const List<Lesson> lessonsExtra = [
  Lesson(
    index: 22,
    stage: 1,
    scene: Scene.moonPhases,
    titleEn: 'When your clock drifts, not your sleep',
    titleAr: 'حين ينزلق ساعتك، لا نومك',
    bodyEn:
        'There are two systems under a night of sleep. One is sleep pressure: the longer you are awake, the more of it builds, and it drains while you sleep. The other is your body clock, which decides when sleep is possible at all. A window only works on the first. If you go to bed at 23:00 and cannot fall asleep until 01:30, night after night, the problem is often that your clock is running late, and no amount of pressure will move it.\n\nThe clock is set by light and by regularity, in that order. Morning light pulls it earlier. Late bright light pushes it later. A wake time that changes by two hours across the week keeps it guessing.\n\nThis matters because it changes the plan. If your clock is late, the first move is a fixed wake time and morning light, and the window comes second.',
    bodyAr:
        'هناك جهازان تحت ليلة النوم. الأول ضغط النوم: كلما طال يقظك زاد، وينزل أثناء النوم. والثاني ساعتك الحيوية، وهي التي تقرر متى يكون النوم ممكنًا أصلًا. النافذة تعمل على الأول فقط. إن ذهبت إلى السرير في 23:00 ولم تنم قبل 01:30 ليلة بعد ليلة، فالمشكلة غالبًا أن ساعتك متأخرة، ولا ضغط يحرّكها.\n\nالساعة تضبطها الإضاءة والانتظام، بهذا الترتيب. ضوء الصباح يقدّمها، والضوء القوي المتأخر يؤخرها. ووقت استيقاظ يتغير ساعتين خلال الأسبوع يجعلها تتخبط.\n\nهذا يهم لأنه يغيّر الخطة. إن كانت ساعتك متأخرة، فالخطوة الأولى وقت استيقاظ ثابت وضوء صباحي، والنافذة تأتي بعد ذلك.',
    actionEn:
        'Tomorrow: out within thirty minutes of waking, for ten minutes, no sunglasses. Same wake time all week, including the weekend.',
    actionAr:
        'غدًا: اخرج في غضون ثلاثين دقيقة من استيقاظك، عشر دقائق، بلا نظارة شمسية. والوقت نفسه طوال الأسبوع، بما فيه نهايته.',
  ),
  Lesson(
    index: 23,
    stage: 2,
    scene: Scene.rest,
    titleEn: 'The bed takes about two weeks to learn',
    titleAr: 'يحتاج السرير نحو أسبوعين ليتعلم',
    bodyEn:
        'The bed is a cue, and cues are learned by pairing. If you spend six hours a week in bed awake and frustrated, the bed learns that: it becomes the place where you lie there thinking. Getting up when you are awake is not a punishment, it is breaking the pairing.\n\nThe first three nights usually feel pointless. Around night four the falling-asleep time starts to shorten. By the end of two weeks most people notice the bed has changed meaning, and that is the point at which the rule stops feeling like a rule.\n\nTwo things slow it down: going back to bed before you are sleepy, and doing anything in bed that is not sleep.',
    bodyAr:
        'السرير إشارة، والإشارات تُتعلَّم بالاقتران. إن قضيت ست ساعات أسبوعيًا في السرير مستيقظًا ومتضايقًا، يتعلم السرير ذلك: يصبح المكان الذي تستلقي فيه وتفكر. النهوض وأنت مستيقظ ليس عقابًا، بل كسر للاقتران.\n\nالليالي الثلاث الأولى تبدو بلا فائدة عادة. وحول الليلة الرابعة يبدأ وقت الدخول في النوم يقصر. وبعد أسبوعين يلاحظ معظم الناس أن معنى السرير تغيّر، وعندها تتوقف القاعدة عن أن تبدو قاعدة.\n\nشيئان يبطئانه: العودة إلى السرير قبل أن تشعر بالنعاس، وفعل أي شيء في السرير ليس نومًا.',
    actionEn:
        'Tonight: if you are awake and frustrated, get up. Dim light, dull activity, back when your eyelids are heavy.',
    actionAr:
        'الليلة: إن كنت مستيقظًا ومتضايقًا فانهض. ضوء خافت، وعمل ممل، وارجع حين تثقل جفونك.',
  ),
  Lesson(
    index: 24,
    stage: 2,
    scene: Scene.curtain,
    titleEn: 'The 4 a.m. waking, step by step',
    titleAr: 'الاستيقاظ في الرابعة، خطوة بخطوة',
    bodyEn:
        'Waking at four is not a failure of the night, it is the end of a sleep cycle, and cycles get lighter toward morning. What turns it into an hour of misery is the reaction: checking the clock, counting the hours left, and starting the day inside your head.\n\nHere is the sequence that works. Do not look at the time. If you are awake and uncomfortable, get up. Sit somewhere dim with something dull. When your eyelids are heavy, go back. If the clock says it is within thirty minutes of your wake time, get up for the day instead, because a broken half hour in bed costs more than it gives.\n\nIf this happens most nights, the fix is usually the window, not the four o\'clock hour itself.',
    bodyAr:
        'الاستيقاظ في الرابعة ليس فشلًا لليلتك، بل نهاية دورة نوم، والدورات تخف نحو الصباح. وما يحوّله إلى ساعة عذاب هو رد الفعل: النظر إلى الساعة، وعدّ الساعات الباقية، وبدء اليوم داخل رأسك.\n\nهذا هو التسلسل الذي يعمل. لا تنظر إلى الوقت. إن كنت مستيقظًا ومتضايقًا فانهض. اجلس في مكان خافت مع شيء ممل. وحين تثقل جفونك ارجع. وإن كانت الساعة على أقل من ثلاثين دقيقة من وقت استيقاظك فانهض لليوم، لأن نصف ساعة مقطعة في السرير تكلّف أكثر مما تعطي.\n\nوإن تكرر ذلك معظم الليالي، فالعلاج عادة في النافذة لا في ساعة الرابعة نفسها.',
    actionEn:
        'Write the sequence on a card and keep it where you cannot see a clock from the bed.',
    actionAr:
        'اكتب التسلسل على بطاقة وضعها حيث لا ترى ساعة من السرير.',
  ),
  Lesson(
    index: 25,
    stage: 3,
    scene: Scene.thermometer,
    titleEn: 'The first week of the window is meant to be hard',
    titleAr: 'الأسبوع الأول من النافذة مقصود أن يكون صعبًا',
    bodyEn:
        'Shortening the window builds sleep pressure, and the first week is where you feel it: sleepier in the afternoon, a headache on day two or three, and a strong urge to go to bed early. That urge is the thing the program is using, so giving in to it undoes the week.\n\nWhat is actually happening is that you are borrowing a little sleep debt to make sleep arrive faster and stay longer. The debt is small, it is deliberate, and it is paid back by the efficiency numbers, not by an early night.\n\nWhat is not normal, and means you stop and ask: falling asleep while driving, or during a conversation, or a mood that drops sharply. Those are reasons to pause the window, not to push through.',
    bodyAr:
        'تضييق النافذة يبني ضغط النوم، والأسبوع الأول هو حيث تشعر به: نعاس في العصر، وصداع في اليوم الثاني أو الثالث، ورغبة قوية في النوم مبكرًا. تلك الرغبة هي ما يستخدمه البرنامج، والاستسلام لها يلغي الأسبوع.\n\nما يحدث فعلًا أنك تقترض قليلًا من دين النوم ليأتي النوم أسرع ويبقى أطول. الدين صغير ومقصود، ويُسدَّد بأرقام الكفاءة لا بليلة مبكرة.\n\nوما ليس طبيعيًا ويستدعي التوقف والسؤال: النوم أثناء القيادة أو أثناء حديث، أو انخفاض حاد في المزاج. هذه أسباب لإيقاف النافذة لا للاستمرار.',
    actionEn:
        'If the afternoon slump is severe, take a ten-minute walk at the time you would normally nap.',
    actionAr:
        'إن كان هبوط العصر شديدًا، امشِ عشر دقائق في الوقت الذي كنت ستأخذ فيه قيلولة.',
  ),
  Lesson(
    index: 26,
    stage: 3,
    scene: Scene.nap,
    titleEn: 'Naps take from tonight',
    titleAr: 'القيلولة تأخذ من ليلتك',
    bodyEn:
        'Sleep pressure is one account, not two. An hour of afternoon sleep spends pressure you needed at eleven, and then the window feels too long and the numbers fall.\n\nThere is one exception worth knowing: if you are dangerously sleepy, a nap under twenty minutes is a safety measure, and safety comes first. Keep it short, keep it before three in the afternoon, and expect the night to be slightly worse.\n\nIf the urge to nap is constant, that is information for the review: the window may be too short, or the wake time has drifted.',
    bodyAr:
        'ضغط النوم حساب واحد لا حسابان. ساعة نوم في العصر تصرف ضغطًا كنت تحتاجه في الحادية عشرة، فتبدو النافذة طويلة والأرقام تنزل.\n\nوفي استثناء واحد يستحق المعرفة: إن كنت نعسانًا بشكل خطر، فقيلولة أقل من عشرين دقيقة إجراء سلامة، والسلامة أولًا. اجعلها قصيرة وقبل الثالثة عصرًا، وتوقّع ليلة أسوأ قليلًا.\n\nوإن كانت الرغبة في القيلولة دائمة، فهذه معلومة للمراجعة: ربما النافذة قصيرة أكثر من اللازم، أو انزلق وقت الاستيقاظ.',
    actionEn: 'Decide tonight what you will do instead of the nap: stairs, water, ten minutes outside.',
    actionAr: 'قرّر الليلة ما ستفعله بدل القيلولة: السلالم، أو الماء، أو عشر دقائق في الخارج.',
  ),
  Lesson(
    index: 27,
    stage: 4,
    scene: Scene.notebook,
    titleEn: 'Worry time, worked through',
    titleAr: 'موعد القلق، مطبَّقًا',
    bodyEn:
        'Worry time is not "stop worrying". It is moving the worry to a slot where it can be finished.\n\nSay the worry out loud: "If I sleep badly again, I will be useless at work and my manager will notice." Then write the next sentence, which is the part people skip: "And then what? What would I actually do?" Usually there is an action, a conversation, or an acceptance. Then the slot is over.\n\nTwo rules make it work. Same time and place each day, so the brain learns there is a place for this. And if a worry arrives outside the slot, write one line and tell yourself it has an appointment.\n\nThe measure of success is not fewer worries. It is that they stop arriving at midnight.',
    bodyAr:
        'موعد القلق ليس "توقف عن القلق". إنه نقل القلق إلى وقت يمكن أن ينتهي فيه.\n\nقل القلق بصوت مسموع: "إن نمت سيئًا مرة أخرى سأكون بلا فائدة في العمل وسيلاحظ مديري". ثم اكتب الجملة التالية، وهي ما يتخطاه الناس: "وبعدها؟ ماذا سأفعل فعلًا؟" عادة هناك فعل أو محادثة أو تقبّل. ثم ينتهي الموعد.\n\nقاعدتان تجعلانه يعمل: الوقت والمكان نفساهما كل يوم، ليتعلم الدماغ أن لهذا مكانًا. وإن وصل قلق خارج الموعد فاكتب سطرًا وقل لنفسك إن له موعدًا.\n\nمقياس النجاح ليس قلقًا أقل، بل أنه يتوقف عن القدوم في منتصف الليل.',
    actionEn: 'Book the slot in your calendar for the next seven days, same time, same chair.',
    actionAr: 'احجز الموعد في تقويمك لسبعة أيام، الوقت نفسه والكرسي نفسه.',
  ),
  Lesson(
    index: 28,
    stage: 4,
    scene: Scene.letter,
    titleEn: 'A thought record, start to finish',
    titleAr: 'سجل أفكار كامل من أوله إلى آخره',
    bodyEn:
        'The sentence that keeps people awake is usually a prediction, not a fact: "If I do not sleep tonight, tomorrow is ruined."\n\nWrite it down word for word. Rate how much you believe it, nought to ten. Then two columns. Evidence for: what is actually true. Evidence against: the night you slept four hours and still ran the meeting; the fact that being tired is unpleasant and rarely ruinous. Then write a fairer sentence, not a positive one: "I will be tired tomorrow, and tired is survivable." Rate the belief again.\n\nThe record is not a trick to feel better in the moment. It is a way of noticing that the prediction has been wrong before, and writing that down where the three-in-the-morning mind cannot edit it.',
    bodyAr:
        'الجملة التي تُبقيك مستيقظًا توقع عادة، لا حقيقة: "إن لم أنم الليلة، فغدًا خراب".\n\nاكتبها كلمة بكلمة. قيّم مدى تصديقك لها من صفر إلى عشرة. ثم عمودان. ما يدعمها: ما هو صحيح فعلًا. وما يعارضها: الليلة التي نمت فيها أربع ساعات وأدرت الاجتماع؛ وحقيقة أن التعب مزعج ونادرًا ما يكون خرابًا. ثم اكتب جملة أعدل لا جملة إيجابية: "سأكون متعبًا غدًا، والتعب يُحتمل". ثم قيّم التصديق مرة أخرى.\n\nالسجل ليس حيلة لتحسين المزاج في اللحظة، بل طريقة لملاحظة أن التوقع أخطأ من قبل، وكتابة ذلك حيث لا يستطيع عقل الثالثة فجرًا تعديله.',
    actionEn: 'Fill one record tonight, in the app, before the window opens.',
    actionAr: 'املأ سجلًا واحدًا الليلة، في التطبيق، قبل أن تُفتح النافذة.',
  ),
  Lesson(
    index: 29,
    stage: 6,
    scene: Scene.sunrise,
    titleEn: 'Travel: the first three nights',
    titleAr: 'السفر: الليالي الثلاث الأولى',
    bodyEn:
        'A new time zone is a clock problem, and the window is your lever. For short trips of two or three nights, the simplest plan is to keep your home wake time and let the local clock be wrong: you will be awake early and sleepy early, which is inconvenient but harmless.\n\nFor longer trips, move the wake time by an hour a day toward local time, and use light deliberately: morning light at the destination pulls you forward, late light at home pulls you back. Keep the window fixed once you land, even if the first night is poor.\n\nDo not use alcohol to force the first night. It shortens the time to fall asleep and then fragments the second half, which is the worst combination when you are already short of sleep.',
    bodyAr:
        'المنطقة الزمنية الجديدة مشكلة ساعة، والنافذة هي رافعتك. في الرحلات القصيرة، ليلتين أو ثلاث، أبسط خطة أن تحفظ وقت استيقاظك البيتي وتدع الساعة المحلية تكون خاطئة: ستستيقظ مبكرًا وتنام مبكرًا، وهذا غير مريح لكنه غير ضار.\n\nوفي الرحلات الأطول، حرّك وقت الاستيقاظ ساعة كل يوم نحو الوقت المحلي، واستخدم الضوء بوعي: ضوء الصباح في الوجهة يقدّمك، والضوء المتأخر في بلدك يؤخرك. واحفظ النافذة ثابتة بعد الوصول، حتى لو كانت الليلة الأولى سيئة.\n\nولا تستخدم الكحول لفرض الليلة الأولى. إنه يقصّر وقت الدخول في النوم ثم يقطّع نصفه الثاني، وهي أسوأ تركيبة وأنت أصلًا قليل النوم.',
    actionEn: 'Before you fly: set the wake time for the first three mornings and put the window in the calendar.',
    actionAr: 'قبل السفر: حدّد وقت الاستيقاظ لأول ثلاثة صباحات وضع النافذة في التقويم.',
  ),
  Lesson(
    index: 30,
    stage: 6,
    scene: Scene.walk,
    titleEn: 'Coming off the plan',
    titleAr: 'الخروج من الخطة',
    bodyEn:
        'The plan is a course, not a permanent diet. Once efficiency is steady above eighty-five per cent for three or four weeks, the window can go up fifteen minutes at a time until it reaches the sleep you actually need, which for most adults is seven to eight hours in bed.\n\nKeep three things after that: a fixed wake time, the rule that bed is for sleep, and the diary when something changes. Those three are what stop a bad week becoming a bad year.\n\nIf insomnia comes back after an illness, a bereavement or a stretch of stress, the whole course does not need repeating. Usually the window and the getting-up rule are enough, and they work faster the second time because you already know them.',
    bodyAr:
        'الخطة دورة، لا حمية دائمة. حين تستقر الكفاءة فوق خمسة وثمانين في المئة ثلاثة أو أربعة أسابيع، يمكن رفع النافذة خمس عشرة دقيقة كل مرة حتى تصل إلى النوم الذي تحتاجه فعلًا، وهو لمعظم البالغين سبع إلى ثماني ساعات في السرير.\n\nأبقِ ثلاثة أشياء بعد ذلك: وقت استيقاظ ثابت، وقاعدة أن السرير للنوم، والمفكرة عند أي تغيير. هذه الثلاثة هي ما يمنع أسبوعًا سيئًا من أن يصبح سنة سيئة.\n\nوإن عاد الأرق بعد مرض أو فقد أو فترة ضغط، فلا حاجة لتكرار الدورة كلها. عادة تكفي النافذة وقاعدة النهوض، وهي تعمل أسرع في المرة الثانية لأنك تعرفها.',
    actionEn: 'Write your three keepers on the last page of the notes and leave them there.',
    actionAr: 'اكتب الثلاثة التي ستحفظها في آخر صفحة من ملاحظاتك واتركها هناك.',
  ),
];
