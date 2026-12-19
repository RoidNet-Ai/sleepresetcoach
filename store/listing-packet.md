# Bedtime Window: Sleep Diary — listing packet

Synced with fastlane/metadata on 2026-12-18 (listing audit). The numbers
behind the keyword set are in `docs/store/research.md`.

## Identity
- Application id: `com.roidnet.sleepresetcoach`
- Version: [VERIFY before submission — pubspec says 1.0.0+1, releases exist up to 1.3.0+4; release notes below are labelled 1.3.0]
- Play category options: Health & Fitness, Lifestyle, Education
- Play tags (official list only, 8): Sleep, Health & fitness, Self-help, Education, Lifestyle, Personal assistant, Productivity, Study guide
- App Store primary category: Health & Fitness — secondary: Lifestyle
- Play health declaration (exact menu choice): `Sleep management`

## Console steps for him (rename pass)
He types these; nothing here is done by an agent.
1. App Store Connect, app name (per locale): `Bedtime Window: Sleep Diary` (en-US), `نافذة النوم: مفكرة النوم` (ar-SA). Subtitle stays as it is. The bundle id does not change: `com.roidnet.sleepresetcoach`.
2. Play Console, app title: `Bedtime Window: Sleep Diary` (en-US), `نافذة النوم: مفكرة النوم` (ar). Package name does not change.
3. App Store Connect, subscription group: the group still carries the reference name `Sleep Reset Pro`. Rename that group to `Bedtime Window Pro` in the same sitting as the app name. Product ids do not change, so nothing in RevenueCat or the app has to move. `tools/ios/asc_prepare.py` keeps the old string on purpose (`SUB_GROUP_REFERENCE`) and only matches the group once it is renamed, so rename the group first, then the script works again.
4. While there: the product list in the In-App Purchase section below is stale. The live set is weekly, monthly and yearly subscriptions plus lifetime and its discount, as written in `store/listing.md` and `lib/core/billing/billing.dart`. Check the console against that file, not against the paragraph below.

## The measured demand this listing is built on
No Arabic CBT-I app exists on either store. About 3,700 Arabic searches a month for الأرق and علاج الأرق together.

## English (en-US)
- Title (27/30): Bedtime Window: Sleep Diary
- Subtitle, iOS (29/30): CBT-I diary and weekly review
- Short description, Play (60/80): CBT-I sleep diary, sleep window and 78 lessons for insomnia.
- Promotional text, iOS (148/170): 78 CBT-I lessons, a sleep window from your real nights, a two-minute diary and a weekly review. First 28 lessons free. Weekly, monthly, yearly or lifetime Pro.
- Keywords, iOS (97/100): restriction,better,fall,asleep,night,waking,efficiency,hygiene,program,help,chronic,awake,bedtime

### Full description, Play (3748/4000)
🌙 Bedtime Window: Sleep Diary — a CBT-I sleep program for insomnia

Bedtime Window is a self-guided, educational sleep program for adults who live with insomnia. It is built on the principles of CBT-I (cognitive behavioral therapy for insomnia), the approach clinical guidelines recommend first for chronic insomnia in adults. This insomnia program teaches the method step by step; it does not diagnose or treat you, and it never replaces a doctor or a sleep specialist.

It is not a meditation library and it is not a sleep tracker. The app gives you a sleep window, a sleep diary, a weekly review and 78 insomnia lessons, and it shows you the sleep numbers behind every change.

✅ A sleep window built from the sleep you really get, not the sleep you wish for. You enter four answers once; the app works out a fixed bedtime and wake time for your sleep window.
✅ A two-minute morning sleep diary: bedtime, getting-up time, minutes to fall asleep, minutes awake in the night, nap minutes, and how the night felt. That sleep diary is the whole input.
✅ A weekly sleep review that reads your last seven nights and moves the sleep window fifteen minutes in one direction, with the reason in plain words: 85% sleep efficiency or below and the window comes in, 90% or above and it goes out.
✅ 78 CBT-I lessons in six stages: how sleep works, taking the bed back (stimulus control), the sleep window (restriction and efficiency), the 3 a.m. mind (worry time, thought records, letting go of effort), the day around the night (light, caffeine, alcohol, food, movement, naps), and keeping it (travel, setbacks, tapering, when to see a doctor).
✅ 111 sleep facts you can check, each sorted by what it is about, from caffeine half-life to why watching the clock makes a night waking longer.

