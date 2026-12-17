#!/usr/bin/env python3
"""Store art for Sleep Reset.

Draws ten in-app screens at 1080x2290, then composes the approved template:
brand gradient, two soft glows, uppercase keyword pill, ExtraBold headline with
one accent word, bold subline with air under it, and the app's own screen
bleeding off the bottom. EN + AR, iPhone, iPad and Play sets.

Writes into fastlane/ and prints every file it wrote. Nothing is uploaded.
"""
from __future__ import annotations

import json
import os
import sys

from PIL import Image, ImageDraw

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import artkit as K  # noqa: E402
import palette as P  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# Counts come from store/counts.json, written by test/counts_test.dart from the
# app's own data, so a number in a frame cannot drift from the app.
COUNTS = json.load(open(f"{ROOT}/store/counts.json", encoding="utf-8"))


_ONES = ("zero one two three four five six seven eight nine ten eleven twelve "
         "thirteen fourteen fifteen sixteen seventeen eighteen nineteen").split()
_TENS = "_ _ twenty thirty forty fifty sixty seventy eighty ninety".split()


def spell(n):
    """The count in words, for the one sentence that reads as prose."""
    n = int(n)
    if n < 20:
        return _ONES[n]
    if n < 100:
        t, o = divmod(n, 10)
        return _TENS[t] + ("-" + _ONES[o] if o else "")
    h, r = divmod(n, 100)
    return _ONES[h] + " hundred" + (" and " + spell(r) if r else "")


# A number spelled out in a frame drifts the moment the app changes; the one
# prose count in the set is therefore spelled from the same asset as the digits.
COUNTS["nw"] = spell(COUNTS["n"]).capitalize()


def fill(text):
    """Formats {n}-style placeholders in a frame line from COUNTS."""
    return text.format(**COUNTS) if isinstance(text, str) else text


# ---------------------------------------------------------------- brand
# The app's own palette: plum night, one apricot lamp, rose and mint for state.
# Keep these equal to Palette.night in lib/core/theme/app_theme.dart.
# Every colour below is a constant in lib/core/theme/app_theme.dart: the plum
# night it draws on, its lamp for the pill, its deep lamp for the accent word,
# its ink. Nothing typed here, so this sheet cannot wear another app's palette.
STORE = P.store_palette(('bg', 'artGround', 'lamp', 'lampDeep', 'ink'))
SCREEN_BG = (0x0F, 0x09, 0x17)
CARD = (0x1D, 0x15, 0x27)
CARD_SOFT = (0x29, 0x20, 0x35)
INK = (0xF5, 0xF2, 0xF9)
MUTED = (0xB5, 0xAE, 0xBC)
ACCENT = (0xEF, 0xA9, 0x6A)
GOOD = (0x95, 0xD8, 0xBA)

W, H = 1080, 2290


def _c(d, box, fill, r=44):
    d.rounded_rectangle(box, radius=r, fill=fill)


def _t(d, xy, s, f, fill, lang, anchor="la"):
    d.text(xy, s, font=f, fill=fill, anchor=anchor, **K._kw(lang))


def _ring(d, cx, cy, r, frac, colour, width, track):
    d.arc([cx - r, cy - r, cx + r, cy + r], 0, 360, fill=track, width=width)
    d.arc([cx - r, cy - r, cx + r, cy + r], -90, -90 + int(360 * frac),
          fill=colour, width=width)


def _slider(d, x, y, w, frac, colour, track):
    d.rounded_rectangle([x, y, x + w, y + 18], radius=9, fill=track)
    d.rounded_rectangle([x, y, x + int(w * frac), y + 18], radius=9, fill=colour)
    cx = x + int(w * frac)
    d.ellipse([cx - 26, y - 17, cx + 26, y + 35], fill=(255, 255, 255))


