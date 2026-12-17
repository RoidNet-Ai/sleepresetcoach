import '../art/scene_art.dart';
import 'lessons_deep.dart';
import 'lessons_deep2.dart';
import 'lessons_extra.dart';
import 'lessons_more.dart';
import 'practical_sleep.dart';

/// The program: lessons in six stages, written for someone whose sleep
/// has been broken for months. Each lesson says one thing to understand and
/// one thing to do tonight, because understanding alone does not change sleep.
/// Every lesson carries its own drawing, so a lesson is something you look at
/// as well as read.
class Lesson {
  const Lesson({
    required this.index,
    required this.stage,
    required this.scene,
    required this.titleEn,
    required this.titleAr,
    required this.bodyEn,
    required this.bodyAr,
    required this.actionEn,
    required this.actionAr,
  });

  final int index; // 1-based, assigned by the program order below
  final int stage; // 1..6
  final Scene scene;
  final String titleEn;
  final String titleAr;
  final String bodyEn;
  final String bodyAr;
  final String actionEn;
  final String actionAr;

  String title(bool ar) => ar ? titleAr : titleEn;
  String body(bool ar) => ar ? bodyAr : bodyEn;
  String action(bool ar) => ar ? actionAr : actionEn;

  /// The lesson's paragraphs, one per screen.
  List<String> steps(bool ar) =>
      body(ar).split('\n\n').where((s) => s.trim().isNotEmpty).toList();

  /// The same lesson, renumbered for its place in the program.
  Lesson at(int number) => Lesson(
        index: number,
        stage: stage,
        scene: scene,
        titleEn: titleEn,
        titleAr: titleAr,
        bodyEn: bodyEn,
        bodyAr: bodyAr,
        actionEn: actionEn,
        actionAr: actionAr,
      );
}

