# Arabic review (11.4c)

The record of 11.4c (D50): every string an agent pass flagged, and what was done with it. The passes were run by fresh agents that never saw the drafting: **A** a blind back-translation of all 693 unique strings (Arabic only, no English), **A′** a comparison of those back-translations with the English (no Arabic), **B** three reviewers with the English, the screen, the glossary and a checklist, and **C** two reviewers of 55 screenshots of the app in Arabic (`ar_AE` and `ar_SA`, Large and the largest accessibility size, the widgets on an Arabic Home Screen).

Passes A′ and B flagged 87 findings on 79 strings; 9 were kept with a reason and the rest fixed. Pass C is below. Every Arabic string stayed Needs Review until 11.5d, when a second model's review (pass D) and a last screenshot pass (E) were applied and `catalog.py approve ar` marked them Translated. The questions at the end are still for a native reader.

## Findings from passes A′ and B

| # | English | Flag | Outcome |
|---|---|---|---|
| 11 | Applies to | B low: "ينطبق على" ("is applicable to") is a rule-like calque with a masculine verb for the feminine budget; "تُطبَّق على" reads as a setting's label. | Fixed: تُطبَّق على |
| 21 | Opens a new expense. | B medium: "يفتح مصروفًا جديدًا" ("opens an expense") is a calque; in Arabic you open a form or start adding. Control Center description. | Fixed: يفتح نموذج مصروف جديد. |
| 34 | Entries already logged stay in History. | B low: "already" is lost, and "الإدخالات المسجلة في السجل" can be read as "the entries recorded in History remain". Mark that they were logged before. | Fixed: تبقى الإدخالات المسجَّلة سابقًا في السجل. |
| 46 | Your changes weren't saved. Make sure your iPhone has free storage, then try again. | B low: "مساحة تخزين فارغة" ("empty storage") is a calque of "free"; iOS's Arabic speaks of available space (مساحة متاحة / توفر مساحة). | Fixed: لم تُحفظ تغييراتك. تأكد من توفر مساحة تخزين على iPhone، ثم حاول مرة أخرى. |
| 55 | Closes %@ | B high: If %@ can be "tomorrow"/"today" (StatementPill uses the lowercase "tomorrow" key), "يُغلق في غدًا" is ungrammatical. Without في it works for a word or a date. The glossary row "Closes %@" would need the same change. | Kept. Always a formatted date (StatementPill), never "today" or "tomorrow"; those two keys are used only in Siri's card answer. |
| 68 | When is ${card} due? | B medium: يُستحق (passive) is a common error: the debt "falls due" is the active يستحق, and Apple's term is the adjective مستحق / تاريخ الاستحقاق. "متى يُستحق Visa" is also stiff. Use the glossary's due-date noun. | Fixed: متى موعد استحقاق ${card}؟ |
| 69 | When is my ${card} due in ${applicationName} \| When is my ${card} card due in ${applicationName} \| When is my card due in ${applicationName} \| ${applicationName} card due date | B medium: Two phrases use the passive يُستحق/تُستحق (wrong form, and not how a Saudi or Emirati user would ask Siri). Use موعد استحقاق / موعد سداد, and add an equivalent of English's fourth phrase ("${applicationName} card due date"). | Fixed: متى موعد استحقاق ${card} في ${applicationName} \| متى موعد سداد بطاقة ${card} في ${applicationName} \| متى موعد سداد بطاقتي في ${applicationName} \| موعد استحقاق البطاقة في ${applicationName} |
| 82 | Yearly rate | A′ low: 'Yearly rate' became 'Annual interest', which can be read as an interest amount rather than a percentage rate field. | Kept. Shown beside a percent ("24%") and as a chip that edits a percent, so it reads as a rate. |
| 91 | Day | B medium: اليوم is also the translation of "Today" (#43, #110); as a label for a day field or axis it reads as "Today". Use the indefinite يوم.<br>A′ medium: 'Day' is translated as اليوم, which a reader takes as 'Today'; a day label or picker reads as the word Today. | Fixed: يوم |
| 92 | Day %lld | B low: "اليوم %lld" can read as "today 5"; the indefinite يوم %lld is the usual "day 5". | Fixed: يوم %lld |
| 93 | Due %@ | B high: The lowercase "today"/"tomorrow" keys (StatementPill, NotificationScheduler, BillAlertPlan) suggest %@ is often a relative word, giving "مستحق في غدًا" / "مستحق في اليوم", which is ungrammatical (and في اليوم reads "per day"). Without في it reads right for both a word and a date (مستحق غدًا، مستحق ٥ ديسمبر), as Apple's terse UI dates do. | Kept. Always a formatted date (StatementPill), never "today" or "tomorrow". |
| 94 | Due %1$@ · %2$@ | B high: Same as "Due %@": if %1$@ can be today/tomorrow, في breaks the grammar. Drop it. | Kept. Always a formatted date (StatementPill), never "today" or "tomorrow". |
| 95 | Nothing is due on %@ now. | B low: With a bare card name ("لا شيء مستحق على Visa الآن") the Siri reply is abrupt; naming the card and the amount reads naturally. | Fixed: لا يوجد مبلغ مستحق على %@ حاليًا. |
| 102 | This cycle so far: %1$@. It closes on %2$@ and is due on %3$@. | B low: تُستحق (passive) is the wrong form; use the active تستحق, or as here the noun with the statement as subject. | Fixed: الدورة الحالية حتى الآن: %1$@. تُغلق في %2$@ ويحين استحقاقها في %3$@. |
| 123 | Due the month after the statement. | B low: Passive يُستحق is the wrong form of the verb (the active يستحق means "falls due"); the noun avoids it and is shorter. | Fixed: الاستحقاق في الشهر التالي للكشف. |
| 127 | one: Its %1$lld expense moves to %2$@.; other: Its %1$lld expenses move to %2$@. | B medium: "مصروفاتها الـ %arg" ("its the-3 expenses") is a colloquial calque and ignores Arabic number agreement; the few/many/other forms are identical, so the plural forms do nothing. Use the counted noun with each form.<br>A′ low: Zero plural form reads oddly ('its 0 expenses will be moved'), with a definite article before the number. | Fixed: ‏%#@expenses@ إلى %2$@. [%#@expenses@ = few: ستُنقل %arg مصروفات; many: سيُنقل %arg مصروفًا; one: سيُنقل مصروفها الوحيد; other: سيُنقل %arg مصروف; two: سيُنقل مصروفاها; zero: لن يُنقل أي مصروف] |
| 128 | Its expenses stay, marked as cash. Its payments and payoff plan go with it. | B medium: "مسجلة كنقد" ("recorded as cash money") does not follow the glossary, where Cash as a payment method is نقدًا; the expenses are recorded as paid in cash. | Fixed: تبقى مصروفاتها مسجلة كمدفوعة نقدًا، وتُحذف دفعاتها وخطة سدادها معها. |
| 157 | Its bills log to %@ from now on. | B low: "من الآن" means "from now"; "from now on" is من الآن فصاعدًا. | Fixed: ستُسجَّل فواتيرها في %@ من الآن فصاعدًا. |
| 162 | %@ more assigned than your budget | B medium: "خُصص %@ أكثر من ميزانيتك" is a word-for-word calque that reads oddly ("was assigned Rs500 more than your budget"). Say the assigned total exceeds the budget by the amount, using the glossary's بـ pattern. | Fixed: المخصَّص يزيد على ميزانيتك بـ %@ |
| 177 | Line | A′ medium: 'Line' is translated as الخط, which reads as 'Font' (or handwriting); the user won't recognise a line (chart/symbol) option. | Fixed: خط بياني |
| 178 | Owed | B low: "المستحق" alone collides with the Due wording (مستحق) on the same sheet; the glossary gives المبلغ المستحق for Owed as a label. | Fixed: المبلغ المستحق |
| 180 | Rate %@ | B high: Used in CreditCard, PayoffPlan and CardDetailSheet, where %@ is the payoff plan's interest rate ("Rate 24%"). تقييم means a star rating, so the card screen reads "Rating 24%". If Settings' "Rate SpendWise" shares this key, the two uses need separate keys; for the card context use the glossary's الفائدة. | Kept. Only Settings' "Rate SpendWise" row uses this key (checked in the code); the interest rate is "Yearly rate". |
| 207 | The expense wasn't deleted. Make sure your iPhone has free storage, then try again. | B low: Same as the save error: "مساحة تخزين فارغة" is a calque; keep the two messages identical in wording. | Fixed: لم يُحذف المصروف. تأكد من توفر مساحة تخزين على iPhone، ثم حاول مرة أخرى. |
| 223 | %@, paid once. Nothing renews. | B low: "لا شيء يتجدد" is a literal calque; "لا يتجدد" or "دون تجديد" is how store terms read in Arabic. | Fixed: ‏%@، يُدفع مرة واحدة دون تجديد. |
| 231 | By week and day, your pace, and income against spending. | B low: "وتيرتك" ("your pace") is vague alone; the glossary's term is وتيرة الإنفاق. | Fixed: حسب الأسبوع واليوم، ووتيرة إنفاقك، والدخل مقارنةً بالإنفاق. |
| 236 | First payment of %@, then every month until you cancel. Cancel before this date and you pay nothing. | B low: 'الدفعة الأولى %@' with a price reads abruptly; 'حتى تلغي' and 'ألغِ' have no object (the subscription). | Fixed: أول دفعة بقيمة %@، ثم كل شهر حتى تُلغي الاشتراك. ألغِه قبل هذا التاريخ ولن تدفع شيئًا. |
| 237 | First payment of %@, then every year until you cancel. Cancel before this date and you pay nothing. | B low: Same as the monthly string: add 'بقيمة' and the object of 'cancel'. | Fixed: أول دفعة بقيمة %@، ثم كل عام حتى تُلغي الاشتراك. ألغِه قبل هذا التاريخ ولن تدفع شيئًا. |
| 239 | Free trial included | B low: 'تشمل' is a verb with no subject on a badge; a badge reads better as a phrase. | Fixed: مع تجربة مجانية |
| 240 | Full access to Pro. Nothing to pay. | B low: 'دون أي دفع' is stiff. English has two sentences. | Fixed: وصول كامل إلى Pro، دون أي رسوم. |
| 245 | Nothing due today. After %1$@, you'll be charged %2$@, auto-renewing unless canceled. | B medium: 'ستُحاسب بمبلغ' is an odd rendering of 'be charged' (حاسب also means 'hold to account'), and 'يتجدد … ما لم تُلغه' has no stated subject, so the pronoun has nothing to refer to. | Fixed: لا شيء مستحق اليوم. بعد %1$@، سيتم تحصيل %2$@ منك، ويتجدد الاشتراك تلقائيًا ما لم تُلغِه. |
| 246 | Nothing due today. After your free trial, you'll be charged %@, auto-renewing unless canceled. | B medium: Same as the previous string: 'ستُحاسب بمبلغ' is odd for 'be charged', and the renewal clause has no subject for 'يتجدد'/'تُلغه'. | Fixed: لا شيء مستحق اليوم. بعد انتهاء التجربة المجانية، سيتم تحصيل %@ منك، ويتجدد الاشتراك تلقائيًا ما لم تُلغِه. |
| 247 | Plan ahead, automate your bills and see how your spending moves. | B medium: 'أتمت' (imperative of أتمت) is rare and reads at a glance as 'أتمّت' (she completed). Say it plainly. | Fixed: خطّط مسبقًا، واجعل فواتيرك تُسجَّل تلقائيًا، وتابع حركة إنفاقك. |
| 263 | Try free for %@ | B low: 'جرّبه' has no antecedent in a title (the English has no 'it'). | Fixed: جرّب مجانًا لمدة %@ |
| 273 | Added | B medium: Inconsistent with its pair 'Withdrawn' (مسحوب, an adjective): 'أُضيف' is a past-tense verb. Both labels mark an entry's kind, so use the matching participle. | Fixed: مُضاف |
| 280 | saved of %@ | B medium: 'مدّخر من %@' reads as 'saved from %@'. 'Of' (out of a target) is 'من أصل'. | Fixed: مدّخر من أصل %@ |
| 281 | Add a date | B low: Button: the glossary uses verbal nouns for buttons (إضافة). | Fixed: إضافة تاريخ |
| 292 | This goal holds %@. | B low: 'يحتوي … على' (contains) is physical; for money 'رصيد' reads naturally. | Fixed: رصيد هذا الهدف %@. |
| 304 | Budget used | B low: 'الميزانية المستخدمة' means 'the budget that is used'; the label is the share used of the budget. | Fixed: المستخدم من الميزانية |
| 305 | Budget used. Even pace today: %@ | B low: Same as 'Budget used'. | Fixed: المستخدم من الميزانية. الوتيرة المتوازنة اليوم: %@ |
| 315 | You're on track. | A′ low: 'You're on track' (pace is fine) became 'You are within the budget', a status about the total rather than the pace; mild shift. | Kept. Ahmad's decision of 2026-12-09 (glossary). |
| 322 | Business | A′ low: 'Business' as an income source is rendered as a vague plural ('the works/business'), unclear as a source label. | Fixed: تجارة |
| 326 | You've spent %@ more than came in. | B low: Word order 'أنفقت %@ أكثر من دخلك' is a calque; Arabic puts the difference after, with بمقدار. | Fixed: أنفقت أكثر من دخلك بمقدار %@. |
| 329 | Face ID unlocks the app when you turn on the lock in Settings. | B medium: 'تفتح … التطبيق' means 'opens/launches the app', not 'unlocks' it. Apple's unlock is فتح القفل. | Fixed: تُستخدم بصمة الوجه لفتح قفل التطبيق عند تشغيل القفل في الإعدادات. |
| 353 | The expense wasn’t saved. Make sure your iPhone has free storage, then try again. | B low: 'مساحة تخزين فارغة' is unidiomatic; Apple says available/enough storage. | Fixed: لم يُحفظ المصروف. تأكد من توفر مساحة تخزين على iPhone، ثم حاول مرة أخرى. |
| 354 | What did you spend? | B low: 'ماذا أنفقت؟' is odd in Arabic (one spends money, not 'what'); Siri is asking for the expense.<br>A′ low: Siri prompt 'What did you spend?' can be read as 'What did you spend on?', inviting a merchant rather than an amount sentence. | Fixed: كم أنفقت وعلى ماذا؟ |
| 366 | Keep the streak alive | A′ low: 'Keep the streak alive' became 'Keep your continuity'; the streak idea is lost and the title is vague. | Fixed: حافظ على عادتك اليومية |
| 380 | See when its statement closes and when it’s due. You can add more on Bills & Cards. | B high: Second sentence changes meaning: 'add more on Bills & Cards' (more cards, on the Bills & Cards tab) became 'add more bills and cards', losing the tab name. 'ومتى يُستحق' is also an awkward passive with no clear subject.<br>A′ medium: 'You can add more on Bills & Cards' became 'You can add more bills and cards': the pointer to the Bills & Cards screen is lost and it now suggests adding bills here too. | Fixed: اعرف متى يُغلق كشفها ومتى يحين موعد استحقاقها. يمكنك إضافة المزيد من البطاقات في «الفواتير والبطاقات». |
| 382 | Start tracking | B low: Button: glossary uses verbal nouns for buttons (cf. Get started البدء). | Fixed: بدء التتبع |
| 383 | Statement on day %1$lld, due on day %2$lld. | B low: 'في يوم 15' reads 'on a day 15'; with an ordinal day number Arabic uses the definite 'في اليوم'. | Fixed: الكشف في اليوم %1$lld، والاستحقاق في اليوم %2$lld. |
| 387 | Every category at a glance | B low: 'في لمحة' is a calque; 'بنظرة سريعة' (Apple's wording for at-a-glance) is natural. | Fixed: كل الفئات بنظرة سريعة |
| 388 | Everyday card | B low: 'بطاقة يومية' reads as 'a daily card' (a card that is valid per day). | Fixed: بطاقة الاستخدام اليومي |
| 389 | Know where you stand | B medium: 'اعرف أين أنت' is a literal calque meaning 'know your location'. The idiom is about your financial position. | Fixed: اعرف وضعك المالي |
| 393 | Choose another currency | B low: Button: glossary uses verbal nouns for buttons. | Fixed: اختيار عملة أخرى |
| 406 | Nothing owed on this card. | A′ low: 'Nothing owed on this card' became 'Nothing is due on this card', which can read as no payment due now rather than no balance owed. | Fixed: لا رصيد مستحق على هذه البطاقة. |
| 407 | Owed from before | B medium: 'مستحق من قبل' can be read as 'من قِبَل' (owed by …). Also make it match the label in the hint (definite, as 408).<br>A′ low: 'Owed from before' is unclear as a label in Arabic, per the back-translator; user may not know what to enter. | Fixed: المستحق سابقًا |
| 408 | Owed from before. %@ left on part-paid statements is added for you. | B high: 'يُضاف لك' reads in a money context as 'credited to you', not 'added automatically on your behalf'. 'من قبل' can also be read as 'من قِبَل' (by). Use 'سابقًا' and 'تلقائيًا'.<br>A′ low: '...is added for you' reads oddly (added to you?); unclear that part-paid rests are added to the balance. | Fixed: المستحق سابقًا. يُضاف تلقائيًا المتبقي من الكشوف المدفوعة جزئيًا، وقدره %@. |
| 416 | What you owed before your statements in the app. Part-paid statements are added for you. | B medium: 'تُضاف الكشوف ... لك' reads as 'statements are added to you'; the meaning is that they're included automatically.<br>A′ low: 'Part-paid statements are added for you' reads as 'added to you'; unclear what they are added to. | Fixed: ما كان مستحقًا عليك قبل كشوفك في التطبيق. تُضاف الكشوف المدفوعة جزئيًا تلقائيًا. |
| 434 | Say “Log an expense in %@”. | B medium: Grammar: the object of the imperative needs the accusative, 'مصروفًا'. Keep it identical to the Arabic phrase in AppShortcuts.xcstrings (fix both together if the phrase has the same error). | Fixed: قل «سجّل مصروفًا في %@». |
| 443 | iPhone 15 Pro and later. | B low: 'والأحدث' leaves the noun out; 'and later models' reads naturally. | Fixed: في iPhone 15 Pro والطرز الأحدث. |
| 448 | Days %1$lld to %2$lld, %3$@ | B low: A range needs 'من … إلى'; 'الأيام 1 إلى 7' is clipped. | Fixed: الأيام من %1$lld إلى %2$lld، %3$@ |
| 471 | Target | A′ low: 'Target' (a goal's target amount) became 'The goal', easily confused with the goal itself rather than its amount. | Fixed: المبلغ المستهدف |
| 507 | Require Face ID | B low: Apple's Arabic for 'Require …' in its own app lock and passcode settings is طلب …, for example طلب رمز الدخول. المطالبة بـ is heavier and not Apple's wording. | Kept. Apple's own app lock (AppProtectionUI) says المطالبة برمز الدخول, 10 strings; طلب is the rarer form. |
| 508 | Require Passcode | B low: Same as Require Face ID: Apple's Settings say طلب رمز الدخول. | Kept. Apple's own app lock (AppProtectionUI) says المطالبة برمز الدخول. |
| 509 | Require Touch ID | B low: Same as Require Face ID: use Apple's طلب. | Kept. As Require Face ID. |
| 515 | Something went wrong and your data wasn't deleted. Please try again, or contact us from the General section if the problem continues. | B low: The sentence mixes a verbal noun (يُرجى المحاولة) with an imperative (أو تواصل معنا) in one coordinated request. Keep both as verbal nouns after يُرجى. | Fixed: حدث خطأ ولم تُحذف بياناتك. يُرجى المحاولة مرة أخرى، أو التواصل معنا من قسم «عام» إذا استمرت المشكلة. |
| 520 | Widgets and Siri still show amounts. | B low: تظل الأدوات وSiri تعرض المبالغ is clumsy: the predicate is feminine singular after a mixed compound subject. It is more natural to make the amounts the subject. | Fixed: تبقى المبالغ ظاهرة في الأدوات وفي Siri. |
| 536 | Log an expense in ${applicationName} \| Add an expense in ${applicationName} \| ${applicationName} log expense | B medium: The first phrase, which QuickLogGuideSheet and Siri tips show as the written phrase, has the object without its accusative ending (سجّل مصروف); the same applies to أضف مصروف. Keep the spoken forms for recognition, but put the grammatical one first. English also has an app-name-first variant, which the Arabic drops. | Fixed: سجّل مصروفًا في ${applicationName} \| سجّل مصروف في ${applicationName} \| أضف مصروفًا في ${applicationName} \| أضف مصروف في ${applicationName} \| ${applicationName} تسجيل مصروف |
| 542 | See this month’s budget and spending at a glance. | B low: في لمحة is a literal calque of 'at a glance'; بنظرة سريعة is the usual Arabic. | Fixed: اطّلع بنظرة سريعة على ميزانية هذا الشهر وإنفاقه. |
| 557 | over your %@ budget | B medium: Glossary: Over (budget) is تجاوز, and the sentence form (554) says تجاوزت ميزانيتك. Here فوق ميزانيتك breaks that, and as a caption under the amount it reads like a calque. | Fixed: تجاوز ميزانيتك البالغة %@ |
| 560 | Everything else | A′ low: 'Everything else' became 'Other than that' (otherwise), which reads like a sentence connector, not a group label. | Fixed: فئات أخرى |
| 562 | Page %1$lld of %2$lld | B low: Apple's Arabic for page counters uses the definite form, الصفحة %1$@ من %2$@. This string is also read by VoiceOver on the onboarding pages. | Fixed: الصفحة %1$lld من %2$lld |
| 594 | Mark a bill as a subscription to see what they cost together. | B low: حدّد means select or specify. The glossary's 'Mark as' is تمييز كـ, so the verb should be ميّز. The English 'a bill' is indefinite, but الفاتورة is definite. | Fixed: ميّز فاتورة كاشتراك لترى تكلفة اشتراكاتك معًا. |
| 614 | Family | B low: Every other symbol name in the picker is indefinite (حافلة, طائرة, منزل), but this one is definite. | Fixed: عائلة |
| 636 | Paw print | B medium: أثر مخلب means a claw mark or scratch, not a paw print. The symbol is a paw (pets). | Fixed: أثر قدم حيوان |
| 643 | Sage | B low: Alone, مريمي reads as 'Marian' rather than a colour. The colour is normally called أخضر مريمي (sage green). The other tone names (رملي, ليلكي, زبدي) are clear on their own.<br>A′ low: 'Sage' tone uses an uncommon adjective that many readers won't recognise as a colour. | Fixed: أخضر مريمي |
| 657 | Teddy bear | B low: دبدوب is colloquial; the rest of the symbol list is MSA. | Fixed: دمية دب |
| 660 | Tools | B low: أدوات is also the app's word for Widgets (الأدوات), so VoiceOver reads this symbol like the Widgets settings row. Use a word for a toolkit. | Fixed: عُدّة |
| 664 | Wine glass | A′ low: 'Wine glass' symbol name كأس also means trophy/cup; VoiceOver users may hear the wrong object. | Fixed: كأس مشروب |
| 676 | Add Expense opens a new expense from anywhere. | B medium: 'Opens a new expense' is a calque: يفتح … مصروفًا جديدًا (opens an expense) is unnatural in Arabic. Say what the control lets you do. | Fixed: يتيح لك «إضافة مصروف» تسجيل مصروف جديد من أي مكان. |

## Findings from pass C (screenshots)

| Screen | Text | Flag | Outcome |
|---|---|---|---|
| 13-guide-1.png | iPhone 15 Pro والطرز الأحدث. | medium: The Action Button subtitle starts with a Latin word, so the line gets a left-to-right base direction: right-aligned, an Arabic reader meets the period first, then 'والطرز الأحدث', then 'iPhone 15 Pro', which reads in the wrong order with the full stop on the wrong side. | Fixed: في iPhone 15 Pro والطرز الأحدث. (starts in Arabic, and the right-to-left mark rule now covers any string that starts Latin). |
| 03-history.png | Groceries، نقدًا | medium: When the first part of a row's subtitle is a Latin name (category), the line takes a left-to-right base direction: the Arabic comma sticks to the Latin word and, read right to left, the line reads 'نقدًا ... Groceries،' with the parts reversed and the comma dangling. Same cause in 23-card-detail ('Dine OUT، Faysal'). | Fixed in code: ListText.shown starts with a right-to-left mark in right-to-left languages; seen fixed on the simulator. |
| 23-card-detail.png | Dine OUT، Faysal | medium: Same left-to-right base problem as History: the line starts with a Latin category name, so the comma attaches to 'OUT' and the parts read in reverse order from the right. | Fixed: as History (ListText.shown). |
| 25-payoff.png | كل شهر | medium: The third chip selects the monthly payment amount for the keypad, but 'كل شهر' reads as a frequency ('every month'), and it is the same text as the category budget's This month / Every month switch, so its meaning beside 'المبلغ المستحق' and 'الفائدة السنوية' is unclear. | Fixed: الدفعة الشهرية. |
| 22-income-form.png | الراتب، تجارة، عمل حر، هدية، أخرى | low: Income source tiles mix definite and indefinite forms, and 'Business' is تجارة where the glossary fixes الأعمال. | Kept تجارة (pass A′ found الأعمال vague); glossary updated. Tile labels are short nouns; mixing is as the English (Salary, Freelance…). |
| 21-expense-form.png | مصروف \| الدخل | low: The Expense / Income switch pairs an indefinite word with a definite one. Same in 27-bill-form. | Fixed: Expense is المصروف, so the switch reads المصروف \| الدخل. |
| 01-home.png | Rs 122,000 غير مخصص | low: مخصص is the glossary word for 'Custom', so 'غير مخصص' can read as 'not custom' rather than 'not assigned to a category'. | Fixed: غير مُخصَّص, with the shadda and damma that make it 'assigned'. |
| 03-history.png | سبت، 5 ديسمبر | low: The day header uses the short weekday without the article; Arabic dates read 'السبت، 5 ديسمبر'. Same in 23-card-detail ('اثنين، 16 نوفمبر', where the short form also lacks the hamza: إثنين). | Kept: the system's own date format for ar (DateFormatter), not a catalog string. |
| 27-bill-form.png | يبدأ في 9 ديسمبر، 2026 | low: English-style comma before the year; Arabic dates are written without it. | Kept: the system's own date format for ar. |
| 16-widgets-guide-1.png | في iOS / 17، اضغط على +. | low: 'iOS 17' breaks across two lines ('iOS' at the end of one line, '17،' at the start of the next). | Fixed: a no-break space in iOS 17 and iOS 26. |
| 09-category-edit.png | 0 Rs | low: The budget field's placeholder shows the symbol on the right of the number and sits at the left edge, while every displayed amount shows 'Rs' on the left (Rs 150,000) and the card form's filled field (26) sits at the right edge. | Kept: 11.3 decided number fields read left to right with the symbol beside the digits (numberFieldAlignment); not a translation. |
| 26-card-form.png | 50000 Rs | low: The spending limit field shows the symbol on the opposite side from the same amount elsewhere ('من Rs 50,000' on the card tile). | Kept: as above (11.3). |
| 20-currency.png | د.إ.، AED / Rs، PKR | low: Rows whose symbol is Latin get a left-to-right base, so the code sits on the right (PKR) while the AED row has it on the left; the symbol/code pair flips sides from row to row. | Fixed: ListText.shown's right-to-left mark gives every row the same base direction. |
| 20-currency.png | روبية باكستاني / روبية هندي / روبية نيبالي | low: Gender agreement: روبية is feminine, so the adjective should be feminine (the LKR row already is: روبية سريلانكية). These names likely come from iOS's currency names, but they read as errors. | Kept: currency names come from iOS (Locale.localizedString(forCurrencyCode:)), not the catalogs. |
| 18-export.png | 3 إدخالات | low: إدخالات reads as 'data inputs'; for exported expenses and income the glossary's word is المعاملات. | Fixed: %lld entries is now معاملة (Apple's FinanceKit word), with six plural forms. |
| 13-guide-1.png | «1500 غداء بـHBL» | low: The Siri example uses HBL, a Pakistani bank, which Saudi and UAE users won't recognise as a card name. | Fixed: the Siri examples use «45 غداء بـVisa» and «45 في ماكدونالدز بـVisa». |
| 04-bills.png | الفواتير والبطاقات | low: The large screen title wraps onto two lines beside the Add Card button (English fits on one), pushing the cards down. | Kept: the large title wraps, nothing is cut; D39 keeps the full screen title and only the tab may be shorter. |
| 07-insights-lower.png | 6 آلاف / 4 آلاف / 2 ألف | low: The chart axis's compact numbers mix آلاف and ألف, and '2 ألف' is ungrammatical (ألفان); this comes from the system's compact number format. | Kept: Swift Charts' compact number format from iOS, not a catalog string. |
| 46-sa-bills.png | Rs ٤,٠٠٠,٢٥ | medium: Under ar_SA the large rounded amount draws the thousands separator and the decimal separator as the same comma-like stroke, so 4,000.25 reads as "4,000,25" (also in the Coming up card on 45-sa-home: "Rs ٤,٠٠٠,٢٥"). The Arabic decimal mark ٫ and group mark ٬ should look different. | Closed: following the system. The characters are right (U+066C, U+066B), and iOS's own fonts draw them apart, ٬ as a straight slash and ٫ as a curved comma, only alike when small. Apple's own apps show amounts this way on a Saudi phone, and a user who prefers 4,000.25 switches Arabic numbers to Western in Language & Region, which `Money.format` follows. |
| 52-ax-home-3.png | متبقٍ Rs 8,000 | low: The tanween kasratan under the last letter of متبقٍ sits on the baseline right against the number and looks like a comma or a missing space ("متبق,8,000"); same on 32-categories ("متبقٍ Rs 8,000", "متبقٍ Rs 19,868"), 35-onboarding-2 ("متبقٍ 270 د.إ") and 34/45/50 ("متبقٍ من أصل"). The headline beside it says يتبقى for the same idea. | Fixed: %@ left is يتبقى %@ and left of %@ is المتبقي من أصل %@ (glossary rule updated). |
| 40-setup-summary.png | الميزانية الشهرية — غير محدد | low: Gender agreement: الميزانية is feminine, so the value should be غير محددة. The same "not set" string may sit beside masculine labels elsewhere, so it may need its own key here. | Fixed: غير محددة (the string is only the monthly budget). |
| 29-goal-detail.png | الإيداعات والسحوبات / مُضاف / إضافة مبلغ | low: Three names for one thing on one screen: the button says إضافة مبلغ (glossary: Add money), the row says مُضاف, but the list header calls them الإيداعات (deposits), a word the glossary doesn't use. | Fixed: the header is الإضافات والسحوبات. |
| 43-paywall-2.png | …وأين ذهبت أموالك، والأدوات، ومزامنة iCloud. | low: In this list of free features, الأدوات on its own reads as "the tools", not Home Screen widgets; nothing nearby tells the reader it means widgets (same in 44-paywall-3). | Fixed: وأدوات الشاشة الرئيسية in the free list. |
| 56-ax-expense-form.png | مصروف \| الدخل | low: The Expense / Income switch mixes an indefinite noun (مصروف) with a definite one (الدخل), so the two halves of one control don't match. | Fixed: as 5. |
| 33-new-category.png | الميزانية (اختياري) — 0 Rs | low: The budget field's amount (placeholder "0 Rs") sits at the far left of the field, across from its right-aligned label, while the name field above is centred: the failure CLAUDE.md describes for digit-only fields without .numberFieldAlignment(). | Kept: as 10 (11.3). |
| 46-sa-bills.png | Rs ٠ | low: A lone Arabic-Indic zero in the large rounded amount font is a bold dot, so "Rs ٠" looks like the hidden-amount dots (•••) or a bullet, not a zero (also 45-sa-home's Today / This week figures "Rs ٠"). | Closed: following the system. ٠ is how Arabic writes zero, drawn the same in Apple's own apps; a lone zero amount is rare outside empty states. |
| 52-ax-home-3.png | Dine OUT (under the clock and Dynamic Island) | low: At the largest accessibility size, scrolled content on Home runs under the status bar with no material behind it, so large text overlaps the clock, the Dynamic Island and the status icons (also 51-ax-home-2: "Rs 0" over the battery). Not specific to Arabic. | Not a translation issue: Home's scrolled content under the status bar at the largest text size; left for Ahmad to look at in English. |
| 43-paywall-2.png | شروط الخدمة · سياسة الخصوصية | low: The footer still uses the middle dot " · " between the two links, while glossary rule 4 makes every on-screen separator "، ". It's harmless here (no digits nearby) but inconsistent with the rest of the app. | Fixed in code: the footer uses ListText.dot (، in Arabic). |

## Findings from pass D (second model, 11.5d)

**D** is a second model (Codex, D51) reading every Arabic string with its English, comment and Swift files, the glossary and this record, with no screenshots: the store set as a native reader, then every string, then the process. Numbers are rows of `catalog.py dump ar` (2026-12-10). It flagged 35 findings on 33 strings; 33 were fixed (7 in Claude's own wording) and 2 kept. Eight were the glossary's own rules not yet applied everywhere: من أصل for "of" a total (13, 654, 721) and معاملة for an entry (134, 227, 228, 319, 320); "Delete this entry?" (حذف هذه المعاملة؟), which Codex didn't list, was changed with them.

Three findings changed the English (356, 537, 641): Restore Purchases also brings back Lifetime, so its messages no longer say subscription. The paywall's and Settings' successes are one key, "Your purchases were restored.", and the paywall's "nothing found" reuses Settings' "No active purchases were found to restore." (لم يُعثر على مشتريات نشطة لاستعادتها.).

| # | English | Flag | Outcome |
|---|---|---|---|
| 13 | %1$@ of %2$@ | D medium: GoalsSection places the amount saved beside the target. With two currency amounts, من alone can suggest the money came from the second amount. The goal detail already uses من أصل for the same comparison. | Fixed: ‏%1$@ من أصل %2$@ |
| 57 | Add a merchant or note | D low: This is a free-text field on the expense form. أضف تاجرًا sounds like creating a merchant record. The user enters a name or a note. | Fixed: أدخل اسم التاجر أو ملاحظة |
| 71 | Add what you spent today and stay on top of your goals. | D low: وابقَ متابعًا لأهدافك is a literal rendering of “stay on top of” in a short reminder. A direct verb makes the action clear. | Fixed: سجّل ما أنفقته اليوم وتابع تقدّمك نحو أهدافك. |
| 90 | Back Tap needs it. Do this once. | D low: يحتاج إليه الضغط من الخلف makes the gesture itself sound like a person needing something. The guide is explaining why the user must create a shortcut once. | Fixed: أضف الاختصار مرة واحدة لاستخدامه مع الضغط من الخلف. |
| 96 | Before a card is due, and before its statement closes. | D medium: استحقاق البطاقة can sound like eligibility for the card. This paywall feature sends two alerts, one for a payment deadline and one for the statement closing date. | Fixed: قبل موعد سداد البطاقة وقبل إغلاق كشفها. |
| 115 | By week and day, your pace, and income against spending. | D low: The paywall detail begins with حسب الأسبوع واليوم and then abruptly changes to a list of nouns. Naming spending makes the weekly and daily breakdown intelligible on first reading. | Fixed: إنفاقك حسب الأسبوع واليوم، ووتيرة إنفاقك، ومقارنة بين دخلك وإنفاقك. |
| 134 | Changes apply from the next entry. | D low: The recurring bill or income form calls a financial transaction an إدخال, the word for a data input. This hint is about the next transaction recorded. | Fixed: تسري التغييرات بدءًا من المعاملة التالية. |
| 169 | Daily money moment | D low: لحظتك المالية اليومية sounds like a literal slogan. A Saudi or Egyptian reader seeing the notification in isolation needs to know it is a moment to review spending. | Fixed: لحظة لمراجعة مصروفاتك |
| 227 | Entries already logged stay in History. | D low: The deletion confirmation calls earlier expenses and income إدخالات, although the export count calls the same records معاملات. Keep the reassurance that earlier transactions remain in History. | Fixed: تبقى المعاملات المسجّلة سابقًا في السجل. |
| 228 | Entry type | D low: The Expense/Income picker selects the kind of financial transaction. نوع الإدخال sounds like a choice of input method. | Fixed: نوع المعاملة |
| 253 | Free for %@ | D medium: The configured two-week offer supplies the standalone duration أسبوعان. The heading becomes مجانًا لمدة أسبوعان, where لمدة requires أسبوعين. A separate duration label accepts the formatter output unchanged. | Fixed so the nominative length needs no other case: ‏%@ مجانًا |
| 254 | Free forever: logging, history, your monthly budget, cards with due dates and mark as paid, where your money went, widgets and iCloud sync. | D medium: تمييزها كمدفوعة refers to the cards themselves. Users mark individual statements as paid. التسجيل at the start can also sound like account registration on a purchase screen. | Fixed: مجاني دائمًا: تسجيل المعاملات، والسجل، والميزانية الشهرية، ومواعيد سداد البطاقات وتمييز كشوفها كمدفوعة، والإنفاق حسب الفئة، وأدوات الشاشة الرئيسية، ومزامنة iCloud. |
| 281 | How much you want to spend on it in each statement. | D medium: في كل كشف describes spending inside a statement. The field sets the cap for purchases during each billing cycle. | Fixed: المبلغ الذي تريد إنفاقه بالبطاقة خلال كل دورة كشف حساب. |
| 315 | Log today’s expenses so your trends stay accurate. | D medium: اتجاهاتك in a standalone notification reads as your personal inclinations. The data kept accurate by logging are the trends in spending. | Fixed: سجّل مصروفات اليوم لتظلّ اتجاهات إنفاقك دقيقة. |
| 319 | Logs %1$lld entries, from %2$@ to %3$@. | D medium: The backdated schedule preview counts the financial transactions that saving will create. إدخالات sounds like data inputs, and the export count names the same records معاملات. The dual takes معاملتين after سيسجّل. | Fixed: سيسجّل التطبيق %#@entries@، من %2$@ إلى %3$@. [%#@entries@ = few: %arg معاملات; many: %arg معاملة; one: معاملة واحدة; other: %arg معاملة; two: معاملتين; zero: %arg معاملة] |
| 320 | Logs 1 entry, for %@. | D medium: In this backdated preview, في followed by a past date can sound like the day the logging takes place. The transaction will be created on save and assigned that earlier date. | Fixed: سيسجّل التطبيق معاملة واحدة بتاريخ %@. |
| 356 | No active subscription found to restore. | D medium: The paywall restore action checks the lifetime purchase as well as subscriptions. The English shares this problem. اشتراك نشط leaves a lifetime buyer unsure whether their purchase was checked. | Fixed in the English too: the paywall now uses Settings' "No active purchases were found to restore.": لم يُعثر على مشتريات نشطة لاستعادتها. |
| 372 | Nothing due today. After %1$@, you'll be charged %2$@, auto-renewing unless canceled. | D medium: The live phrase is a standalone duration. The two-week offer gives بعد أسبوعان, where بعد requires أسبوعين. Give the duration its own label before stating the first charge. | Fixed, the length as a predicate in the nominative: لا شيء مستحق اليوم. مدة التجربة المجانية %1$@، وبعدها يُخصم منك %2$@، ويتجدد الاشتراك تلقائيًا ما لم تُلغِه. |
| 390 | Opens the app on a new expense. | D medium: The shortcut opens the form for adding an expense. يفتح التطبيق على مصروف جديد suggests an expense record already exists when the app opens. | Fixed: يفتح التطبيق لإضافة مصروف جديد. |
| 411 | Paused | D low: The same status follows both a bill name and regular income. متوقف مؤقتًا agrees with دخل but jars beside فاتورة. The action that has paused is automatic logging in both cases. | Kept. متوقف مؤقتًا is Apple's own status label for Paused; it stands alone after the separator, not as a predicate of the bill's name. |
| 452 | Restricted | D low: This status is displayed beside مزامنة iCloud in Settings. مقيّد has masculine agreement while مزامنة is feminine. | Fixed: مقيّدة |
| 488 | See your month without opening %@. Tap a widget to add an expense. | D medium: اطّلع على شهرك translates “see your month” literally and leaves the widget guide sounding like a calendar feature. The widgets show spending and budget figures. | Fixed: تابع إنفاقك هذا الشهر دون فتح %@. اضغط على أداة لإضافة مصروف. |
| 523 | Starts %@ | D low: This date chip is shared by a bill and regular income. يبدأ works with الدخل but gives the bill a masculine verb. A date label works for both. | Kept. The chip's implicit subject is the schedule, not the bill, and يبدأ في reads naturally for both bills and income. |
| 537 | Subscription restored successfully. | D medium: A lifetime-only owner also reaches this paywall confirmation after Restore Purchases. تمت استعادة الاشتراك tells them they restored a subscription, which can suggest future charges. The English has the same scope issue. | Fixed in the English too: the paywall and Settings both say "Your purchases were restored.": تمت استعادة مشترياتك. |
| 567 | This cycle so far: %1$@. It closes on %2$@ and is due on %3$@. | D medium: Siri makes الدورة the subject of both closing and becoming due. CardDueIntent supplies the running spend, the statement closing date and its payment due date. A billing cycle itself is never payable. | Fixed: أنفقت %1$@ في هذه الدورة حتى الآن. يُغلق الكشف في %2$@ ويحين موعد سداده في %3$@. |
| 574 | Tiny habit, big clarity | D low: عادة صغيرة، ووضوح كبير translates the slogan word for word. On a notification, وضوح كبير gives the reader no idea what becomes clearer. | Fixed: عادة بسيطة توضّح لك أين تنفق |
| 587 | Try free for %@ | D medium: The paywall title becomes جرّب مجانًا لمدة أسبوعان for the two-week offer. Put the standalone duration in a separate phrase so the formatter can keep its nominative dual. | Fixed so the nominative length needs no other case: جرّب مجانًا: %@ |
| 588 | Unavailable for now | D low: This value appears on the مزامنة iCloud row. Use the feminine form for the temporarily unavailable sync operation, as for its restricted state. | Fixed: غير متاحة حاليًا |
| 605 | What you owed before your statements in the app. Part-paid statements are added for you. | D high: تُضاف الكشوف المدفوعة جزئيًا says the statements themselves are added. A user entering prior debt could understand that their full face values enter the payoff plan. PayoffPlanSheet adds only each unpaid remainder to the balance entered. | Fixed: أدخل المبلغ الذي كان مستحقًا عليك قبل أول كشف في التطبيق. يُضاف إليه تلقائيًا ما تبقّى من الكشوف المدفوعة جزئيًا. |
| 614 | Widgets and Siri still show amounts. | D medium: ظاهرة في الأدوات وفي Siri describes visual disclosure only. SpendingQuestionIntents also speaks unhidden amounts. This is the privacy explanation in Settings, so explicitly cover spoken replies. | Fixed, saying Siri does speak them: تبقى المبالغ ظاهرة في الأدوات، ويعرضها Siri وينطق بها. |
| 634 | Your %1$@ %2$@ statement due on %3$@ is paid. | D medium: Siri postpones مدفوع until after the card name, total and due date. The listener must retain all three before learning the answer. Lead with payment status, then give the amount and date. | Fixed: سُدّد كشف %2$@ بالكامل. مبلغه %1$@ وتاريخ استحقاقه %3$@. |
| 641 | Your subscription was restored successfully. | D medium: Settings shows the same success message for a restored lifetime purchase. اشتراكك suggests the lifetime owner has a subscription. The English message also needs the broader purchase wording. | Fixed in the English too, as 537: تمت استعادة مشترياتك. |
| 654 | of %@ | D medium: The caption follows an amount already spent and introduces the full budget or card limit. من alone can read as a source of funds. These tiles and widgets need the glossary’s part-of-total wording. | Fixed: من أصل %@ |
| 702 | Opens the app on a new expense. | D medium: The shortcut opens the form for adding an expense. يفتح التطبيق على مصروف جديد suggests an expense record already exists when the app opens. | Fixed: يفتح التطبيق لإضافة مصروف جديد. |
| 721 | of %@ | D medium: The caption follows an amount already spent and introduces the full budget or card limit. من alone can read as a source of funds. These tiles and widgets need the glossary’s part-of-total wording. | Fixed: من أصل %@ |

### Pass D: the process

- **The trial's length.** iOS gives it in the nominative (أسبوعان), so it never follows لمدة or بعد (253, 372, 587, glossary). A rendering of the three paywall sentences with the real offer is part of the screenshot pass.
- **Plurals and arguments.** Done in `catalog.py check`: arguments are compared as (number, type) with repeats kept, a substitution takes its number and type from its declaration and an undeclared one never matches, every substitution must be used, and every plural form shows its count except zero, one and two, which may spell it (يوم واحد, يومان).
- **Siri coverage.** Done: Siri phrases get the typography checks, and a card's phrases must keep one with `${card}` and one without, as the English does. Trying them aloud in Saudi, Emirati and Egyptian Arabic stays with the human reader.
- **Screen fit.** Done: `check` stops with an error when the width measurement fails or measures fewer strings than it was given. من أصل in the tiles' and widgets' captions (1.34 × the English) is looked at in the screenshot pass.
- **Glossary.** من أصل now names its two-amount and caption uses, معاملة covers every record of money (the bill form and History's delete included), restore messages say مشتريات, and the trial's length has its rule. Retained items stay as they were, as Codex agreed.
- **The payoff sheet (605).** It now tells the user what to enter and that only what's left on part-paid statements is added.

## Findings from pass E (screenshots after pass D)

**E** is a fresh agent reviewing 27 screenshots of the app with pass D's fixes in (`ar_AE` at Large and the largest accessibility size, `ar_SA`, onboarding, the paywall with Pro off, the bill form's backdated line, the payoff sheet, the two guides, Settings, and the Home Screen widgets with the simulator in Arabic). The new strings fit where they're drawn: جرّب مجانًا: 14 يومًا on the paywall, من أصل under the card tiles and in both widgets, غير متاحة حاليًا on the iCloud row. E flagged 7: 3 fixed, 3 kept, and 1 not about the translation.

| Screen | Text | Flag | Outcome |
|---|---|---|---|
| ar-23-card-detail.png | Transport، Meezan Visa / Dine OUT، Meezan Visa | medium: When both parts of the line are Latin, the Arabic comma between them takes the Latin direction and the whole line becomes one left-to-right run. The category then sits on the left and the card on the right, the opposite of History ("Groceries، نقدًا", category on the right), so an Arabic reader starting from the right reads the card first. | Fixed in the catalog: the on-screen separator is now ، followed by a right-to-left mark, so a line of two Latin parts lays out from the right, category first (checked: „Meezan Visa ،Transport“ in the card sheet). `ListText.shown` already starts the line with one. |
| ar-47-sa-bills.png | شهريًا، التالي: ٣١ ديسمبر | medium: On the Saudi screen the card pills and statement ranges use Hijri dates (مستحق في ١٩ رجب، الكشف ٢٥ جمادى الأولى – ٢٥ جمادى الآخرة), but the bill row just below gives its next date in Gregorian. Two calendars on one screen, with nothing saying which is which, is confusing. Home (ar-45) also mixes them: the title is ديسمبر and the Coming up card says ١٢ رجب. | Not a translation issue: the bill row pins its next date to the Gregorian calendar (`BillsList`) while card pills use the user's. Left for 11.7, which settles calendars on `ar_SA`. |
| ar-25-payoff.png | المبلغ المستحق / الفائدة السنوية / الدفعة الشهرية | low: The three chips that choose what the keypad edits don't fit on one row in Arabic, so they stack into a centred column. That reads like a vertical list, not a segmented choice, and pushes the amount down. | Kept. The chips fall back to a column through the sheet's own `ViewThatFits` when they don't fit one row, which is the designed layout, and المبلغ المستحق is the glossary's choice so it never reads as "due". |
| ar-43-paywall-2.png | شروط الخدمة ، سياسة الخصوصية | low: The separator between the two links floats with a space on both sides. An Arabic comma always attaches to the word before it, so a free-standing "،" looks like a stray mark. | Kept. The separator sits between two buttons, so it can't be attached to the first link's text without becoming part of that link. |
| ar-34-onboarding-1.png | اعرف وضعك المالي / اعرف المتبقي هذا الشهر، وهل تنفق أسرع من الوتيرة المتوازنة. | low: Both the title and the body start with اعرف, and page 2's body starts with it again (اعرف أين تذهب الأموال). The repetition reads like a careless draft. | Fixed: the first two pages' bodies now start شاهد ما يتبقى لك هذا الشهر… and تابع أين تذهب أموالك…, so only the first page's title says اعرف. |
| ar-01-home.png | القادم | low: As a section header, the bare masculine adjective القادم ("the next one") sounds unfinished: it doesn't say what is coming, and the section holds bills and card dues (plural). | Fixed: المواعيد القادمة (checked on Home beside عرض الكل). |
| ar-47-sa-bills.png | Rs ٤,٠٠٠,٢٥ | low: At this resolution, the decimal mark and the thousands separator in Arabic-Indic amounts look the same, so 4,000.25 can read as ٤,٠٠٠,٢٥. Foundation does give the distinct ٫ (U+066B) and ٬ (U+066C), so this may be how the rounded amount font draws them. | Kept, and a question for the human reader: Foundation writes the distinct ٬ (U+066C) and ٫ (U+066B), but the system font draws them almost alike (seen at full resolution on ar_SA: ٤٬٠٠٠٫٢٥). Not something the strings can change. |

## For the human reader: the store set (138 strings, about 868 English words)

What a new user meets first: onboarding, the paywall, Home's headline, notifications, Siri and the Face ID prompt. A native speaker reads the Arabic column; the back-translation column is a literal English reading of the Arabic by an agent that never saw the English, so Ahmad can follow along. Rows marked *changed* were rewritten after the back-translation, which is then of the earlier draft and left out.

| English | Arabic | Back-translation |
|---|---|---|
| %1$@ of your %2$@ %3$@ statement is left to pay, due on %4$@, %5$@. | يتبقى %1$@ للدفع من كشف %3$@ البالغ %2$@، المستحق في %4$@، %5$@. | There remains %1$@ to pay from the %3$@ statement amounting to %2$@, due on %4$@, %5$@. |
| Nothing is due on %@ now. | لا يوجد مبلغ مستحق على %@ حاليًا. | *changed* |
| Says when a card’s statement is due, how much, and whether it’s paid. | يخبرك بموعد استحقاق كشف البطاقة، ومبلغه، وهل دُفع. | Tells you when the card statement is due, its amount, and whether it was paid. |
| This cycle so far: %1$@. It closes on %2$@ and is due on %3$@. | أنفقت %1$@ في هذه الدورة حتى الآن. يُغلق الكشف في %2$@ ويحين موعد سداده في %3$@. | *changed* |
| You haven’t added a card to %@ yet. | لم تُضف بطاقة إلى %@ بعد. | No card has been added to %@ yet. |
| Your %1$@ %2$@ statement due on %3$@ is paid. | سُدّد كشف %2$@ بالكامل. مبلغه %1$@ وتاريخ استحقاقه %3$@. | *changed* |
| Your %1$@ statement of %2$@ is due on %3$@, %4$@. | كشف %1$@ البالغ %2$@ مستحق في %3$@، %4$@. | The %1$@ statement amounting to %2$@ is due on %3$@, %4$@. |
| Your %1$@ statement was due on %2$@. %3$@ is still to pay. | كان كشف %1$@ مستحقًا في %2$@. لا يزال %3$@ بانتظار الدفع. | The %1$@ statement was due on %2$@. %3$@ is still awaiting payment. |
| Coming up | القادم | Upcoming |
| in %lld days | few: بعد %lld أيام; many: بعد %lld يومًا; one: بعد يوم واحد; other: بعد %lld يوم; two: بعد يومين; zero: بعد %lld يوم | few: in %lld days; many: in %lld days; one: in one day; other: in %lld days; two: in two days; zero: in %lld days |
| Statement %1$@ – %2$@ | الكشف %1$@ – %2$@ | Statement %1$@ – %2$@ |
| Which card? | أي بطاقة؟ | Which card? |
| %@ over | تجاوز بـ %@ | Over by %@ |
| Card Due Date | موعد استحقاق البطاقة | Card due date |
| Due %@ | مستحق في %@ | Due on %@ |
| Due %1$@ · %2$@ | مستحق في %1$@، %2$@ | Due on %1$@, %2$@ |
| %@ left | يتبقى %@ | *changed* |
| %@ spent | أنفقت %@ | You spent %@ |
| Day %lld | يوم %lld | *changed* |
| This cycle so far | الدورة الحالية حتى الآن | Current cycle so far |
| %@ · One-time purchase | ‏%@، شراء لمرة واحدة | *changed* |
| %@, auto-renewing. Cancel anytime in App Store settings. | ‏%@، يتجدد تلقائيًا. يمكنك الإلغاء في أي وقت من إعدادات App Store. | *changed* |
| %@, paid once. Nothing renews. | ‏%@، يُدفع مرة واحدة دون تجديد. | *changed* |
| %1$@/mo · save %2$@ | ‏%1$@ شهريًا، وفّر %2$@ | *changed* |
| A budget for each category, every month or just this one. | ميزانية لكل فئة، لكل شهر أو لهذا الشهر فقط. | A budget for each category, for every month or for this month only. |
| Any period's expenses and income, as a spreadsheet or a statement. | مصروفات ودخل أي فترة، كجدول بيانات أو كشف. | Expenses and income of any period, as a spreadsheet or a statement. |
| Before a card is due, and before its statement closes. | قبل موعد سداد البطاقة وقبل إغلاق كشفها. | *changed* |
| Bills and subscriptions | الفواتير والاشتراكات | Bills and subscriptions |
| By week and day, your pace, and income against spending. | إنفاقك حسب الأسبوع واليوم، ووتيرة إنفاقك، ومقارنة بين دخلك وإنفاقك. | *changed* |
| Category budgets | ميزانيات الفئات | Category budgets |
| Check your internet connection and try again. Prices and subscription terms appear once plans load. | تحقق من اتصالك بالإنترنت وحاول مرة أخرى. تظهر الأسعار وشروط الاشتراك بعد تحميل الخطط. | Check your internet connection and try again. Prices and subscription terms appear after the plans load. |
| Export as CSV or PDF | التصدير بصيغة CSV أو PDF | Export in CSV or PDF format |
| Final details shown by App Store | يعرض App Store التفاصيل النهائية | The App Store shows the final details |
| First payment of %@, then every month until you cancel. Cancel before this date and you pay nothing. | أول دفعة بقيمة %@، ثم كل شهر حتى تُلغي الاشتراك. ألغِه قبل هذا التاريخ ولن تدفع شيئًا. | *changed* |
| First payment of %@, then every year until you cancel. Cancel before this date and you pay nothing. | أول دفعة بقيمة %@، ثم كل عام حتى تُلغي الاشتراك. ألغِه قبل هذا التاريخ ولن تدفع شيئًا. | *changed* |
| Free forever: logging, history, your monthly budget, cards with due dates and mark as paid, where your money went, widgets and iCloud sync. | مجاني دائمًا: تسجيل المعاملات، والسجل، والميزانية الشهرية، ومواعيد سداد البطاقات وتمييز كشوفها كمدفوعة، والإنفاق حسب الفئة، وأدوات الشاشة الرئيسية، ومزامنة iCloud. | *changed* |
| Free trial included | مع تجربة مجانية | *changed* |
| Full access to Pro. Nothing to pay. | وصول كامل إلى Pro، دون أي رسوم. | *changed* |
| Loading plans... | يجري تحميل الخطط… | Plans are loading… |
| Logged when they're due, with reminders and yearly totals. | تُسجَّل عند استحقاقها، مع تذكيرات وإجماليات سنوية. | They are logged when due, with reminders and yearly totals. |
| No active purchases were found to restore. | لم يُعثر على مشتريات نشطة لاستعادتها. | *changed* |
| Nothing due today. After %1$@, you'll be charged %2$@, auto-renewing unless canceled. | لا شيء مستحق اليوم. مدة التجربة المجانية %1$@، وبعدها يُخصم منك %2$@، ويتجدد الاشتراك تلقائيًا ما لم تُلغِه. | *changed* |
| Nothing due today. After your free trial, you'll be charged %@, auto-renewing unless canceled. | لا شيء مستحق اليوم. بعد انتهاء التجربة المجانية، سيتم تحصيل %@ منك، ويتجدد الاشتراك تلقائيًا ما لم تُلغِه. | *changed* |
| Plan ahead, automate your bills and see how your spending moves. | خطّط مسبقًا، واجعل فواتيرك تُسجَّل تلقائيًا، وتابع حركة إنفاقك. | *changed* |
| Plan is unavailable right now. Please try again. | الخطة غير متاحة حاليًا. يُرجى المحاولة مرة أخرى. | The plan is not currently available. Please try again. |
| Plans couldn't be loaded | تعذّر تحميل الخطط | Couldn't load the plans |
| Purchase is pending approval. | عملية الشراء بانتظار الموافقة. | The purchase is awaiting approval. |
| Review the price and terms before confirming with the App Store. | راجع السعر والشروط قبل التأكيد في App Store. | Review the price and terms before confirming in the App Store. |
| Save toward as many things as you like, each with its own target. | ادّخر لما تشاء من الأهداف، ولكلٍّ منها مبلغه المستهدف. | Save for as many goals as you like, each with its own target amount. |
| Spending trends | اتجاهات الإنفاق | Spending trends |
| Start your free trial | بدء التجربة المجانية | Start the free trial |
| Subscribe anytime | اشترك في أي وقت | Subscribe at any time |
| Subscribe to %@ | الاشتراك في %@ | Subscribing to %@ |
| Your purchases were restored. | تمت استعادة مشترياتك. | *changed* |
| Terms of Service | شروط الخدمة | Terms of Service |
| Try free for %@ | جرّب مجانًا: %@ | *changed* |
| Unlimited savings goals | أهداف ادخار غير محدودة | Unlimited savings goals |
| What Pro adds | ما يضيفه Pro | What Pro adds |
| When each card will be paid off, and what it costs in interest. | متى تُسدَّد كل بطاقة بالكامل، وكم تكلّف من الفائدة. | When each card will be paid off in full, and how much it costs in interest. |
| Privacy Policy | سياسة الخصوصية | Privacy Policy |
| Restore Purchases | استعادة المشتريات | Restore Purchases |
| Budget used. Even pace today: %@ | المستخدم من الميزانية. الوتيرة المتوازنة اليوم: %@ | *changed* |
| Edit budget | تعديل الميزانية | Edit budget |
| Even pace today | الوتيرة المتوازنة اليوم | The balanced pace today |
| No budget was set. | لم تُحدَّد ميزانية. | No budget has been set. |
| You stayed within budget. | بقيت ضمن الميزانية. | You stayed within the budget. |
| You went over budget. | تجاوزت الميزانية. | You exceeded the budget. |
| This week | هذا الأسبوع | This week |
| Budget used | المستخدم من الميزانية | *changed* |
| No budget set | لا توجد ميزانية | There is no budget |
| No budget set. | لم تُحدَّد ميزانية. | No budget has been set. |
| You're spending a little fast. | إنفاقك أسرع قليلًا من اللازم. | Your spending is a little faster than it should be. |
| You've gone over this month. | تجاوزت ميزانية هذا الشهر. | You exceeded this month's budget. |
| %1$lld days left · about %2$@ a day | يتبقى %#@days@، نحو %2$@ يوميًا [%#@days@ = few: %arg أيام; many: %arg يومًا; one: يوم واحد; other: %arg يوم; two: يومان; zero: %arg يوم] | *changed* |
| You're on track. | أنت ضمن الميزانية. | You are within the budget. |
| Even pace | الوتيرة المتوازنة | The balanced pace |
| Face ID unlocks the app when you turn on the lock in Settings. | تُستخدم بصمة الوجه لفتح قفل التطبيق عند تشغيل القفل في الإعدادات. | *changed* |
| How much did you spend? | كم أنفقت؟ | How much did you spend? |
| Logs an expense from a sentence such as “1500 at McDonald’s on HBL”. | يسجّل مصروفًا من جملة مثل «45 في ماكدونالدز بـVisa». | *changed* |
| Open %@ to finish setting up first. | افتح %@ لإكمال الإعداد أولًا. | Open %@ to complete the setup first. |
| The expense wasn’t saved. Make sure your iPhone has free storage, then try again. | لم يُحفظ المصروف. تأكد من توفر مساحة تخزين على iPhone، ثم حاول مرة أخرى. | *changed* |
| What did you spend? | كم أنفقت وعلى ماذا؟ | *changed* |
| Which category? | أي فئة؟ | Which category? |
| Logged %1$@ · %2$@ · %3$@ | سُجّل %1$@، %2$@، %3$@ | Logged %1$@, %2$@, %3$@ |
| Logged %1$@ · %2$@ · %3$@ · %4$@ | سُجّل %1$@، %2$@، %3$@، %4$@ | Logged %1$@, %2$@, %3$@, %4$@ |
| Hide amounts | إخفاء المبالغ | Hide amounts |
| %1$@ due in %2$lld days, on %3$@. | ‏%1$@ مستحق بعد %#@days@، في %3$@. [%#@days@ = few: %arg أيام; many: %arg يومًا; one: يوم واحد; other: %arg يوم; two: يومين; zero: %arg يوم] | *changed* |
| %@ due tomorrow. | ‏%@ مستحق غدًا. | *changed* |
| Add what you spent today and stay on top of your goals. | سجّل ما أنفقته اليوم وتابع تقدّمك نحو أهدافك. | *changed* |
| Capture today’s spend before it fades. Your insights stay sharp. | سجّل إنفاق اليوم قبل أن تنساه، لتبقى تحليلاتك دقيقة. | Log today's spending before you forget it, so your analyses stay accurate. |
| Daily money moment | لحظة لمراجعة مصروفاتك | *changed* |
| Keep the streak alive | حافظ على عادتك اليومية | *changed* |
| Log today’s expenses in 20 seconds. Keep your budget honest. | سجّل مصروفات اليوم في عشرين ثانية، وحافظ على دقة ميزانيتك. | Log today's expenses in twenty seconds, and keep your budget accurate. |
| Log today’s expenses so your trends stay accurate. | سجّل مصروفات اليوم لتظلّ اتجاهات إنفاقك دقيقة. | *changed* |
| Open %@ and drop today’s expenses. Future you will thank you. | افتح %@ وسجّل مصروفات اليوم. ستشكر نفسك لاحقًا. | Open %@ and log today's expenses. You will thank yourself later. |
| Quick money check‑in | مراجعة مالية سريعة | A quick financial review |
| Spending snapshot | لمحة عن إنفاقك | A glimpse of your spending |
| Statement closes tomorrow: %@ this cycle. | يُغلق الكشف غدًا: %@ في هذه الدورة. | The statement closes tomorrow: %@ in this cycle. |
| Tiny habit, big clarity | عادة بسيطة توضّح لك أين تنفق | *changed* |
| Card alerts | تنبيهات البطاقات | Card alerts |
| Starts %@ | يبدأ في %@ | Starts on %@ |
| Card Alerts | تنبيهات البطاقات | Card alerts |
| Add a credit card | إضافة بطاقة ائتمان | Add a credit card |
| Here’s what you set up. You can change any of it later. | هذا ما أعددته. يمكنك تغيير أي منه لاحقًا. | This is what you set up. You can change any of it later. |
| Not set | غير محددة | *changed* |
| See when its statement closes and when it’s due. You can add more on Bills & Cards. | اعرف متى يُغلق كشفها ومتى يحين موعد استحقاقها. يمكنك إضافة المزيد من البطاقات في «الفواتير والبطاقات». | *changed* |
| Start tracking | بدء التتبع | *changed* |
| Statement on day %1$lld, due on day %2$lld. | الكشف في اليوم %1$lld، والاستحقاق في اليوم %2$lld. | *changed* |
| Use for new expenses | استخدامها للمصروفات الجديدة | Use it for new expenses |
| Your plan is ready | خطتك جاهزة | Your plan is ready |
| Card payments and bills show up on Home before they’re due. | تظهر دفعات البطاقات والفواتير في الرئيسية قبل استحقاقها. | Card payments and bills appear on the Home screen before they are due. |
| Every category at a glance | كل الفئات بنظرة سريعة | *changed* |
| Everyday card | بطاقة الاستخدام اليومي | *changed* |
| Know where you stand | اعرف وضعك المالي | *changed* |
| Never miss a due date | لا تفوّت أي موعد استحقاق | Don't miss any due date |
| See what’s left this month, and whether you’re spending faster than an even pace. | اعرف المتبقي هذا الشهر، وهل تنفق أسرع من الوتيرة المتوازنة. | Know what remains this month, and whether you are spending faster than the balanced pace. |
| See where the money goes, and which categories are close to their limit. | اعرف أين تذهب الأموال، وأي الفئات تقترب من حدها. | Know where the money goes, and which categories are approaching their limit. |
| Choose another currency | اختيار عملة أخرى | *changed* |
| Every amount in the app is shown in it. You can change it later in Settings. | تظهر بها كل المبالغ في التطبيق. يمكنك تغييرها لاحقًا من الإعدادات. | All amounts in the app appear in it. You can change it later from Settings. |
| It’s your budget for every month. You can change it any time from Home. | هذه ميزانيتك لكل شهر. يمكنك تغييرها في أي وقت من الرئيسية. | This is your budget for each month. You can change it at any time from Home. |
| What do you want to spend each month? | كم تريد أن تنفق كل شهر؟ | How much do you want to spend each month? |
| Which currency do you use? | ما العملة التي تستخدمها؟ | Which currency do you use? |
| Get started | البدء | The start |
| %1$lld days left, about %2$@ a day. | يتبقى %#@days@، نحو %2$@ يوميًا. [%#@days@ = few: %arg أيام; many: %arg يومًا; one: يوم واحد; other: %arg يوم; two: يومان; zero: %arg يوم] | *changed* |
| Last day of the month. | آخر يوم في الشهر. | The last day of the month. |
| No budget is set. You’ve spent %@ this month. | لم تُحدَّد ميزانية. أنفقت %@ هذا الشهر. | No budget has been set. You spent %@ this month. |
| Says how much of this month’s budget is left. | يخبرك بالمتبقي من ميزانية هذا الشهر. | It tells you what remains of this month's budget. |
| Says how much you’ve spent this month. | يخبرك بما أنفقته هذا الشهر. | It tells you what you spent this month. |
| You’ve spent %@ this month. | أنفقت %@ هذا الشهر. | You spent %@ this month. |
| %lld days left | few: يتبقى %lld أيام; many: يتبقى %lld يومًا; one: يتبقى يوم واحد; other: يتبقى %lld يوم; two: يتبقى يومان; zero: يتبقى %lld يوم | few: %lld days remain; many: %lld days remain; one: one day remains; other: %lld day remains; two: two days remain; zero: %lld day remains |
| This month | هذا الشهر | This month |
| Last day of the month | آخر يوم في الشهر | The last day of the month |
| You’re %1$@ over your %2$@ budget. | تجاوزت ميزانيتك البالغة %2$@ بمبلغ %1$@. | You exceeded your budget of %2$@ by an amount of %1$@. |
| over your %@ budget | تجاوز ميزانيتك البالغة %@ | *changed* |
| %1$@ left of %2$@. %3$@ | يتبقى %1$@ من أصل %2$@. %3$@ | *changed* |
| left of %@ | المتبقي من أصل %@ | *changed* |
| %lld days left. | few: يتبقى %lld أيام.; many: يتبقى %lld يومًا.; one: يتبقى يوم واحد.; other: يتبقى %lld يوم.; two: يتبقى يومان.; zero: يتبقى %lld يوم. | few: %lld days remain.; many: %lld days remain.; one: one day remains.; other: %lld day remains.; two: two days remain.; zero: %lld day remains. |
| No budget | بلا ميزانية | Without a budget |

## Questions for the human reader

1. Siri's phrases ("سجّل مصروفًا في SpendWise" and the others): would you say them this way? A spoken form without the accusative is kept as a second phrase so Siri matches either.
2. Anything in the store set that reads as translated rather than written in Arabic.
3. On `ar_SA` amounts use ٬ for thousands and ٫ for decimals, which the system font draws almost alike (٤٬٠٠٠٫٢٥): does an amount read clearly to you? (11.5d)
4. The card question to Siri, with a card’s name and without (متى موعد سداد بطاقة Visa…, متى موعد سداد بطاقتي…): try one of each aloud, in your own dialect. (11.5d)
5. On the payoff sheet, a 1,000 statement has 400 paid: is it clear that you enter only debt from before the app, and the app adds the remaining 600 itself? (11.5d)

