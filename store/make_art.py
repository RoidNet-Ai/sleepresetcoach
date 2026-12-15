#!/usr/bin/env python3
"""Store art for Sleep Reset.

Draws ten in-app screens at 1080x2290, then composes the approved template:
brand gradient, two soft glows, uppercase keyword pill, ExtraBold headline with
one accent word, bold subline with air under it, and the app's own screen
bleeding off the bottom. EN + AR, iPhone, iPad and Play sets.

Writes into fastlane/ and prints every file it wrote. Nothing is uploaded.
"""
from __future__ import annotations

import os
import sys

from PIL import Image, ImageDraw

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import artkit as K  # noqa: E402

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

# ---------------------------------------------------------------- brand
STORE = ((0x18, 0x1D, 0x46), (0x2F, 0x39, 0x82), (0xE9, 0xA0, 0x3C),
         (0xF7, 0xF4, 0xEE))
SCREEN_BG = (0x14, 0x1A, 0x3E)
CARD = (0x23, 0x2A, 0x63)
CARD_SOFT = (0x2C, 0x34, 0x76)
INK = (0xEE, 0xF1, 0xFB)
MUTED = (0xA9, 0xB0, 0xD8)
ACCENT = (0xE9, 0xA0, 0x3C)
GOOD = (0x7E, 0xD3, 0xA6)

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


# ---------------------------------------------------------------- screens
def scr_tonight(lang):
    img = Image.new("RGB", (W, H), SCREEN_BG)
    d = ImageDraw.Draw(img)
    _header(d, lang, T[lang]["kicker"], T[lang]["windowTitle"])
    _c(d, [48, 250, W - 48, 610], CARD)
    f_lab = K.font(lang, 32, "bold")
    f_big = K.font(lang, 78, "black")
    _t(d, (108, 300), T[lang]["bedAt"], f_lab, MUTED, lang)
    _t(d, (108, 350), "23:15", f_big, INK, lang)
    _t(d, (W - 108, 300), T[lang]["wakeAt"], f_lab, MUTED, lang, anchor="ra")
    _t(d, (W - 108, 350), "07:00", f_big, ACCENT, lang, anchor="ra")
    d.rounded_rectangle([104, 480, W - 104, 486], radius=3, fill=CARD_SOFT)
    _t(d, (108, 520), T[lang]["inBed"], K.font(lang, 38, "bold"), MUTED, lang)
    _t(d, (W - 108, 520), T[lang]["d745"], K.font(lang, 38, "bold"), INK, lang,
       anchor="ra")

    _c(d, [48, 640, W - 48, 930], CARD)
    _ring(d, 190, 785, 86, 0.88, ACCENT, 22, CARD_SOFT)
    _t(d, (190, 785), "88", K.font(lang, 52, "black"), INK, lang, anchor="mm")
    _t(d, (320, 720), T[lang]["eff"], K.font(lang, 42, "bold"), INK, lang)
    _t(d, (320, 782), T[lang]["effSub"], K.font(lang, 32), MUTED, lang)
    _bars(d, 320, 828, 520, [70, 96, 84, 120, 104, 132, 118], ACCENT)

    _c(d, [48, 960, W - 48, 1330], CARD)
    _t(d, (108, 1010), T[lang]["lesson"], K.font(lang, 32, "bold"), ACCENT, lang)
    _t(d, (108, 1060), T[lang]["lessonNo"], K.font(lang, 30), MUTED, lang)
    _t(d, (108, 1104), T[lang]["lessonTitle"], K.font(lang, 52, "black"), INK,
       lang)
    _button(d, 108, 1196, W - 216, 92, T[lang]["read"], K.font(lang, 40, "black"),
            lang)

    _c(d, [48, 1360, W - 48, 1660], CARD_SOFT)
    _t(d, (108, 1408), T[lang]["tip"], K.font(lang, 34, "bold"), ACCENT, lang)
    yy = 1462
    for line in K.wrap(d, T[lang]["tipBody"], K.font(lang, 34), lang, W - 216):
        _t(d, (108, yy), line, K.font(lang, 34), INK, lang)
        yy += 50

    _c(d, [48, 1690, W - 48, 1830], CARD)
    _t(d, (108, 1740), T[lang]["diaryCta"], K.font(lang, 40, "bold"), INK, lang)
    _t(d, (W - 108, 1740), "2 min", K.font(lang, 34), ACCENT, lang, anchor="ra")

    # bottom navigation
    d.rounded_rectangle([48, 2000, W - 48, 2180], radius=70, fill=CARD)
    for i, key in enumerate(["tabTonight", "tabDiary", "tabProgram", "tabSettings"]):
        x = 48 + (W - 96) * (i + 0.5) / 4
        col = ACCENT if i == 0 else MUTED
        d.ellipse([x - 16, 2046, x + 16, 2078], fill=col)
        _t(d, (x, 2110), T[lang][key], K.font(lang, 26, "bold"), col, lang,
           anchor="mm")
    return img


