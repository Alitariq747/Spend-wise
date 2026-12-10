# Codex review: Arabic (D51, BUILD_ORDER 11.5d)

## For Ahmad: how to run it

1. Claude prepares the inputs first (step 11.5d): `l10n-review/ar/strings.json` and the screenshots in `l10n-review/ar/screens/`. The folder is gitignored.
2. Open Codex on this repo (in Terminal, `cd` here and run `codex`, or open the folder in the Codex app). Use the strongest model it offers, at high reasoning effort.
3. Send it: *Read docs/localization/codex-review-ar.md and do all three jobs in it.*
4. When it has finished, tell Claude. Claude checks that `git status` shows no change to a tracked file, sorts the findings, applies fixes through `catalog.py`, and records them as pass D in `ar-review.md`.

Everything below is for Codex.

---

## Your role

You are a second reviewer of the Arabic translation of SpendWise, an iPhone expense tracker: budgets, expenses and income, credit cards with statements and due dates, recurring bills and subscriptions, savings goals, a Pro subscription, Siri shortcuts, and Home Screen and Lock Screen widgets. Another AI model drafted the Arabic and reviewed it in several passes. You were not part of that, and your value is a fresh, independent judgement: read it as an Arabic-speaking user would, in the Gulf (Saudi Arabia, the UAE) and in Egypt. The Arabic is Modern Standard Arabic as Apple's own Arabic UI writes it, aimed at a Saudi reader first; flag wording that would read oddly in one of those regions.

Be selective. A finding is something a native speaker would notice: wrong, unclear, unnatural, inconsistent, or not fitting on screen. Don't flag a wording that is correct and natural just because you would phrase it another way. If a job turns up nothing, say so.

## Rules

- **Write only inside `l10n-review/ar/`.** Don't edit the String Catalogs (`*.xcstrings`), Swift files, docs or anything else, and don't run builds or git commands that change anything. Your fixes go into your output, and Claude applies them with `catalog.py`, which writes the catalogs in Xcode's format and adds the right-to-left marks.
- **The glossary is settled.** `docs/localization/ar-glossary.md` holds the terms and style rules Ahmad approved (مصروف for expense, "، " as the separator on screen, أنت ضمن الميزانية for "You're on track", من أصل for "of" a total…). Flag a glossary choice only when a string shows a real problem with it in context, and say what the problem is.
- **Earlier findings.** `docs/localization/ar-review.md` lists what the earlier passes flagged and why some were kept. Don't raise a kept item again unless you have a reason the record doesn't answer; then say what's new.

## Inputs

- `l10n-review/ar/strings.json`: every Arabic string. Each row has `id`, `catalog`, `key`, `en` (the English; for plurals an object of forms), `ar`, an optional `comment` (the developer's note on where it appears), `used` (Swift files that use it; open them when you need to know what fills a placeholder or where the text sits) and `store` (true for the store set, below).
- The `ar` value has one of four shapes, and your fixes must use the same shape:
  - a string;
  - a list of strings: alternative Siri phrases;
  - `{"forms": {"zero": …, "one": …, "two": …, "few": …, "many": …, "other": …}}`: plural forms, when the count is the only argument;
  - `{"format": "… %#@days@ …", "subs": {"days": {"arg": 2, "spec": "lld", "forms": {…}}}}`: plural forms for one argument among several; inside the forms `%arg` is the number.
- Placeholders (`%@`, `%lld`, `%1$@`, `${applicationName}`, `${card}`) must survive every fix with the same number and type. Markdown (`**bold**`) marks iOS's own menu names in the guides. Some strings start with an invisible right-to-left mark (U+200F); leave it, and don't count it as an error.
- `l10n-review/ar/screens/*.png`: screenshots of the app in Arabic. The file name says the screen; `sa-` is `ar_SA` (Arabic-Indic digits), the rest `ar_AE` (Latin digits), and `ax-` the largest accessibility text size (text is expected to wrap there). This is a test device: category names (Groceries, Dine OUT…), merchant, card and goal names, the currency Rs and the paywall's $ prices are test data, not translation.
- `docs/localization/ar-glossary.md`, `docs/localization/ar-review.md` and `docs/localization/catalog.py` (the merge and the checks every string must pass).
- Facts that look like errors but aren't: an amount is never written into a string (`Money.format` places the number and symbol for the locale); dates, weekday and month names, currency names and chart axis numbers come from iOS; ٬ and ٫ are drawn alike at small sizes in iOS's font, as in Apple's apps.

## Job 1: the store set, as a native reader

Read every row with `"store": true` (about 140 strings: onboarding, the paywall, Home's headline, notifications, Siri and the Face ID prompt). These are what a new user meets first. Ask of each: does it read as written in Arabic, or as translated? Is the tone right for a calm, friendly finance app?

Write `l10n-review/ar/codex-store.json`: an array of findings, each
`{"id": …, "key": "…", "en": …, "ar": …, "severity": "high|medium|low", "flag": "<what a native reader notices, and why>", "fix": <Arabic in the row's shape>}`.

## Job 2: every string, and the screenshots

Review all of `strings.json` (the store set again is fine) and then every screenshot. Check:

1. **Meaning:** says what the English says, nothing lost or added, and fits where it is shown.
2. **Grammar:** gender and number agreement (with the user, addressed in the masculine singular, and with whatever a placeholder holds: a card or category name, an amount, a date, "SpendWise"), case endings where written, the counted noun after a number, verb forms (active, not a stray passive).
3. **Plurals:** all six forms present and right, read with 0, 1, 2, 3, 11 and 100; "one" and "two" without the digit where Arabic drops it.
4. **Register:** clear Modern Standard Arabic as in Apple's UI, natural in the Gulf and in Egypt; buttons as verbal nouns (إضافة), instructions in the imperative (أضف، اضغط على).
5. **Apple's Arabic:** iOS's own names exactly as iOS writes them (الإعدادات، تسهيلات الاستخدام، الاختصارات، مركز التحكم، شاشة القفل، الشاشة الرئيسية، زر الإجراءات…).
6. **Spelling:** hamza, taa marbuta, alif maqsura, tanween where it matters for reading, no stray Latin punctuation, "، " as the separator.
7. **Consistency:** one English term, one Arabic term, across the app.
8. **Siri phrases:** what a Saudi or Emirati user would actually say to Siri; every phrase keeps `${applicationName}`.
9. **On screen:** text cut off (…), a line laid out in the wrong direction (reads backwards), crowding or overlap, English left in the app's own text.

Write `l10n-review/ar/codex-strings.json` (same fields as Job 1, plus `"category"`: one of meaning, grammar, plural, register, apple-term, spelling, consistency, siri, length, direction) and `l10n-review/ar/codex-screens.json`, each finding
`{"screen": "<file name>", "text": "<as shown>", "severity": "…", "flag": "…", "suggestion": "<better Arabic, or what to change>"}`.

## Job 3: the process

Read `catalog.py` (its `check` function especially), the glossary and `ar-review.md`, and write `l10n-review/ar/codex-process.md`:

1. What kinds of mistakes can this process miss? For each, say whether a script check could catch it (and how), or only a reader.
2. Glossary terms or style rules you would change, and why.
3. Kept findings in `ar-review.md` you think should have been fixed, and why.
4. Anything else that would make the Arabic better before it ships.

Keep it short and concrete: each point something Claude can act on.

## When you finish

Check that each JSON file parses, then reply with the count of findings per file by severity, and the three findings you think matter most.