🌙 Tools for the night itself
✅ An "Awake now" page: a calm protocol for a night that has already gone wrong, one step at a time, for the hour when nobody can think clearly.
✅ A caffeine cutoff tool: pick what you drank and when, and see roughly how much caffeine is still in your body at lights out.
✅ A wind-down list of 21 steps to build your own evening routine, and a thought library with the sentences that arrive at night and a fairer sentence beside each one.
✅ A progress page that shows your sleep pattern night by night, so one bad night never decides anything on its own.

🌙 Private by design
Everything stays on your phone. No account, no sign-in, no email, and no copy of your sleep diary on a server. The app works offline, in English and Arabic, with Latin digits in both languages.

🌙 Free and Pro
Free: the sleep window, the sleep diary, the weekly review, the tools, the 111 facts, and the first 28 of the 78 lessons (35%).
Pro: choose a weekly, monthly or yearly subscription, or a one-time lifetime plan. Every plan unlocks the remaining 50 lessons and removes all ads. Subscriptions renew automatically until you cancel; cancel any time in your store settings. The lifetime plan is one payment and does not renew. A discounted yearly or lifetime offer may appear if you close the first offer; it unlocks exactly the same Pro content.

🌙 Please read this once
This app is educational and is not medical advice. It does not diagnose or treat any condition, and it is not a replacement for care from a doctor or a sleep specialist. Do not drive or operate machinery when you are drowsy. If you are pregnant, take medication, have a heart condition, a seizure disorder, bipolar disorder or sleep apnoea, or your mood has been low for weeks, talk to a doctor before you narrow your sleep window. If you snore loudly with pauses in breathing, wake gasping, or fall asleep without warning during the day, see a doctor: those need a clinician, not an app.

Download Bedtime Window, set your first sleep window tonight, and let your own sleep diary decide the next small change, one week at a time.

For support and inquiries: info@roidnet.com

### Description, App Store (2667/4000)
Bedtime Window is a self-guided, educational CBT-I program for adults who live with chronic insomnia. CBT-I is the approach clinical guidelines recommend first for chronic insomnia in adults; this app teaches its principles step by step and does not diagnose or treat you.

A SLEEP WINDOW, NOT A BEDTIME RULE
Four answers once, and the app works out a fixed bedtime and wake time from the sleep you really get.

TWO MINUTES IN THE MORNING
Bedtime, getting-up time, minutes to fall asleep, minutes awake, nap minutes, and how it felt. That is the whole diary.

A WEEKLY REVIEW THAT MOVES ONE THING
At 85% sleep efficiency or below, the window comes in fifteen minutes. At 90% or above, it goes out. In between, hold another week. The reason is always shown in plain words.

78 LESSONS IN SIX STAGES
- How sleep works
- Taking the bed back (stimulus control)
- The sleep window (restriction and efficiency)
- The 3 a.m. mind (worry time, thought records, letting go of effort)
- The day around the night (light, caffeine, alcohol, food, movement, naps)
- Keeping it (travel, setbacks, tapering, when to see a doctor)

TOOLS FOR THE NIGHT ITSELF
- Awake now: calm steps for a night that has already gone wrong
- Caffeine cutoff: roughly what is still in your body at lights out
- A wind-down list of 21 steps and a thought library for night sentences
- 111 sleep facts you can check, sorted by topic
- A progress page that shows the pattern, night by night

ON YOUR PHONE ONLY
No account, no sign-in, no server copy of your diary. Works offline, in English and Arabic.

