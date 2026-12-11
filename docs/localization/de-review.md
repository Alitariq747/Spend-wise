# German review (11.5c)

The record of 11.5c (D50), as `ar-review.md` is for Arabic: every string an agent pass flagged, and what was done with it. The passes were run by fresh agents that never saw the drafting: **A** a blind back-translation of all 672 unique German strings (three agents, German only, no English), **A′** a comparison of those back-translations with the English (no German), **B** four reviewers with the English, the German, each key's comment and Swift files, the glossary and a checklist (du, Apple's wording, case and agreement with what is substituted, hyphens, plurals, Siri phrases, length), and **C** two reviewers of 54 screenshots of the app in German (`de_DE` at Large and the largest accessibility size, `de_CH`, onboarding, the paywall, and the three Home Screen widgets with the simulator in German).

Passes A′ and B flagged 60 findings on 58 strings; 45 were fixed and 15 kept with a reason. Pass C flagged 39; 23 were fixed, 14 kept with a reason, and 2 are not about the translation. Every German string stayed Needs Review until 11.5d, when a second model's review (pass D) and a last screenshot pass (E) were applied and `catalog.py approve de` marked them Translated. The questions at the end are still for a native reader.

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

## Findings from pass D (second model, 11.5d)

**D** is a second model (Codex, D51) reading every German string with its English, comment and Swift files, the glossary and this record, with no screenshots: the store set as a native reader, then every string, then the process. Numbers are rows of `catalog.py dump de` (2026-12-10). It flagged 38 findings on 36 strings; 36 were fixed (5 in Claude’s own wording) and 2 kept. Two earlier keeps were reopened with a new reason and fixed: Custom (168: the chip sits under Zeitraum, so a bare Eigene has the wrong ending) and the backdated bill preview (319: „vom … bis … werden … erfasst“ read as logging on those past dates).

One finding (Arabic 356, 537, 641) changed the English: Restore Purchases also brings back Lifetime, so its messages no longer say subscription. The paywall's and Settings' successes are one key, "Your purchases were restored." (Deine Käufe wurden wiederhergestellt.), and the paywall's "nothing found" reuses Settings' "No active purchases were found to restore."

