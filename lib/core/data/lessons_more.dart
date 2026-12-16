import '../art/scene_art.dart';
import 'lessons.dart';

/// Twelve more lessons, two in each stage. They answer the questions the first
/// sixty leave open: what a tracker can actually see, what the twenty-minute
/// rule means when there is no clock in the room, how to compute efficiency by
/// hand, what to do when the window makes driving unsafe, and how to stop a
/// sleeping tablet without doing it alone.
const List<Lesson> lessonsMore = [
  Lesson(
    index: 0,
    stage: 1,
    scene: Scene.stairs,
    titleEn: 'Sleep is not a debt you can repay',
    titleAr: 'النوم ليس دَينًا يمكن سداده',
    bodyEn:
        'It is tempting to treat a short night as a debt and Saturday morning as the repayment. The body does not work that way. Sleep that is lost is not stored as a balance; what carries over is sleep pressure, and pressure is spent by sleeping, not by sleeping late.\n\nSleeping until eleven on Saturday spends the pressure you needed for Saturday night, so Saturday night starts late and ends badly, and Sunday is worse. That is how one bad week becomes a bad month. The steadier the wake time, the less there is to repay.',
    bodyAr:
        'من السهل أن تتعامل مع ليلة قصيرة كدَين، وصباح السبت كسداد. الجسم لا يعمل بهذه الطريقة. النوم المفقود لا يُخزَّن كرصيد؛ ما ينتقل معك هو ضغط النوم، والضغط يُستهلك بالنوم، لا بالنوم المتأخر.\n\nالنوم حتى الحادية عشرة صباح السبت يستهلك الضغط الذي تحتاجه لليلة السبت، فتبدأ ليلة السبت متأخرة وتنتهي سيئة، ويصبح الأحد أسوأ. هكذا يتحول أسبوع سيئ إلى شهر سيئ. كلما كان وقت استيقاظك أثبت، قلّ ما تحتاج إلى سداده.',
    actionEn:
        'Pick one wake time you can hold seven days a week, and write it where you will see it before bed.',
    actionAr:
        'اختر وقت استيقاظ واحدًا يمكنك الالتزام به سبعة أيام في الأسبوع، واكتبه في مكان تراه قبل النوم.',
  ),
  Lesson(
    index: 0,
    stage: 1,
    scene: Scene.phone,
    titleEn: 'What a watch can and cannot see',
    titleAr: 'ما تراه الساعة وما لا تراه',
    bodyEn:
        'A wrist device infers sleep from movement and pulse. It is reasonably good at telling sleep from wake across a whole night and poor at telling one stage of sleep from another, and it cannot see the difference between lying still and being asleep.\n\nWatching the score every morning turns some people into worse sleepers: the number becomes the verdict on the day, and a bad number produces the worry that produces another bad night. Sleep clinicians have a name for it now, orthosomnia. Use the diary in this app, which records what you remember, and treat the watch as a rough second opinion, not a judge.',
    bodyAr:
        'ساعة المعصم تستنتج النوم من الحركة والنبض. هي جيدة نسبيًا في التمييز بين النوم واليقظة على مدى ليلة كاملة، وضعيفة في التمييز بين مراحل النوم، ولا تستطيع التفريق بين الاستلقاء الساكن والنوم.\n\nمتابعة الدرجة كل صباح تجعل بعض الناس أسوأ نومًا: يصبح الرقم حكمًا على يومهم، والرقم السيئ ينتج القلق الذي ينتج ليلة سيئة أخرى. لهذا صار لدى المختصين اسم: هوس النوم المثالي. استخدم مفكرة هذا التطبيق، فهي تسجّل ما تتذكره، وتعامل مع الساعة كرأي ثانٍ تقريبي، لا كقاضٍ.',
    actionEn:
        'If you wear a device, check its score once a week, not once a morning, and never in the first hour after waking.',
    actionAr:
        'إن كنت تلبس ساعة، اقرأ درجتها مرة في الأسبوع، لا كل صباح، ولا في الساعة الأولى بعد الاستيقاظ.',
  ),
  Lesson(
    index: 0,
    stage: 2,
    scene: Scene.clockThree,
    titleEn: 'The twenty-minute rule without a clock',
    titleAr: 'قاعدة العشرين دقيقة بلا ساعة',
    bodyEn:
        'The rule is simple: if you have been awake in bed for what feels like twenty minutes, get up. The trap is that checking the time to see whether the twenty minutes are up is itself the thing that keeps you awake.\n\nSo do not measure. Turn the clock away, put the phone across the room, and use a feel instead: when you notice you are rehearsing tomorrow, or arguing with someone in your head, or counting the hours left, that noticing is the signal. Leave the bed, sit somewhere dim with something dull, and go back only when your eyes are heavy. The point is not the number, it is the pattern: bed stops being the place where you lie awake.',
    bodyAr:
        'القاعدة بسيطة: إن مضى في السرير ما تشعر أنه عشرون دقيقة وأنت مستيقظ، انهض. الفخ أن النظر إلى الساعة لمعرفة انقضاء العشرين دقيقة هو نفسه ما يبقيك مستيقظًا.\n\nلذلك لا تقس. أدر الساعة بعيدًا، وضع الهاتف في الطرف الآخر من الغرفة، واستخدم إحساسًا بدلًا من الرقم: عندما تلاحظ أنك تراجع الغد، أو تجادل أحدًا في رأسك، أو تعدّ الساعات المتبقية، فذلك الملاحظة هي الإشارة. اترك السرير، واجلس في مكان خفيف الضوء مع شيء ممل، ولا تعد إلا حين تثقل عيناك. المقصود ليس الرقم، بل النمط: أن يتوقف السرير عن كونه مكانًا للاستلقاء مستيقظًا.',
    actionEn:
        'Tonight, put the clock face away and the phone out of reach before you get into bed. Decide now where you will sit if you get up.',
    actionAr:
        'الليلة، أدر وجه الساعة وضع الهاتف بعيدًا قبل أن تدخل السرير. وقرّر الآن أين ستجلس إن نهضت.',
  ),
  Lesson(
    index: 0,
    stage: 2,
    scene: Scene.bed,
    titleEn: 'What the bed is for',
    titleAr: 'لماذا يوجد السرير',
    bodyEn:
        'The bed has one job in this program: sleep, and the closeness that belongs in the same place. Everything else that happens there teaches the body that bed is a place for being awake and thinking. Working on a laptop under the duvet is the clearest example, but scrolling, arguing and eating are the same lesson.\n\nMove the other things somewhere else and give them a place of their own. Reading is the one exception, and only in a chair, and only something printed. If your bedroom is also your office or your living room, the chair by the window becomes the second place, and it matters more than it sounds.',
    bodyAr:
        'للسرير وظيفة واحدة في هذا البرنامج: النوم، والقُرب الذي ينتمي إلى المكان نفسه. كل ما يحدث فيه غير ذلك يعلّم الجسم أن السرير مكان للبقاء مستيقظًا والتفكير. العمل على حاسوب تحت البطانية أوضح مثال، لكن التمرير والجدال والأكل هي الدرس نفسه.\n\nانقل الأشياء الأخرى إلى مكان آخر وامنحها مكانًا خاصًا بها. القراءة هي الاستثناء الوحيد، وعلى كرسي فقط، ولشيء مطبوع فقط. وإن كانت غرفة نومك مكتبك أو غرفة جلوسك أيضًا، فكرسيّ بجانب النافذة يصبح المكان الثاني، وهو أهم مما يبدو.',
    actionEn:
        'Name the two things that happen in your bed besides sleep, and move both of them out today.',
    actionAr:
        'سمِّ الأمرين اللذين يحدثان في سريرك غير النوم، وانقل كليهما خارج الغرفة اليوم.',
  ),
  Lesson(
    index: 0,
    stage: 3,
    scene: Scene.gauge,
    titleEn: 'Efficiency you can work out on paper',
    titleAr: 'الكفاءة التي تحسبها على ورقة',
    bodyEn:
        'Sleep efficiency is the share of your time in bed that you were actually asleep. Eight hours in bed with six hours of sleep is 75 per cent; seven and a half hours in bed with seven hours asleep is 93 per cent. The app works it out for you, but doing it once by hand makes the weekly review obvious.\n\nTake the minutes asleep from the diary, divide by the minutes in bed, and multiply by a hundred. Under 85 per cent for a week means the window is longer than your sleep needs and can come in by fifteen minutes. Above 90 per cent for a week means it can go out by fifteen. One number, one decision, once a week.',
    bodyAr:
        'كفاءة النوم هي نسبة الوقت الذي كنت نائمًا فيه من الوقت الذي أمضيته في السرير. ثماني ساعات في السرير مع ست ساعات نوم تعني 75 بالمئة؛ وسبع ساعات ونصف في السرير مع سبع ساعات نوم تعني 93 بالمئة. يحسبها التطبيق عنك، لكن حسابها مرة واحدة بيدك يجعل المراجعة الأسبوعية بديهية.\n\nخذ دقائق النوم من المفكرة، واقسمها على دقائق السرير، واضرب في مئة. أقل من 85 بالمئة لأسبوع يعني أن النافذة أطول من حاجة نومك ويمكن تقليصها 15 دقيقة. وأكثر من 90 بالمئة لأسبوع يعني أنها تستطيع التوسع 15 دقيقة. رقم واحد، وقرار واحد، مرة في الأسبوع.',
    actionEn:
        'Work out last night by hand: minutes asleep divided by minutes in bed. Write the two numbers and the percentage.',
    actionAr:
        'احسب ليلة أمس بيدك: دقائق النوم مقسومة على دقائق السرير. اكتب الرقمين والنسبة.',
  ),
  Lesson(
    index: 0,
    stage: 3,
    scene: Scene.shield,
    titleEn: 'When the window makes the day unsafe',
    titleAr: 'حين تجعل النافذة نهارك غير آمن',
    bodyEn:
        'A short window makes sleep pressure high, and high pressure works. It also makes some days dangerous. Sleepiness behind the wheel is a leading cause of serious road crashes, and it does not announce itself: the moment you notice you are struggling to keep your eyes open, you have already been asleep for a second or two.\n\nThere are floors this program does not go under. Never push the window below about five and a half hours in bed, and do not drive, operate machinery or work at heights when you are sleepy. If you work shifts, drive for a living, are pregnant, or have a heart or seizure condition, take the window to a clinician before you start. A program that ignores that is not worth following.',
    bodyAr:
        'النافذة القصيرة ترفع ضغط النوم، والضغط العالي يعمل. لكنه يجعل بعض الأيام خطرة أيضًا. النعاس خلف المقود من الأسباب الأولى لحوادث الطرق الجسيمة، وهو لا يعلن عن نفسه: في اللحظة التي تلاحظ فيها صعوبة في إبقاء عينيك مفتوحتين تكون قد نمت ثانية أو ثانيتين.\n\nلهذا البرنامج حدود لا يتجاوزها. لا تنزل بالنافذة تحت نحو خمس ساعات ونصف في السرير، ولا تقُد ولا تشغّل آلات ولا تعمل على ارتفاع وأنت نعسان. وإن كنت تعمل بنظام الورديات، أو تقود كعمل، أو كنت حاملًا، أو لديك حالة قلبية أو نوبات صرع، فاعرض النافذة على طبيب قبل أن تبدأ. برنامج يتجاهل ذلك لا يستحق الاتباع.',
    actionEn:
        'Write your floor: the shortest window you will allow. If any of the conditions above apply to you, that number needs a clinician first.',
    actionAr:
        'اكتب حدك الأدنى: أقصر نافذة تسمح بها. وإن انطبق عليك أي شرط مما سبق، فذلك الرقم يحتاج طبيبًا أولًا.',
  ),
  Lesson(
    index: 0,
    stage: 4,
    scene: Scene.notebook,
    titleEn: 'Worry time is an appointment, not a habit',
    titleAr: 'موعد القلق: موعد لا عادة',
    bodyEn:
        'Telling yourself to stop worrying at midnight does not work, because the mind has already decided the night is the only quiet time it gets. Worry time gives it a better slot. Twenty minutes, in the late afternoon or early evening, in the same chair, with paper.\n\nWrite every worry down, then beside each one write the next small step, or the words "not mine to solve". When the same worry arrives at three in the morning, the answer is one sentence: it has an appointment. Most people find that the list is shorter than the night suggests, and that a worry written in daylight is smaller than the same worry at three a.m.',
    bodyAr:
        'أن تقول لنفسك "توقف عن القلق" في منتصف الليل لا ينفع، لأن العقل قرّر أصلًا أن الليل هو وقته الهادئ الوحيد. موعد القلق يمنحه موعدًا أفضل: عشرون دقيقة، في آخر النهار أو أوله، على الكرسي نفسه، مع ورقة.\n\nاكتب كل قلق، ثم اكتب بجانب كل واحد الخطوة الصغيرة التالية، أو عبارة "ليس من شأني أن أحلّه". وحين يأتي القلق نفسه في الثالثة فجرًا، يكون الجواب جملة واحدة: له موعد. يكتشف معظم الناس أن القائمة أقصر مما يوحي الليل، وأن قلقًا مكتوبًا في النهار أصغر من القلق نفسه في الثالثة فجرًا.',
    actionEn:
        'Set the appointment for tomorrow: a time, a chair, a pen. Twenty minutes, and a timer so it ends.',
    actionAr:
        'حدّد الموعد لغد: وقت وكرسي وقلم. عشرون دقيقة، ومؤقّت لينتهي في وقته.',
  ),
  Lesson(
    index: 0,
    stage: 4,
    scene: Scene.rest,
    titleEn: 'The night you stop trying',
    titleAr: 'الليلة التي تتوقف فيها عن المحاولة',
    bodyEn:
        'Effort is the strangest part of insomnia: the harder you try to fall asleep, the further it moves. Falling asleep is not a task you perform, it is what happens when you stop performing. Clinicians use a deliberate version of this, called paradoxical intention.\n\nTonight, instead of trying to sleep, lie comfortably in the dark with your eyes closed and try to stay awake, gently, without moving. Do not check whether it is working. What this does is remove the performance: there is nothing to fail at, so the alarm that keeps you alert has nothing to guard against. It sounds backwards, and it works for the same reason that a person who is told not to think of a white bear thinks of one.',
    bodyAr:
        'الجهد أغرب جزء في الأرق: كلما حاولت النوم أكثر، ابتعد أكثر. النوم ليس مهمة تؤديها، بل ما يحدث حين تتوقف عن الأداء. يستخدم المختصون نسخة مقصودة من هذا تُسمى النية العكسية.\n\nالليلة، بدلًا من محاولة النوم، استلقِ مرتاحًا في الظلام وعيناك مغمضتان وحاول أن تبقى مستيقظًا بلطف، دون حركة. لا تتفقد إن كان الأمر يعمل. ما يفعله هذا أنه يزيل الأداء: لا شيء لتفشل فيه، فلا يبقى للإنذار الذي يبقيك متنبهًا ما يحرسه. يبدو معكوسًا، وهو يعمل للسبب نفسه الذي يجعل من يُقال له "لا تفكر في دب أبيض" يفكر فيه.',
    actionEn:
        'Try it for one night only, and judge it by the morning, not by the first ten minutes.',
    actionAr:
        'جرّبه ليلة واحدة فقط، واحكم عليه في الصباح، لا في العشر دقائق الأولى.',
  ),
  Lesson(
    index: 0,
    stage: 5,
    scene: Scene.sunrise,
    titleEn: 'Morning light is the strongest lever',
    titleAr: 'ضوء الصباح أقوى رافعة',
    bodyEn:
        'Of everything in the day, light in the first hour after waking moves the body clock the most. Ten to thirty minutes outdoors, without sunglasses, is enough on a bright morning; a grey winter day needs longer, and a window does much less than the sky does.\n\nEvening light does the opposite. That is why a bright screen at eleven keeps some people up, and why dimming the rooms in the last hour is worth more than any supplement. If your clock is running late, morning light plus a fixed wake time moves it earlier within days; if it is running early, evening light is the lever instead.',
    bodyAr:
        'من بين كل ما في النهار، الضوء في الساعة الأولى بعد الاستيقاظ هو أكثر ما يحرّك ساعة الجسم. عشر إلى ثلاثين دقيقة في الهواء الطلق، بلا نظارة شمسية، تكفي في صباح مشمس؛ واليوم الرمادي في الشتاء يحتاج وقتًا أطول، والنافذة تفعل أقل بكثير مما تفعله السماء.\n\nضوء المساء يفعل العكس. لهذا يُبقي سطوع الشاشة في الحادية عشرة بعض الناس مستيقظين، ولهذا يستحق تخفيت إضاءة الغرف في الساعة الأخيرة أكثر من أي مكمّل. إن كانت ساعتك متأخرة، فضوء الصباح مع وقت استيقاظ ثابت يقدّمها في أيام؛ وإن كانت متقدمة، فضوء المساء هو الرافعة.',
    actionEn:
        'Take tomorrow\'s first ten minutes outside, before any screen, and note the time you went out.',
    actionAr:
        'اخرج غدًا في أول عشر دقائق، قبل أي شاشة، وسجّل وقت خروجك.',
  ),
  Lesson(
    index: 0,
    stage: 5,
    scene: Scene.nap,
    titleEn: 'The nap that pays and the nap that costs',
    titleAr: 'القيلولة التي تنفع والقيلولة التي تُكلّف',
    bodyEn:
        'A short nap can rescue a bad day. It can also spend the sleep pressure you need for the coming night, which is why the same nap helps one person and hurts another. Two rules keep it useful: keep it to twenty minutes, and take it before mid-afternoon.\n\nLonger than that and you wake from deep sleep foggy, and later than that and you have moved the pressure too close to bedtime. If your nights are already short and broken, the honest trade is usually no nap at all for two or three weeks, then decide with the diary in front of you rather than with how the afternoon feels.',
    bodyAr:
        'القيلولة القصيرة قد تنقذ يومًا سيئًا. وقد تستهلك ضغط النوم الذي تحتاجه للليلة القادمة، ولهذا تنفع شخصًا وتضرّ آخر. قاعدتان تحفظان نفعها: اجعلها عشرين دقيقة، وخُذها قبل منتصف العصر.\n\nأطول من ذلك تستيقظ من نوم عميق مثقلًا، وأبعد من ذلك تكون قد قرّبت الضغط من وقت النوم أكثر من اللازم. وإن كانت لياليك قصيرة ومتقطعة أصلًا، فالمقايضة الصادقة هي غالبًا بلا قيلولة لاثنين أو ثلاثة أسابيع، ثم تقرر وأنت تنظر إلى المفكرة، لا إلى إحساس العصر.',
    actionEn:
        'Decide now which one you are doing for the next two weeks: twenty-minute naps before three, or none.',
    actionAr:
        'قرّر الآن أي الخيارين ستتبعه أسبوعين: قيلولة عشرين دقيقة قبل الثالثة، أو لا قيلولة.',
  ),
  Lesson(
    index: 0,
    stage: 6,
    scene: Scene.map,
    titleEn: 'Travel and shifts move the clock, not the sleep',
    titleAr: 'السفر والورديات يحرّكان الساعة، لا النوم',
    bodyEn:
        'A long flight east moves your clock the wrong way for the body: the day shortens, and sleep comes late. West is easier. For a few days the rule is to hold the wake time at the new place and get light at the new morning, even if the night was short, because the clock follows the light, not the tiredness.\n\nShift work is the same problem on a schedule. Anchor one sleep block, keep the room dark and cool for it, and accept that the day after a night shift is a recovery day rather than a normal one. If you work nights regularly, the honest advice is to have a clinician look at the whole pattern, because the risk is not only tiredness.',
    bodyAr:
        'الطيران شرقًا مسافة طويلة يحرّك ساعتك في الاتجاه الخاطئ للجسم: يقصر النهار ويتأخر النوم. والغرب أسهل. لأيام قليلة القاعدة أن تثبّت وقت الاستيقاظ في المكان الجديد وتحصل على الضوء في صباحه الجديد، حتى لو كانت الليلة قصيرة، لأن الساعة تتبع الضوء لا التعب.\n\nالعمل بالورديات هو المشكلة نفسها على جدول. ثبّت كتلة نوم واحدة، وأبقِ الغرفة معتمة وباردة من أجلها، وتقبّل أن اليوم بعد وردية ليلية يوم تعافٍ لا يوم عادي. وإن كنت تعمل ليلًا بانتظام، فالنصيحة الصادقة أن ينظر طبيب في النمط كله، لأن الخطر ليس التعب وحده.',
    actionEn:
        'For your next trip or shift week, write the one sleep block you will protect and the light you will get at its end.',
    actionAr:
        'لرحلتك أو أسبوع وردياتك القادم، اكتب كتلة النوم الواحدة التي ستحميها والضوء الذي ستحصل عليه في نهايتها.',
  ),
  Lesson(
    index: 0,
    stage: 6,
    scene: Scene.letter,
    titleEn: 'Coming off a sleeping tablet',
    titleAr: 'التوقف عن حبوب النوم',
    bodyEn:
        'Stopping suddenly after months of nightly use can cause rebound insomnia and, with some tablets, withdrawal that is genuinely unpleasant. This is not a reason to stay on them forever; it is a reason not to do it alone or in one jump.\n\nA usual plan is a slow taper over weeks, with the dose reduced in steps, and a fixed wake time and window doing the work underneath so there is sleep to step down onto. Some tablets need a different schedule from others, and a few interact with pregnancy, driving and alcohol. Talk to the prescriber before you change anything, and never stop a tablet that was prescribed for something other than sleep without their advice.',
    bodyAr:
        'التوقف المفاجئ بعد شهور من الاستخدام الليلي قد يسبب أرقًا ارتداديًا، ومع بعض الحبوب أعراض انسحاب مزعجة فعلًا. هذا ليس سببًا للبقاء عليها للأبد، بل سبب لعدم التوقف وحدك أو دفعة واحدة.\n\nالخطة المعتادة تخفيف بطيء على مدى أسابيع، بتقليل الجرعة على خطوات، مع وقت استيقاظ ثابت ونافذة تعمل من تحتها ليكون هناك نوم تنزل عليه. بعض الحبوب تحتاج جدولًا مختلفًا، وقليل منها يتفاعل مع الحمل والقيادة والكحول. تحدث مع من وصف الدواء قبل أن تغيّر شيئًا، ولا توقف دواءً وُصف لغير النوم دون مشورته.',
    actionEn:
        'If you take a tablet for sleep, write down the dose and how long you have taken it, and book the conversation with the prescriber.',
    actionAr:
        'إن كنت تأخذ حبة للنوم، اكتب الجرعة ومدة استخدامك، واحجز الحديث مع من وصفها.',
  ),
];