FREE AND PRO
Free: the window, the diary, the weekly review, the tools, the facts, and the first 28 of the 78 lessons.
Pro: choose a weekly, monthly or yearly subscription, or a one-time lifetime plan. Every plan unlocks the remaining 50 lessons and removes all ads. Subscriptions renew automatically until you cancel; cancel any time in your store settings. The lifetime plan is one payment and does not renew. A discounted yearly or lifetime offer may appear if you close the first offer; it unlocks exactly the same Pro content.

PLEASE READ THIS ONCE
Educational only. Not medical advice, not a diagnosis, not a treatment, and not a replacement for a doctor or a sleep specialist. Do not drive or operate machinery when you are drowsy. If you are pregnant, take medication, have a heart condition, a seizure disorder, bipolar disorder or sleep apnoea, or your mood has been low for weeks, talk to a doctor before you narrow your sleep window. If you snore loudly with pauses in breathing, wake gasping, or fall asleep without warning during the day, see a doctor.

Set your first sleep window tonight, and let your own diary decide the next small change.

For support: info@roidnet.com
Terms of Use (EULA): https://roidnet.com/links/app-terms.html
Privacy Policy: https://roidnet.com/links/app-privacy.html

SUBSCRIPTIONS
Pro Weekly - 1 week - USD 4.99
Pro Monthly - 1 month - USD 12.99
Pro Yearly - 1 year - USD 39.99
Pro Yearly Discount - 1 year - USD 24.99
Pro Lifetime - one-time purchase - USD 49.99, does not renew
Pro Lifetime Discount - one-time purchase - USD 29.99, does not renew
Payment is charged to your Apple ID account at confirmation of purchase. Subscriptions renew automatically unless cancelled at least 24 hours before the end of the current period. Manage or cancel in Settings > Apple ID > Subscriptions. Prices are in USD and may differ by region.

### What's New, Play (327/500)
🚀 What's New

✅ 78 CBT-I lessons for insomnia, with the first 28 free
✅ A sleep window built from the sleep you actually get
✅ A two-minute sleep diary and a weekly review in plain words
✅ Awake-now steps, caffeine cutoff and 111 sleep facts
✅ Works offline, in English and Arabic
⭐ Enjoying the app? Your rating helps us grow!

### What's New, App Store
What's New in Version 1.3.0

- 78 CBT-I lessons for insomnia, with the first 28 free
- A sleep window built from the sleep you actually get
- A two-minute sleep diary and a weekly review in plain words
- Awake-now steps, caffeine cutoff and 111 sleep facts
- Works offline, in English and Arabic
- If you enjoy the app, a rating on the App Store helps us keep improving.

## Arabic (ar-SA / ar)
- Title (24/30): نافذة النوم: مفكرة النوم
- Subtitle, iOS (28/30): مفكرة ونافذة ومراجعة أسبوعية
- Short description, Play (56/80): مفكرة نوم ونافذة نوم و78 درسًا للأرق، بمنهج معرفي سلوكي.
- Promotional text, iOS (130/170): 78 درسًا بمنهج CBT-I، ونافذة نوم من لياليك الحقيقية، ومفكرة بدقيقتين ومراجعة أسبوعية. أول 28 درسًا مجانًا. اشتراك أسبوعي أو شهري أو سنوي، أو مدى الحياة.
- Keywords, iOS (67/100): علاج,تنظيم,استيقاظ,ليلًا,كفاءة,عادات,برنامج,مزمن,نعاس,يقظة,سرير,قلق

### الوصف الكامل، Play (3014/4000)
🌙 نافذة النوم: مفكرة النوم — برنامج نوم تعليمي بمنهج CBT-I

«نافذة النوم» برنامج نوم تعليمي ذاتي للبالغين الذين يعانون الأرق. وهو مبني على مبادئ العلاج المعرفي السلوكي للأرق (CBT-I)، وهو النهج الذي توصي به الإرشادات الإكلينيكية أولًا للأرق المزمن عند البالغين. يعلّمك هذا البرنامج الطريقة خطوة بخطوة؛ وهو لا يشخّص حالتك ولا يعالجها، ولا يحل أبدًا محل طبيب أو مختص نوم.

