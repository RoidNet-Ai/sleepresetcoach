# Bedtime Window — copy-paste listing card

## English (Google Play / App Store)
- Name (27/30): `Bedtime Window: Sleep Diary`
- Subtitle, iOS (29/30): `CBT-I diary and weekly review`
- Short description, Play (60/80): `CBT-I sleep diary, sleep window and 78 lessons for insomnia.`
- Promotional text, iOS (148/170): `78 CBT-I lessons, a sleep window from your real nights, a two-minute diary and a weekly review. First 28 lessons free. Weekly, monthly, yearly or lifetime Pro.`
- Package / bundle id: `com.roidnet.sleepresetcoach`
- Repo: `RoidNet-Ai/sleepresetcoach`
- iOS keywords (97/100): `restriction,better,fall,asleep,night,waking,efficiency,hygiene,program,help,chronic,awake,bedtime` (no word repeated from name/subtitle, per flutter-ios-store-listing)

## العربية
- الاسم (24/30): `نافذة النوم: مفكرة النوم`
- العنوان الفرعي iOS (28/30): `مفكرة ونافذة ومراجعة أسبوعية`
- الوصف القصير Play (56/80): `مفكرة نوم ونافذة نوم و78 درسًا للأرق، بمنهج معرفي سلوكي.`
- النص الترويجي iOS: انظر `fastlane/metadata/ios/ar-SA/promotional_text.txt` (خطط أسبوعية وشهرية وسنوية ومدى الحياة).
- كلمات iOS (67/100): `علاج,تنظيم,استيقاظ,ليلًا,كفاءة,عادات,برنامج,مزمن,نعاس,يقظة,سرير,قلق` (لا كلمة مكررة من الاسم/العنوان الفرعي)

## Categories and tags (official lists only)
- Play category options (in order): Health & Fitness, Lifestyle, Education
- Play tags (8, official list, English always): Sleep, Health & fitness, Self-help, Education, Lifestyle, Personal assistant, Productivity, Study guide
- App Store primary: Health & Fitness — secondary: Lifestyle
- Play health declaration (exact menu choice): `Sleep management`

## What is free, what is paid
- Free: sleep window, diary, weekly review, tools (Awake now, caffeine cutoff, wind-down, thought library), the 111 facts, and lessons 1-28 (35% of 78).
- Paid (unified model, 2026-12-18): `pro_weekly` USD 4.99/week, `pro_monthly` USD 12.99/month, `pro_yearly` USD 39.99/year, `pro_lifetime` USD 49.99 once; discount page `pro_yearly_discount` USD 24.99/year and `pro_lifetime_discount` USD 29.99 once (Apple: `pro_lifetime_offer`). Every plan unlocks the remaining 50 lessons and removes all ads. Competitor/pricing study: `docs/store/research.md`.

## Store images in this repo
- Apple (iPhone-only, TARGETED_DEVICE_FAMILY=1): `fastlane/screenshots/{en-US,ar-SA}/designed/` 10 frames at 1320x2868, `designed-1179x2556/` 10 frames at 1179x2556, plus `header-3840x1646.png` and `search-3840x2560.png` inside `designed/`. No iPad set.
- Google Play: `fastlane/metadata/android/{en-US,ar}/images/phoneScreenshots/` 8 frames at 1080x1920, `featureGraphic.png` (1024x500), `icon.png` (512x512).
- Regenerate with `python3 store/make_art.py` (Pillow + libraqm for Arabic).
- Store art refreshed and visually reviewed 2026-12-18 (PR #8): open lesson + facts frames added, no no-subscription or strong medical claim, phone frames complete, header/search balanced, Latin digits, white-crescent icon matching the app. iPad frames removed with the iPhone-only change.