def scr_diary(lang):
    img = Image.new("RGB", (W, H), SCREEN_BG)
    d = ImageDraw.Draw(img)
    _header(d, lang, T[lang]["diaryKicker"], T[lang]["diaryTitle"])
    _c(d, [48, 250, W - 48, 470], CARD)
    f = K.font(lang, 38, "bold")
    _t(d, (108, 292), T[lang]["diaryBed"], f, MUTED, lang)
    _t(d, (W - 108, 292), "23:40", K.font(lang, 46, "black"), INK, lang,
       anchor="ra")
    d.rounded_rectangle([104, 358, W - 104, 362], radius=2, fill=CARD_SOFT)
    _t(d, (108, 392), T[lang]["diaryWake"], f, MUTED, lang)
    _t(d, (W - 108, 392), "07:00", K.font(lang, 46, "black"), ACCENT, lang,
       anchor="ra")

    y = 520
    for label, value, frac in [
        (T[lang]["latency"], "35", 0.20),
        (T[lang]["awake"], "50", 0.21),
        (T[lang]["nap"], "0", 0.0),
    ]:
        _c(d, [48, y, W - 48, y + 220], CARD)
        _t(d, (108, y + 44), f"{label}: {value}", f, INK, lang)
        _slider(d, 108, y + 130, W - 216, frac, ACCENT, CARD_SOFT)
        y += 250

    _c(d, [48, y, W - 48, y + 130], CARD_SOFT)
    for i, (k, v) in enumerate([
        (T[lang]["quality"], T[lang]["q4"]),
    ]):
        _t(d, (108, y + 46), k, K.font(lang, 34), MUTED, lang)
        _t(d, (W - 108, y + 40), v, K.font(lang, 40, "bold"), INK, lang,
           anchor="ra")
    y += 160

    _c(d, [48, y, W - 48, y + 300], CARD)
    rows = [(T[lang]["inBed"], T[lang]["d720"]), (T[lang]["asleep"], T[lang]["d625"]),
            (T[lang]["eff"], "87%")]
    yy = y + 46
    for k, v in rows:
        _t(d, (108, yy), k, K.font(lang, 34), MUTED, lang)
        _t(d, (W - 108, yy), v, K.font(lang, 38, "bold"), INK, lang, anchor="ra")
        yy += 82
    y += 330
    _button(d, 48, y, W - 96, 108, T[lang]["save"], K.font(lang, 42, "black"), lang)
    return img


def scr_review(lang):
    img = Image.new("RGB", (W, H), SCREEN_BG)
    d = ImageDraw.Draw(img)
    _header(d, lang, T[lang]["reviewKicker"], T[lang]["reviewTitle"])
    _c(d, [48, 250, W - 48, 560], CARD)
    _t(d, (108, 300), T[lang]["avgEff"], K.font(lang, 34, "bold"), MUTED, lang)
    _t(d, (108, 352), "89%", K.font(lang, 132, "black"), ACCENT, lang)
    _t(d, (108, 500), T[lang]["fromNights"], K.font(lang, 32), MUTED, lang)
    _bars(d, 470, 330, 480, [70, 96, 84, 120, 104, 132, 118], ACCENT)

    _c(d, [48, 590, W - 48, 880], CARD)
    rows = [(T[lang]["asleep"], T[lang]["d640"]),
            (T[lang]["latency"], T[lang]["d28"]),
            (T[lang]["inBed"], T[lang]["d730"])]
    yy = 640
    for k, v in rows:
        _t(d, (108, yy), k, K.font(lang, 34), MUTED, lang)
        _t(d, (W - 108, yy), v, K.font(lang, 38, "bold"), INK, lang, anchor="ra")
        yy += 78

    _c(d, [48, 910, W - 48, 1400], CARD_SOFT)
    _t(d, (108, 960), T[lang]["extend"], K.font(lang, 52, "black"), INK, lang)
    yy = 1046
    for line in K.wrap(d, T[lang]["extendWhy"], K.font(lang, 34), lang, W - 216):
        _t(d, (108, yy), line, K.font(lang, 34), INK, lang)
        yy += 50
    _button(d, 108, 1260, W - 216, 96, T[lang]["apply"], K.font(lang, 40, "black"),
            lang)

    _c(d, [48, 1430, W - 48, 1700], CARD)
    _t(d, (108, 1478), T[lang]["history"], K.font(lang, 40, "bold"), INK, lang)
    yy = 1540
    for row in T[lang]["hist"]:
        _t(d, (108, yy), row, K.font(lang, 32), MUTED, lang)
        yy += 52
    return img


