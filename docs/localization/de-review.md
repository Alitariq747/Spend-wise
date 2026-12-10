# German review (11.5c)

The record of 11.5c (D50), as `ar-review.md` is for Arabic: every string an agent pass flagged, and what was done with it. The passes were run by fresh agents that never saw the drafting: **A** a blind back-translation of all 672 unique German strings (three agents, German only, no English), **A′** a comparison of those back-translations with the English (no German), **B** four reviewers with the English, the German, each key's comment and Swift files, the glossary and a checklist (du, Apple's wording, case and agreement with what is substituted, hyphens, plurals, Siri phrases, length), and **C** two reviewers of 54 screenshots of the app in German (`de_DE` at Large and the largest accessibility size, `de_CH`, onboarding, the paywall, and the three Home Screen widgets with the simulator in German).

Passes A′ and B flagged 60 findings on 58 strings; 45 were fixed and 15 kept with a reason. Pass C flagged 39; 23 were fixed, 14 kept with a reason, and 2 are not about the translation. Every German string is still marked Needs Review in the catalogs for the human reader.

Two code changes came out of the passes: Bills & Cards' header puts the Add card chip under the title when the two don't fit side by side (`ViewThatFits`), so „Rechnungen & Karten“ no longer breaks mid-word (found in 11.5b; it also fixes the two-line Arabic title kept in 11.4c); and a month's total income has its own key, `figure.income`, so German can say Einnahmen there while the switch says Einnahme.

## Findings from passes A′ and B

