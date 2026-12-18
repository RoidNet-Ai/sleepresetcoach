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
- النص الترويجي iOS (130/170): `78 درسًا بمنهج CBT-I، ونافذة نوم من لياليك الحقيقية، ومفكرة بدقيقتين ومراجعة أسبوعية. أول 28 درسًا مجانًا. دفعة واحدة، بلا اشتراك.`
- كلمات iOS (67/100): `علاج,تنظيم,استيقاظ,ليلًا,كفاءة,عادات,برنامج,مزمن,نعاس,يقظة,سرير,قلق` (لا كلمة مكررة من الاسم/العنوان الفرعي)

## Categories and tags (official lists only)
- Play category options (in order): Health & Fitness, Lifestyle, Education
- Play tags (8, official list, English always): Sleep, Health & fitness, Self-help, Education, Lifestyle, Personal assistant, Productivity, Study guide
- App Store primary: Health & Fitness — secondary: Lifestyle
- Play health declaration (exact menu choice): `Sleep management`

## What is free, what is paid
- Free: sleep window, diary, weekly review, tools (Awake now, caffeine cutoff, wind-down, thought library), the 111 facts, and lessons 1-28 (35% of 78).
- Paid: one payment, `pro_lifetime`, unlocks the remaining 50 lessons and removes all ads. A `pro_lifetime_discount` product (same unlock, lower one-time price) is shown when the first paywall is closed. No subscription, nothing renews.
- AD GATE: AdMob ids are still empty in code, so no ad loads today. The "removes all ads" line in the listings is correct only for the planned build with real AdMob ids filled. Do NOT submit this copy with a build whose AdMob ids are empty; either fill the ids first or delete that line.

## Store images in this repo
- Apple: `fastlane/screenshots/{en-US,ar-SA}/designed/` 10 frames at 1320x2868, `designed-1179x2556/` 10 frames at 1179x2556, `ipad13/` 10 frames at 2064x2752, plus `header-3840x1646.png` and `search-3840x2560.png` inside `designed/`.
- Google Play: `fastlane/metadata/android/{en-US,ar}/images/phoneScreenshots/` 8 frames at 1080x1920, `featureGraphic.png` (1024x500), `icon.png` (512x512).
- Regenerate with `python3 store/make_art.py` (Pillow + libraqm for Arabic).
- Known image defects (2026-12-18 audit, see listing-fix/REPORT.md): Play `icon.png` (both locales) is a stale orange-crescent/star mark that does not match the in-app/iOS white-crescent icon; iPad frames show a narrow phone screen with large empty sides; header frames have a large empty middle. Regenerate those before submission.