| # | English | Flag | Outcome |
|---|---|---|---|
| 5 | %1$@ due in %2$lld days, on %3$@. | D low: The notification inserts an amount as the subject, which gives „50 Euro ist … fällig“. The earlier decision protected the abbreviated date at the end. Putting the amount last also keeps the date inside the sentence and works for one or many euros. | Fixed: In %#@days@ (am %3$@) fällig: %1$@. [%#@days@ = one: %arg Tag; other: %arg Tagen] |
| 6 | %@ due tomorrow. | D low: The one-day notification uses the same amount slot as #5. „50 Euro ist morgen fällig“ sounds wrong when read aloud. A due-date label works at every amount. | Fixed: Morgen fällig: %@. |
| 11 | %@ more assigned than your budget | D low: A budget does not idiomatically ‘have’ an amount in this comparison. CategoryGrid shows how far the assigned total exceeds the available budget. | Fixed: %@ mehr verteilt, als dein Budget hergibt. Hergibt keeps "than your budget", which Codex's „zu viel verteilt“ drops. |
| 15 | %1$@ of your %2$@ %3$@ statement is left to pay, due on %4$@, %5$@. | D medium: Siri can speak a remaining balance of exactly one euro. „Sind noch ein Euro offen“ fails even though the earlier edit fixed the card name. Making Restbetrag the subject works for any amount. | Fixed: Deine Abrechnung für %3$@ beträgt %2$@. Der Restbetrag von %1$@ ist am %4$@ fällig, also %5$@. |
| 28 | %@, auto-renewing. Cancel anytime in App Store settings. | D medium: The slot is a price per period. Read aloud, „2,99 €/Monat, verlängert sich automatisch“ makes the price sound like the thing that renews. Name the subscription in the purchase disclosure. | Fixed: %@. Dein Abo verlängert sich automatisch. Du kannst es jederzeit in den Einstellungen für den App Store kündigen. |
| 45 | 1 week and 1 day before | D medium: „1 Woche und 1 Tag vorher“ is normally read as a single lead time of eight days. CardAlertPlan schedules two alerts, seven days and one day before the due date. | Fixed: 1 Woche vorher und am Vortag |
| 46 | 3 days and 1 day before | D medium: The paired reminder option should be just as explicit as the week option. CardAlertPlan schedules two separate alerts, three days before the due date and again the day before. | Fixed: 3 Tage vorher und am Vortag |
| 96 | Before a card is due, and before its statement closes. | D medium: „Fälligkeit einer Karte“ can suggest that the card itself expires. CardAlertPlan warns about two events, the statement closing and the payment falling due. | Fixed, as a phrase like the paywall's other lines rather than Codex's sentence: Vor der Fälligkeit der Abrechnung und vor dem Abrechnungstag. |
| 108 | Budget used. Even pace today: %@ | D medium: HomeHeadline inserts a cumulative percentage here and the bar separately announces the actual percentage spent. „Gleichmäßiges Tempo heute“ sounds like a rate for today. A listener needs to know what the first percentage measures. | Fixed, shorter for VoiceOver than Codex's wording: Budgetverbrauch. Bei gleichmäßigem Tempo wären heute %@ verbraucht. |
| 115 | By week and day, your pace, and income against spending. | D medium: Under Ausgabentrends, „Pro Woche und Tag, dein Tempo“ leaves the first two time units dangling and never says what the pace measures. Name the things the buyer can compare. | Fixed: Deine Ausgaben pro Woche und pro Tag, dein Ausgabentempo und der Vergleich von Einnahmen und Ausgaben. |
| 118 | Capture today’s spend before it fades. Your insights stay sharp. | D low: „Die Ausgaben noch wissen“ is a literal way to describe remembering purchases. The reminder reads more naturally if it asks what the user spent while the purchases are fresh in mind. | Fixed: Trag ein, was du heute ausgegeben hast, solange du dich noch gut daran erinnerst. So bleibt deine Auswertung genau. |
| 122 | Card Due Date | D medium: As a standalone Shortcuts title, „Fälligkeit der Karte“ leaves open whether this action reports the card’s expiry. CardDueIntent gives the payment date of its statement. | Fixed: Fälligkeit der Kartenabrechnung |
| 168 | Custom | D low: ExportSheet places this chip under „Zeitraum“. The implicit noun is masculine, so „Eigene“ has the wrong ending. The earlier count of Apple uses does not establish agreement with this heading. | Fixed: Frei wählen |
| 283 | Includes %@ left on part-paid statements. | D low: „Enthält 25 € Rest“ is an awkward amount–noun combination in the payoff plan. The displayed figure already includes this outstanding balance. A label can express that without agreement with a number. | Fixed: Darin enthalten ist ein Restbetrag von %@ aus teilweise bezahlten Abrechnungen. |
| 319 | Logs %1$lld entries, from %2$@ to %3$@. | D medium: The earlier review established that the auxiliary is present. In RecurringRuleForm the user saves today and gets backdated entries immediately. „Vom … bis … werden … erfasst“ instead sounds like a schedule for doing the logging during those past dates. | Fixed, reordered so the sentence doesn't end on an abbreviated date (11.5b): Für den Zeitraum vom %2$@ bis zum %3$@ %#@entries@ beim Sichern nachgetragen. [%#@entries@ = one: wird %arg Eintrag; other: werden %arg Einträge] |
| 353 | Next %@ | D low: On the recurring-rule row the German can read „Monatlich · Nächste: 5. Dez.“. There is no visible feminine noun to complete „Nächste“. Naming the date works for salary and subscription rows alike. | Fixed: Am %@. Codex's Nächster Termin: %@ was cut off beside the amount in the screenshot pass („Monatlich · Nächster Termin: 31…“); Am %@ names the date, as Heute and Morgen do in the same place. |
| 372 | Nothing due today. After %1$@, you'll be charged %2$@, auto-renewing unless canceled. | D low: The trial duration now stands in the right case, but „werden … berechnet, mit automatischer Verlängerung“ attaches renewal to a charge. Give the subscription its own sentence so the renewal terms can be read aloud. | Fixed: Heute zahlst du nichts. Du testest %1$@ kostenlos. Danach zahlst du %2$@. Dein Abo verlängert sich automatisch, bis du kündigst. |
| 373 | Nothing due today. After your free trial, you'll be charged %@, auto-renewing unless canceled. | D low: The duration-free purchase disclosure has the same dangling „mit automatischer Verlängerung“ after the price. A subject and verb make clear what renews. | Fixed: Heute zahlst du nichts. Nach dem kostenlosen Probeabo zahlst du %@. Dein Abo verlängert sich automatisch, bis du kündigst. |
| 422 | Plan ahead, automate your bills and see how your spending moves. | D high: On the Pro paywall, „automatisiere deine Rechnungen“ can sound like an offer to issue or pay bills automatically. RecurringEntries creates expense entries when bills fall due. Say which step the customer is buying. | Fixed: Plane voraus, lass wiederkehrende Rechnungen automatisch erfassen und sieh, wie sich deine Ausgaben entwickeln. |
| 446 | Require Face ID | D low: The settings switch uses an ordinary space inside Face ID, while the permission prompt and glossary rule 11 keep the name together. The wording itself matches the system. | Fixed: Face ID anfordern |
| 448 | Require Touch ID | D low: The space inside Touch ID on this settings switch is breakable. Apply the same name-spacing rule as for Face ID. | Fixed: Touch ID anfordern |
| 484 | See what’s left this month, and whether you’re spending faster than an even pace. | D medium: „Schneller ausgibst als im gleichmäßigen Tempo“ leaves out what is being spent and gives no reference for ‘faster’. BudgetPace compares spending to date with the share of the monthly budget for the elapsed days. | Fixed: Du siehst, wie viel diesen Monat übrig ist und ob du dein Monatsbudget zu schnell aufbrauchst. |
| 486 | See when this card will be paid off, and what it costs in interest. | D medium: German tilgt a debt or balance. „Diese Karte getilgt“ makes the card itself sound like the debt. The payoff projection is about its outstanding amount. | Fixed: Sieh dir an, wann der offene Betrag auf dieser Karte getilgt ist und wie viel du bis dahin an Zinsen zahlst. |
| 489 | See your spending by week and day, your pace against your budget, and income against spending, with Pro. | D medium: „Dein Tempo gegenüber dem Budget“ compares a speed with an amount. The chart actually compares cumulative spending with a line that distributes the budget evenly across the month. | Fixed: Mit Pro siehst du deine Ausgaben pro Woche und pro Tag. Du erfährst, ob du mit deinem Monatsbudget im Plan liegst, und kannst Einnahmen und Ausgaben vergleichen. |
| 564 | The money recorded in it goes too. Your spending doesn't change. | D medium: In a deletion confirmation, „Das … Geld wird ebenfalls entfernt“ makes the money itself the object being removed. The app deletes this goal’s contribution records, including withdrawals. | Fixed: Auch die für dieses Sparziel erfassten Einzahlungen und Abhebungen werden gelöscht. Deine Ausgaben ändern sich nicht. |
| 566 | This cycle so far | D low: The earlier decision kept one caption across the app and widget. The widget has a one-line constraint (#712), and CCView also reads this label straight after the amount in VoiceOver. „Laufender Zeitraum“ works in both places and distinguishes the open cycle from a closed date range. | Fixed: Laufender Zeitraum |
| 567 | This cycle so far: %1$@. It closes on %2$@ and is due on %3$@. | D medium: In the spoken answer, „Aktueller Zeitraum bisher: 80 €“ never identifies the amount as spending. Unlike the tile considered in pass C, Siri has no adjacent visual figure or heading. CardDueIntent supplies spending in the open cycle. | Fixed: Im laufenden Abrechnungszeitraum hast du bisher %1$@ ausgegeben. Die Abrechnung wird am %2$@ erstellt und ist am %3$@ fällig. |
| 570 | This permanently removes your expenses, income, categories, budgets, cards, bills and savings goals from this device — and from your other devices once iCloud finishes syncing. Your currency, appearance, and reminder preferences are kept. This can't be undone. | D high: The delete-all confirmation promises that reminders survive. DataWipe deletes recurring rules, including their bill reminders. The user keeps the reminder preferences, a narrower assurance that matters before confirming deletion. | Fixed: Damit werden deine Ausgaben, Einnahmen, Kategorien, Budgets, Karten, Rechnungen und Sparziele endgültig von diesem Gerät entfernt – und von deinen anderen Geräten, sobald iCloud synchronisiert hat. Deine Einstellungen für Währung, Erscheinungsbild und Erinnerungen bleiben erhalten. Dieser Vorgang kann nicht widerrufen werden. |
| 595 | Unlock to see your spending. | D low: „Entsperre“ is missing its object in this authentication prompt. Naming the app also distinguishes the app lock from unlocking the iPhone. | Fixed: Entsperre die App, um deine Ausgaben zu sehen. |
| 605 | What you owed before your statements in the app. Part-paid statements are added for you. | D medium: The payoff explanation says partially paid statements are added, which can suggest adding their entire original amounts. PayoffPlanSheet adds only the unpaid balances. The distinction tells the user how much to enter manually. | Fixed: Gib den Betrag an, der schon offen war, bevor du die Karte in der App erfasst hast. Restbeträge aus teilweise bezahlten Abrechnungen werden automatisch hinzugerechnet. |
| 606 | When each card will be paid off, and what it costs in interest. | D medium: „Jede Karte getilgt“ describes paying off a card as an object. In the paywall’s Tilgungsplan description, the thing being repaid is the outstanding balance on each card. | Fixed: Wann der offene Betrag auf jeder Karte getilgt ist und wie viel du bis dahin an Zinsen zahlst. |
| 607 | When is ${card} due? | D low: The Shortcuts action summary uses a freely named card as the thing that is due. With „Reisekonto“ as the name, „Wann ist Reisekonto fällig?“ gives no clue that the answer concerns a statement payment. | Fixed: Wann ist die Abrechnung für ${card} fällig? |
| 627 | You're spending a little fast. | D low: In this standalone budget headline, „Du gibst etwas zu schnell aus“ leaves ausgeben without an object. Name the budget to make clear that the concern is how fast it is being used. | Kept. Ausgeben without an object is everyday German (Du gibst zu viel aus), and the headline sits under the month's budget. |
| 712 | This cycle so far | D low: Pass C kept the shared wording on the card tile. The widget’s open-period caption has a different constraint: CreditCardsWidget uses one line beside a variable-width amount. The earlier screenshot finding concerned the closed range. This shorter caption names the open period without the trailing „bisher“. | Fixed: Laufender Zeitraum |
| 714 | Week's budget used | D high: WeeklySpentWidget uses this VoiceOver label even at 30% of the week’s budget. „Wochenbudget verbraucht“ announces that the whole budget has been used, just before ProgressBar reads the actual percentage. | Fixed with the noun pass B chose for Budgetverbrauch (11.5c): Verbrauch des Wochenbudgets |
| 718 | You're spending a little fast. | D low: In this standalone budget headline, „Du gibst etwas zu schnell aus“ leaves ausgeben without an object. Name the budget to make clear that the concern is how fast it is being used. | Kept, as 627 (the same headline in Month Overview). |
| 726 | How much budget is left in ${applicationName} | D low: „SpendWise-Budget übrig“ sounds like search keywords. Keep the two questions and give the short alternative a verb a user could actually say. | Fixed: Wie viel Budget ist in ${applicationName} übrig / Wie viel ist von meinem ${applicationName}-Budget übrig / Was bleibt mir in ${applicationName} noch übrig |
| 729 | When is my ${card} due in ${applicationName} | D medium: „Meine ${card}“ forces a feminine possessive onto any saved name, including „Urlaubskonto“. Some phrases also sound like questions about card expiry. Asking about the Abrechnung works with the actual name and the action’s reply. | Fixed: Wann ist die Abrechnung für ${card} in ${applicationName} fällig / Wann muss ich die Abrechnung für ${card} in ${applicationName} bezahlen / Wann ist meine Kartenabrechnung in ${applicationName} fällig / Wann muss ich laut ${applicationName} meine Kartenabrechnung bezahlen |

### Pass D: the process

- **Format arguments.** Done in `catalog.py check`: arguments are compared as (number, type) with repeats kept, a substitution takes its number and type from its declaration and an undeclared one never matches, every substitution must be used, and every plural form shows its count except zero, one and two, which may spell it.
- **Siri and typography.** Done: Siri phrases get every typography check (quotes, du, no-break names), and a card's phrases must keep one with `${card}` and one without, as the English does. No-break spaces in Face ID, Touch ID, iOS 17 and iOS 26 are now checked (glossary rule 11); 446 and 448 had ordinary ones.
- **Width.** Done: `check` stops with an error when the measurement fails or measures fewer strings than it was given, instead of skipping every width flag. "This cycle so far" is now Laufender Zeitraum, and the widget's caption is looked at in the screenshot pass.
- **Fixtures read aloud** (1 €, a named card, both day forms). Not a script: glossary rule 14 now keeps an amount out of a sentence's subject, which is what made „1 € sind noch offen“ fail, and the screenshot pass and the reader's questions cover the rest.
- **Glossary.** Added rule 14 (an amount is never the subject), rule 15 (a card names the account, an Abrechnung is fällig, an offener Betrag is getilgt), Verbrauch des Wochenbudgets, and a "Settled in 11.5d" list (Custom, purchase terms, bills on the paywall, restore messages). Diesen Monat übrig stays the widget's name; Nebenkosten stays a question for the reader.
- **Delete all data.** 570 said reminders are kept; it now says the reminder settings are, as the English does, since bill reminders go with their bills.

## Findings from pass E (screenshots after pass D)

**E** is a fresh agent reviewing 36 screenshots of the app with pass D's fixes in (`de_DE` at Large and the largest accessibility size, `de_CH`, onboarding, the paywall with Pro off, the bill form's backdated line, the Delete all data and goal delete confirmations, Export's Frei wählen, and the Home Screen widgets). Before it, Claude's own pass over the screenshots found one: Codex's Nächster Termin: %@ was cut off in the bill row and is now Am %@ (row 353 above). E flagged 6: 3 fixed, 3 kept.

| Screen | Text | Flag | Outcome |
|---|---|---|---|
| de-53-ax-bills.png | Fällig am 28. / Dez. | medium: At accessibility size the due pill breaks the date between the day and the month, leaving "Dez." alone on the second line; a German reader sees "28." and "Dez." as one unit. | Kept. The date comes from iOS's formatter and wraps only at the largest accessibility size, inside a pill that never cuts it; a no-break space would mean changing how every date is formatted, in every language. |
| de-53-ax-bills.png | Abrechnung 5. / Nov. – 5. Dez. | low: The statement range wraps between "5." and "Nov.", splitting the first date across lines (same on de-53b: "Abrechnung 1. / Nov. – 1. Dez."). | Kept, as the pill above: iOS's date range at the largest size, nothing cut. |
| de-27-bill-form.png | … werden 2 / Einträge beim Sichern nachgetragen. | low: The count sits at the end of one line and its noun starts the next, which reads badly in a short hint. | Fixed: a no-break space between the count and its noun in both forms (wird %arg Eintrag, werden %arg Einträge). |
| de-27-bill-form.png | Name, etwa Miete oder Netflix | low: "etwa" here means "for example", but the glossary sets "z. B." for that, and Home uses "etwa" for "about" (etwa 6.812 Rs pro Tag), so the same word carries two meanings. | Fixed: Name, z. B. Miete oder Netflix, with a no-break space, as the glossary and the goal form (pass C) write it. |
| de-42-paywall-1.png | $1.67/Monat · 44% sparen | low: German writes a space before the percent sign, as Insights does ("100 %"); the paywall's "44%" is inconsistent with it (also on de-43 and de-44). | Kept, as in pass C: the badge is formatted in the store's locale (11.3), and a German storefront gives „44 %“. The test store is American. |
| de-37-setup-currency.png | Welche Währung nutzt / du? | low: The large title leaves "du?" alone on its second line, a widow that looks unbalanced on the setup screen. | Fixed: a no-break space in „nutzt du?“, so the title breaks as „Welche Währung / nutzt du?“. |

## For the human reader: the store set (138 strings, about 868 English words)

The same set as the Arabic: what a new user meets first (onboarding, the paywall, Home's headline, notifications, Siri and the Face ID prompt). A native speaker reads the German column; the back-translation column is a literal English reading of the German by an agent that never saw the English, so Ahmad can follow along. Rows marked *changed* were rewritten after the back-translation, which is then of the earlier draft and left out.

| English | German | Back-translation |
|---|---|---|
| %1$@ of your %2$@ %3$@ statement is left to pay, due on %4$@, %5$@. | Deine Abrechnung für %3$@ beträgt %2$@. Der Restbetrag von %1$@ ist am %4$@ fällig, also %5$@. | *changed* |
| Nothing is due on %@ now. | Für %@ ist gerade nichts fällig. | *changed* |
| Says when a card’s statement is due, how much, and whether it’s paid. | Sagt, wann die Abrechnung einer Karte fällig ist, wie hoch sie ist und ob sie bezahlt ist. | Tells you when a card's statement is due, how much it is, and whether it's paid. |
| This cycle so far: %1$@. It closes on %2$@ and is due on %3$@. | Im laufenden Abrechnungszeitraum hast du bisher %1$@ ausgegeben. Die Abrechnung wird am %2$@ erstellt und ist am %3$@ fällig. | *changed* |
| You haven’t added a card to %@ yet. | Du hast in %@ noch keine Karte hinzugefügt. | *changed* |
| Your %1$@ %2$@ statement due on %3$@ is paid. | Deine Abrechnung für %2$@ über %1$@, fällig am %3$@, ist bezahlt. | *changed* |
| Your %1$@ statement of %2$@ is due on %3$@, %4$@. | Deine Abrechnung für %1$@ über %2$@ ist am %3$@ fällig, %4$@. | *changed* |
| Your %1$@ statement was due on %2$@. %3$@ is still to pay. | Deine Abrechnung für %1$@ war am %2$@ fällig. Noch offen: %3$@. | *changed* |
| Coming up | Demnächst | Coming soon |
| in %lld days | one: in %lld Tag; other: in %lld Tagen | forms: {'one': 'in %lld day', 'other': 'in %lld days'} |
| Statement %1$@ – %2$@ | Abrechnung %1$@ – %2$@ | Statement %1$@ – %2$@ |
| Which card? | Welche Karte? | Which card? |
| %@ over | %@ drüber | %@ over |
| Card Due Date | Fälligkeit der Kartenabrechnung | *changed* |
| Due %@ | Fällig am %@ | Due on %@ |
| Due %1$@ · %2$@ | Fällig am %1$@ · %2$@ | Due on %1$@ · %2$@ |
| %@ left | %@ übrig | %@ left |
| %@ spent | %@ ausgegeben | %@ spent |
| Day %lld | Tag %lld | Day %lld |
| This cycle so far | Laufender Zeitraum | *changed* |
| %@ · One-time purchase | %@ · Einmalkauf | %@ · one-time purchase |
| %@, auto-renewing. Cancel anytime in App Store settings. | %@. Dein Abo verlängert sich automatisch. Du kannst es jederzeit in den Einstellungen für den App Store kündigen. | *changed* |
| %@, paid once. Nothing renews. | %@, einmalige Zahlung. Keine automatische Verlängerung. | *changed* |
| %1$@/mo · save %2$@ | %1$@/Monat · %2$@ sparen | %1$@/month · save %2$@ |
| A budget for each category, every month or just this one. | Ein Budget für jede Kategorie, für jeden Monat oder nur diesen. | A budget for each category, for every month or just this one. |
| Any period's expenses and income, as a spreadsheet or a statement. | Ausgaben und Einnahmen eines beliebigen Zeitraums, als Tabelle oder Auszug. | Expenses and income for any period, as a spreadsheet or statement. |
| Before a card is due, and before its statement closes. | Vor der Fälligkeit der Abrechnung und vor dem Abrechnungstag. | *changed* |
| Bills and subscriptions | Rechnungen und Abos | Bills and subscriptions |
| By week and day, your pace, and income against spending. | Deine Ausgaben pro Woche und pro Tag, dein Ausgabentempo und der Vergleich von Einnahmen und Ausgaben. | *changed* |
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
| No active purchases were found to restore. | Es wurden keine aktiven Käufe zum Wiederherstellen gefunden. | *changed* |
| Nothing due today. After %1$@, you'll be charged %2$@, auto-renewing unless canceled. | Heute zahlst du nichts. Du testest %1$@ kostenlos. Danach zahlst du %2$@. Dein Abo verlängert sich automatisch, bis du kündigst. | *changed* |
| Nothing due today. After your free trial, you'll be charged %@, auto-renewing unless canceled. | Heute zahlst du nichts. Nach dem kostenlosen Probeabo zahlst du %@. Dein Abo verlängert sich automatisch, bis du kündigst. | *changed* |
| Plan ahead, automate your bills and see how your spending moves. | Plane voraus, lass wiederkehrende Rechnungen automatisch erfassen und sieh, wie sich deine Ausgaben entwickeln. | *changed* |
| Plan is unavailable right now. Please try again. | Dieses Angebot ist gerade nicht verfügbar. Bitte versuche es erneut. | This offer isn't available right now. Please try again. |
| Plans couldn't be loaded | Angebote konnten nicht geladen werden | Offers couldn't be loaded |
| Purchase is pending approval. | Der Kauf wartet auf Genehmigung. | The purchase is waiting for approval. |
| Review the price and terms before confirming with the App Store. | Prüfe Preis und Bedingungen, bevor du im App Store bestätigst. | Check the price and terms before you confirm in the App Store. |
| Save toward as many things as you like, each with its own target. | Spare auf so viele Dinge, wie du willst, jedes mit eigenem Zielbetrag. | *changed* |
| Spending trends | Ausgabentrends | Spending trends |
| Start your free trial | Kostenloses Probeabo starten | Start free trial |
| Subscribe anytime | Jederzeit abonnierbar | Can be subscribed to at any time |
| Subscribe to %@ | %@ abonnieren | Subscribe to %@ |
| Your purchases were restored. | Deine Käufe wurden wiederhergestellt. | *changed* |
| Terms of Service | Nutzungsbedingungen | Terms of Use |
| Try free for %@ | %@ kostenlos testen | Try %@ for free |
| Unlimited savings goals | Unbegrenzt viele Sparziele | Unlimited savings goals |
| What Pro adds | Das bringt Pro | What Pro gives you |
| When each card will be paid off, and what it costs in interest. | Wann der offene Betrag auf jeder Karte getilgt ist und wie viel du bis dahin an Zinsen zahlst. | *changed* |
| Privacy Policy | Datenschutzerklärung | Privacy Policy |
| Restore Purchases | Käufe wiederherstellen | Restore purchases |
| Budget used. Even pace today: %@ | Budgetverbrauch. Bei gleichmäßigem Tempo wären heute %@ verbraucht. | *changed* |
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
| %1$@ due in %2$lld days, on %3$@. | In %#@days@ (am %3$@) fällig: %1$@. [%#@days@ = one: %arg Tag; other: %arg Tagen] | *changed* |
| %@ due tomorrow. | Morgen fällig: %@. | *changed* |
| Add what you spent today and stay on top of your goals. | Erfasse, was du heute ausgegeben hast, und behalte deine Ziele im Blick. | Record what you spent today and keep your goals in view. |
| Capture today’s spend before it fades. Your insights stay sharp. | Trag ein, was du heute ausgegeben hast, solange du dich noch gut daran erinnerst. So bleibt deine Auswertung genau. | *changed* |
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
| See what’s left this month, and whether you’re spending faster than an even pace. | Du siehst, wie viel diesen Monat übrig ist und ob du dein Monatsbudget zu schnell aufbrauchst. | *changed* |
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
5. Siri's replies with 1 € in them („Der Restbetrag von 1,00 € ist …“) and the card phrases („Wann ist die Abrechnung für Visa in SpendWise fällig“): do they sound right aloud? (11.5d)
