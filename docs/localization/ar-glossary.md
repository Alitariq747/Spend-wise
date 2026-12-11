# Arabic glossary and style rules

Step 11.4a (D50). Every Arabic string in the app follows this file. The draft (11.4b) uses these words and no synonyms, and the review (11.4c) checks against it. A change here is a change everywhere: update the catalogs with it.

**Register.** Modern Standard Arabic aimed at Saudi Arabia and the UAE, as short as Apple's own UI text. No dialect, no tashkeel except where Apple uses it (غدًا, شهريًا, تخطٍ).

**Source column.** *Apple* means iOS 26.5's own Arabic uses this word for the same English, with the app or framework it comes from (looked up with `docs/localization/apple_terms.py`, which reads the simulator runtime). *Ours* means Apple has no match, so the word is our choice, with the reason. Where Apple has two words, the one chosen is the one used in money or settings contexts.

## Money

| English | Arabic | Source | Notes |
|---|---|---|---|
| Expense / expenses | مصروف / المصروفات | Ours | Apple has no term. مصروفات is the usual word in Gulf banking apps; مصاريف is colloquial. "Add expense" إضافة مصروف. The Expense / Income switch and Siri's parameter are المصروف / الدخل, both definite (11.4c). |
| Entries (expenses and income together) | معاملة / المعاملات | Apple (FinanceKit) | "3 entries" in Export: ٣ معاملات (11.4c). Everywhere an entry is a record of money, the bill form and History's delete included: نوع المعاملة, حذف هذه المعاملة؟ Never إدخال, which reads as typing data in (11.5d). |
| Log (an expense) | تسجيل / سجّل | Ours | Siri's action is تسجيل مصروف. |
| Spending | الإنفاق | Apple (PassKit) | The noun: "Spending by category" الإنفاق حسب الفئة. |
| Spent (verb, figure) | أنفقت / مُنفَق | Apple (PassKit: أنفقت) | "You've spent %@" أنفقت %@. As a label beside a figure: المُنفَق. |
| Income | الدخل | Apple (FinanceKit) | Regular income: دخل منتظم. |
| Budget | الميزانية | Apple (Shortcuts example) | Monthly budget: الميزانية الشهرية. |
| Left (remaining) | يتبقى %@ / المتبقي | Apple (Charge, Workout: المتبقي) | Beside an amount the verb: يتبقى %@, المتبقي من أصل %@. Not متبقٍ there: its tanween sits on the baseline and reads as a comma before the amount (11.4c). |
| Over (budget, limit) | تجاوز | Ours | "Over budget" تجاوز الميزانية; "%@ over" تجاوز بـ %@. |
| On track | ضمن الميزانية | Ours | The headline "You're on track." أنت ضمن الميزانية. Reads plainer than a calque of "on track". |
| Spending pace / even pace | وتيرة الإنفاق / الوتيرة المتوازنة | Ours | Apple's "pace" is running speed (السرعة), wrong here. |
| Net | الصافي | Ours | |
| Amount | المبلغ | Apple (FinanceKit) | |
| Total | الإجمالي | Apple (FinanceKit) | |
| Transactions | المعاملات | Apple (FinanceKit) | Only if a string needs it; the app says expenses and income. |
| Merchant | التاجر | Apple (ContentKit) | |
| Note | ملاحظة | Apple | |
| Cash | نقدًا | Ours | As a payment method ("paid in cash"). Siri already reads نقدا, كاش. |
| Payment method / default payment | طريقة الدفع / طريقة الدفع الافتراضية | Apple (StoreKit, PassKit) | |
| Currency | العملة | Apple (Calculator) | |

## Cards and bills

| English | Arabic | Source | Notes |
|---|---|---|---|
| Card / cards | البطاقة / البطاقات | Apple (PassKit) | |
| Credit card | بطاقة ائتمان | Apple | Plural: بطاقات الائتمان. |
| Statement | كشف الحساب / الكشف | Apple (Wallet) | Short form الكشف where the card is clear. Statement day: يوم الكشف. |
| Closes (statement) | يُغلق الكشف | Ours | "Closes %@" يُغلق في %@. |
| Cycle | الدورة | Ours | "This cycle so far" الدورة الحالية حتى الآن. |
| Due / due date / due day | مستحق / تاريخ الاستحقاق / يوم الاستحقاق | Apple (PassKit) | "Due today" مستحق اليوم (Apple's موعده اليوم is Reminders' wording). |
| Overdue | متأخر | Apple (Reminders) | Pill: متأخر. |
| Paid / paid in full | مدفوع / مدفوع بالكامل | Apple (FinanceKit, PassKit) | |
| Mark as paid / unpaid | تمييز كمدفوع / تمييز كغير مدفوع | Apple pattern (Mail: تمييز كمقروءة) | |
| Payment / payments | دفعة / الدفعات | Apple (PassKit) | Statement payment: دفعة الكشف. |
| Owed | مستحق عليك / المبلغ المستحق | Ours | The label is المبلغ المستحق, so it never reads as "due" on the same sheet; owed before the app: المستحق سابقًا (not من قبل, which reads as من قِبَل, "by"). |
| Spending limit | حد الإنفاق | Ours, from Apple's الحد | Apple's credit limit is الحد الائتماني; ours is a spending cap the user sets. |
| Interest / yearly rate | الفائدة / الفائدة السنوية | Apple (PassKit) | |
| Payoff plan | خطة السداد | Ours | |
| Bill / bills | فاتورة / الفواتير | Apple (PassKit) | |
| Subscription / subscriptions | اشتراك / الاشتراكات | Apple (App Store) | |
| Recurring / regular | متكرر / منتظم | Apple (PassKit: متكررة) | Bills are متكررة; regular income is دخل منتظم. |
| Pause / paused / resume | إيقاف مؤقت / متوقف مؤقتًا / استئناف | Apple | |

