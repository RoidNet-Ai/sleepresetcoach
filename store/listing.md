# Sleep Reset — copy-paste listing card

## English (Google Play / App Store)
- Name (27/30): `Sleep Reset: Insomnia Coach`
- Subtitle, iOS (29/30): `CBT-I diary and weekly review`
- Short description, Play (60/80): `CBT-I sleep diary, sleep window and 78 lessons for insomnia.`
- Promotional text, iOS (148/170): `78 CBT-I lessons, a sleep window from your real nights, a two-minute diary and a weekly review. First 28 lessons free. Weekly, monthly, yearly or lifetime Pro.`
- Package / bundle id: `com.roidnet.sleepresetcoach`
- Repo: `RoidNet-Ai/sleepresetcoach`
- iOS keywords (97/100): `restriction,better,fall,asleep,night,waking,efficiency,hygiene,program,help,chronic,awake,bedtime` (no word repeated from name/subtitle, per flutter-ios-store-listing)

## العربية
- الاسم (23/30): `إعادة النوم: مدرب الأرق`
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
- Apple: `fastlane/screenshots/{en-US,ar-SA}/designed/` 10 frames at 1320x2868, `designed-1179x2556/` 10 frames at 1179x2556, `ipad13/` 10 frames at 2064x2752, plus `header-3840x1646.png` and `search-3840x2560.png` inside `designed/`.
- Google Play: `fastlane/metadata/android/{en-US,ar}/images/phoneScreenshots/` 8 frames at 1080x1920, `featureGraphic.png` (1024x500), `icon.png` (512x512).
- Regenerate with `python3 store/make_art.py` (Pillow + libraqm for Arabic).
- Known image defects (2026-12-18 audit, see listing-fix/REPORT.md): Play `icon.png` (both locales) is a stale orange-crescent/star mark that does not match the in-app/iOS white-crescent icon; iPad frames show a narrow phone screen with large empty sides; header frames have a large empty middle. Regenerate those before submission.