ليس مكتبة تأملات، وليس جهاز تتبّع نوم. يمنحك التطبيق نافذة نوم، ومفكرة نوم، ومراجعة أسبوعية، و78 درسًا عن الأرق، ويعرض لك أرقام النوم وراء كل تغيير.

✅ نافذة نوم مبنية على النوم الذي تحصل عليه فعلًا، لا الذي تتمناه. تُدخل أربع إجابات مرة واحدة، فيحسب التطبيق وقت نوم ووقت استيقاظ ثابتين لنافذة نومك.
✅ مفكرة نوم صباحية بدقيقتين: وقت النوم، ووقت النهوض، ودقائق حتى النوم، ودقائق الاستيقاظ في الليل، ودقائق القيلولة، وكيف كانت الليلة. هذه المفكرة هي كل المدخلات.
✅ مراجعة نوم أسبوعية تقرأ لياليك السبع الأخيرة وتحرّك نافذة النوم خمس عشرة دقيقة في اتجاه واحد، مع السبب بكلمات واضحة: كفاءة نوم 85% أو أقل فتُقلَّص النافذة، و90% أو أكثر فتتوسع.
✅ 78 درسًا بمنهج CBT-I في ست مراحل: كيف يعمل النوم، استعادة السرير (التحكم بالمثيرات)، نافذة النوم (التضييق والكفاءة)، عقل الثالثة فجرًا (موعد القلق وسجل الأفكار وترك الجهد)، النهار حول الليل (الضوء والكافيين والكحول والطعام والحركة والقيلولة)، والحفاظ عليه (السفر والانتكاسات والتخفيف ومتى تراجع طبيبًا).
✅ 111 معلومة عن النوم يمكنك التحقق منها، مرتبة بحسب موضوعها، من عمر النصف للكافيين إلى لماذا تجعل مراقبة الساعة الاستيقاظ الليلي أطول.

🌙 أدوات لليل نفسه
✅ صفحة «مستيقظ الآن»: خطوات هادئة لليلة ساءت فعلًا، خطوة واحدة في كل مرة، للساعة التي لا يستطيع فيها أحد التفكير بوضوح.
✅ أداة حد الكافيين: اختر ما شربته ومتى، وشاهد تقريبًا كم بقي من الكافيين في جسمك عند إطفاء الضوء.
✅ قائمة تهدئة مسائية من 21 خطوة تبني منها روتينك، ومكتبة أفكار فيها الجمل التي تأتي ليلًا وجملة أعدل بجانب كل واحدة.
✅ صفحة تقدم تعرض نمط نومك ليلة بعد ليلة، حتى لا تقرر ليلة سيئة واحدة أي شيء وحدها.

🌙 خصوصية بالتصميم
كل شيء يبقى على هاتفك. لا حساب، ولا تسجيل دخول، ولا بريد، ولا نسخة من مفكرة نومك على خادم. ويعمل التطبيق دون إنترنت، بالعربية والإنجليزية، وبأرقام لاتينية (0-9) في اللغتين.

🌙 المجاني وPro
المجاني: نافذة النوم، ومفكرة النوم، والمراجعة الأسبوعية، والأدوات، و111 معلومة، وأول 28 درسًا من 78 (35%).
Pro: اختر اشتراكًا أسبوعيًا أو شهريًا أو سنويًا، أو خطة مدى الحياة بدفعة واحدة. كل الخطط تفتح الدروس الخمسين الباقية وتزيل جميع الإعلانات. الاشتراكات تتجدد تلقائيًا حتى تلغيها، ويمكنك الإلغاء في أي وقت من إعدادات المتجر. وخطة مدى الحياة دفعة واحدة ولا تتجدد. وقد يظهر عرض سنوي أو مدى الحياة بسعر مخفّض إذا أغلقت العرض الأول؛ وهو يفتح محتوى Pro نفسه تمامًا.