| # | English | Flag | Outcome |
|---|---|---|---|
| 5 | %1$@ due in %2$lld days, on %3$@. | B low: The trailing ", in 3 Tagen" after the date is awkward; German puts the relative time first, as the English does, and as the glossary's "In 3 Tagen fällig" does. | Kept. With the days first the sentence ends on an abbreviated date („…, am 6. Dez..“), which 11.5b rules out. |
| 5 | %1$@ due in %2$lld days, on %3$@. | A′ low: The German uses a %#@days@ substitution in place of %2$lld, and the review input carried neither its forms nor its argument number. Check that the substitution exists with argNum 2 and both plural forms, or the string shows raw. The same applies to 37, 38, 204, 283, 311 and 630. | Checked: every substitution has its argument number and both forms (`catalog.py check` reads them since 11.5b); the back-translators saw only the format. On 5 itself see pass B. |
| 11 | %@ more assigned than your budget | B low: "mehr verteilt als dein Budget" compares the distributed amount with the budget itself and reads clipped; a comparative clause is more natural German. | Fixed: %@ mehr verteilt, als dein Budget hat |
| 15 | %1$@ of your %2$@ %3$@ statement is left to pay, due on %4$@, %5$@. | B medium: With a card name substituted, "deiner Abrechnung HBL über 1.000 €" sounds odd in Siri's spoken reply; the name needs a preposition (a compound like HBL-Abrechnung can't be built from an arbitrary name). | Fixed: Von deiner Abrechnung für %3$@ über %2$@ sind noch %1$@ offen, fällig am %4$@, %5$@. |
| 30 | %@, over budget | B low: Glossary gives "Over budget" as "Budget überschritten"; this VoiceOver value (a percent) should use the same wording as the rest of the app. | Fixed: %@, Budget überschritten (the glossary's Over budget). |
| 31 | %@, paid once. Nothing renews. | B low: "Nichts verlängert sich" is a literal calque; German purchase terms say "keine automatische Verlängerung", and "einmalige Zahlung" is the usual phrasing. | Fixed: %@, einmalige Zahlung. Keine automatische Verlängerung. |
| 61 | Add cards in Bills & Cards. | A′ medium: This sends the user to a tab called just 'Rechnungen' (Bills), but the screen is 'Rechnungen & Karten' (item 98). Unless the German tab label really is 'Rechnungen', it names a place the user won't find, and 'Bills' alone isn't where you'd look for cards. | Kept. The tab's label is Rechnungen (glossary decision 3), so the pointer names what the tab bar shows. |
| 78 | All time | A′ low: 'Insgesamt' is an adverb ('in total'), so as a period chip next to This month / This year it doesn't clearly name a time range. A phrase like 'Gesamter Zeitraum' would. | Kept. Insgesamt is Game Center's All Time (glossary, 11.5b), a chip beside Dieser Monat and Dieses Jahr. |
| 90 | Back Tap needs it. Do this once. | B low: "Nur einmal." is clipped and doesn't say what is done once; make it a short full instruction. | Fixed: Für „Auf Rückseite tippen“ nötig. Einmal reicht. |
| 100 | Bills & alerts | A′ low: 'Hinweise' (notices/hints) is weaker than 'alerts'. A user looking for the notification settings may not recognise this section. The same applies to 120, 'Card Alerts'. | Kept. Hinweise is Apple's word for alerts (glossary). |
| 107 | Budget used | A′ low: 'Aufgebraucht' means 'used up / exhausted', not 'used so far'. If this is the pace chart's label for the share spent, as opposed to a status, it wrongly says the budget is gone. Item 664 uses the neutral 'used' for the same idea. The same applies to 107. | Fixed with pass B's row 108: Budgetverbrauch. |
| 108 | Budget used. Even pace today: %@ | B high: This is the VoiceOver label of Home's budget bar, whose value is the share spent; "Budget verbraucht" means the budget is used up, so VoiceOver says it is exhausted at 30 %. Use the noun (and the same word for the standalone "Budget used" key, which is outside this batch). | Fixed: Budgetverbrauch. Gleichmäßiges Tempo heute: %@ (and Budget used is Budgetverbrauch, in the app and the Lock Screen widget; A′ found the same). |
| 113 | By day | B low: Section title of the Trends card; "Nach Tag" (and its sibling "Nach Woche") is a calque of "By day". "Pro Tag" / "Pro Woche" is the usual German for a per-day chart. | Fixed: Pro Tag, Pro Woche, and the paywall's Pro Woche und Tag … (pass C found the same). |
| 136 | Checking… | A′ low: The infinitive 'Prüfen …' reads like a button ('Check') rather than a progress status ('Wird geprüft …'). | Kept. Apple's German writes progress as the infinitive with an ellipsis (Laden …, Überprüfen …). |
| 168 | Custom | A′ low: The bare adjective 'Eigene' ('own') has no noun, so the export period chip doesn't clearly say 'custom range'. | Kept. Eigene is Apple's Custom (70 uses in iOS). |
| 232 | Every amount in the app is shown in it. You can change it later in Settings. | B medium: "darin" has no clear referent and "sie" then reads as the nearest plural noun, "Beträge", so it says you can change the amounts later. Name the currency so "sie" refers to it. | Fixed: Alle Beträge in der App werden in dieser Währung angezeigt. Du kannst sie später in den Einstellungen ändern. |
| 254 | Free forever: logging, history, your monthly budget, cards with due dates and mark as paid, where your money went, widgets and iCloud sync. | B low: The clause "wohin dein Geld geflossen ist" breaks the list of nouns and reads heavy; the feature is the spending-by-category breakdown, which the glossary names "Ausgaben nach Kategorie". | Fixed: … Ausgaben nach Kategorie, Widgets und iCloud-Synchronisierung. |
| 259 | Full access to Pro. Nothing to pay. | B low: "Nichts zu zahlen" is a stiff calque; the timeline step reads more naturally addressing the user. | Fixed: Voller Zugriff auf Pro. Du zahlst nichts. |
| 262 | Get %@ | B low: "SpendWise Pro holen" reads colloquial and flat as a paywall title and button; German apps say "Hol dir …" for this call to action. | Kept. Matches the button Pro holen on Insights: one verb for one action. |
| 284 | Income | B medium: One key serves the Expense / Income switch and History's row (singular is right there) and also the figure label on Home's Income · Spent · Net row (HomeMoneyFlow) and the PDF statement's tile, where a month's total must be plural: "Einnahme · Ausgegeben · Saldo" reads wrong. The code needs a separate key for the total label. | Fixed in code: the month's total is a key of its own, `figure.income` (Einnahmen; Arabic الدخل), in `HomeFigure.incomeTotal`, used by Home, Insights and the PDF statement. The switch and History's rows keep Einnahme. |
| 291 | Its %1$lld expense moves to %2$@. | A′ low: Back-translated as 'moved to', which reads as already done. This line sits in a delete confirmation, before anything has moved. It should be future or present ('werden … verschoben'). | Kept. As 311: 3 Ausgaben werden nach … verschoben. |
| 293 | Its expenses stay, marked as cash. Its payments and payoff plan go with it. | B medium: "Die Ausgaben bleiben, als bar bezahlt" is a broken calque of "stay, marked as cash"; it needs a verb for the marking. | Fixed: Die Ausgaben bleiben erhalten und gelten als bar bezahlt. Zahlungen und Tilgungsplan der Karte werden mitgelöscht. |
| 296 | Know where you stand | B medium: The imperative "Wisse" is stilted and almost never used in modern German UI; an onboarding headline reads more naturally as an infinitive phrase. | Fixed: Immer wissen, wo du stehst (pass C found the same). |
| 314 | Log today’s expenses in 20 seconds. Keep your budget honest. | B low: "ein ehrliches Budget" is a calque; German would say the budget stays realistic or under control. | Fixed: … So bleibt dein Budget realistisch. |
| 319 | Logs %1$lld entries, from %2$@ to %3$@. | A′ medium: The German drops the auxiliary verb, so it reads as past tense ('were logged'). The English describes what saving the rule will do. A user may think past entries were already added, and 312 uses the future 'wird erfasst', so the two are inconsistent. | Kept. The verb is in the substitution's forms (wird 1 Eintrag / werden 3 Einträge … erfasst), present tense; the back-translators saw only the format. |
| 320 | Logs 1 entry, for %@. | B medium: The hint shows when the start date is in the past: saving logs one entry dated that day now. "Am 31. Aug. wird … erfasst" says the logging happens on that (past) date, which is a future tense against a past date and misleads. | Fixed: Für den %@ wird 1 Eintrag erfasst. |
| 323 | Map | B low: This is a symbol's spoken name in the symbol picker, which also has "Kreditkarte" and in an app where "Karte" always means a card; VoiceOver users can't tell them apart. | Fixed: Landkarte |
| 372 | Nothing due today. After %1$@, you'll be charged %2$@, auto-renewing unless canceled. | B high: %1$@ comes from DateComponentsFormatter (.full) in the nominative, e.g. "14 Tage" or "3 Monate", so after "Nach" (dative) it reads "Nach 14 Tage" / "Nach 3 Monate", which is ungrammatical. Rephrase so the duration needs no case, as row 253 ("%@ kostenlos") already does. | Fixed: Heute zahlst du nichts. %1$@ kostenlos, danach werden %2$@ berechnet, mit automatischer Verlängerung bis zur Kündigung. Read from the built bundle: „14 Tage kostenlos, danach werden 19,99 € berechnet“. |
| 374 | Nothing is due on %@ now. | B low: %@ is a card name; "Auf HBL ist gerade nichts fällig" without an article reads clumsily. "Für" works with any name and matches row 15's fix. | Fixed: Für %@ ist gerade nichts fällig. |
| 397 | Owed | A′ low: 'Offen' alone can read as 'open', which clashes with the open cycle on the same card screens, rather than 'amount owed'. | Kept. Offen is the payoff sheet's chip beside Jahreszins and Pro Monat (glossary, 11.5b), where open cycles don't appear. |
| 398 | Owed from before | A′ low: 'Bereits offen' ('already open/outstanding') as a field label doesn't clearly mean a balance carried over from before the app. Item 589's explanation is also awkward ('before your statements in the app'). | Kept; its explanation under the field was rewritten (pass C, 25-payoff). |
| 399 | Owed from before. %@ left on part-paid statements is added for you. | A′ low: 'Der Rest von %@' can read as 'the remainder of %@', making %@ a total rather than the remaining amount that is added. | Fixed: Bereits offen. Dazu kommen automatisch %@ aus teilweise bezahlten Abrechnungen. |
| 406 | Paid off by %@ | B low: %@ is the month the last payment falls in ("Dezember 2027"); "Getilgt bis" can read as "paid off up to". "Getilgt im" says exactly the month. | Fixed: Getilgt im %@ |
| 426 | Please try again. If this keeps happening, reinstall the app or contact support. | B low: "Wenn das weiter passiert" is colloquial for an error screen; the usual UI phrasing is "Wenn das Problem weiterhin auftritt". | Fixed: Bitte versuche es erneut. Wenn das Problem weiterhin auftritt, installiere die App neu oder kontaktiere den Support. |
| 427 | Preferences | B medium: "Präferenzen" is unusual for a settings section in German UI (it reads like a survey or market-research word). The section holds Currency and Appearance; "Voreinstellungen" is the familiar UI word and doesn't clash with the screen title Einstellungen. | Fixed: Voreinstellungen. Apple's word for Preferences is Einstellungen, which is the screen's title (A′ and C found the same). |
| 427 | Preferences | A′ low: 'Präferenzen' is a stiff, unusual settings heading in German. iOS uses 'Einstellungen' or similar. | Fixed with pass B's row 427: Voreinstellungen. |
| 446 | Require Face ID | B medium: Apple's German for iOS's own app-lock option "Require Face ID" is "Face ID anfordern" (SpringBoard); "verlangen" is not Apple's wording. | Fixed: Face ID anfordern, as Apple's own app lock writes it (AppProtectionUI: Code anfordern). |
| 447 | Require Passcode | B medium: Apple writes "Require Passcode" as "Code anfordern"; match the Face ID and Touch ID rows. | Fixed: Code anfordern (pass C found the same). |
| 448 | Require Touch ID | B medium: Apple's German for "Require Touch ID" is "Touch ID anfordern". | Fixed: Touch ID anfordern |
| 469 | Save toward as many things as you like, each with its own target. | B low: "target" is the target amount; with Ziel already meaning "goal" (Sparziel), "jedes mit eigenem Ziel" is circular. Zielbetrag says it. | Fixed: … jedes mit eigenem Zielbetrag. (pass C found the same) |
| 485 | See when its statement closes and when it’s due. You can add more on Bills & Cards. | A′ medium: Same tab-name problem as 61: it points to a 'Rechnungen' tab instead of 'Rechnungen & Karten'. 'Closes' has also become 'is created' ('erstellt'), which is close enough but doesn't match the 'Abrechnung am' wording used elsewhere. | Kept for the tab, as 61. The first sentence was rewritten from pass C: Sieh, wann die Abrechnung der Karte erstellt wird … |
| 486 | See when this card will be paid off, and what it costs in interest. | B low: A bare "Sieh, wann …" is stiff; German says "Sieh dir an, wann …". | Fixed: Sieh dir an, wann diese Karte getilgt ist und was sie an Zinsen kostet. |
| 509 | Sparkles | B low: Name of a symbol in the picker; "Funkeln" is the act of sparkling, not a thing you can see. "Glitzer" names the picture. | Fixed: Glitzer |
| 542 | Swipe down from the top-right corner of the screen. | B low: English says the corner; Apple's German for this gesture is "von der oberen rechten Ecke", and "Bildschirmrand" (edge) is less precise. | Fixed: Streiche von der oberen rechten Ecke des Bildschirms nach unten. |
| 553 | Tap **Edit**, then **Add Widget**. On iOS 17, tap **+**. | B low: Fronting "Unter iOS 17" before an imperative is awkward; the imperative goes first. | Fixed: Tippe unter iOS 17 auf **+**. (pass C found the same; a no-break space in iOS 17) |
| 561 | The %@ recorded for it will be removed. | B low: %@ is an amount; the plural adjective and verb clash with amounts like "1,00 €" and with hidden "•••". Naming the payment avoids agreement with the number. | Fixed: Die dafür erfasste Zahlung von %@ wird entfernt. |
| 568 | This goal holds %@. | B low: "In diesem Ziel sind 1 €" agrees badly with a single unit and reads clumsy; "enthält" avoids number agreement. | Fixed: Dieses Ziel enthält %@. |
| 598 | Utilities | A′ low: In German, 'Nebenkosten' usually means a tenant's service charges (heating, water, building costs). Users may not see electricity, phone and internet as belonging there, so the category is narrower than intended. | Kept, and a question for the native reader: Nebenkosten is the glossary's choice for electricity, water, heating and internet. |
| 623 | You haven’t added a card to %@ yet. | B low: %@ is the app name: "Du hast SpendWise noch keine Karte hinzugefügt" makes the app the dative recipient; "in" is what's meant. | Fixed: Du hast in %@ noch keine Karte hinzugefügt. |
| 630 | You've put %@ into your goals. | B low: "gesteckt" is colloquial; the goal action is Einzahlen (glossary), so "eingezahlt" matches the goal sheet. | Fixed: Du hast %@ in deine Ziele eingezahlt. |
| 633 | You've taken %@ out of your goals. | B low: The goal's withdraw action is Abheben (glossary, "Abgehoben" on the goal sheet); "entnommen" is a second word for the same thing. | Fixed: Du hast %@ von deinen Zielen abgehoben. |
| 634 | Your %1$@ %2$@ statement due on %3$@ is paid. | B medium: "Deine Abrechnung Visa" puts the card's name as a bare apposition, which isn't natural German; "für" + name reads right with any card name. | Fixed: Deine Abrechnung für %2$@ über %1$@, fällig am %3$@, ist bezahlt. |
| 635 | Your %1$@ statement of %2$@ is due on %3$@, %4$@. | B medium: Same bare apposition ("Deine Abrechnung Visa über …"); use "für" before the card name, as in the other Siri answers. | Fixed: Deine Abrechnung für %1$@ über %2$@ ist am %3$@ fällig, %4$@. |
| 636 | Your %1$@ statement was due on %2$@. %3$@ is still to pay. | B medium: Bare apposition of the card name, and "%3$@ sind noch offen" forces a plural verb on any amount ("1 € sind"); a label form avoids the agreement. | Fixed: Deine Abrechnung für %1$@ war am %2$@ fällig. Noch offen: %3$@. |
| 639 | Your expenses, income, categories, budgets, cards, bills and savings goals have been removed. If iCloud sync is on, your other devices will update the next time they sync. | B low: "Ist … an" is colloquial; Apple writes a setting as aktiviert. | Fixed: Ist die iCloud-Synchronisierung aktiviert, … |
| 675 | %@, over budget | B low: VoiceOver status after a percent; the glossary's "Over budget" is "Budget überschritten", which reads better after "112 %,". | Fixed: as row 30. |
| 702 | Over budget | B medium: The glossary gives "Over budget" as "Budget überschritten"; "Über dem Budget" reads as a fragment on the widget's status line. | Kept in the Lock Screen widget only: it's the rectangular widget's title, where Über dem Budget is shorter. Everywhere else it is Budget überschritten. |
| 725 | How much budget is left in ${applicationName} \\| How much is left in my ${applicationName} budget \\| ${applicationName} budget left | B low: A brand joined to a German noun takes a hyphen (rule 6): ${applicationName}-Budget. | Fixed: ${applicationName}-Budget in the two phrases. |
| 726 | How much have I spent this month in ${applicationName} \\| How much have I spent in ${applicationName} \\| ${applicationName} spending this month | B low: Hyphen between the brand and the German noun (rule 6). | Fixed: ${applicationName}-Ausgaben diesen Monat |
| 728 | When is my ${card} due in ${applicationName} \\| When is my ${card} card due in ${applicationName} \\| When is my card due in ${applicationName} \\| ${applicationName} card due date | B low: "${applicationName} Fälligkeit der Karte" isn't something a user would say; a short spoken question is more natural. | Fixed: the fourth phrase is Fälligkeit meiner Karte in ${applicationName}. |

## Findings from pass C (screenshots)

| Screen | Text | Flag | Outcome |
|---|---|---|---|
| 13-guide-1.png | Öffne Einstellungen, dann Aktions-taste. | medium: The bold iOS name Aktionstaste is hyphenated across two lines (Aktions- / taste). A menu name the user has to find in Settings should never be split, and the break looks like a typo. | Fixed: Öffne **Einstellungen** und tippe auf **Aktionstaste**, so the name starts its own line. |
| 22-income-form.png | Freiberuflich | medium: The tile label is drawn visibly smaller than Gehalt, Gewerbe, Geschenk and Sonstiges, so it has been shrunk to fit (the glossary says never a smaller font). It is also the only adjective among nouns. | Fixed: Honorar, a noun like the others, drawn at full size. |
| 25-payoff.png | Was du vor deinen Abrechnungen in der App schon offen hattest. Teilweise bezahlte Abrechnungen werden automatisch hinzugerechnet. | medium: The first sentence is hard to parse: "vor deinen Abrechnungen in der App" reads as if the statements were before something in the app. It is meant as the balance owed before the app started tracking the card. | Fixed: Was auf der Karte schon offen war, bevor du sie in der App erfasst hast. … |
| 16-widgets-guide-1.png | Diesen Monat übrig. | medium: As the name of the Lock Screen widget (also in step 3: "tippe auf … Diesen Monat übrig"), an accusative time phrase plus an adjective reads like a sentence fragment, not a name. It must also match the name shown in the widget gallery exactly. | Kept, and a question for the native reader: it is the widget's name in the gallery, the guide and the widget itself. |
| 16-widgets-guide-1.png | Unter iOS 17 tippe auf +. | low: In German the imperative goes first. Putting "Unter iOS 17" before it sounds stilted. Elsewhere the guide writes "Tippe … unter iOS 26 auf ‹". | Fixed (with pass B). |
| 16-widgets-guide-1.png | Sieh deinen Monat, ohne SpendWise zu öffnen. | low: "Sieh deinen Monat" is a literal calque of "See your month" and sounds unnatural. | Fixed: Behalte deinen Monat im Blick, ohne %@ zu öffnen. … |
| 16-widgets-guide-1.png | Halte eine leere Stelle auf dem Home-Bildschirm gedrückt. | low: The iOS name Home-Bildschirm breaks at its hyphen (Home- / Bildschirm). That is allowed, but it is ugly for a UI name the user looks for. | Kept. German breaks a hyphenated word at its hyphen, as Apple's own text does. |
| 23-card-detail.png | Sieh, wann diese Karte getilgt ist und was sie an Zinsen kostet. | low: "Sieh, wann …" is a literal "See when …" and sounds odd as an invitation. The same text is on 23b. | Fixed (with pass B): Sieh dir an, wann … |
| 23-card-detail.png | Keine Kartenausgaben in dieser Abrechnung. | low: This shows on the open cycle ("Aktueller Zeitraum bisher"), which isn't a statement yet, so "in dieser Abrechnung" doesn't match the header above it. | Fixed: Keine Kartenausgaben in diesem Zeitraum (true of a statement and of the open cycle). |
| 04-bills.png | Aktueller Zeitraum bisher | low: This follows the glossary, but the word order reads like a calque of "This cycle so far". Under an amount, German would put bisher first. The same text is on 23-card-detail. | Kept. The glossary's wording (11.5b), on the card tile, the sheet and the widget. |
| 02-home-lower.png | ausgegeben · kein Budget | low: On every category tile without a budget, the line wraps so that "Budget" sits alone on a third line ("ausgegeben · kein / Budget"). The tiles with a budget fit on two lines. | Kept. The line wraps between words; English fits on two. |
| 04b-bills-lower.png | Trag Miete, Abos oder Gehalt einmal ein, und sie werden erfasst, wenn sie fällig sind. | low: The sentence is understandable but clunky: "und sie werden erfasst" is passive, and a salary is not usually "fällig". | Fixed: Trag Miete, Abos oder Gehalt einmal ein – sie werden dann automatisch zum Termin erfasst. |
| 10-settings.png | Code verlangen | low: iOS's own German Settings call this "Code anfordern" (Face ID & Code). "verlangen" is understandable but doesn't match Apple's wording. | Fixed (with pass B): Code anfordern. |
| 10-settings.png | Präferenzen | low: "Präferenzen" is rare in Apple's German UI and reads as an anglicism under the title Einstellungen. | Fixed (with pass B): Voreinstellungen. |
| 19-reminders.png | Dezent & sanft | low: "Dezent" and "sanft" mean nearly the same, so the pair sounds redundant beside the one-word levels Ruhig and Intensiv. | Kept. The level's name, from the English Subtle & gentle. |
| 19-reminders.png | Ruhig | low: In the Settings row ("Erinnerungen  Ruhig") the level reads as "quiet reminders", but it means no reminders at all. Only the sheet's subtitle makes that clear. | Kept. The English level is Quiet too, and the sheet says Keine Erinnerungen under it. |
| 06-insights.png | Nach Woche / Nach Tag | low: "Nach Woche" is a literal "By week". As a section title German says "Pro Woche" / "Pro Tag". | Fixed (with pass B): Pro Woche / Pro Tag. |
| 01-home.png | Alle Kategorien | low: At this scroll position the floating + button covers most of the section's "Alle Kategorien" action. The longer German text runs further under it than the English would. | Not a translation issue: the floating + covers a section's action at some scroll positions in English too, and scrolls clear of it. |
| 18-export.png | Dieser Monat · Letzter Monat · Dieses Jahr · [cut off] | low: The fourth period chip is cut off at the right edge. If the row scrolls sideways this is intended, but with German lengths only three chips fit, so Insgesamt and Eigene are out of sight. | Kept. The period chips scroll sideways, as in English; the cut chip shows there are more. |
| 11-settings-2.png | iCloud-Synchronisierung  Derzeit nicht verfügbar | low: The value wraps onto two lines beside the long label, so this row is taller than the others. | Fixed: Nicht verfügbar. |
| 64-widget-cards.png | Abrechnung 1. Nov. –… | high: The Meezan Visa row's statement period is cut off with an ellipsis in the Credit Cards widget; the end date is lost. "Abrechnung" plus two spelled-out dates doesn't fit beside the amount. | Fixed: in the widget the range has no word before it („1. Nov. – 1. Dez.“), from its own key in the widget catalog; the app keeps Abrechnung. |
| 53-ax-bills.png | Fällig am 28. / Dez. | medium: At accessibility size the due pill breaks the date between the day and the month, leaving "Dez." alone on the next line. A German reader expects "28. Dez." to stay together. | Kept. iOS's own date text at the largest size; Apple's apps wrap dates the same way, and nothing is cut. |
| 53-ax-bills.png | Abrechnung 5. / Nov. – 5. Dez. | medium: The statement period's first date is split across lines ("5." at the end of one line, "Nov." on the next). | Kept, as the row above. |
| 36-onboarding-3.png | Kartenzahlungen und Rechnungen erscheinen in der Übersicht, bevor sie fällig sind. | medium: In German "Kartenzahlung" means paying with a card at a till, not paying off the credit card's bill, so the sentence reads as if card purchases will appear before they are due. | Fixed: Kartenabrechnungen und Rechnungen erscheinen in der Übersicht, bevor sie fällig sind. |
| 39-setup-card.png | Sieh, wann ihre Abrechnung erstellt wird und wann sie fällig ist. | medium: "ihre" points back to "Kreditkarte" in the title, but at the start of a sentence it reads first as "her/their" or as a mistaken formal "Ihre", which clashes with the du register. | Fixed: Sieh, wann die Abrechnung der Karte erstellt wird … |
| 34-onboarding-1.png | Wisse, wo du stehst | medium: The imperative "Wisse" is archaic and stilted in modern German; nobody writes it in app copy. | Fixed (with pass B). |
| 40-setup-summary.png | Neue Ausgaben — Bar | low: As a summary row label, "Neue Ausgaben" with the value "Bar" doesn't say what was set; it is the default payment method, a term the glossary already has. | Kept. It mirrors the English summary (New expenses: Cash) and the switch above it, Für neue Ausgaben verwenden. |
| 42-paywall-1.png | Spare auf so viele Dinge, wie du willst, jedes mit eigenem Ziel. | low: Under the heading "Unbegrenzt viele Sparziele", "jedes mit eigenem Ziel" is circular (each goal with its own goal); the English means its own target amount. | Fixed (with pass B): Zielbetrag. |
| 42-paywall-1.png | Erfasst, wenn sie fällig sind, mit Erinnerungen und Jahressummen. | low: Starting with the bare participle "Erfasst" reads like a fragment; it isn't clear who logs what. | Fixed: Automatisch erfasst, wenn sie fällig sind, … |
| 33-new-category.png | Dieser Monat / Jeden Monat | low: The two segments mix cases (nominative "Dieser", accusative "Jeden"), so the pair reads unevenly as options. | Kept. Every month is one key, also used as an adverb (a subscription's period, a category's budget), where Jeden Monat is right. |
| 35-onboarding-2.png | welche Kategorien nah an ihrem Limit sind. | low: Categories have a budget everywhere else in the app; "Limit" is the word for a card's spending limit, so it mixes the two terms. | Fixed: … welche Kategorien ihr Budget fast erreicht haben. |
| 36-onboarding-3.png | Verpasse keine Fälligkeit | low: "Fälligkeit" as a countable thing you miss is stiff and bureaucratic for a headline. | Fixed: Verpasse keinen Zahlungstermin. |
| 32-categories.png | ausgegeben · kein / Budget | low: In every tile without a budget, "Budget" wraps alone onto its own line, splitting "kein Budget" and making the tiles uneven. | Kept, as pass C1's same finding. |
| 45-ch-home.png | Alle Kategorien | low: The floating + button sits over the "Alle Kategorien" link at this scroll position, covering its "o" ("Alle Kateg+rien"). | Not a translation issue, as pass C1's same finding. |
| 29-goal-detail.png | Noch 1.150.000 Rs. Spare 230.000 Rs pro Monat, um es bis Apr. 2027 zu erreichen. | low: The sentence period after the currency symbol makes it read as the abbreviation "Rs.", and "um es … zu erreichen" has an unclear "es" (the goal is not named in the sentence). | Fixed: Noch %1$@ offen. Spare %2$@ pro Monat, um dein Ziel bis %3$@ zu erreichen. |
| 43-paywall-2.png | $1.67/Monat · 44% sparen | low: German writes a space before the percent sign ("44 %"), as the app's own chart legend does ("100 %" on 41-insights-free), so the two screens disagree. | Kept. The badge is formatted in the store's locale (11.3); a German storefront gives „44 %“. The test store is American. |
| 63-widget-week.png | Zeigt, wie viel du diese Woche ausgegeben hast | low: This widget description has no final period, while the other two widget descriptions (Monatsübersicht, Kreditkarten) end with one. | Fixed. |
| 31-goal-form.png | Name, etwa Neues Auto oder Urlaub | low: "etwa" in a placeholder reads oddly; German placeholders use "z. B.". | Fixed: z. B., with a no-break space. |
| 54-ax-insights.png | ausge- / geben | low: At accessibility size the label inside the donut hyphenates "ausgegeben" into "ausge-geben"; correct syllable-wise but cramped for a two-word centre label. | Kept. iOS hyphenates at the right syllable at the largest size, in a ring of fixed size; nothing is cut. |

## For the human reader: the store set (138 strings, about 868 English words)

The same set as the Arabic: what a new user meets first (onboarding, the paywall, Home's headline, notifications, Siri and the Face ID prompt). A native speaker reads the German column; the back-translation column is a literal English reading of the German by an agent that never saw the English, so Ahmad can follow along. Rows marked *changed* were rewritten after the back-translation, which is then of the earlier draft and left out.

| English | German | Back-translation |
|---|---|---|
| %1$@ of your %2$@ %3$@ statement is left to pay, due on %4$@, %5$@. | Von deiner Abrechnung für %3$@ über %2$@ sind noch %1$@ offen, fällig am %4$@, %5$@. | *changed* |
| Nothing is due on %@ now. | Für %@ ist gerade nichts fällig. | *changed* |
| Says when a card’s statement is due, how much, and whether it’s paid. | Sagt, wann die Abrechnung einer Karte fällig ist, wie hoch sie ist und ob sie bezahlt ist. | Tells you when a card's statement is due, how much it is, and whether it's paid. |
| This cycle so far: %1$@. It closes on %2$@ and is due on %3$@. | Aktueller Zeitraum bisher: %1$@. Abrechnung am %2$@, fällig am %3$@. | Current period so far: %1$@. Statement on %2$@, due on %3$@. |
| You haven’t added a card to %@ yet. | Du hast in %@ noch keine Karte hinzugefügt. | *changed* |
| Your %1$@ %2$@ statement due on %3$@ is paid. | Deine Abrechnung für %2$@ über %1$@, fällig am %3$@, ist bezahlt. | *changed* |
| Your %1$@ statement of %2$@ is due on %3$@, %4$@. | Deine Abrechnung für %1$@ über %2$@ ist am %3$@ fällig, %4$@. | *changed* |
| Your %1$@ statement was due on %2$@. %3$@ is still to pay. | Deine Abrechnung für %1$@ war am %2$@ fällig. Noch offen: %3$@. | *changed* |
| Coming up | Demnächst | Coming soon |
| in %lld days | one: in %lld Tag; other: in %lld Tagen | forms: {'one': 'in %lld day', 'other': 'in %lld days'} |
| Statement %1$@ – %2$@ | Abrechnung %1$@ – %2$@ | Statement %1$@ – %2$@ |
| Which card? | Welche Karte? | Which card? |
| %@ over | %@ drüber | %@ over |
| Card Due Date | Fälligkeit der Karte | Card due date |
| Due %@ | Fällig am %@ | Due on %@ |
| Due %1$@ · %2$@ | Fällig am %1$@ · %2$@ | Due on %1$@ · %2$@ |
| %@ left | %@ übrig | %@ left |
| %@ spent | %@ ausgegeben | %@ spent |
| Day %lld | Tag %lld | Day %lld |
| This cycle so far | Aktueller Zeitraum bisher | Current period so far |
| %@ · One-time purchase | %@ · Einmalkauf | %@ · one-time purchase |
| %@, auto-renewing. Cancel anytime in App Store settings. | %@, verlängert sich automatisch. Jederzeit in den App Store-Einstellungen kündbar. | %@, renews automatically. Can be cancelled at any time in the App Store settings. |
| %@, paid once. Nothing renews. | %@, einmalige Zahlung. Keine automatische Verlängerung. | *changed* |
| %1$@/mo · save %2$@ | %1$@/Monat · %2$@ sparen | %1$@/month · save %2$@ |
| A budget for each category, every month or just this one. | Ein Budget für jede Kategorie, für jeden Monat oder nur diesen. | A budget for each category, for every month or just this one. |
| Any period's expenses and income, as a spreadsheet or a statement. | Ausgaben und Einnahmen eines beliebigen Zeitraums, als Tabelle oder Auszug. | Expenses and income for any period, as a spreadsheet or statement. |
| Before a card is due, and before its statement closes. | Vor der Fälligkeit einer Karte und vor ihrem Abrechnungstag. | Before a card's due date and before its statement day. |
| Bills and subscriptions | Rechnungen und Abos | Bills and subscriptions |
| By week and day, your pace, and income against spending. | Pro Woche und Tag, dein Tempo und Einnahmen gegenüber Ausgaben. | *changed* |
| Category budgets | Kategoriebudgets | Category budgets |
| Check your internet connection and try again. Prices and subscription terms appear once plans load. | Prüfe deine Internetverbindung und versuche es erneut. Preise und Abobedingungen erscheinen, sobald die Angebote geladen sind. | Check your internet connection and try again. Prices and subscription terms appear once the offers have loaded. |
| Export as CSV or PDF | Als CSV oder PDF exportieren | Export as CSV or PDF |
| Final details shown by App Store | Die endgültigen Details zeigt der App Store | The App Store shows the final details |
| First payment of %@, then every month until you cancel. Cancel before this date and you pay nothing. | Erste Zahlung von %@, danach monatlich bis zur Kündigung. Kündigst du vor diesem Datum, zahlst du nichts. | First payment of %@, then monthly until cancelled. If you cancel before this date, you pay nothing. |
| First payment of %@, then every year until you cancel. Cancel before this date and you pay nothing. | Erste Zahlung von %@, danach jährlich bis zur Kündigung. Kündigst du vor diesem Datum, zahlst du nichts. | First payment of %@, then yearly until cancelled. If you cancel before this date, you pay nothing. |
| Free forever: logging, history, your monthly budget, cards with due dates and mark as paid, where your money went, widgets and iCloud sync. | Für immer kostenlos: Erfassen, Verlauf, dein Monatsbudget, Karten mit Fälligkeiten und „Als bezahlt markieren“, Ausgaben nach Kategorie, Widgets und iCloud-Synchronisierung. | *changed* |
| Free trial included | Kostenloses Probeabo inklusive | Free trial included |
| Full access to Pro. Nothing to pay. | Voller Zugriff auf Pro. Du zahlst nichts. | *changed* |
| Loading plans... | Angebote werden geladen … | Loading offers … |
| Logged when they're due, with reminders and yearly totals. | Automatisch erfasst, wenn sie fällig sind, mit Erinnerungen und Jahressummen. | *changed* |
| No active subscription found to restore. | Kein aktives Abo zum Wiederherstellen gefunden. | No active subscription found to restore. |
| Nothing due today. After %1$@, you'll be charged %2$@, auto-renewing unless canceled. | Heute zahlst du nichts. %1$@ kostenlos, danach werden %2$@ berechnet, mit automatischer Verlängerung bis zur Kündigung. | *changed* |
| Nothing due today. After your free trial, you'll be charged %@, auto-renewing unless canceled. | Heute zahlst du nichts. Nach dem kostenlosen Probeabo werden %@ berechnet, mit automatischer Verlängerung bis zur Kündigung. | You pay nothing today. After the free trial, %@ will be charged, renewing automatically until you cancel. |
| Plan ahead, automate your bills and see how your spending moves. | Plane voraus, automatisiere deine Rechnungen und sieh, wie sich deine Ausgaben entwickeln. | Plan ahead, automate your bills and see how your spending develops. |
| Plan is unavailable right now. Please try again. | Dieses Angebot ist gerade nicht verfügbar. Bitte versuche es erneut. | This offer isn't available right now. Please try again. |
| Plans couldn't be loaded | Angebote konnten nicht geladen werden | Offers couldn't be loaded |
| Purchase is pending approval. | Der Kauf wartet auf Genehmigung. | The purchase is waiting for approval. |
| Review the price and terms before confirming with the App Store. | Prüfe Preis und Bedingungen, bevor du im App Store bestätigst. | Check the price and terms before you confirm in the App Store. |
| Save toward as many things as you like, each with its own target. | Spare auf so viele Dinge, wie du willst, jedes mit eigenem Zielbetrag. | *changed* |
| Spending trends | Ausgabentrends | Spending trends |
| Start your free trial | Kostenloses Probeabo starten | Start free trial |
| Subscribe anytime | Jederzeit abonnierbar | Can be subscribed to at any time |
| Subscribe to %@ | %@ abonnieren | Subscribe to %@ |
| Subscription restored successfully. | Abo erfolgreich wiederhergestellt. | Subscription restored successfully. |
| Terms of Service | Nutzungsbedingungen | Terms of Use |
| Try free for %@ | %@ kostenlos testen | Try %@ for free |
| Unlimited savings goals | Unbegrenzt viele Sparziele | Unlimited savings goals |
| What Pro adds | Das bringt Pro | What Pro gives you |
| When each card will be paid off, and what it costs in interest. | Wann jede Karte getilgt ist und was sie an Zinsen kostet. | When each card will be paid off and what it costs in interest. |
| Privacy Policy | Datenschutzerklärung | Privacy Policy |
| Restore Purchases | Käufe wiederherstellen | Restore purchases |
| Budget used. Even pace today: %@ | Budgetverbrauch. Gleichmäßiges Tempo heute: %@ | *changed* |
| Edit budget | Budget bearbeiten | Edit budget |
| Even pace today | Gleichmäßiges Tempo heute | Even pace today |
| No budget was set. | Es war kein Budget festgelegt. | No budget was set. |
| You stayed within budget. | Du bist im Budget geblieben. | You stayed within budget. |
| You went over budget. | Du hast das Budget überschritten. | You went over the budget. |
| This week | Diese Woche | This week |
| Budget used | Budgetverbrauch | *changed* |
| No budget set | Kein Budget festgelegt | No budget set |
| No budget set. | Kein Budget festgelegt. | No budget set. |
| You're spending a little fast. | Du gibst etwas zu schnell aus. | You're spending a bit too fast. |
| You've gone over this month. | Du bist diesen Monat über dem Budget. | You're over budget this month. |
| %1$lld days left · about %2$@ a day | Noch %#@days@ · etwa %2$@ pro Tag [%#@days@ = one: %arg Tag; other: %arg Tage] | %#@days@ left · about %2$@ per day |
| You're on track. | Du liegst im Plan. | You're on track. |
| Even pace | Gleichmäßiges Tempo | Even pace |
| Face ID unlocks the app when you turn on the lock in Settings. | Face ID entsperrt die App, wenn du die Sperre in den Einstellungen einschaltest. | Face ID unlocks the app when you turn on the lock in Settings. |
| How much did you spend? | Wie viel hast du ausgegeben? | How much did you spend? |
| Logs an expense from a sentence such as “1500 at McDonald’s on HBL”. | Erfasst eine Ausgabe aus einem Satz wie „15 bei McDonald’s mit Visa“. | Logs an expense from a sentence like “15 at McDonald’s with Visa”. |
| Open %@ to finish setting up first. | Öffne zuerst %@, um die Einrichtung abzuschließen. | Open %@ first to finish setting up. |
| The expense wasn’t saved. Make sure your iPhone has free storage, then try again. | Die Ausgabe wurde nicht gesichert. Achte darauf, dass dein iPhone genug freien Speicher hat, und versuche es erneut. | The expense was not saved. Make sure your iPhone has enough free storage and try again. |
| What did you spend? | Was hast du ausgegeben? | What did you spend? |
| Which category? | Welche Kategorie? | Which category? |
| Logged %1$@ · %2$@ · %3$@ | Erfasst: %1$@ · %2$@ · %3$@ | Logged: %1$@ · %2$@ · %3$@ |
| Logged %1$@ · %2$@ · %3$@ · %4$@ | Erfasst: %1$@ · %2$@ · %3$@ · %4$@ | Logged: %1$@ · %2$@ · %3$@ · %4$@ |
| Hide amounts | Beträge ausblenden | Hide amounts |
| %1$@ due in %2$lld days, on %3$@. | %1$@ ist am %3$@ fällig, in %#@days@. [%#@days@ = one: %arg Tag; other: %arg Tagen] | %1$@ is due on %3$@, in %#@days@. |
| %@ due tomorrow. | %@ ist morgen fällig. | %@ is due tomorrow. |
| Add what you spent today and stay on top of your goals. | Erfasse, was du heute ausgegeben hast, und behalte deine Ziele im Blick. | Record what you spent today and keep your goals in view. |
| Capture today’s spend before it fades. Your insights stay sharp. | Halte die heutigen Ausgaben fest, solange du sie noch weißt. So bleibt deine Auswertung genau. | Record today's spending while you still remember it. That keeps your analysis accurate. |
| Daily money moment | Täglicher Kassensturz | Daily cash check |
| Keep the streak alive | Bleib dran | Stick with it |
| Log today’s expenses in 20 seconds. Keep your budget honest. | Erfasse die heutigen Ausgaben in 20 Sekunden. So bleibt dein Budget realistisch. | *changed* |
| Log today’s expenses so your trends stay accurate. | Erfasse die heutigen Ausgaben, damit deine Trends genau bleiben. | Log today's expenses so your trends stay accurate. |
| Open %@ and drop today’s expenses. Future you will thank you. | Öffne %@ und trag die heutigen Ausgaben ein. Dein zukünftiges Ich wird es dir danken. | Open %@ and enter today's expenses. Your future self will thank you. |
| Quick money check‑in | Kurzer Kassensturz | Quick money check |
| Spending snapshot | Ausgaben im Überblick | Spending at a glance |
| Statement closes tomorrow: %@ this cycle. | Abrechnung morgen: %@ in diesem Zeitraum. | Statement tomorrow: %@ in this period. |
| Tiny habit, big clarity | Kleine Gewohnheit, großer Überblick | Small habit, big overview |
| Card alerts | Kartenhinweise | Card notices |
| Starts %@ | Ab %@ | From %@ |
| Card Alerts | Kartenhinweise | Card notices |
| Add a credit card | Kreditkarte hinzufügen | Add credit card |
| Here’s what you set up. You can change any of it later. | Das hast du eingerichtet. Du kannst alles später ändern. | This is what you've set up. You can change everything later. |
| Not set | Nicht festgelegt | Not set |
| See when its statement closes and when it’s due. You can add more on Bills & Cards. | Sieh, wann die Abrechnung der Karte erstellt wird und wann sie fällig ist. Weitere Karten fügst du im Tab „Rechnungen“ hinzu. | *changed* |
| Start tracking | Loslegen | Get started |
| Statement on day %1$lld, due on day %2$lld. | Abrechnung am %1$lld., fällig am %2$lld. | Statement on the %1$lld, due on the %2$lld |
| Use for new expenses | Für neue Ausgaben verwenden | Use for new expenses |
| Your plan is ready | Dein Plan steht | Your plan is set |
| Card payments and bills show up on Home before they’re due. | Kartenabrechnungen und Rechnungen erscheinen in der Übersicht, bevor sie fällig sind. | *changed* |
| Every category at a glance | Alle Kategorien auf einen Blick | All categories at a glance |
| Everyday card | Alltagskarte | Everyday card |
| Know where you stand | Immer wissen, wo du stehst | *changed* |
| Never miss a due date | Verpasse keinen Zahlungstermin | *changed* |
| See what’s left this month, and whether you’re spending faster than an even pace. | Sieh, was diesen Monat übrig ist und ob du schneller ausgibst als im gleichmäßigen Tempo. | See what's left this month and whether you're spending faster than at an even pace. |
| See where the money goes, and which categories are close to their limit. | Sieh, wohin das Geld geht und welche Kategorien ihr Budget fast erreicht haben. | *changed* |
| Choose another currency | Andere Währung auswählen | Choose another currency |
| Every amount in the app is shown in it. You can change it later in Settings. | Alle Beträge in der App werden in dieser Währung angezeigt. Du kannst sie später in den Einstellungen ändern. | *changed* |
| It’s your budget for every month. You can change it any time from Home. | Das ist dein Budget für jeden Monat. Du kannst es jederzeit in der Übersicht ändern. | This is your budget for every month. You can change it anytime in the Overview. |
| What do you want to spend each month? | Wie viel willst du pro Monat ausgeben? | How much do you want to spend per month? |
| Which currency do you use? | Welche Währung nutzt du? | Which currency do you use? |
| Get started | Los geht’s | Let's go |
| %1$lld days left, about %2$@ a day. | Noch %#@days@, etwa %2$@ pro Tag. [%#@days@ = one: %arg Tag; other: %arg Tage] | %#@days@ left, about %2$@ per day. |
| Last day of the month. | Letzter Tag des Monats. | Last day of the month. |
| No budget is set. You’ve spent %@ this month. | Es ist kein Budget festgelegt. Du hast diesen Monat %@ ausgegeben. | No budget is set. You've spent %@ this month. |
| Says how much of this month’s budget is left. | Sagt, wie viel vom Budget dieses Monats übrig ist. | Tells you how much of this month's budget is left. |
| Says how much you’ve spent this month. | Sagt, wie viel du diesen Monat ausgegeben hast. | Tells you how much you've spent this month. |
| You’ve spent %@ this month. | Du hast diesen Monat %@ ausgegeben. | You spent %@ this month. |
| %lld days left | one: Noch %lld Tag; other: Noch %lld Tage | forms: {'one': '%lld more day', 'other': '%lld more days'} |
| This month | Dieser Monat | This month |
| Last day of the month | Letzter Tag des Monats | Last day of the month |
| You’re %1$@ over your %2$@ budget. | Du bist %1$@ über deinem Budget von %2$@. | You are %1$@ over your budget of %2$@. |
| over your %@ budget | über deinem Budget von %@ | over your budget of %@ |
| %1$@ left of %2$@. %3$@ | %1$@ von %2$@ übrig. %3$@ | %1$@ of %2$@ left. %3$@ |
| left of %@ | übrig von %@ | left of %@ |
| %lld days left. | one: Noch %lld Tag.; other: Noch %lld Tage. | forms: {'one': '%lld day left.', 'other': '%lld days left.'} |
| No budget | Kein Budget | No budget |

## Questions for the human reader

1. The Siri phrases („Ausgabe in SpendWise erfassen“, „Wie viel habe ich diesen Monat in SpendWise ausgegeben“ and the others): would you say them this way?
2. Nebenkosten for Utilities (electricity, water, heating, internet): does it read as those, or only as a tenant's service charges?
3. The Lock Screen widget's name, Diesen Monat übrig: natural as a name, or would you call it something else?
4. Anything in the store set that reads as translated rather than written in German.
