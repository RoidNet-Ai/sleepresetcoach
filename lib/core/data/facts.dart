import '../art/scene_art.dart';
import 'facts_deep.dart';
import 'facts_more.dart';
import 'practical_sleep.dart';

/// What a fact is about. The list can be filtered by it, and each one has its
/// own drawing, so a fact is a picture as well as a sentence.
enum FactKind { science, body, habit, mind, day, caution }

/// The drawing that belongs to each kind of fact.
Scene sceneForFact(FactKind kind) => switch (kind) {
      FactKind.science => Scene.hypnogram,
      FactKind.body => Scene.thermometer,
      FactKind.habit => Scene.bed,
      FactKind.mind => Scene.worryLoop,
      FactKind.day => Scene.morningLight,
      FactKind.caution => Scene.shield,
    };

/// Short, checkable statements about sleep. Nothing here is a promise about an
/// individual's outcome.
class SleepFact {
  const SleepFact(this.en, this.ar, {this.kind = FactKind.science});
  final String en;
  final String ar;
  final FactKind kind;
}

const List<SleepFact> factsCore = [
  SleepFact(
      'Cognitive behavioral therapy for insomnia (CBT-I) is recommended as the first-line treatment for chronic insomnia in adults in clinical guidelines, ahead of sleeping tablets.',
      'العلاج المعرفي السلوكي للأرق (CBT-I) موصى به في الأدلة الإكلينيكية كخط علاج أول للأرق المزمن عند البالغين، قبل الحبوب المنومة.',
      kind: FactKind.science),
  SleepFact(
      'A night is built from cycles of about 90 minutes, and briefly surfacing between cycles is normal at every age.',
      'الليلة مبنية من دورات طولها نحو 90 دقيقة، والاستيقاظ القصير بين الدورات طبيعي في كل الأعمار.',
      kind: FactKind.science),
  SleepFact(
      'The body clock is set mainly by when light reaches your eyes in the morning, not by when you go to bed.',
      'تُضبط ساعة الجسم أساسًا بوقت وصول الضوء إلى عينيك صباحًا، لا بوقت نومك.',
      kind: FactKind.science),
  SleepFact(
      'Caffeine has a half-life of roughly five to six hours in most adults, so an afternoon coffee is still active at bedtime.',
      'عمر النصف للكافيين نحو خمس إلى ست ساعات عند معظم البالغين، فقهوة بعد الظهر لا تزال فعّالة عند النوم.',
      kind: FactKind.day),
  SleepFact(
      'Alcohol shortens the time it takes to fall asleep and then fragments the second half of the night.',
      'الكحول يقصّر وقت الدخول في النوم، ثم يمزّق النصف الثاني من الليل.',
      kind: FactKind.body),
  SleepFact(
      'Time in bed that is not sleep weakens the link between bed and sleep; that link is what stimulus control rebuilds.',
      'الوقت في السرير الذي ليس نومًا يُضعف علاقة السرير بالنوم، وهي العلاقة التي يعيد التحكم بالمثيرات بناءها.',
      kind: FactKind.habit),
  SleepFact(
      'Sleep efficiency is time asleep divided by time in bed. Six hours asleep from eight in bed is 75%.',
      'كفاءة النوم هي وقت النوم مقسومًا على وقت السرير. ست ساعات نوم من ثماني ساعات تعني 75%.',
      kind: FactKind.science),
  SleepFact(
      'Most adults need somewhere between six and nine hours a night, and the number is stable for a given person.',
      'يحتاج معظم البالغين بين ست وتسع ساعات في الليلة، والرقم ثابت عند الشخص نفسه.',
      kind: FactKind.science),
  SleepFact(
      'A short sleep window usually produces sleepier nights within one to two weeks, which is why the weekly review moves it slowly.',
      'النافذة القصيرة تصنع ليالي أكثر نعاسًا خلال أسبوع أو أسبوعين عادةً، ولهذا تحرّكها المراجعة الأسبوعية ببطء.',
      kind: FactKind.science),
  SleepFact(
      'Naps longer than about 20 minutes, or late in the afternoon, take pressure away from the coming night.',
      'القيلولة الأطول من نحو 20 دقيقة، أو المتأخرة بعد الظهر، تسحب من ضغط الليلة القادمة.',
      kind: FactKind.habit),
  SleepFact(
      'Watching the clock at night turns a normal brief waking into a long one, because the calculation itself is arousing.',
      'مراقبة الساعة ليلًا تحوّل استيقاظًا قصيرًا عاديًا إلى استيقاظ طويل، لأن الحساب نفسه منبّه.',
      kind: FactKind.mind),
  SleepFact(
      'Scheduled worry time in the early evening reduces night-time worry for many people, because the worry has a place to go.',
      'موعد القلق المحدد في أول المساء يقلل القلق الليلي عند كثير من الناس، لأن القلق يجد مكانًا يذهب إليه.',
      kind: FactKind.mind),
  SleepFact(
      'Paradoxical intention, giving yourself permission to stay awake, is a standard part of CBT-I and reduces the effort that keeps the body alert.',
      'النية المعاكسة، أي السماح لنفسك بالبقاء مستيقظًا، جزء قياسي من العلاج المعرفي السلوكي للأرق، وتقلل الجهد الذي يبقي الجسم متنبهًا.',
      kind: FactKind.mind),
  SleepFact(
      'Morning daylight, ideally outdoors within an hour of waking, is the strongest free tool for moving the body clock earlier.',
      'ضوء الصباح، ويفضل في الخارج خلال ساعة من الاستيقاظ، أقوى أداة مجانية لتقديم ساعة الجسم.',
      kind: FactKind.day),
  SleepFact(
      'One bad night does not undo a program. Recovery sleep comes quickly when the wake time stays fixed.',
      'ليلة سيئة واحدة لا تلغي البرنامج. نوم التعافي يأتي سريعًا حين يبقى وقت الاستيقاظ ثابتًا.',
      kind: FactKind.mind),
  SleepFact(
      'Loud snoring with pauses in breathing, or falling asleep without warning during the day, needs a doctor rather than an app.',
      'الشخير العالي مع توقفات في التنفس، أو النوم نهارًا دون سابق إنذار، يحتاج طبيبًا لا تطبيقًا.',
      kind: FactKind.caution),
  SleepFact(
      'Shift workers do better with a fixed wake time on days off, bright light at the start of a night shift and sunglasses on the way home.',
      'أصحاب الورديات يتحسنون بوقت استيقاظ ثابت في أيام الراحة، وضوء ساطع في بداية وردية الليل، ونظارة شمسية في طريق العودة.',
      kind: FactKind.day),
  SleepFact(
      'A warm bath and a cool room work together: a bath an hour before bed helps because the body then sheds heat, and a cool room holds sleep better than a warm one.',
      'الغرفة الباردة والحمام الدافئ كلاهما مهم: حمام قبل النوم بساعة يساعد لأن الجسم يفقد الحرارة بعده، والغرفة المعتدلة الباردة تحفظ النوم أفضل من الدافئة.',
      kind: FactKind.day),
  SleepFact(
      'Regular exercise deepens sleep, but vigorous training within two hours of bed keeps some people alert.',
      'التمرين المنتظم يعمّق النوم، لكن التدريب العنيف خلال ساعتين من النوم يُبقي بعض الناس متنبهين.',
      kind: FactKind.day),
  SleepFact(
      'Sleeping tablets are usually recommended for short courses only, and CBT-I keeps working after the course ends while tablets do not.',
      'الحبوب المنومة توصى عادةً لفترات قصيرة فقط، والعلاج المعرفي السلوكي يستمر مفعوله بعد انتهاء البرنامج، بخلاف الحبوب.',
      kind: FactKind.caution),
  SleepFact(
      'A fixed wake time does more for a broken night than a fixed bedtime, because it anchors the body clock while the pressure builds on its own.',
      'وقت الاستيقاظ الثابت يفعل لليلة المضطربة أكثر من وقت النوم الثابت، لأنه يثبّت ساعة الجسم بينما يبني الضغط نفسه.',
      kind: FactKind.habit),
  SleepFact(
      'Morning light within an hour of waking, for ten to twenty minutes, is the strongest signal the body clock has.',
      'ضوء الصباح في غضون ساعة من الاستيقاظ، لعشر إلى عشرين دقيقة، هو أقوى إشارة تملكها ساعة الجسم.',
      kind: FactKind.day),
  SleepFact(
      'Lying awake in bed for hours teaches the bed to mean being awake. That learning is what the getting-up rule undoes.',
      'البقاء مستيقظًا في السرير ساعات يعلّم السرير أن معناه اليقظة. وهذا التعلّم هو ما تلغيه قاعدة النهوض.',
      kind: FactKind.habit),
  SleepFact(
      'Waking at three or four in the morning is common in insomnia because sleep cycles get lighter toward morning, not because something is wrong with that hour.',
      'الاستيقاظ في الثالثة أو الرابعة فجرًا شائع في الأرق لأن دورات النوم تخف نحو الصباح، لا لأن خللًا في تلك الساعة.',
      kind: FactKind.science),
  SleepFact(
      'Watching the clock in the night reliably makes a waking feel longer, and it is one of the few habits you can drop tonight with no cost.',
      'مراقبة الساعة ليلًا تجعل الاستيقاظ يبدو أطول، وهي من العادات القليلة التي يمكنك تركها الليلة بلا ثمن.',
      kind: FactKind.mind),
  SleepFact(
      'Jet lag is a clock problem, not a sleep problem: the plan for it is light at the right time and a wake time held steady, not an earlier bedtime.',
      'اضطراب السفر مشكلة ساعة لا مشكلة نوم: خطته ضوء في الوقت الصحيح ووقت استيقاظ ثابت، لا نوم أبكر.',
      kind: FactKind.science),
  SleepFact(
      'If you snore loudly with pauses, wake gasping, or fall asleep without warning in the day, that needs a clinician rather than an app: sleep apnoea is a different problem with a different treatment.',
      'إن كنت تشخر بصوت عال مع توقفات، أو تستيقظ لاهثًا، أو تنام بلا سابق إنذار في النهار، فهذا يحتاج طبيبًا لا تطبيقًا: انقطاع النفس النومي مشكلة مختلفة بعلاج مختلف.',
      kind: FactKind.caution),
];