🌙 اقرأ هذا مرة واحدة
هذا التطبيق تعليمي وليس نصيحة طبية، ولا يشخّص أي حالة ولا يعالجها، وليس بديلًا عن رعاية طبيب أو مختص نوم. لا تقُد السيارة ولا تشغّل آلات وأنت نعسان. وإن كنت حاملًا، أو تتناول دواءً، أو لديك حالة قلبية أو اضطراب صرع أو اضطراب ثنائي القطب أو انقطاع نفس نومي، أو كان مزاجك منخفضًا منذ أسابيع، فاستشر طبيبًا قبل أن تضيّق نافذة نومك. وإن كنت تشخر بصوت عالٍ مع توقفات في التنفس، أو تستيقظ بلهاث، أو تنام نهارًا دون سابق إنذار، فراجع طبيبًا: هذه تحتاج طبيبًا لا تطبيقًا.

حمّل نافذة النوم، واضبط نافذة نومك الأولى الليلة، ودَع مفكرة نومك تقرر التغيير الصغير التالي، أسبوعًا بعد أسبوع.

للدعم والاستفسارات: info@roidnet.com

### الوصف، App Store (2293/4000)
«نافذة النوم» برنامج تعليمي ذاتي بمنهج CBT-I للبالغين الذين يعانون الأرق المزمن. والعلاج المعرفي السلوكي للأرق هو النهج الذي توصي به الإرشادات الإكلينيكية أولًا للأرق المزمن عند البالغين؛ وهذا التطبيق يعلّم مبادئه خطوة بخطوة، ولا يشخّص حالتك ولا يعالجها.

نافذة نوم، لا قاعدة وقت نوم
أربع إجابات مرة واحدة، ويحسب التطبيق وقت نوم ووقت استيقاظ ثابتين من النوم الذي تحصل عليه فعلًا.

دقيقتان في الصباح
وقت النوم، ووقت النهوض، ودقائق حتى النوم، ودقائق الاستيقاظ، ودقائق القيلولة، وكيف كانت الليلة. هذه هي المفكرة كلها.

مراجعة أسبوعية تحرّك شيئًا واحدًا
كفاءة نوم 85% أو أقل: تدخل النافذة خمس عشرة دقيقة. و90% أو أكثر: تتوسع. وبينهما: انتظر أسبوعًا آخر. والسبب ظاهر دائمًا بكلام واضح.

78 درسًا في ست مراحل
- كيف يعمل النوم
- استعادة السرير (التحكم بالمثيرات)
- نافذة النوم (التضييق والكفاءة)
- عقل الثالثة فجرًا (موعد القلق وسجل الأفكار وترك الجهد)
- النهار حول الليل (الضوء والكافيين والكحول والطعام والحركة والقيلولة)
- الحفاظ عليه (السفر والانتكاسات والتخفيف ومتى تراجع طبيبًا)

أدوات لليل نفسه
- مستيقظ الآن: خطوات هادئة لليلة ساءت فعلًا
- حد الكافيين: كم بقي تقريبًا في جسمك عند إطفاء الضوء
- قائمة تهدئة مسائية من 21 خطوة ومكتبة أفكار لجمل الليل
- 111 معلومة عن النوم يمكنك التحقق منها، مرتبة بحسب الموضوع
- صفحة تقدم تعرض النمط، ليلة بعد ليلة

على هاتفك فقط
لا حساب، ولا تسجيل دخول، ولا نسخة من مفكرتك على خادم. ويعمل دون إنترنت، بالعربية والإنجليزية.

المجاني وPro
المجاني: النافذة، والمفكرة، والمراجعة الأسبوعية، والأدوات، والمعلومات، وأول 28 درسًا من 78.
Pro: اختر اشتراكًا أسبوعيًا أو شهريًا أو سنويًا، أو خطة مدى الحياة بدفعة واحدة. كل الخطط تفتح الدروس الخمسين الباقية وتزيل جميع الإعلانات. الاشتراكات تتجدد تلقائيًا حتى تلغيها من إعدادات المتجر. وخطة مدى الحياة لا تتجدد. وقد يظهر عرض مخفّض للسنة أو لمدى الحياة إذا أغلقت العرض الأول؛ وهو يفتح محتوى Pro نفسه.