## Categories and goals

| English | Arabic | Source | Notes |
|---|---|---|---|
| Category / categories | الفئة / الفئات | Apple | All categories: كل الفئات. |
| Uncategorized | بلا فئة | Ours | |
| Other | أخرى | Apple | `category.other`. |
| Goal / goals | الهدف / الأهداف | Apple (Health, Workout) | Savings goal: هدف ادخار. |
| Saved | المدّخر | Ours | "Saved so far: %@" المدّخر حتى الآن: %@. |
| Add money / withdraw | إضافة مبلغ / سحب | Apple (PassKit: سحب) | |
| Dine out | المطاعم | Ours | Default category: restaurants and takeaway. |
| Groceries | البقالة | Apple (Reminders) | |
| Transport | المواصلات | Apple (Maps, Emoji) | |
| Health | الصحة | Apple | Not صحتي, which is the Health app's name. |
| Bills (category) | الفواتير | Apple | Same word as the tab's bills. |
| Shopping | التسوق | Apple | |
| Entertainment | الترفيه | Apple | |
| Education | التعليم | Apple | |
| Utilities | المرافق | Ours | Electricity, gas, water, internet; Saudi banks say فواتير المرافق. Apple's الأدوات المساعدة is the App Store's "Utilities" genre, wrong here. |
| Salary / freelance / business / gift | الراتب / عمل حر / تجارة / هدية | Apple for هدية | Income sources. Business is تجارة: الأعمال read as vague (11.4c). |

## Screens, tabs and settings

| English | Arabic | Source | Notes |
|---|---|---|---|
| Home (tab) | الرئيسية | Apple (Music, Podcasts) | |
| History (tab) | السجل | Ours | Apple's سجل التاريخ is browser history, too long for a tab. |
| Bills & Cards (tab) | الفواتير والبطاقات | Ours | D39. 11.3 saw it fit on iOS 26; a shorter `tab.billsAndCards` (الفواتير) is the fallback if iOS 17 or 18 truncates. |
| Insights (tab) | التحليلات | Apple (Journal) | |
| Trends | الاتجاهات | Ours | Apple Health's مستويات الأداء is fitness-specific. |
| Settings | الإعدادات | Apple | |
| Appearance: light / dark / system | المظهر: فاتح / داكن / النظام | Apple | |
| Security | الأمن | Apple (Settings) | |
| Face ID / Touch ID / passcode | بصمة الوجه / بصمة الإصبع / رمز الدخول | Apple | |
| Hide amounts | إخفاء المبالغ | Apple (إخفاء) | |
| Notifications / reminders | الإشعارات / التذكيرات | Apple | |
| Export / spreadsheet / PDF statement | تصدير / جدول بيانات / كشف PDF | Apple | |
| iCloud Sync | مزامنة iCloud | Apple | iCloud stays Latin. |
| Delete all data | حذف كل البيانات | Apple (حذف) | |
| Privacy Policy / Terms of Use / Terms of Service | سياسة الخصوصية / شروط الاستخدام / شروط الخدمة | Apple | |
| Contact us | تواصل معنا | Ours | Apple's support row is التواصل مع الدعم. |
| Rate (the app) | تقييم | Apple (Game Center) | "Rate %@" تقييم %@. |

## Pro and purchases

| English | Arabic | Source | Notes |
|---|---|---|---|
| Pro | Pro | Apple (keeps "Pro" Latin) | A product name, never translated; `AppInfo.proName` is interpolated. |
| Free trial / start free trial | تجربة مجانية / بدء التجربة المجانية | Apple (StoreKit, App Store) | The trial's length comes from iOS in the nominative (أسبوعان, شهر واحد), so it never follows a word that needs another case (لمدة, بعد): %@ مجانًا; جرّب مجانًا: %@; مدة التجربة المجانية %@ (11.5d). |
| Monthly / yearly / lifetime | شهريًا / سنويًا / مدى الحياة | Apple for the first two | Plan names; "%@/month" %@ شهريًا. |
| Subscribe / upgrade | اشتراك / ترقية | Apple | |
| Restore purchases | استعادة المشتريات | Apple (استعادة) | Its messages say مشتريات, never اشتراك, which belongs to a recurring plan: a restore also brings back Lifetime (11.5d). |
| One-time purchase | شراء لمرة واحدة | Ours | |
| Unlimited | غير محدود | Apple | |