def scr_program(lang):
    img = Image.new("RGB", (W, H), SCREEN_BG)
    d = ImageDraw.Draw(img)
    _header(d, lang, T[lang]["programKicker"], T[lang]["programTitle"])
    _t(d, (64, 232), T[lang]["programSub"], K.font(lang, 32), MUTED, lang)
    y = 300
    for stage, items in T[lang]["stages"]:
        _t(d, (64, y), stage, K.font(lang, 38, "black"), INK, lang)
        y += 62
        for idx, name, done in items:
            _c(d, [48, y, W - 48, y + 116], CARD, r=34)
            d.ellipse([92, y + 30, 148, y + 86],
                      fill=ACCENT if done else CARD_SOFT)
            _t(d, (120, y + 58), str(idx), K.font(lang, 32, "black"),
               SCREEN_BG if done else INK, lang, anchor="mm")
            _t(d, (176, y + 32), name, K.font(lang, 34, "bold"), INK, lang)
            y += 132
        y += 18
    return img


def scr_lesson(lang):
    img = Image.new("RGB", (W, H), SCREEN_BG)
    d = ImageDraw.Draw(img)
    _t(d, (64, 92), T[lang]["stage"], K.font(lang, 32, "bold"), ACCENT, lang)
    _t(d, (64, 140), T[lang]["lessonTitle"], K.font(lang, 64, "black"), INK, lang)
    y = 260
    for para in T[lang]["lessonBody"]:
        for line in K.wrap(d, para, K.font(lang, 34), lang, W - 128):
            _t(d, (64, y), line, K.font(lang, 34), INK, lang)
            y += 50
        y += 26
    _c(d, [48, y + 10, W - 48, y + 400], CARD_SOFT)
    _t(d, (108, y + 60), T[lang]["tonight"], K.font(lang, 34, "bold"), ACCENT,
       lang)
    yy = y + 120
    for line in K.wrap(d, T[lang]["lessonAction"], K.font(lang, 36), lang,
                       W - 216):
        _t(d, (108, yy), line, K.font(lang, 36), INK, lang)
        yy += 54
    _button(d, 48, y + 440, W - 96, 104, T[lang]["markRead"],
            K.font(lang, 40, "black"), lang)
    return img


def scr_wind(lang):
    img = Image.new("RGB", (W, H), SCREEN_BG)
    d = ImageDraw.Draw(img)
    _header(d, lang, T[lang]["windKicker"], T[lang]["windTitle"])
    _t(d, (64, 236), T[lang]["windSub"], K.font(lang, 32), MUTED, lang)
    y = 320
    for i, (step, mins, on) in enumerate(T[lang]["windSteps"]):
        _c(d, [48, y, W - 48, y + 128], CARD, r=34)
        box = [92, y + 36, 148, y + 92]
        d.rounded_rectangle(box, radius=16, outline=ACCENT, width=4,
                            fill=ACCENT if on else CARD)
        if on:
            d.line([108, y + 64, 122, y + 78], fill=SCREEN_BG, width=6)
            d.line([122, y + 78, 138, y + 50], fill=SCREEN_BG, width=6)
        _t(d, (176, y + 34), step, K.font(lang, 34, "bold"), INK, lang)
        _t(d, (176, y + 80), mins, K.font(lang, 28), MUTED, lang)
        y += 144
    _button(d, 48, 1990, W - 96, 104, T[lang]["done"], K.font(lang, 40, "black"),
            lang)
    return img