اقرأ هذا مرة واحدة
تعليمي فقط. ليس نصيحة طبية، ولا تشخيصًا، ولا علاجًا، ولا بديلًا عن طبيب أو مختص نوم. لا تقُد السيارة ولا تشغّل آلات وأنت نعسان. وإن كنت حاملًا، أو تتناول دواءً، أو لديك حالة قلبية أو اضطراب صرع أو اضطراب ثنائي القطب أو انقطاع نفس نومي، أو كان مزاجك منخفضًا منذ أسابيع، فاستشر طبيبًا قبل أن تضيّق نافذة نومك. وإن كنت تشخر بصوت عالٍ مع توقفات في التنفس، أو تستيقظ بلهاث، أو تنام نهارًا دون سابق إنذار، فراجع طبيبًا.

اضبط نافذة نومك الأولى الليلة، ودَع مفكرتك تقرر التغيير الصغير التالي.

للدعم والاستفسارات: info@roidnet.com
شروط الاستخدام (EULA): https://roidnet.com/links/app-terms.html
سياسة الخصوصية: https://roidnet.com/links/app-privacy.html

الاشتراكات
Pro أسبوعي - أسبوع واحد - 4.99 دولار
Pro شهري - شهر واحد - 12.99 دولار
Pro سنوي - سنة واحدة - 39.99 دولار
Pro سنوي مخفّض - سنة واحدة - 24.99 دولار
Pro مدى الحياة - دفعة واحدة - 49.99 دولار، لا يتجدد
Pro مدى الحياة مخفّض - دفعة واحدة - 29.99 دولار، لا يتجدد
يُخصم المبلغ من حساب Apple ID عند تأكيد الشراء. وتتجدد الاشتراكات تلقائيًا ما لم يُلغَ الاشتراك قبل 24 ساعة على الأقل من نهاية الفترة الحالية. ويمكنك إدارة الاشتراك أو إلغاءه من الإعدادات ثم Apple ID ثم الاشتراكات. الأسعار بالدولار الأمريكي وقد تختلف حسب المنطقة.

### ما الجديد، Play (292/500)
🚀 ما الجديد

✅ 78 درسًا بمنهج CBT-I للأرق، وأول 28 درسًا مجانًا
✅ نافذة نوم مبنية على النوم الذي تحصل عليه فعلًا
✅ مفكرة نوم بدقيقتين ومراجعة أسبوعية بكلام واضح
✅ خطوات «مستيقظ الآن» وحد الكافيين و111 معلومة عن النوم
✅ يعمل دون إنترنت، بالعربية والإنجليزية
⭐ إذا أعجبك التطبيق، تقييمك يدعمنا!

### ما الجديد، App Store
ما الجديد في الإصدار 1.3.0

- 78 درسًا بمنهج CBT-I للأرق، وأول 28 درسًا مجانًا
- نافذة نوم مبنية على النوم الذي تحصل عليه فعلًا
- مفكرة نوم بدقيقتين ومراجعة أسبوعية بكلام واضح
- خطوات «مستيقظ الآن» وحد الكافيين و111 معلومة عن النوم
- يعمل دون إنترنت، بالعربية والإنجليزية
- إذا أعجبك التطبيق، تقييمك على App Store يساعدنا على التحسّن باستمرار.

## What the app sells
Source of truth is `lib/core/billing/billing.dart`; `store/listing.md` agrees on every id and price. Every plan unlocks all 78 lessons and removes all ads; the plans differ only in how long the unlock lasts and what it costs. Entitlement: `pro`. RevenueCat offerings: `default`, `discount`, and a legacy `welcome` the code still reads if the store setup serves it.

