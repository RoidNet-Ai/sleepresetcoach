import '../art/scene_art.dart';

/// Content for the tools: the protocol for a night when you are already awake,
/// the drinks the caffeine calculator counts, and the sentences the thought
/// record offers when a person cannot find a fairer one at 3 a.m.

/// One step of the 3 a.m. protocol.
class AwakeStep {
  const AwakeStep(this.en, this.ar, this.scene);
  final String en;
  final String ar;
  final Scene scene;
}

const List<AwakeStep> awakeSteps = [
  AwakeStep(
    'Being awake can be frustrating. If you feel unwell or unsafe, get help instead of following the routine.',
    'قد يكون الاستيقاظ مزعجًا. إذا شعرت بتوعّك أو لم تكن بأمان، فاطلب المساعدة بدل اتباع الروتين.',
    Scene.moonrise,
  ),
  AwakeStep(
    'Do not check the clock and do not pick up the phone. The number will not help you, and the light will not either.',
    'لا تنظر إلى الساعة ولا تأخذ الهاتف. الرقم لن يساعدك، والضوء كذلك.',
    Scene.phone,
  ),
  AwakeStep(
    'If you feel frustrated and can move safely, try getting up for a quiet activity. Use enough light to see where you are going.',
    'إذا شعرت بالضيق وكنت تستطيع التحرك بأمان، فجرّب النهوض لنشاط هادئ. استخدم ضوءًا يكفي لرؤية طريقك.',
    Scene.bed,
  ),
  AwakeStep(
    'Sit in the chair you prepared, under a small lamp. Something dull and repeatable: laundry, a paper book, a puzzle.',
    'اجلس في الكرسي الذي جهّزته، تحت مصباح صغير. شيء ممل ومتكرر: غسيل، كتاب ورقي، لعبة.',
    Scene.laundry,
  ),
  AwakeStep(
    'Leave work and news for later if you can. Take care of anything you need for your health.',
    'اترك العمل والأخبار لوقت لاحق إن استطعت، واعتنِ بما تحتاج إليه لصحتك.',
    Scene.nightstand,
  ),
  AwakeStep(
    'Go back when your eyelids are heavy, not when you think you should try again. If it happens again, get up again.',
    'ارجع حين تثقل جفونك، لا حين تظن أن عليك المحاولة مجددًا. وإن تكرر، فانهض مرة أخرى.',
    Scene.curtain,
  ),
  AwakeStep(
    'Try to keep your usual wake time when practical. If you are too sleepy to drive or work safely, put safety before the schedule.',
    'حاول أن تحافظ على وقت استيقاظك المعتاد ما أمكن. وإذا منعك النعاس من القيادة أو العمل بأمان، فضع سلامتك قبل الجدول.',
    Scene.alarm,
  ),
];

/// A drink the caffeine tool can add up. Milligrams are typical values for the
/// serving described, not a promise about any particular cup.
class CaffeineDrink {
  const CaffeineDrink(this.en, this.ar, this.mg, this.size,
      {this.grams = false});
  final String en;
  final String ar;
  final int mg;
  /// The size of one serving, in millilitres unless [grams] says otherwise.
  /// The line is built by the string table, so each language writes its own
  /// units in its own order.
  final int size;
  final bool grams;
}

const List<CaffeineDrink> caffeineDrinks = [
  CaffeineDrink('Espresso', 'إسبريسو', 63, 30),
  CaffeineDrink('Filter coffee', 'قهوة مُقطَّرة', 95, 240),
  CaffeineDrink('Instant coffee', 'قهوة سريعة التحضير', 60, 240),
  CaffeineDrink('Arabic coffee', 'قهوة عربية', 40, 60),
  CaffeineDrink('Black tea', 'شاي أسود', 47, 240),
  CaffeineDrink('Green tea', 'شاي أخضر', 28, 240),
  CaffeineDrink('Cola', 'كولا', 34, 330),
  CaffeineDrink('Energy drink', 'مشروب طاقة', 80, 250),
  CaffeineDrink('Dark chocolate', 'شوكولاتة داكنة', 22, 30, grams: true),
  CaffeineDrink('Decaf coffee', 'قهوة منزوعة الكافيين', 5, 240),
];

/// A sentence that arrives at night, and a fairer one to read beside it.
class ThoughtLine {
  const ThoughtLine(this.en, this.ar, this.answerEn, this.answerAr);
  final String en;
  final String ar;
  final String answerEn;
  final String answerAr;
}

const List<ThoughtLine> thoughtLibrary = [
  ThoughtLine(
    'If I do not sleep tonight, tomorrow is ruined.',
    'إن لم أنم الليلة، فغدًا خراب.',
    'I have had bad nights before and got through the day. Tired is not ruined.',
    'مرّت عليّ ليالٍ سيئة من قبل ومرّ يومي. التعب ليس خرابًا.',
  ),
  ThoughtLine(
    'I need eight hours or I cannot function.',
    'أحتاج ثماني ساعات وإلا لا أستطيع العمل.',
    'Most adults function on six to nine hours. My body has worked on less before.',
    'معظم البالغين يعملون بست إلى تسع ساعات. وجسمي عمل بأقل من ذلك من قبل.',
  ),
  ThoughtLine(
    'I will never sleep normally again.',
    'لن أنام طبيعيًا مرة أخرى.',
    'That is a prediction, not a fact. Nights have already changed since I started.',
    'هذا تنبؤ، لا حقيقة. والليالي تغيّرت فعلًا منذ أن بدأت.',
  ),
  ThoughtLine(
    'Something is badly wrong with me.',
    'هناك شيء خطير بي.',
    'Insomnia is common and treatable. Nothing here needs a diagnosis at three in the morning.',
    'الأرق شائع وقابل للعلاج. ولا شيء هنا يحتاج تشخيصًا في الثالثة فجرًا.',
  ),
  ThoughtLine(
    'If I get up now I will be awake all night.',
    'إن نهضت الآن سأبقى مستيقظًا الليل كله.',
    'Getting up is the training, not the failure. The bed learns from it.',
    'النهوض هو التدريب، لا الفشل. والسرير يتعلم منه.',
  ),
  ThoughtLine(
    'I must fall asleep right now.',
    'يجب أن أنام الآن.',
    'Effort is what keeps me awake. My job is to be in bed at the right time, not to force sleep.',
    'الجهد هو ما يبقيني مستيقظًا. عملي أن أكون في السرير في الوقت الصحيح، لا أن أفرض النوم.',
  ),
  ThoughtLine(
    'Tomorrow will go badly because of tonight.',
    'غدًا سيكون سيئًا بسبب الليلة.',
    'I cannot see tomorrow from a dark room. I can write it down and read it in daylight.',
    'لا أستطيع رؤية الغد من غرفة مظلمة. أستطيع كتابته وقراءته في النهار.',
  ),
  ThoughtLine(
    'I cannot switch my mind off.',
    'لا أستطيع إيقاف عقلي.',
    'The mind is doing its job. I can give it paper instead of arguing with it.',
    'العقل يفعل عمله. أستطيع أن أعطيه ورقة بدل أن أجادله.',
  ),
];