const List<Lesson> lessonsCore = [
  Lesson(
    index: 1,
    stage: 1,
    scene: Scene.storm,
    titleEn: 'Why sleep breaks',
    titleAr: 'لماذا ينكسر النوم',
    bodyEn:
        'Insomnia almost always starts with something else: a stressful month, a new baby, a night shift, an illness, a loss. That is the trigger. The problem is what stays behind after the trigger is gone.\n\nSleep researchers call it the three Ps. Predisposing: you were always a light sleeper. Precipitating: the thing that started it. Perpetuating: everything you now do to cope, which is what keeps it going. The third one is the one this program changes, and it is the one you control. You will not be asked to fix your life. You will be asked to change a handful of habits around the bed, in a fixed order, for a few weeks.',
    bodyAr:
        'الأرق يبدأ غالبًا بشيء آخر: شهر مرهق، مولود جديد، عمل بالليل، مرض، أو فقد. هذا هو المُطلِق. المشكلة الحقيقية هي ما يبقى بعد أن يزول المُطلِق.\n\nيسمي الباحثون ذلك العوامل الثلاثة: عوامل مهيّئة، أي أن نومك كان خفيفًا من الأصل؛ وعوامل مُطلِقة، وهي ما بدأ المشكلة؛ وعوامل مُدامة، وهي كل ما تفعله الآن للتكيّف، وهذا ما يُبقي الأرق. العامل الثالث هو ما يغيّره هذا البرنامج، وهو الوحيد الذي تملكه. لن نطلب منك إصلاح حياتك، بل تغيير عدد محدود من العادات حول السرير، بترتيب ثابت، لأسابيع قليلة.',
    actionEn:
        'Write one line about when this started and what was happening in your life that month. That is the trigger, and it is history.',
    actionAr:
        'اكتب سطرًا واحدًا عن وقت بداية المشكلة وما كان يحدث في حياتك ذلك الشهر. هذا هو المُطلِق، وقد صار ماضيًا.',
  ),
  Lesson(
    index: 2,
    stage: 1,
    scene: Scene.twoClocks,
    titleEn: 'Sleep pressure and the body clock',
    titleAr: 'ضغط النوم وساعة الجسم',
    bodyEn:
        'Two systems decide when you sleep. Sleep pressure builds the whole time you are awake, like a hunger that grows. The body clock decides the window in which that pressure turns into sleep.\n\nLying in bed awake does not build pressure, and it does not move the clock. That is why a long night of broken sleep leaves you tired but unable to sleep the next night: you spent ten hours in bed and built only a few hours of pressure. Time awake, out of bed, in ordinary light, is what makes the next night possible. This is the single idea the lessons that follow are built on.',
    bodyAr:
        'جهازان يقرران متى تنام. ضغط النوم يتراكم طوال فترة يقظتك، مثل جوع يتزايد. وساعة الجسم تقرر النافذة التي يتحول فيها هذا الضغط إلى نوم.\n\nالاستلقاء في السرير مستيقظًا لا يبني ضغطًا، ولا يحرّك الساعة. لهذا تبقى ليلة مليئة بالاستيقاظ متعبًا لكنك لا تنام في الليلة التالية: أمضيت عشر ساعات في السرير فبنيت ساعات قليلة من الضغط فقط. الوقت الذي تقضيه مستيقظًا خارج السرير، في ضوء عادي، هو ما يجعل الليلة التالية ممكنة. هذه هي الفكرة التي تُبنى عليها الدروس التي تليها.',
    actionEn:
        'Keep your wake time the same tomorrow, whatever happens tonight. That is the first anchor, and it costs nothing.',
    actionAr:
        'اجعل وقت استيقاظك نفسه غدًا، أيًّا كان ما يحدث الليلة. هذا هو المرساة الأولى، ولا يكلّفك شيئًا.',
  ),
  Lesson(
    index: 3,
    stage: 1,
    scene: Scene.hypnogram,
    titleEn: 'What a normal night looks like',
    titleAr: 'كيف تبدو الليلة الطبيعية',
    bodyEn:
        'Nobody sleeps in one unbroken block. A night is four to six cycles of about ninety minutes, and between cycles most people surface briefly. Those awakenings are normal and usually forgotten by morning.\n\nWhat changes with insomnia is not that you wake, it is what happens after: you check the clock, count the hours left, and the waking turns into an hour of worry. Most adults need somewhere between six and nine hours, and the number is personal and stable. Chasing eight perfect hours is a common way to make a night worse. The target in this program is not a perfect night; it is a bed that is used for sleeping again.',
    bodyAr:
        'لا أحد ينام كتلة واحدة متصلة. الليلة أربع إلى ست دورات، كل واحدة نحو تسعين دقيقة، وبين الدورات يستيقظ معظم الناس استيقاظًا قصيرًا. هذا طبيعي وينساه الناس في الصباح.\n\nالذي يتغير مع الأرق ليس الاستيقاظ، بل ما يحدث بعده: تنظر إلى الساعة، وتحسب الساعات المتبقية، فيتحول الاستيقاظ إلى ساعة من القلق. يحتاج معظم البالغين بين ست وتسع ساعات، والرقم شخصي وثابت. والسعي وراء ثماني ساعات كاملة طريقة شائعة لجعل الليلة أسوأ. هدف هذا البرنامج ليس ليلة مثالية، بل سريرًا يُستخدم للنوم من جديد.',
    actionEn:
        'Tonight, when you wake, do not count what is left. Notice it, and let it pass without doing arithmetic.',
    actionAr:
        'الليلة، حين تستيقظ، لا تحسب ما تبقّى. لاحظ الاستيقاظ واتركه يمر دون حسابات.',
  ),
  Lesson(
    index: 4,
    stage: 1,
    scene: Scene.cycles,
    titleEn: 'What keeps it going',
    titleAr: 'ما يُبقي المشكلة مستمرة',
    bodyEn:
        'The habits that make sense in the short term are the ones that hold insomnia in place: going to bed earlier to catch up, staying in bed later, napping in the afternoon, drinking to fall asleep, checking the clock, and trying harder each night.\n\nEach of these tells the body that the bed is a place of effort and worry, and each one takes sleep pressure away from the night. You do not have to remove all of them at once. The program removes them in an order that keeps you functional while it does: first the bed association, then the window, then the thoughts.',
    bodyAr:
        'العادات التي تبدو منطقية على المدى القصير هي التي تُثبّت الأرق: الذهاب إلى السرير أبكر لتعويض النوم، والبقاء فيه حتى وقت متأخر، والقيلولة بعد الظهر، وشرب الكحول للنوم، ومراقبة الساعة، ومحاولة النوم بجهد أكبر كل ليلة.\n\nكل واحدة من هذه تقول للجسم إن السرير مكان للجهد والقلق، وكل واحدة تسحب من ضغط النوم الليلي. لا يلزمك التخلص منها كلها دفعة واحدة. البرنامج يزيلها بترتيب يحفظ قدرتك على العمل: أولًا علاقة السرير، ثم نافذة النوم، ثم الأفكار.',
    actionEn:
        'From this list, write down the two you recognize most in yourself. You will come back to them by lesson 12.',
    actionAr:
        'من هذه القائمة، اكتب العادتين الأكثر حضورًا فيك. ستعود إليهما في الدرس 12.',
  ),
  Lesson(
    index: 5,
    stage: 2,
    scene: Scene.bed,
    titleEn: 'The bed is for sleeping',
    titleAr: 'السرير للنوم',
    bodyEn:
        'Your body learns by association. If the bed is where you watch videos, answer messages, work, argue and lie awake frustrated, it learns all of that as easily as it learns sleep. The aim of stimulus control is to make the bed mean one thing again.\n\nSo: use the bed for sleep and for sex, nothing else. No phone, no television, no work, no long worrying. Read in a chair, not in bed. This sounds small and it is the part of the program people report as the biggest change, because it works on the same learning system that created the problem.',
    bodyAr:
        'يتعلم جسمك بالاقتران. إذا كان السرير مكانًا لمشاهدة الفيديو والرد على الرسائل والعمل والجدال والاستلقاء المستيقظ المحبَط، فسيتعلم كل ذلك بسهولة تعلّم النوم. هدف التحكم بالمثيرات أن يعود للسرير معنى واحد.\n\nلذلك: استخدم السرير للنوم وللعلاقة الزوجية فقط. لا هاتف، لا تلفاز، لا عمل، لا قلق طويل. اقرأ على كرسي، لا في السرير. تبدو الفكرة صغيرة، وهي الجزء الذي يصفه الناس بأكبر تغيير، لأنها تعمل على نظام التعلّم نفسه الذي صنع المشكلة.',
    actionEn:
        'Pick the chair and the lamp you will use when you get out of bed at night. Decide now, so you are not deciding at 2 a.m.',
    actionAr:
        'اختر الكرسي والمصباح الذي ستستخدمهما حين تنهض من السرير ليلًا. قرّر الآن، حتى لا تقرر في الثانية بعد منتصف الليل.',
  ),
  Lesson(
    index: 6,
    stage: 2,
    scene: Scene.clockThree,
    titleEn: 'The twenty-minute rule',
    titleAr: 'قاعدة العشرين دقيقة',
    bodyEn:
        'If you are awake and frustrated in bed, get up. Roughly twenty minutes is the guide, and you will learn to feel it without a clock. Leave the room, keep the light low, and do something dull: fold laundry, read a paper book, sit quietly.\n\nGo back when your eyelids are heavy, not when you think you should try again. If you are awake again twenty minutes later, get up again. One night this may happen four times. That is not failure; it is the training. Every time you leave the bed awake and return sleepy, the bed gets a little more clearly labelled as the place where sleep happens.',
    bodyAr:
        'إذا كنت مستيقظًا ومحبَطًا في السرير، انهض. الدليل نحو عشرين دقيقة، وستتعلم الإحساس بها دون ساعة. اخرج من الغرفة، وأبقِ الضوء خفيفًا، وافعل شيئًا مملًا: رتّب الغسيل، اقرأ كتابًا ورقيًا، اجلس بهدوء.\n\nارجع حين تثقل جفونك، لا حين تظن أنه يجب أن تحاول مجددًا. وإن استيقظت بعد عشرين دقيقة أخرى، انهض مرة أخرى. قد يحدث هذا أربع مرات في ليلة واحدة. هذا ليس فشلًا، بل هو التدريب. وكل مرة تترك السرير مستيقظًا وتعود نعسانًا، يصبح السرير أوضح قليلًا كمكان يحدث فيه النوم.',
    actionEn:
        'Prepare the boring thing tonight: a book, a basket of laundry. Put it where you will sit, not beside the bed.',
    actionAr:
        'جهّز الشيء الممل الليلة: كتابًا أو سلة غسيل. ضعه حيث ستجلس، لا بجانب السرير.',
  ),
  Lesson(
    index: 7,
    stage: 2,
    scene: Scene.alarm,
    titleEn: 'One wake time, every day',
    titleAr: 'وقت استيقاظ واحد كل يوم',
    bodyEn:
        'The wake time is the anchor of the whole program. The body clock sets itself mainly by when light hits your eyes in the morning, and by when you get up, not by when you go to bed. That is why a fixed wake time does more than any bedtime rule.\n\nKeep it seven days a week for the first weeks, including the bad nights and the weekend. If you slept three hours, you still get up. The daytime cost of one tired day is the price of a clock that starts working again. Get outside, or at least to a bright window, within an hour of waking.',
    bodyAr:
        'وقت الاستيقاظ هو مرساة البرنامج كله. تضبط ساعة الجسم نفسها أساسًا بوقت وصول الضوء إلى عينيك صباحًا، وبوقت نهوضك، لا بوقت نومك. لهذا يفعل وقت استيقاظ ثابت أكثر من أي قاعدة عن وقت النوم.\n\nحافظ عليه سبعة أيام في الأسبوع في الأسابيع الأولى، بما فيها الليالي السيئة ونهاية الأسبوع. إن نمت ثلاث ساعات، فاستيقظ في الوقت نفسه. ثمن يوم واحد متعب نهارًا هو أن تعود الساعة إلى العمل. اخرج إلى الخارج، أو إلى نافذة مضيئة على الأقل، خلال ساعة من استيقاظك.',
    actionEn:
        'Set the alarm for your wake time and put the phone across the room, so getting up is a decision your body makes, not your hand.',
    actionAr:
        'اضبط المنبه على وقت استيقاظك وضع الهاتف في الطرف الآخر من الغرفة، حتى يكون النهوض قرارًا يتخذه جسمك لا يدك.',
  ),
  Lesson(
    index: 8,
    stage: 2,
    scene: Scene.phone,
    titleEn: 'Stop watching the clock',
    titleAr: 'توقف عن مراقبة الساعة',
    bodyEn:
        'Every look at the clock at night adds a calculation: how much is left, how bad tomorrow will be. The calculation is what wakes the body up, and it turns a normal surfacing into a long waking.\n\nTurn the clock away, put the phone face down across the room, and do not check the time until morning. If you need to know roughly how the night went, estimate it in the morning, and put the estimate in the diary. The diary will be less exact and far more useful, because it records sleep rather than anxiety about sleep.',
    bodyAr:
        'كل نظرة إلى الساعة ليلًا تضيف حسابًا: كم بقي، وكيف سيكون الغد. هذا الحساب هو ما يوقظ الجسم، ويحوّل استيقاظًا عاديًا إلى سهر طويل.\n\nأدر الساعة بعيدًا، وضع الهاتف مقلوبًا في الطرف الآخر من الغرفة، ولا تنظر في الوقت قبل الصباح. إن احتجت معرفة تقريبية لسير الليلة، فقدّرها صباحًا وسجّل التقدير في المفكرة. ستكون المفكرة أقل دقة وأكثر فائدة بكثير، لأنها تسجّل النوم لا القلق من النوم.',
    actionEn:
        'Turn the clock face away from the bed tonight. If the phone is your alarm, set it before you lie down and leave it out of reach.',
    actionAr:
        'أدر وجه الساعة بعيدًا عن السرير الليلة. وإن كان الهاتف منبهك، فاضبطه قبل أن تستلقي واتركه بعيدًا عن متناول يدك.',
  ),
  Lesson(
    index: 9,
    stage: 3,
    scene: Scene.windowNight,
    titleEn: 'Your sleep window',
    titleAr: 'نافذة نومك',
    bodyEn:
        'The sleep window is a short, fixed period in bed, built from the sleep you are actually getting. If you sleep five and a half hours a night but spend nine in bed, your window starts near six hours, and it is the same every night.\n\nIt feels backwards: sleep less to sleep better. But time in bed that is not sleep is what teaches the body that the bed is where you lie awake. A shorter window concentrates sleep pressure into the hours you are in bed, and the body responds within a week or two. Your window is shown on the Tonight screen, and it moves only once a week, on the numbers in your diary.',
    bodyAr:
        'نافذة النوم فترة قصيرة وثابتة في السرير، مبنية على النوم الذي تحصل عليه فعلًا. إن كنت تنام خمس ساعات ونصفًا وتقضي تسعًا في السرير، فستبدأ نافذتك قرب ست ساعات، وتكون هي نفسها كل ليلة.\n\nيبدو الأمر معكوسًا: نم أقل لتنام أفضل. لكن الوقت في السرير الذي ليس نومًا هو ما يعلّم الجسم أن السرير مكان الاستلقاء مستيقظًا. النافذة الأقصر تركّز ضغط النوم في ساعات وجودك في السرير، ويستجيب الجسم خلال أسبوع أو أسبوعين. نافذتك معروضة في شاشة الليلة، ولا تتغير إلا مرة في الأسبوع، بناءً على أرقام مفكرتك.',
    actionEn:
        'Tonight, go to bed only when your window opens. If you are not sleepy, wait, and get into bed at the window time anyway.',
    actionAr:
        'الليلة، اذهب إلى السرير فقط حين تُفتح نافذتك. إن لم تكن نعسانًا فانتظر، ثم ادخل السرير في وقت النافذة على أي حال.',
  ),
  Lesson(
    index: 10,
    stage: 3,
    scene: Scene.gauge,
    titleEn: 'Sleep efficiency',
    titleAr: 'كفاءة النوم',
    bodyEn:
        'Sleep efficiency is the share of your time in bed that you were actually asleep. Six hours asleep out of eight in bed is 75 percent; six out of six and a half is 92 percent. It is the number this program steers by.\n\nThe target is 85 to 90 percent. Below 85, the bed is holding too much waking, and the window comes in. At 90 and above for a week, the bed has earned a little more time, and the window goes out by fifteen minutes. Between the two, hold and collect another week. This is why the diary matters: the change is made from your numbers, not from how the week felt.',
    bodyAr:
        'كفاءة النوم هي نسبة الوقت الذي نمت فيه فعلًا من وقتك في السرير. ست ساعات نوم من ثماني ساعات في السرير تعني 75 بالمئة، وست من ست ونصف تعني 92 بالمئة. هذا هو الرقم الذي يقود البرنامج.\n\nالهدف بين 85 و90 بالمئة. أقل من 85 يعني أن السرير يحمل يقظة أكثر من اللازم، فتُقلَّص النافذة. وعند 90 أو أكثر لأسبوع كامل، يكون السرير قد استحق وقتًا إضافيًا، فتتوسع النافذة خمس عشرة دقيقة. وبينهما، انتظر أسبوعًا آخر. لهذا المفكرة مهمة: التغيير يُبنى على أرقامك، لا على إحساسك بالأسبوع.',
    actionEn:
        'Log every night this week, even the bad ones. Five nights is the minimum for a review; seven is better.',
    actionAr:
        'سجّل كل ليلة هذا الأسبوع، حتى السيئة منها. خمس ليالٍ هي الحد الأدنى للمراجعة، وسبع أفضل.',
  ),
  Lesson(
    index: 11,
    stage: 3,
    scene: Scene.stairs,
    titleEn: 'The first week is hard',
    titleAr: 'الأسبوع الأول صعب',
    bodyEn:
        'Restricting the window builds a sleep debt, and for the first week or two you will feel it in the afternoon. That is expected, and it is the mechanism working, not a sign that you are doing damage.\n\nThree rules keep it safe. Do not drive or operate machinery when you are drowsy. If you must nap, keep it under twenty minutes and before three in the afternoon, so it does not eat the pressure you need at night. And if you feel genuinely unwell, faint, or unable to function, open the window by thirty minutes rather than pushing through. This program is not a competition, and the window is not a punishment.',
    bodyAr:
        'تضييق النافذة يبني دَينَ نوم، وستشعر به في فترة بعد الظهر خلال الأسبوع الأول أو الثاني. هذا متوقع، وهو عمل الآلية نفسها، لا دليل على أنك تؤذي نفسك.\n\nثلاث قواعد تحفظ السلامة. لا تقُد السيارة ولا تشغّل آلات وأنت نعسان. وإن اضطررت إلى القيلولة، فاجعلها أقل من عشرين دقيقة وقبل الثالثة عصرًا، حتى لا تأكل الضغط الذي تحتاجه ليلًا. وإن شعرت بتوعك حقيقي أو دوار أو عجز عن أداء عملك، فوسّع النافذة ثلاثين دقيقة بدل أن تُكابر. هذا البرنامج ليس مسابقة، والنافذة ليست عقابًا.',
    actionEn:
        'Write your nap rule on paper and put it where you work: under 20 minutes, before 3 p.m., never in the evening.',
    actionAr:
        'اكتب قاعدة القيلولة على ورقة وضعها حيث تعمل: أقل من 20 دقيقة، قبل الثالثة عصرًا، ولا مساءً أبدًا.',
  ),
  Lesson(
    index: 12,
    stage: 3,
    scene: Scene.map,
    titleEn: 'When the window moves',
    titleAr: 'متى تتحرك النافذة',
    bodyEn:
        'Once a week, on the same day, the program reads your last seven nights and asks one question: was the bed being used for sleep? The answer is the average efficiency, and it allows one of three moves.\n\nAt 90 percent or more, add fifteen minutes to the window. Under 85, take fifteen minutes away. In between, change nothing and collect another week. Fifteen minutes is deliberate: bigger jumps produce a bad week and a lost user. Two or three adjustments are usually enough to reach a window you can live in, and then the work moves to keeping it.\n\nEvery move happens at the bedtime. The wake time stays exactly where it is, seven days a week. The wake time is the anchor the body clock sets itself by, so moving it would move the thing the whole program rests on; the bedtime is the free end of the window, and it is where the extra time is added or taken away.',
    bodyAr:
        'مرة في الأسبوع، وفي اليوم نفسه، يقرأ البرنامج لياليك السبع الأخيرة ويسأل سؤالًا واحدًا: هل كان السرير يُستخدم للنوم؟ الجواب هو متوسط الكفاءة، وهو يسمح بثلاثة تحركات.\n\nعند 90 بالمئة أو أكثر، أضف خمس عشرة دقيقة إلى النافذة. وأقل من 85، اطرح خمس عشرة دقيقة. وبينهما، لا تغيّر شيئًا واجمع أسبوعًا آخر. الخمس عشرة دقيقة مقصودة: القفزات الكبيرة تصنع أسبوعًا سيئًا وتفقد المستخدم. وعادةً تكفي تعديلات اثنان أو ثلاثة للوصول إلى نافذة يمكن العيش فيها، ثم ينتقل العمل إلى الحفاظ عليها.\n\nكل تحرك يحدث عند وقت النوم. أما وقت الاستيقاظ فيبقى كما هو تمامًا، سبعة أيام في الأسبوع. وقت الاستيقاظ هو المرساة التي تضبط بها ساعة الجسم نفسها، فتحريكه يعني تحريك ما يقوم عليه البرنامج كله؛ ووقت النوم هو الطرف الحر في النافذة، وعنده تُضاف الدقائق أو تُطرح.',
    actionEn:
        'Do the weekly review today. Open Review, read the number, and make the one change it asks for.',
    actionAr:
        'أجرِ المراجعة الأسبوعية اليوم. افتح المراجعة، واقرأ الرقم، ونفّذ التغيير الواحد الذي تطلبه.',
  ),
  Lesson(
    index: 13,
    stage: 4,
    scene: Scene.worryLoop,
    titleEn: 'The thought at three in the morning',
    titleAr: 'الفكرة في الثالثة فجرًا',
    bodyEn:
        'At three in the morning the mind produces its most convincing sentences: I will never sleep again, tomorrow is ruined, this will never end. They arrive with the certainty of facts, and they are not facts. They are predictions made by a tired brain at the worst hour.\n\nThe first move is to notice one and write it down in daylight. Then ask three questions: what is the evidence for it, what else could be true, and what would I say to a friend who said this to me. You are not trying to argue yourself into optimism. You are trying to take a sentence that feels like a verdict and make it a sentence again.',
    bodyAr:
        'في الثالثة فجرًا ينتج العقل أكثر جمله إقناعًا: لن أنام أبدًا، غدًا خراب، هذا لن ينتهي. تأتي بثقة الحقائق، وهي ليست حقائق. إنها توقعات يصنعها دماغ متعب في أسوأ ساعة.\n\nالخطوة الأولى أن تلاحظ فكرة وتكتبها في النهار. ثم اسأل ثلاثة أسئلة: ما الدليل عليها، وما الذي قد يكون صحيحًا غيرها، وماذا كنت ستقول لصديق قال لك هذا الكلام. أنت لا تحاول إقناع نفسك بالتفاؤل، بل تحاول إعادة جملة تشبه الحكم النهائي إلى مجرد جملة.',
    actionEn:
        'Write your worst night-time thought in the thought record. Just one, honestly, with the three answers.',
    actionAr:
        'اكتب أسوأ فكرة ليلية عندك في سجل الأفكار. فكرة واحدة بصدق، مع الأجوبة الثلاثة.',
  ),
  Lesson(
    index: 14,
    stage: 4,
    scene: Scene.calendar,
    titleEn: 'Give worry an appointment',
    titleAr: 'أعطِ القلق موعدًا',
    bodyEn:
        'Worry feels urgent at night because nothing else is competing for attention. In daylight, the same worry is a task that can be scheduled. Pick fifteen minutes in the early evening, sit with a notebook, and write every worry down with one next step if there is one.\n\nWhen the worry arrives in bed, you can answer it honestly: this is on the list, and the list has an appointment tomorrow at six. The point is not to dismiss the worry but to move it out of the bed and into a time when you can do something about it. Most people find the list is shorter than the night made it feel.',
    bodyAr:
        'يبدو القلق ملحًّا في الليل لأن لا شيء ينافسه على الانتباه. وفي النهار يصبح المِثل مهمة يمكن جدولتها. اختر خمس عشرة دقيقة في أول المساء، واجلس مع دفتر، واكتب كل قلق مع خطوة تالية واحدة إن وُجدت.\n\nحين يأتي القلق في السرير، يمكنك أن تجيبه بصدق: هذا في القائمة، وللقائمة موعد غدًا في السادسة. الهدف ليس تجاهل القلق، بل إخراجه من السرير إلى وقت تستطيع فيه أن تفعل شيئًا. ومعظم الناس يجدون القائمة أقصر مما جعلها الليل تبدو.',
    actionEn:
        'Set a daily fifteen-minute worry appointment for 6 p.m. and keep it for one week, even when you feel fine.',
    actionAr:
        'اجعل لك موعد قلق يوميًا مدته خمس عشرة دقيقة في السادسة مساءً، والتزم به أسبوعًا، حتى في الأيام التي تشعر فيها بخير.',
  ),
  Lesson(
    index: 15,
    stage: 4,
    scene: Scene.breath,
    titleEn: 'Trying hard is the problem',
    titleAr: 'المحاولة القوية هي المشكلة',
    bodyEn:
        'Sleep is one of the few things that will not come when it is chased. Effort wakes the body: muscles tense, attention sharpens, the mind starts monitoring for sleep and finds none. This is why the harder you try, the further it goes.\n\nThe way out is paradoxical and it works: give yourself permission to stay awake. Lie comfortably with the light off, eyes closed, and let go of the goal. If sleep comes, fine; if it does not, you are resting, which is not wasted. Paradoxical intention is one of the standard parts of CBT-I for exactly this reason: it removes the effort that was keeping the body alert.',
    bodyAr:
        'النوم من الأشياء القليلة التي لا تأتي حين تُطارَد. الجهد يوقظ الجسم: تتوتر العضلات، ويحدّ الانتباه، ويبدأ العقل بمراقبة النوم فلا يجد شيئًا. لهذا كلما حاولت أكثر ابتعد أكثر.\n\nالمخرج معاكس لكنه يعمل: اسمح لنفسك بالبقاء مستيقظًا. استلقِ مرتاحًا والضوء مطفأ وعيناك مغمضتان، واترك هدف النوم. إن جاء النوم فخير، وإن لم يأتِ فأنت تستريح، وهذا ليس وقتًا ضائعًا. النية المعاكسة جزء قياسي من العلاج المعرفي السلوكي للأرق لهذا السبب بالضبط: إنها تزيل الجهد الذي يبقي الجسم متنبهًا.',
    actionEn:
        'Tonight, for the first ten minutes in bed, give yourself permission to stay awake all night. Mean it.',
    actionAr:
        'الليلة، في أول عشر دقائق في السرير، اسمح لنفسك بالبقاء مستيقظًا الليلة كلها. وقُلها بصدق.',
  ),
  Lesson(
    index: 16,
    stage: 4,
    scene: Scene.letter,
    titleEn: 'When the mind starts working at night',
    titleAr: 'حين يبدأ العقل بالعمل ليلًا',
    bodyEn:
        'Some nights the mind is not worried, it is busy: a list, a plan, a conversation you would have had. Problem-solving in bed feels productive and it is the opposite, because the bed learns that night is for thinking.\n\nKeep a pad and a pencil beside the bed. Write the thought in three or four words, not a paragraph, and tell yourself it is captured and will be handled tomorrow. If it keeps coming back, get up and write it properly in the low light, then return when you are sleepy. The page is doing the job your memory was doing, and it does it without keeping you awake.',
    bodyAr:
        'في بعض الليالي لا يكون العقل قلقًا بل مشغولًا: قائمة، خطة، حوار كنت ستخوضه. حل المشكلات في السرير يبدو منتجًا وهو العكس، لأن السرير يتعلم أن الليل للتفكير.\n\nضع ورقة وقلمًا بجانب السرير. اكتب الفكرة بثلاث أو أربع كلمات، لا بفقرة، وقل لنفسك إنها محفوظة وستُعالَج غدًا. وإن عادت مرارًا، فانهض واكتبها جيدًا في ضوء خفيف، ثم ارجع حين تصير نعسانًا. الورقة تؤدي العمل الذي كانت تؤديه ذاكرتك، وتؤديه دون أن تُبقيك مستيقظًا.',
    actionEn:
        'Put a pad and a pencil by the bed tonight. Not your phone: a pad.',
    actionAr:
        'ضع ورقة وقلمًا بجانب السرير الليلة. لا هاتفك: ورقة وقلم.',
  ),
  Lesson(
    index: 17,
    stage: 5,
    scene: Scene.windDown,
    titleEn: 'Light, caffeine, alcohol, wind-down',
    titleAr: 'الضوء والكافيين والكحول والتهيئة',
    bodyEn:
        'Four things move sleep more than willpower. Light: bright light at night delays the clock, morning light advances it, so dim the room an hour before bed and get outside early. Caffeine: it has a half-life of about five to six hours, so a 4 p.m. coffee is still a quarter strength at ten. Alcohol: it shortens the time to fall asleep and then fragments the second half of the night. Wind-down: a repeated forty-five minutes of quiet activity tells the body what is coming.\n\nNone of these needs to be perfect. Change the two that apply to you and keep them.',
    bodyAr:
        'أربعة أشياء تحرّك النوم أكثر من قوة الإرادة. الضوء: الضوء الساطع ليلًا يؤخر الساعة، وضوء الصباح يقدّمها، فخفّف إضاءة الغرفة قبل النوم بساعة واخرج صباحًا باكرًا. الكافيين: عمر النصف لديه نحو خمس إلى ست ساعات، فقهوة الرابعة عصرًا لا تزال بربع قوتها في العاشرة. الكحول: يقصّر وقت الدخول في النوم ثم يمزّق نصف الليل الثاني. التهيئة: خمس وأربعون دقيقة متكررة من النشاط الهادئ تخبر الجسم بما هو قادم.\n\nلا شيء من هذا يحتاج إلى كمال. غيّر الاثنين اللذين يخصّانك والتزم بهما.',
    actionEn:
        'Build your wind-down now in the app: pick three steps and one fixed start time.',
    actionAr:
        'ابنِ تهيئتك الآن في التطبيق: اختر ثلاث خطوات ووقت بداية ثابتًا.',
  ),
  Lesson(
    index: 18,
    stage: 6,
    scene: Scene.dusk,
    titleEn: 'Travel, shifts, and one bad night',
    titleAr: 'السفر والورديات وليلة سيئة',
    bodyEn:
        'One bad night changes nothing. The body recovers sleep quickly when it is allowed to, and the danger is not the night but the story you tell about it. Expect two or three broken nights a month; they are part of a normal month.\n\nTravel: keep your wake time on the new clock as soon as you arrive, and get daylight in the morning at the destination. Shifts: keep the wake time on the days off, use bright light at the start of a night shift and sunglasses on the way home, and protect one long sleep after the run ends. If your work rotates weekly, plan the transitions rather than fighting them.',
    bodyAr:
        'ليلة سيئة واحدة لا تغيّر شيئًا. يستعيد الجسم النوم سريعًا إذا سُمح له، والخطر ليس في الليلة بل في الحكاية التي تحكيها عنها. توقّع ليلتين أو ثلاث ليالٍ مقطّعة في الشهر؛ فهي جزء من شهر عادي.\n\nالسفر: حافظ على وقت استيقاظك على الساعة الجديدة فور وصولك، واحصل على ضوء الصباح في بلد الوصول. الورديات: حافظ على وقت الاستيقاظ في أيام الراحة، واستخدم ضوءًا ساطعًا في بداية وردية الليل ونظارة شمسية في طريق العودة، واحمِ نومًا طويلًا واحدًا بعد انتهاء السلسلة. وإن كانت وردياتك تتغير أسبوعيًا، فخطّط للانتقالات بدل مقاومتها.',
    actionEn:
        'Write your own recovery rule: what you will do after a bad night, in one sentence. Say it out loud.',
    actionAr:
        'اكتب قاعدة تعافيك: ما ستفعله بعد ليلة سيئة، في جملة واحدة. قلها بصوت مسموع.',
  ),
  Lesson(
    index: 19,
    stage: 6,
    scene: Scene.shield,
    titleEn: 'Setbacks are data',
    titleAr: 'الانتكاسات بيانات',
    bodyEn:
        'There will be a week that undoes your progress: a deadline, a sick child, a holiday. A setback is not a relapse unless you respond to it with the old habits, going to bed early to catch up and staying there late.\n\nSo plan the response now. After a bad week, keep the wake time, return to the window you had reached, and log the nights. Most people find the window works faster the second time, because the association between bed and sleep is already partly rebuilt. If a setback lasts more than two or three weeks, treat it as information: something in the plan needs adjusting, or something else in your life needs attention.',
    bodyAr:
        'ستأتي أسبوعٌ يمحو تقدّمك: موعد نهائي، طفل مريض، عطلة. الانتكاسة لا تصبح عودة كاملة إلا إذا قابلتها بالعادات القديمة: النوم مبكرًا للتعويض والبقاء في السرير متأخرًا.\n\nلذلك خطّط للاستجابة الآن. بعد أسبوع سيئ، حافظ على وقت الاستيقاظ، وعُد إلى النافذة التي وصلت إليها، وسجّل الليالي. يجد معظم الناس أن النافذة تعمل أسرع في المرة الثانية، لأن علاقة السرير بالنوم أُعيد بناؤها جزئيًا. وإن استمرت الانتكاسة أكثر من أسبوعين أو ثلاثة، فاعتبرها معلومة: شيء في الخطة يحتاج تعديلًا، أو شيء في حياتك يحتاج انتباهًا.',
    actionEn:
        'Choose the day you would restart, and what you would do that day. Write it down where you will see it.',
    actionAr:
        'اختر اليوم الذي ستعيد منه البداية، وما ستفعله في ذلك اليوم. اكتبه حيث تراه.',
  ),
  Lesson(
    index: 20,
    stage: 6,
    scene: Scene.dawn,
    titleEn: 'Widening the window for good',
    titleAr: 'توسيع النافذة على المدى الطويل',
    bodyEn:
        'After four to six weeks at 85 to 90 percent efficiency, the window can be widened deliberately until you reach the amount of sleep you need, not the amount you were hoping for. Add fifteen minutes a week, keep the fixed wake time, and stop when efficiency drops below 85.\n\nThat stopping point is your sleep need, and it is usually less than people expect. Most adults land between seven and eight hours in bed. The goal is not the longest possible night; it is a night you can repeat for years without thinking about it. Keep the diary going for a month after you stop adjusting, then you can let it go.',
    bodyAr:
        'بعد أربعة إلى ستة أسابيع بكفاءة بين 85 و90 بالمئة، يمكن توسيع النافذة عمدًا حتى تصل إلى كمية النوم التي تحتاجها، لا التي كنت تتمناها. أضف خمس عشرة دقيقة أسبوعيًا، وحافظ على وقت الاستيقاظ الثابت، وتوقف حين تنخفض الكفاءة تحت 85.\n\nنقطة التوقف تلك هي حاجتك إلى النوم، وهي عادةً أقل مما يتوقع الناس. يستقر معظم البالغين بين سبع وثماني ساعات في السرير. الهدف ليس أطول ليلة ممكنة، بل ليلة يمكنك تكرارها لسنوات دون تفكير. واصل المفكرة شهرًا بعد أن تتوقف عن التعديل، ثم يمكنك تركها.',
    actionEn:
        'Write your target: the window you want to reach, and the week you expect to reach it.',
    actionAr:
        'اكتب هدفك: النافذة التي تريد الوصول إليها، والأسبوع الذي تتوقع الوصول فيه.',
  ),
  Lesson(
    index: 21,
    stage: 6,
    scene: Scene.key,
    titleEn: 'When to see a doctor',
    titleAr: 'متى تراجع طبيبًا',
    bodyEn:
        'This program is for chronic insomnia, and it is not a diagnosis. Some sleep problems need a clinician, and no app should stand in the way.\n\nSee a doctor if you snore loudly with pauses in breathing, wake gasping, or fall asleep during the day without warning. See a doctor if your legs cannot be still in the evening, if your mood has been low for weeks, if you are taking anything to sleep, or if you feel unsafe. Ask specifically about CBT-I as a referral, because it is recommended as the first treatment for chronic insomnia in adults, and sleeping tablets are not. Bring this app’s diary with you: four weeks of numbers is a better starting point than a memory.',
    bodyAr:
        'هذا البرنامج مخصص للأرق المزمن، وليس تشخيصًا. بعض مشاكل النوم تحتاج طبيبًا، ولا يجوز لأي تطبيق أن يقف في الطريق.\n\nراجع طبيبًا إذا كنت تشخر بصوت عالٍ مع توقفات في التنفس، أو تستيقظ بلهاث، أو تنام نهارًا دون سابق إنذار. وراجع طبيبًا إذا كانت ساقاك لا تستقران مساءً، أو كان مزاجك منخفضًا منذ أسابيع، أو كنت تتناول شيئًا للنوم، أو شعرت بأنك غير آمن. اسأل تحديدًا عن العلاج المعرفي السلوكي للأرق كإحالة، لأنه موصى به كعلاج أول للأرق المزمن عند البالغين، وليس الحبوب المنومة. وخُذ مفكرة التطبيق معك: أربعة أسابيع من الأرقام أفضل من ذاكرة.',
    actionEn:
        'Note the one thing here that applies to you, and the words you would use to tell a doctor about it.',
    actionAr:
        'سجّل الشيء الواحد الذي ينطبق عليك هنا، والكلمات التي ستستخدمها لتخبر طبيبًا عنه.',
  ),
];