def _button(d, x, y, w, h, text, f, lang, fill=ACCENT, ink=SCREEN_BG):
    d.rounded_rectangle([x, y, x + w, y + h], radius=h // 2, fill=fill)
    _t(d, (x + w / 2, y + h / 2), text, f, ink, lang, anchor="mm")


def _header(d, lang, kicker, title):
    _t(d, (64, 92), kicker, K.font(lang, 34, "bold"), ACCENT, lang)
    _t(d, (64, 140), title, K.font(lang, 62, "black"), INK, lang)


def _bars(d, x, y, w, heights, colour):
    """A small seven-bar sparkline of the week's efficiencies."""
    bw = w / (len(heights) * 1.7)
    for i, hgt in enumerate(heights):
        bx = x + i * bw * 1.7
        d.rounded_rectangle([bx, y + (140 - hgt), bx + bw, y + 140],
                            radius=int(bw / 2), fill=colour)


# The captured screens, in frame order, written by
# test/capture_screens_test.dart from the real widget tree.
CAPTURES = [f"{i:02d}" for i in range(1, 13)]

# ---------------------------------------------------------------- copy
T = {
    "en": {
        "kicker": "Tonight",
        "d745": "7h 45m", "d720": "7h 20m", "d625": "6h 25m",
        "d640": "6h 40m", "d730": "7h 30m", "d630": "6h 30m", "d28": "28 min",
        "hist": ["07:15 - 07:00 · 6h 30m", "23:30 - 07:00 · 7h 30m",
                 "23:45 - 07:00 · 7h 15m"],
        "windowTitle": "Your sleep window",
        "bedAt": "Lights out",
        "wakeAt": "Wake",
        "inBed": "in bed",
        "eff": "Sleep efficiency",
        "effSub": "From your last 7 nights",
        "lesson": "Tonight's lesson",
        "lessonNo": "Lesson 9",
        "lessonTitle": "Your sleep window",
        "read": "Read it",
        "tip": "Tip",
        "tipBody": "Go to bed at the window time, not before. Awake and frustrated for 20 minutes? Get up.",
        "diaryCta": "Log last night",
        "tabTonight": "Tonight",
        "tabDiary": "Diary",
        "tabProgram": "Program",
        "tabSettings": "Settings",
        "diaryKicker": "Last night",
        "diaryTitle": "Sleep diary",
        "diaryBed": "Bedtime",
        "diaryWake": "Got up",
        "latency": "Minutes to fall asleep",
        "awake": "Minutes awake",
        "nap": "Nap minutes",
        "quality": "How did it feel?",
        "q4": "Good",
        "inBedShort": "Time in bed",
        "asleep": "Time asleep",
        "save": "Save last night",
        "reviewKicker": "Week 3",
        "reviewTitle": "Weekly review",
        "avgEff": "Average efficiency",
        "fromNights": "from 7 nights",
        "extend": "Add 15 minutes",
        "extendWhy": "At 89% the bed is being used for sleep. The window has earned 15 more minutes this week.",
        "apply": "Apply",
        "history": "Window changes",
        "programKicker": "21 lessons",
        "programTitle": "The programme",
        "programSub": "One lesson a night. Five stages.",
        "stages": [
            ("How sleep works", [(1, "Why sleep breaks", True),
                                 (2, "Sleep pressure", True)]),
            ("Take back the bed", [(5, "The bed is for sleeping", True),
                                   (6, "The 20-minute rule", False)]),
            ("The sleep window", [(9, "Your sleep window", False),
                                  (10, "Sleep efficiency", False)]),
        ],
        "stage": "Stage 3 · The sleep window",
        "lessonBody": [
            "The sleep window is a short, fixed period in bed, built from the sleep you are actually getting.",
            "If you sleep five and a half hours but spend nine in bed, your window starts near six hours, and it is the same every night.",
        ],
        "tonight": "Tonight",
        "lessonAction": "Go to bed only when your window opens, and get in at the window time even if you are not sleepy.",
        "markRead": "Mark as read",
        "windKicker": "45 minutes",
        "windTitle": "Wind-down",
        "windSub": "Pick three to five steps",
        "windSteps": [("Dim the lights", "2 min", True),
                      ("Screens away", "2 min", True),
                      ("Tomorrow's three tasks", "5 min", True),
                      ("Wash up, set out tomorrow", "10 min", True),
                      ("Stretch slowly", "8 min", True),
                      ("Warm drink, no caffeine", "10 min", True),
                      ("Paper book in a chair", "20 min", False)],
        "done": "Done",
        "thoughtKicker": "Tool",
        "thoughtTitle": "Thought record",
        "thoughtSub": "For the sentence that arrives at 3 a.m.",
        "thoughtFields": [
            ("The thought", "I will never sleep properly again."),
            ("Evidence for it", "Three bad weeks, and I woke at 3 again."),
            ("Evidence against it", "I slept six hours on Friday."),
            ("A fairer sentence", "This is a bad stretch, not a verdict."),
            ("What I did tonight", "Read lesson 13, then got up at 3:10."),
        ],
        "intakeKicker": "Step 2 of 2",
        "intakeTitle": "Your first window",
        "windowFirst": "Sleep window",
        "intakeBody": "You are in bed 8h 15m and asleep about 6h. Your window starts at 6h 30m.",
        "intakeNote": "Shorter than the time you spend in bed now, on purpose.",
        "start": "Start the programme",
        "nextTitle": "What happens next",
        "nextBody": ["Log each night in two minutes.",
                     "Every five nights, the review moves the window.",
                     "One lesson a night, in order."],
        "factsKicker": "Facts",
        "factsTitle": "What the evidence says",
        "facts": [
            "CBT-I is recommended first-line for chronic insomnia in adults, ahead of sleeping tablets.",
            "A night is built from cycles of about 90 minutes. Waking between them is normal.",
            "Caffeine's half-life is five to six hours, so a 4 p.m. coffee is still active at bedtime.",
            "Time in bed that is not sleep weakens the link between bed and sleep.",
            "Sleep efficiency is time asleep divided by time in bed: six hours from eight is 75%.",
            "Watching the clock turns a normal brief waking into a long one.",
        ],
        "settingsKicker": "App",
        "settingsTitle": "Settings",
        "settingsRows": [("Appearance", "Dark"), ("Language", "English"),
                         ("My sleep window", "23:15 - 07:00"),
                         ("Wake time", "07:00"),
                         ("Nights logged", "18"),
                         ("Lessons read", "9"),
                         ("Reminder", "Off"),
                         ("Privacy", "On device only")],
        # store frames
        "frames": [
            ("SLEEP WINDOW", [["Your whole night,", "planned."], ], "Built from the sleep you actually get"),
        ],
    },
    "ar": {
        "kicker": "الليلة",
        "d745": "7 س 45 د", "d720": "7 س 20 د", "d625": "6 س 25 د",
        "d640": "6 س 40 د", "d730": "7 س 30 د", "d630": "6 س 30 د",
        "d28": "28 دقيقة",
        "hist": ["07:15 - 07:00 · 6 س 30 د", "23:30 - 07:00 · 7 س 30 د",
                 "23:45 - 07:00 · 7 س 15 د"],
        "windowTitle": "نافذة نومك",
        "bedAt": "إطفاء الضوء",
        "wakeAt": "الاستيقاظ",
        "inBed": "في السرير",
        "eff": "كفاءة النوم",
        "effSub": "من آخر 7 ليالٍ",
        "lesson": "درس الليلة",
        "lessonNo": "الدرس 9",
        "lessonTitle": "نافذة نومك",
        "read": "اقرأه",
        "tip": "نصيحة",
        "tipBody": "ادخل السرير في وقت النافذة لا قبله. وإن بقيت مستيقظًا ومحبَطًا 20 دقيقة، فانهض.",
        "diaryCta": "سجّل ليلة أمس",
        "tabTonight": "الليلة",
        "tabDiary": "المفكرة",
        "tabProgram": "البرنامج",
        "tabSettings": "الإعدادات",
        "diaryKicker": "ليلة أمس",
        "diaryTitle": "مفكرة النوم",
        "diaryBed": "وقت النوم",
        "diaryWake": "وقت النهوض",
        "latency": "دقائق حتى النوم",
        "awake": "دقائق مستيقظًا",
        "nap": "دقائق القيلولة",
        "quality": "كيف كانت الليلة؟",
        "q4": "جيدة",
        "inBedShort": "الوقت في السرير",
        "asleep": "وقت النوم",
        "save": "احفظ ليلة أمس",
        "reviewKicker": "الأسبوع 3",
        "reviewTitle": "المراجعة الأسبوعية",
        "avgEff": "متوسط الكفاءة",
        "fromNights": "من 7 ليالٍ",
        "extend": "أضف 15 دقيقة",
        "extendWhy": "عند 89 بالمئة السرير يُستخدم للنوم، فاستحقّت النافذة 15 دقيقة إضافية هذا الأسبوع.",
        "apply": "نفّذ",
        "history": "تغييرات النافذة",
        "programKicker": "21 درسًا",
        "programTitle": "البرنامج",
        "programSub": "درس واحد في الليلة، وخمس مراحل.",
        "stages": [
            ("كيف يعمل النوم", [(1, "لماذا ينكسر النوم", True),
                              (2, "ضغط النوم", True)]),
            ("استعد السرير", [(5, "السرير للنوم", True),
                            (6, "قاعدة العشرين دقيقة", False)]),
            ("نافذة النوم", [(9, "نافذة نومك", False),
                           (10, "كفاءة النوم", False)]),
        ],
        "stage": "المرحلة 3 · نافذة النوم",
        "lessonBody": [
            "نافذة النوم فترة قصيرة وثابتة في السرير، مبنية على النوم الذي تحصل عليه فعلًا.",
            "إن كنت تنام خمس ساعات ونصفًا وتقضي تسعًا في السرير، فتبدأ نافذتك قرب ست ساعات، وهي نفسها كل ليلة.",
        ],
        "tonight": "الليلة",
        "lessonAction": "ادخل السرير فقط حين تُفتح نافذتك، وادخل في وقت النافذة حتى لو لم تكن نعسانًا.",
        "markRead": "ضع علامة مقروء",
        "windKicker": "45 دقيقة",
        "windTitle": "التهيئة للنوم",
        "windSub": "اختر من ثلاث إلى خمس خطوات",
        "windSteps": [("خفّف الإضاءة", "2 دقيقة", True),
                      ("أبعد الشاشات", "2 دقيقة", True),
                      ("مهام الغد الثلاث", "5 دقائق", True),
                      ("اغسل وجهّز الصباح", "10 دقائق", True),
                      ("تمدّد ببطء", "8 دقائق", True),
                      ("مشروب دافئ بلا كافيين", "10 دقائق", True),
                      ("كتاب ورقي على كرسي", "20 دقيقة", False)],
        "done": "تم",
        "thoughtKicker": "أداة",
        "thoughtTitle": "سجل الأفكار",
        "thoughtSub": "للجملة التي تأتي في الثالثة فجرًا",
        "thoughtFields": [
            ("الفكرة", "لن أنام جيدًا مرة أخرى."),
            ("ما يدعمها", "ثلاثة أسابيع سيئة، واستيقظت الثالثة مجددًا."),
            ("ما يعارضها", "نمت ست ساعات يوم الجمعة."),
            ("جملة أعدل", "هذه فترة سيئة، وليست حكمًا نهائيًا."),
            ("ما فعلته الليلة", "قرأت الدرس 13، ونهضت في الثالثة وعشر دقائق."),
        ],
        "intakeKicker": "الخطوة 2 من 2",
        "intakeTitle": "نافذتك الأولى",
        "windowFirst": "نافذة النوم",
        "intakeBody": "أنت في السرير 8 س 15 د وتنام نحو 6 س. تبدأ نافذتك عند 6 س 30 د.",
        "intakeNote": "أقصر من وقتك الحالي في السرير، وهذا مقصود.",
        "start": "ابدأ البرنامج",
        "nextTitle": "ما يحدث بعد ذلك",
        "nextBody": ["سجّل كل ليلة في دقيقتين.",
                     "كل خمس ليالٍ تحرّك المراجعة النافذة.",
                     "درس واحد في الليلة، بالترتيب."],
        "factsKicker": "حقائق",
        "factsTitle": "ما تقوله الأدلة",
        "facts": [
            "العلاج المعرفي السلوكي للأرق موصى به كخط أول للأرق المزمن عند البالغين، قبل الحبوب المنومة.",
            "الليلة مبنية من دورات طولها نحو 90 دقيقة، والاستيقاظ بينها طبيعي.",
            "عمر النصف للكافيين خمس إلى ست ساعات، فقهوة الرابعة عصرًا لا تزال فعّالة عند النوم.",
            "الوقت في السرير الذي ليس نومًا يُضعف علاقة السرير بالنوم.",
            "كفاءة النوم هي وقت النوم مقسومًا على وقت السرير: ست من ثماني ساعات تعني 75%.",
            "مراقبة الساعة تحوّل استيقاظًا قصيرًا عاديًا إلى استيقاظ طويل.",
        ],
        "settingsKicker": "التطبيق",
        "settingsTitle": "الإعدادات",
        "settingsRows": [("المظهر", "داكن"), ("اللغة", "العربية"),
                         ("نافذة نومي", "23:15 - 07:00"),
                         ("وقت الاستيقاظ", "07:00"),
                         ("الليالي المسجّلة", "18"),
                         ("الدروس المقروءة", "9"),
                         ("التذكير", "مغلق"),
                         ("الخصوصية", "على الجهاز فقط")],
    },
}

# Frames: (pill, headline lines as [text, accent?], subline)
FRAMES = {'en': [('SLEEP WINDOW',
         [[('Your whole night,', False)], [('planned.', True)]],
         'Lights out and wake, set once'),
        ('SLEEP DIARY',
         [[('Two minutes', False)], [('every morning.', True)]],
         'Five questions, then done'),
        ('WEEKLY REVIEW',
         [[('One change', False)], [('a week.', True)]],
         'The numbers, not a feeling'),
        ('{n} LESSONS',
         [[('The 3 a.m. mind,', False)], [('handled.', True)]],
         'CBT-I, in order'),
        ('FIRST WINDOW',
         [[('Your first night', False)], [('starts here.', True)]],
         'Two questions, then the plan'),
        ('LESSON 6',
         [[('Sleep is not', False)], [('a decision.', True)]],
         '{nw} short lessons, in order'),
        ('EVERY NIGHT',
         [[('The pattern,', False)], [('not one night.', True)]],
         'Efficiency, night by night'),
        ('SETTINGS',
         [[('Quiet by', False)], [('default.', True)]],
         'On the phone, nothing synced'),
        ('IN PLAIN WORDS',
         [[('Says what', False)], [('it is.', True)]],
         'Not a substitute for care'),
        ('{f} FACTS',
         [[('Every claim', False)], [('checkable.', True)]],
         'Filtered by what it is about'),
        ('AWAKE AT 3',
         [[('Awake now?', False)], [('A way through.', True)]],
         'The protocol, one step at a time'),
        ('CAFFEINE',
         [[('What is still', False)], [('in you at bed.', True)]],
         'The arithmetic, not a guess')],
 'ar': [('نافذة النوم',
         [[('ليلتك كلها،', False)], [('مخطّطة.', True)]],
         'وقت النوم والاستيقاظ، مرة واحدة'),
        ('مفكرة النوم',
         [[('دقيقتان', False)], [('كل صباح.', True)]],
         'خمسة أسئلة ثم انتهيت'),
        ('المراجعة',
         [[('تغيير واحد', False)], [('كل أسبوع.', True)]],
         'الأرقام لا الشعور'),
        ('{n} درسًا',
         [[('عقل الثالثة', False)], [('فجرًا.', True)]],
         'برنامج CBT-I بالترتيب'),
        ('النافذة الأولى',
         [[('ليلتك الأولى', False)], [('تبدأ هنا.', True)]],
         'سؤالان ثم الخطة'),
        ('الدرس 6',
         [[('النوم ليس', False)], [('قرارًا.', True)]],
         '{n} درسًا قصيرًا بالترتيب'),
        ('كل ليلة',
         [[('النمط،', False)], [('لا ليلة واحدة.', True)]],
         'الكفاءة ليلة بليلة'),
        ('الإعدادات',
         [[('هادئ', False)], [('بطبعه.', True)]],
         'على الهاتف، بلا مزامنة'),
        ('بكلام واضح',
         [[('يقول ما', False)], [('هو.', True)]],
         'ليس بديلًا عن العلاج'),
        ('{f} حقيقة',
         [[('كل عبارة', False)], [('قابلة للتحقق.', True)]],
         'مصنّفة بحسب موضوعها'),
        ('في الثالثة فجرًا',
         [[('مستيقظ الآن؟', False)], [('هناك طريق.', True)]],
         'الخطة، خطوة بخطوة'),
        ('الكافيين',
         [[('ما يتبقى', False)], [('عند النوم.', True)]],
         'حساب لا تخمين')]}

SUBS = {
    "en": ("Sleep Reset", "Your whole night, planned",
           f"{COUNTS['n']} CBT-I lessons · no pills"),
    "ar": ("إعادة النوم", "ليلتك كلها، مخطّطة",
           f"{COUNTS['n']} درسًا · بلا حبوب"),
}


def icon_glyph(d, size, accent):
    # a crescent moon with a small star, drawn with two circles
    r = size * 0.30
    cx, cy = size * 0.50, size * 0.52
    d.ellipse([cx - r, cy - r, cx + r, cy + r], fill=accent)
    d.ellipse([cx - r + size * 0.13, cy - r - size * 0.06,
               cx + r + size * 0.13, cy + r - size * 0.06],
              fill=STORE[0])
    s = size * 0.075
    sx, sy = size * 0.70, size * 0.30
    d.polygon([(sx, sy - s), (sx + s * 0.45, sy - s * 0.3),
               (sx + s * 1.2, sy - s * 0.3), (sx + s * 0.55, sy + s * 0.2),
               (sx + s * 0.8, sy + s * 0.9), (sx, sy + s * 0.45),
               (sx - s * 0.8, sy + s * 0.9), (sx - s * 0.55, sy + s * 0.2),
               (sx - s * 1.2, sy - s * 0.3), (sx - s * 0.45, sy - s * 0.3)],
              fill=(255, 255, 255))


def save(img, path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    img.convert("RGB").save(path, "PNG", compress_level=3)
    print(f"{os.path.relpath(path, ROOT)}  {img.width}x{img.height}")


def main():
    raw = {}
    for lang in ("en", "ar"):
        loc = "en-US" if lang == "en" else "ar-SA"
        play = "en-US" if lang == "en" else "ar"
        shots = []
        for name in CAPTURES:
            path = f"{ROOT}/fastlane/screenshots/{loc}/raw/{name}.png"
            if not os.path.exists(path):
                raise SystemExit(
                    f"missing capture {path}: run flutter test "
                    f"test/capture_screens_test.dart first")
            shot = Image.open(path).convert("RGB")
            if shot.width != 1080 or shot.height < 1200:
                raise SystemExit(f"{path} is {shot.size}, expected 1080 wide")
            shots.append(shot)
        raw[lang] = shots
        loc = "en-US" if lang == "en" else "ar-SA"
        play = "en-US" if lang == "en" else "ar"
        for i, shot in enumerate(shots, start=1):
            save(shot, f"{ROOT}/fastlane/screenshots/{loc}/raw/{i:02d}.png")

        frames = FRAMES[lang]
        for i, shot in enumerate(shots):
            pill, lines, sub = frames[i]
            pill, sub = fill(pill), fill(sub)
            lines = [[(fill(t), a) for t, a in line] for line in lines]
            runs = [[(t, a) for t, a in line] for line in lines]
            save(K.compose(shot, 1320, 2868, STORE, pill, runs, sub, lang),
                 f"{ROOT}/fastlane/screenshots/{loc}/designed/{i + 1:02d}.png")
            save(K.compose(shot, 1179, 2556, STORE, pill, runs, sub, lang),
                 f"{ROOT}/fastlane/screenshots/{loc}/designed-1179x2556/{i + 1:02d}.png")
            save(K.compose(shot, 2064, 2752, STORE, pill, runs, sub, lang,
                           bleed=0.72),
                 f"{ROOT}/fastlane/screenshots/{loc}/ipad13/{i + 1:02d}.png")
            if i < 8:
                save(K.compose(shot, 1080, 1920, STORE, pill, runs, sub, lang,
                               bleed=0.78),
                     f"{ROOT}/fastlane/metadata/android/{play}/images/"
                     f"phoneScreenshots/designed/{i + 1:02d}.png")

        brand, tagline, chips = SUBS[lang]
        save(K.header_img(3840, 1646, STORE, lang,
                          [brand], tagline,
                          [f"{COUNTS['n']} lessons", "CBT-I", "Diary"] if lang == "en"
                          else [f"{COUNTS['n']} درسًا", "بلا حبوب", "مفكرة"],
                          shots),
             f"{ROOT}/fastlane/screenshots/{loc}/designed/header-3840x1646.png")
        save(K.search_img(3840, 2560, STORE, lang,
                          tagline, f"{COUNTS['n']} CBT-I lessons · diary · weekly review"
                          if lang == "en" else
                          f"{COUNTS['n']} درسًا · مفكرة · مراجعة أسبوعية",
                          brand, shots),
             f"{ROOT}/fastlane/screenshots/{loc}/designed/search-3840x2560.png")
        save(K.feature_img(1024, 500, STORE, lang,
                           [brand, "Insomnia Coach" if lang == "en"
                            else "مدرب الأرق"],
                           f"{COUNTS['n']} CBT-I lessons" if lang == "en" else f"{COUNTS['n']} درسًا",
                           shots[0]),
             f"{ROOT}/fastlane/metadata/android/{play}/images/featureGraphic.png")
        save(K.icon_img(1024, STORE, icon_glyph),
             f"{ROOT}/fastlane/metadata/android/{play}/images/icon.png")


if __name__ == "__main__":
    main()