## iOS's own names (guides, Siri)

These must match what the user sees in iOS, so they are always Apple's, exactly.

| English | Arabic (Apple) |
|---|---|
| Settings → Accessibility → Touch → Back Tap → Double Tap | الإعدادات ← تسهيلات الاستخدام ← اللمس ← الضغط من الخلف ← الضغط مرتين |
| Action Button | زر الإجراءات |
| Control Center / Add a Control | مركز التحكم / إضافة عنصر تحكم |
| Home Screen / Lock Screen / Add Widgets | الشاشة الرئيسية / شاشة القفل / إضافة أدوات |
| Widgets | الأدوات |
| Shortcuts (the app) / New Shortcut | الاختصارات / اختصار جديد |
| Done | تم |

11.4b reads the full paths again off the simulator's own Settings in Arabic before writing the guide strings.

## Buttons and common words (Apple)

Close إغلاق · Done تم · Cancel إلغاء · Delete حذف · Edit تعديل · Save حفظ · Add إضافة · Next التالي · Back رجوع · Continue متابعة · Skip تخطٍ · Get started البدء · Unlock فتح القفل · Search بحث · See all عرض الكل · Try again إعادة المحاولة · Custom مخصص · Optional اختياري · On / Off تشغيل / إيقاف · Loading… يجري التحميل… · Processing… تجري المعالجة…

Today اليوم · Yesterday أمس · Tomorrow غدًا · This week هذا الأسبوع · This month هذا الشهر · Last month الشهر الماضي · This year هذا العام (Wallet's) · All time كل الأوقات · Weekly أسبوعيًا · Every 2 weeks كل أسبوعين

## Style rules

1. **Names stay Latin:** SpendWise (through `AppInfo.name`), Pro, iCloud, Siri, iPhone, PDF, and anything the user typed (card and category names). Face ID and Touch ID are translated, as Apple does.
2. **Placeholders** keep their number and type; reorder with positional forms (`%1$@`, `%2$lld`) when Arabic needs another order.
3. **Plurals.** Every string with a count gets Arabic's six forms. For "%lld days":

   | zero | one | two | few (3–10) | many (11–99) | other (100+) |
   |---|---|---|---|---|---|
   | ٠ يوم | يوم واحد | يومان | %lld أيام | %lld يومًا | %lld يوم |

   "one" and "two" drop the number, as Arabic does ("يومان", not "٢ يومان"). The three `^[…](inflect: true)` keys get the same six forms in plain text.
4. **Separators.** `spoken.separator` and `shown.separator` are both "، " (decided below), and so is every " · " written inside a string.
5. **Menu paths** use "←", as Apple's Arabic does, and the guide's "**‹** on iOS 26" becomes "**›**".
6. **Digits** are never written into a string: the locale picks Latin (`ar_AE`) or Arabic-Indic (`ar_SA`, `ar_EG`).
7. **No letter-spacing** (`.tracking`), and no exclamation marks where the English has none.
8. **Length.** Tab labels, buttons, chips and pills at most about 1.3 × the English. If a string can't fit, shorten the Arabic, never the font.
9. **"Of" a total** is من أصل, not من, which reads as "from": متبقٍ من أصل %@, مُنفَق من أصل %@, مدّخر من أصل %@ (11.4c). It covers two amounts side by side (a goal's ‏%1$@ من أصل %2$@) and a caption under an amount (a tile's or widget's من أصل %@) (11.5d). A page number or a percent keeps من.
10. **Buttons** are verbal nouns, as Apple writes them (إضافة تاريخ, بدء التتبع, اختيار عملة أخرى); body text and instructions address the user directly (أضف, اضغط على).
11. **Direction.** A string that starts with a placeholder or a Latin word starts with a right-to-left mark (U+200F), as Apple's own Arabic does, or the line lays out left to right and reads backwards ("Groceries، نقدًا", "SpendWise مقفل", "$2.99 شهريًا"). `catalog.py` adds it on merge and `check` flags it; `ListText.shown` adds it to the lines it joins. Amounts from `Money.format` are already isolated (11.3).
12. **No-break spaces** inside names that must not wrap: "iOS 17", "iOS 26".
13. **Gender.** Address the user in the masculine singular, as Apple's Arabic UI does (أنفقت, أضف), and keep it consistent.

## Decided 2026-12-09 (Ahmad)

1. **The on-screen separator** is "، ", like `spoken.separator`. Apple's own Arabic keeps " · " in 165 strings (often after a right-to-left mark), but ours sits beside amounts far more often, where 11.3 saw it read as the zero ٠ ("Rs ١٥٠,٠٠٠ · متبقي").
2. **Expense** is مصروف / المصروفات, the usual word in Gulf banking apps; نفقة reads formal, even legal.
3. **"You're on track."** is أنت ضمن الميزانية ("you're within budget"), plainer than أنت على المسار الصحيح.