def scr_thought(lang):
    img = Image.new("RGB", (W, H), SCREEN_BG)
    d = ImageDraw.Draw(img)
    _header(d, lang, T[lang]["thoughtKicker"], T[lang]["thoughtTitle"])
    _t(d, (64, 236), T[lang]["thoughtSub"], K.font(lang, 32), MUTED, lang)
    y = 320
    for label, value in T[lang]["thoughtFields"]:
        _t(d, (64, y), label, K.font(lang, 30, "bold"), ACCENT, lang)
        _c(d, [48, y + 44, W - 48, y + 224], CARD, r=30)
        yy = y + 76
        for line in K.wrap(d, value, K.font(lang, 32), lang, W - 168)[:3]:
            _t(d, (88, yy), line, K.font(lang, 32), INK, lang)
            yy += 46
        y += 258
    _button(d, 48, 1990, W - 96, 104, T[lang]["save"], K.font(lang, 40, "black"),
            lang)
    return img


def scr_intake(lang):
    img = Image.new("RGB", (W, H), SCREEN_BG)
    d = ImageDraw.Draw(img)
    _header(d, lang, T[lang]["intakeKicker"], T[lang]["intakeTitle"])
    _c(d, [48, 260, W - 48, 900], CARD)
    _t(d, (108, 320), T[lang]["windowFirst"], K.font(lang, 36, "bold"), MUTED,
       lang)
    _t(d, (108, 380), T[lang]["d630"], K.font(lang, 116, "black"), ACCENT, lang)
    yy = 540
    for line in K.wrap(d, T[lang]["intakeBody"], K.font(lang, 34), lang,
                       W - 216):
        _t(d, (108, yy), line, K.font(lang, 34), INK, lang)
        yy += 50
    _c(d, [48, 940, W - 48, 1400], CARD)
    rows = [(T[lang]["bedAt"], "00:30"), (T[lang]["wakeAt"], "07:00")]
    yy = 1000
    for k, v in rows:
        _t(d, (108, yy), k, K.font(lang, 34), MUTED, lang)
        _t(d, (W - 108, yy - 6), v, K.font(lang, 52, "black"), INK, lang,
           anchor="ra")
        yy += 110
    d.rounded_rectangle([104, 1230, W - 104, 1236], radius=3, fill=CARD_SOFT)
    yy = 1276
    for line in K.wrap(d, T[lang]["intakeNote"], K.font(lang, 32), lang,
                       W - 216):
        _t(d, (108, yy), line, K.font(lang, 32), MUTED, lang)
        yy += 46
    _c(d, [48, 1470, W - 48, 1860], CARD)
    _t(d, (108, 1518), T[lang]["nextTitle"], K.font(lang, 38, "bold"), ACCENT,
       lang)
    yy = 1580
    for line in T[lang]["nextBody"]:
        _t(d, (108, yy), line, K.font(lang, 32), INK, lang)
        yy += 52
    _button(d, 48, 1900, W - 96, 108, T[lang]["start"], K.font(lang, 42, "black"),
            lang)
    return img


def scr_facts(lang):
    img = Image.new("RGB", (W, H), SCREEN_BG)
    d = ImageDraw.Draw(img)
    _header(d, lang, T[lang]["factsKicker"], T[lang]["factsTitle"])
    y = 280
    for fact in T[lang]["facts"]:
        lines = K.wrap(d, fact, K.font(lang, 32), lang, W - 216)
        h = 120 + len(lines) * 46
        _c(d, [48, y, W - 48, y + h], CARD, r=36)
        d.ellipse([100, y + 40, 132, y + 72], fill=ACCENT)
        yy = y + 40
        for line in lines:
            _t(d, (168, yy), line, K.font(lang, 32), INK, lang)
            yy += 46
        y += h + 22
    return img


def scr_settings(lang):
    img = Image.new("RGB", (W, H), SCREEN_BG)
    d = ImageDraw.Draw(img)
    _header(d, lang, T[lang]["settingsKicker"], T[lang]["settingsTitle"])
    y = 260
    for row, value in T[lang]["settingsRows"]:
        _c(d, [48, y, W - 48, y + 128], CARD, r=34)
        _t(d, (104, y + 44), row, K.font(lang, 34, "bold"), INK, lang)
        _t(d, (W - 104, y + 44), value, K.font(lang, 32), MUTED, lang,
           anchor="ra")
        y += 144
    return img