/// Stage titles, in program order.
class Stage {
  const Stage(this.number, this.titleEn, this.titleAr, this.subEn, this.subAr);
  final int number;
  final String titleEn;
  final String titleAr;
  final String subEn;
  final String subAr;
}

const List<Stage> stages = [
  Stage(1, 'How sleep works', 'كيف يعمل النوم',
      'The two systems, and what keeps insomnia in place', 'الجهازان، وما يُبقي الأرق مستمرًا'),
  Stage(2, 'Take back the bed', 'استعد السرير',
      'Stimulus control: bed means sleep again', 'التحكم بالمثيرات: السرير يعني النوم من جديد'),
  Stage(3, 'The sleep window', 'نافذة النوم',
      'Restriction, efficiency, and the weekly review', 'التضييق والكفاءة والمراجعة الأسبوعية'),
  Stage(4, 'The three a.m. mind', 'عقل الثالثة فجرًا',
      'Worry time, thought records, and letting go of effort', 'موعد القلق وسجل الأفكار وترك الجهد'),
  Stage(5, 'The day around the night', 'النهار حول الليل',
      'Light, caffeine, food, movement, naps, and the evening', 'الضوء والكافيين والطعام والحركة والقيلولة والمساء'),
  Stage(6, 'Keeping it', 'الحفاظ عليه',
      'Travel, setbacks, tapering, and when to get help', 'السفر والانتكاسات والتخفيف ومتى تطلب المساعدة'),
];

/// The program in reading order: stage by stage, each stage in the order it
/// was written, renumbered so the counter on a lesson matches its place.
final List<Lesson> lessons = _program();

List<Lesson> _program() {
  const all = [
    ...lessonsCore,
    ...lessonsExtra,
    ...lessonsDeep,
    ...lessonsDeep2,
    ...lessonsMore,
  ];
  final out = <Lesson>[];
  for (var s = 1; s <= stages.length; s++) {
    for (final lesson in all.where((l) => l.stage == s)) {
      out.add(lesson.at(out.length + 1));
    }
  }
  // Append new material after the core IDs; saved progress is keyed by ID.
  // Each stage still shows its own practical lesson after its core lessons.
  for (final lesson in practicalSleepLessons) {
    out.add(lesson.at(out.length + 1));
  }
  return List<Lesson>.unmodifiable(out);
}

/// The number of lessons in the program, read from the program itself.
final int lessonCount = lessons.length;

/// Lessons in one stage, in reading order.
List<Lesson> lessonsInStage(int stage) =>
    lessons.where((l) => l.stage == stage).toList();
