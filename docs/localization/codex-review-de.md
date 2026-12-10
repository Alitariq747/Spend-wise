# Codex review: German (D51, BUILD_ORDER 11.5d)

## For Ahmad: how to run it

1. Claude prepares the inputs first (step 11.5d): `l10n-review/de/strings.json` and the screenshots in `l10n-review/de/screens/`. The folder is gitignored.
2. Open Codex on this repo (in Terminal, `cd` here and run `codex`, or open the folder in the Codex app). Use the strongest model it offers, at high reasoning effort.
3. Send it: *Read docs/localization/codex-review-de.md and do all three jobs in it.*
4. When it has finished, tell Claude. Claude checks that `git status` shows no change to a tracked file, sorts the findings, applies fixes through `catalog.py`, and records them as pass D in `de-review.md`.

Everything below is for Codex.

---

## Your role

You are a second reviewer of the German translation of SpendWise, an iPhone expense tracker: budgets, expenses and income, credit cards with statements and due dates, recurring bills and subscriptions, savings goals, a Pro subscription, Siri shortcuts, and Home Screen and Lock Screen widgets. Another AI model drafted the German and reviewed it in several passes. You were not part of that, and your value is a fresh, independent judgement: read it as a German-speaking user from Germany, Austria or Switzerland would.

Be selective. A finding is something a native speaker would notice: wrong, unclear, unnatural, inconsistent, or not fitting on screen. Don't flag a wording that is correct and natural just because you would phrase it another way. If a job turns up nothing, say so.

## Rules

- **Write only inside `l10n-review/de/`.** Don't edit the String Catalogs (`*.xcstrings`), Swift files, docs or anything else, and don't run builds or git commands that change anything. Your fixes go into your output, and Claude applies them with `catalog.py`, which writes the catalogs in Xcode's format.
- **The glossary is settled.** `docs/localization/de-glossary.md` holds the terms and style rules Ahmad approved (du, Rechnungen for bills, the tabs Übersicht · Verlauf · Rechnungen · Auswertung, Einnahmen, Abrechnung…). Flag a glossary choice only when a string shows a real problem with it in context, and say what the problem is.
- **Earlier findings.** `docs/localization/de-review.md` lists what the earlier passes flagged and why some were kept. Don't raise a kept item again unless you have a reason the record doesn't answer; then say what's new.

## Inputs

- `l10n-review/de/strings.json`: every German string. Each row has `id`, `catalog`, `key`, `en` (the English; for plurals an object of forms), `de`, an optional `comment` (the developer's note on where it appears), `used` (Swift files that use it; open them when you need to know what fills a placeholder or where the text sits) and `store` (true for the store set, below).
- The `de` value has one of four shapes, and your fixes must use the same shape:
  - a string;
  - a list of strings: alternative Siri phrases;
  - `{"forms": {"one": …, "other": …}}`: plural forms, when the count is the only argument;
  - `{"format": "… %#@days@ …", "subs": {"days": {"arg": 2, "spec": "lld", "forms": {…}}}}`: plural forms for one argument among several; inside the forms `%arg` is the number.
- Placeholders (`%@`, `%lld`, `%1$@`, `${applicationName}`, `${card}`) must survive every fix with the same number and type. Markdown (`**bold**`) marks iOS's own menu names in the guides.
- `l10n-review/de/screens/*.png`: screenshots of the app in German. The file name says the screen; `ax-` is the largest accessibility text size (text is expected to wrap there), `ch-` the Swiss locale (1'250.50). This is a test device: category names (Groceries, Dine OUT…), merchant, card and goal names, the currency Rs and the paywall's $ prices are test data, not translation.
- `docs/localization/de-glossary.md`, `docs/localization/de-review.md` and `docs/localization/catalog.py` (the merge and the checks every string must pass).
- Two facts that look like errors but aren't: an amount is never written into a string (`Money.format` gives "1.250,50 €" in the locale), and dates come from iOS in the user's locale. A sentence never ends on an abbreviated date ("am 6. Dez.."), so some sentences put the date earlier on purpose.

## Job 1: the store set, as a native reader

Read every row with `"store": true` (about 140 strings: onboarding, the paywall, Home's headline, notifications, Siri and the Face ID prompt). These are what a new user meets first. Ask of each: does it read as written in German, or as translated? Is the tone right for a calm, friendly finance app that says du?

Write `l10n-review/de/codex-store.json`: an array of findings, each
`{"id": …, "key": "…", "en": …, "de": …, "severity": "high|medium|low", "flag": "<what a native reader notices, and why>", "fix": <German in the row's shape>}`.

## Job 2: every string, and the screenshots

Review all of `strings.json` (the store set again is fine) and then every screenshot. Check:

1. **Meaning:** says what the English says, nothing lost or added, and fits where it is shown.
2. **Grammar:** case after prepositions (in 3 Tagen), adjective endings, verb position, and agreement with a count (1 Eintrag / 3 Einträge) and with whatever a placeholder holds: does the sentence still work with a card name, a category name, an amount, a date, "SpendWise"?
3. **Plurals:** both forms present and right, read with 1 and with 5.
4. **Register:** du throughout; instructions in the du imperative (Tippe auf …); buttons in Apple's style (usually the infinitive: Hinzufügen, Sichern).
5. **Apple's German:** iOS's own names exactly as iOS writes them (Einstellungen, Bedienungshilfen, Kurzbefehle, Kontrollzentrum, Sperrbildschirm, Home-Bildschirm, Aktionstaste…).
6. **Spelling:** compounds, hyphens joining a brand and a German word (iCloud-Synchronisierung), „…“ quotes, ß, no-break spaces where a name must not wrap.
7. **Consistency:** one English term, one German term, across the app.
8. **Siri phrases:** what a German speaker would actually say to Siri; every phrase keeps `${applicationName}`.
9. **On screen:** text cut off (…), a word broken badly across lines, crowding or overlap caused by German length, English left in the app's own text.

Write `l10n-review/de/codex-strings.json` (same fields as Job 1, plus `"category"`: one of meaning, grammar, plural, register, apple-term, spelling, consistency, siri, length) and `l10n-review/de/codex-screens.json`, each finding
`{"screen": "<file name>", "text": "<as shown>", "severity": "…", "flag": "…", "suggestion": "<better German, or what to change>"}`.

## Job 3: the process

Read `catalog.py` (its `check` function especially), the glossary and `de-review.md`, and write `l10n-review/de/codex-process.md`:

1. What kinds of mistakes can this process miss? For each, say whether a script check could catch it (and how), or only a reader.
2. Glossary terms or style rules you would change, and why.
3. Kept findings in `de-review.md` you think should have been fixed, and why.
4. Anything else that would make the German better before it ships.

Keep it short and concrete: each point something Claude can act on.

## When you finish

Check that each JSON file parses, then reply with the count of findings per file by severity, and the three findings you think matter most.