SCREENS = [scr_tonight, scr_diary, scr_review, scr_program, scr_lesson,
           scr_wind, scr_thought, scr_intake, scr_facts, scr_settings]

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
FRAMES = {
    "en": [
        ("SLEEP WINDOW", [[("Your whole night,", False)], [("planned.", True)]],
         "Built from the sleep you actually get"),
        ("SLEEP DIARY", [[("Two minutes", False)], [("every morning.", True)]],
         "Six numbers decide the next change"),
        ("WEEKLY REVIEW", [[("One change", False)], [("a week.", True)]],
         "From your own numbers, not a guess"),
        ("21 LESSONS", [[("The 3 a.m. mind,", False)], [("handled.", True)]],
         "CBT-I, the first-line treatment"),
        ("CBT-I", [[("Lessons that", False)], [("do the work.", True)]],
         "One idea, one action, every night"),
        ("WIND-DOWN", [[("Forty-five minutes", False)], [("before bed.", True)]],
         "Pick three to five steps"),
        ("THOUGHT RECORD", [[("Take the sentence", False)], [("apart.", True)]],
         "Evidence for, evidence against"),
        ("FIRST WINDOW", [[("Your first night", False)], [("starts here.", True)]],
         "Four answers, one window"),
        ("EVIDENCE", [[("What actually", False)], [("works.", True)]],
         "Facts, not folklore, about sleep"),
        ("YOUR WINDOW", [[("Set it, then", False)], [("keep it.", True)]],
         "Change it any time you need to"),
    ],
    "ar": [
        ("نافذة النوم", [[("ليلتك كلها،", False)], [("مخطّطة.", True)]],
         "مبنية على النوم الذي تحصل عليه فعلًا"),
        ("مفكرة النوم", [[("دقيقتان", False)], [("كل صباح.", True)]],
         "ستة أرقام تقرر التغيير القادم"),
        ("المراجعة", [[("تغيير واحد", False)], [("كل أسبوع.", True)]],
         "من أرقامك أنت، لا من التخمين"),
        ("21 درسًا", [[("عقل الثالثة", False)], [("فجرًا.", True)]],
         "العلاج المعرفي السلوكي للأرق"),
        ("برنامج علاجي", [[("دروس", False)], [("تعمل فعليًا.", True)]],
         "فكرة واحدة وخطوة واحدة كل ليلة"),
        ("التهيئة", [[("45 دقيقة", False)], [("قبل النوم.", True)]],
         "اختر من ثلاث إلى خمس خطوات"),
        ("سجل الأفكار", [[("فكّك", False)], [("الجملة.", True)]],
         "ما يدعمها وما يعارضها"),
        ("النافذة الأولى", [[("ليلتك الأولى", False)], [("تبدأ هنا.", True)]],
         "أربعة أسئلة ونافذة واحدة"),
        ("حقائق", [[("ما ينفع", False)], [("حقًا.", True)]],
         "حقائق عن النوم، لا خرافات"),
        ("نافذتك", [[("اضبطها،", False)], [("ثم حافظ عليها.", True)]],
         "غيّرها وقتما تحتاج"),
    ],
}

SUBS = {
    "en": ("Sleep Reset", "Your whole night, planned",
           "21 CBT-I lessons · no pills"),
    "ar": ("إعادة النوم", "ليلتك كلها، مخطّطة",
           "21 درسًا · بلا حبوب"),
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
        shots = [fn(lang) for fn in SCREENS]
        raw[lang] = shots
        loc = "en-US" if lang == "en" else "ar-SA"
        play = "en-US" if lang == "en" else "ar"
        for i, shot in enumerate(shots, start=1):
            save(shot, f"{ROOT}/fastlane/screenshots/{loc}/raw/{i:02d}.png")

        frames = FRAMES[lang]
        for i, shot in enumerate(shots):
            pill, lines, sub = frames[i]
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
                          ["21 lessons", "CBT-I", "Diary"] if lang == "en"
                          else ["21 درسًا", "بلا حبوب", "مفكرة"],
                          shots),
             f"{ROOT}/fastlane/screenshots/{loc}/designed/header-3840x1646.png")
        save(K.search_img(3840, 2560, STORE, lang,
                          tagline, "21 CBT-I lessons · diary · weekly review"
                          if lang == "en" else
                          "21 درسًا · مفكرة · مراجعة أسبوعية",
                          brand, shots),
             f"{ROOT}/fastlane/screenshots/{loc}/designed/search-3840x2560.png")
        save(K.feature_img(1024, 500, STORE, lang,
                           [brand, "Insomnia Coach" if lang == "en"
                            else "مدرب الأرق"],
                           "21 CBT-I lessons" if lang == "en" else "21 درسًا",
                           shots[0]),
             f"{ROOT}/fastlane/metadata/android/{play}/images/featureGraphic.png")
        save(K.icon_img(1024, STORE, icon_glyph),
             f"{ROOT}/fastlane/metadata/android/{play}/images/icon.png")


if __name__ == "__main__":
    main()