First paywall, in the order the app lists them, best value first:
1. `pro_yearly` — auto-renewing subscription — USD 39.99 / year.
2. `pro_monthly` — auto-renewing subscription — USD 12.99 / month.
3. `pro_weekly` — auto-renewing subscription — USD 4.99 / week.
4. `pro_lifetime` — one-time, non-consumable — USD 49.99 once.

Discount page, shown when the first paywall is closed, same unlock at a lower price:
5. `pro_yearly_discount` — auto-renewing subscription — USD 24.99 / year, shown against `pro_yearly` with the old price struck through.
6. `pro_lifetime_discount` — one-time, non-consumable — USD 29.99 once, shown against `pro_lifetime`.

Apple ids differ for the two discount products, because the plain ids were already burned on App Store Connect: `pro_lifetime_discount` is `pro_lifetime_offer` on Apple, and `pro_yearly_discount` has `pro_yearly_offer` as its backup Apple id. Play keeps the plain ids. The app matches both, so nothing breaks whichever way the console ends up.

Two notes on the sources. The old paragraph in this packet described two lifetime products and told the reader there was no subscription at all; that was stale and is replaced by this section. And `listing.md` lists the Apple alias for the lifetime discount but not the yearly one; `billing.dart` defines both, so the code is followed here and `listing.md` should gain the missing alias next time it is touched.

## What he creates or confirms in the consoles for that list to be true
Play Console, one per app, ids exactly as above:
- Three subscriptions (`pro_weekly`, `pro_monthly`, `pro_yearly`), each with a base plan and the price above.
- Two one-time products (`pro_lifetime`, `pro_lifetime_discount`), and `pro_yearly_discount` as a subscription with its own base plan.
App Store Connect:
- One subscription group, renamed to `Bedtime Window Pro` (see Console steps above), holding `pro_weekly`, `pro_monthly`, `pro_yearly` and `pro_yearly_discount`; `pro_yearly_offer` and `pro_lifetime_offer` exist as the aliases described above.
- Two non-consumables: `pro_lifetime` and `pro_lifetime_offer`.
RevenueCat:
- The `pro` entitlement attached to all six products, and two offerings (`default`, `discount`) that match the two groups above.
Prices here are the values in the code. They are not live-verified against either console: confirm each price and currency in the consoles, because a product whose console price does not match what the paywall expects fails to load.

## Why these words
The Arabic set leads with the measured terms (الأرق in the name, علاج in the keyword field; Apple indexes name + subtitle + keywords together). English name/subtitle carry sleep/insomnia/CBT-I/diary/weekly review, so the 100-char keyword field spends every character on non-repeated terms (restriction, efficiency, hygiene, night waking...). No keyword tool volume is claimed for any word outside the two measured Arabic terms.

## Content rating and policy items for a human
- Ads: AdMob wired with EMPTY ids today, so no ad loads in the current build. The listings say Pro "removes all ads" because ads are planned and Pro removes them in code. GATE: fill real AdMob ids before submitting this copy, or delete that line everywhere. If ids are filled: Play "Contains ads" + advertising ID in Data Safety; iOS ATT prompt (already coded, before UMP consent) + App Privacy advertising data.
- Purchases: subscriptions `pro_weekly` / `pro_monthly` / `pro_yearly` / `pro_yearly_discount` and non-consumables `pro_lifetime` / `pro_lifetime_discount`, Restore purchase on the paywall. Play and Apple declarations must list subscriptions and in-app purchases, not one-time products only.
- Data safety: diary/window data stays on device; nothing leaves the phone except store/RevenueCat purchase data (and AdMob data once ids exist).
- Health copy: educational CBT-I principles, no diagnosis/treatment claim; disclaimer in-app and in both descriptions, including driving, pregnancy/medication/heart/seizure/bipolar/apnoea cautions and red-flag referral. Health declaration choice: `Sleep management` only — do not tick any Medical choice.
- Support URL is https://roidnet.com/ [VERIFY a dedicated support page exists]; privacy https://roidnet.com/links/app-privacy.html; terms https://roidnet.com/links/app-terms.html (labelled in both iOS descriptions).