/// Wind-down steps a user can pick from to build a fixed 45-minute routine.
class WindStep {
  const WindStep(this.en, this.ar, this.minutes);
  final String en;
  final String ar;
  final int minutes;
}

/// Everything, in the order it is shown: the core set, the deeper one, then the last.
final List<SleepFact> facts = List<SleepFact>.unmodifiable([
  ...factsCore,
  ...factsDeep,
  ...factsMore,
  ...practicalSleepFacts,
]);

/// Facts of one kind, in list order.
List<SleepFact> factsOf(FactKind kind) =>
    facts.where((f) => f.kind == kind).toList();

const List<WindStep> windSteps = [
  WindStep('Dim the lights in the rooms you use', 'خفّف إضاءة الغرف التي تستخدمها', 2),
  WindStep('Put every screen away, including the phone', 'أبعد كل الشاشات، بما فيها الهاتف', 2),
  WindStep('Write tomorrow\'s three tasks on paper', 'اكتب مهام الغد الثلاث على ورقة', 5),
  WindStep('Wash up and set out what you need for the morning', 'اغسل الأواني وجهّز ما تحتاجه صباحًا', 10),
  WindStep('Stretch slowly on the floor for a few minutes', 'تمدّد ببطء على الأرض دقائق قليلة', 8),
  WindStep('Read a paper book in a chair', 'اقرأ كتابًا ورقيًا على كرسي', 20),
  WindStep('Take a warm shower an hour before bed', 'خذ حمامًا دافئًا قبل النوم بساعة', 10),
  WindStep('Breathe slowly: in for 4, out for 6, for ten rounds', 'تنفّس ببطء: شهيق 4 وزفير 6، لعشر جولات', 5),
  WindStep('Sit with a warm drink that has no caffeine', 'اجلس مع مشروب دافئ بلا كافيين', 10),
  WindStep('Say the same two lines about tomorrow being handled', 'قل الجملتين نفسيهما عن أن الغد مُدار', 2),
  WindStep('Close the kitchen: nothing to eat after this', 'أغلق المطبخ: لا طعام بعد هذه اللحظة', 1),
  WindStep('Lay out tomorrow\'s clothes', 'جهّز ملابس الغد', 5),
  WindStep('Set the alarm and put the phone out of reach', 'اضبط المنبه وضع الهاتف بعيدًا', 2),
  WindStep('Open a window and cool the bedroom', 'افتح نافذة وبرّد غرفة النوم', 2),
  WindStep('Write tomorrow\'s worry and its first step', 'اكتب قلق الغد وخطوته الأولى', 5),
  WindStep('Tidy one small surface', 'رتّب سطحًا صغيرًا واحدًا', 5),
  WindStep('Fold laundry, slowly', 'رتّب الغسيل ببطء', 10),
  WindStep('Read something printed, not a screen', 'اقرأ شيئًا مطبوعًا، لا شاشة', 20),
  WindStep('Ten slow breaths, out longer than in', 'عشر أنفاس بطيئة، الزفير أطول من الشهيق', 4),
  WindStep('Same two lines about tomorrow being handled', 'الجملتان نفساهما عن أن الغد مُدار', 2),
  WindStep('Lights off at the window time, not before', 'أطفئ الضوء في وقت النافذة، لا قبله', 1),
];

