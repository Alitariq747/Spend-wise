# German glossary and style rules

Step 11.5a (D50). Every German string in the app follows this file. The draft (11.5b) uses these words and no synonyms, and the review (11.5c) checks against it. A change here is a change everywhere: update the catalogs with it.

**Register.** Standard German for Germany, Austria and Switzerland (ß as in Germany), as short as Apple's own UI text. The user is "du", as in Apple's German: iOS 26.5's German strings use du forms about 40,000 times and Sie about 350.

**Source column.** *Apple* means iOS 26.5's own German uses this word for the same English, with the app or framework it comes from (looked up with `docs/localization/apple_terms.py de`). *Ours* means Apple has no match, or its word is wrong here, so the word is our choice, with the reason.

## Money

| English | German | Source | Notes |
|---|---|---|---|
| Expense / expenses | Ausgabe / Ausgaben | Apple (PassKit: "your recurring expenses" deine wiederkehrenden Ausgaben) | "Add expense" Ausgabe hinzufügen. The Expense / Income switch: Ausgabe / Einnahme. |
| Entries (expenses and income together) | Eintrag / Einträge | Ours | Apple's Transaktionen is bank wording; the app counts its own entries. "3 entries" 3 Einträge. |
| Log (an expense) | erfassen | Ours | The usual verb in German finance apps; Siri's action is Ausgabe erfassen. |
| Spending | Ausgaben | Apple (PassKit) | "Spending by category" Ausgaben nach Kategorie. |
| Spent | ausgegeben | Ours | "You've spent %@" Du hast %@ ausgegeben. As a label beside a figure: Ausgegeben. |
| Income | Einnahmen / Einnahme | Ours | Apple's FinanceKit has Einkünfte, which reads as tax wording. Einnahmen und Ausgaben is the household-book pair. Regular income: regelmäßige Einnahme. A month's total (Home, Insights, the PDF) is Einnahmen, its own key `figure.income` (11.5c); the switch and History's rows say Einnahme. |
| Budget | Budget | Apple (Shortcuts example) | Monthly budget: Monatsbudget. |
| Left (remaining) | übrig / verbleibend | Apple (Workout: Verbleiben) | Beside an amount: %@ übrig. "Left of %@": übrig von %@. |
| Over (budget, limit) | über | Ours | "Over budget" Budget überschritten, except the Lock Screen widget's title, Über dem Budget, for room (11.5c); "%@ over" %@ drüber. "Budget used" (a bar's label) is Budgetverbrauch, never verbraucht, which says it is used up (11.5c); "Week's budget used" Verbrauch des Wochenbudgets (11.5d). |
| On track | im Plan | Ours | The headline "You're on track." Du liegst im Plan. |
| Spending pace / even pace | Ausgabentempo / gleichmäßiges Tempo | Ours | |
| Net | Saldo | Ours | Income less spending. Apple's Saldo is a card's balance, which the app never names. |
| Amount | Betrag | Apple (ContentKit) | |
| Total | Gesamt | Apple (FinanceKit) | |
| Merchant | Händler | Apple (ContentKit) | |
| Note | Notiz | Apple | |
| Cash | Bar / Bargeld | Apple (PassKit) | As a payment method: Bar; in a sentence: bar bezahlt. Siri already reads bar, Bargeld. |
| Payment method / default payment | Zahlungsmethode / Standardzahlungsmethode | Apple (PassKit) | |
| Currency | Währung | Apple (Calculator) | |

## Cards and bills

| English | German | Source | Notes |
|---|---|---|---|
| Card / cards | Karte / Karten | Apple (PassKit) | |
| Credit card | Kreditkarte | Apple | |
| Statement | Abrechnung | Apple (Wallet: Abrechnungen) | Statement day: Abrechnungstag; statement date: Abrechnungsdatum. A card named in a sentence takes für: deine Abrechnung für Visa (11.5c). The Credit Cards widget shows only the range, 1. Nov. – 1. Dez., for room. |
| Closes (statement) | Abrechnung am %@ | Ours | "Closes %@" Abrechnung am %@. |
| Cycle | Abrechnungszeitraum | Ours | "This cycle so far" Laufender Zeitraum, one line in the widget (11.5d). |
| Due / due date / due day | fällig / Fälligkeitsdatum / Fälligkeitstag | Apple (PassKit, Reminders) | "Due today" Heute fällig (Apple). "Due in 3 days" In 3 Tagen fällig. |
| Overdue | Überfällig | Apple (PassKit, Reminders) | |
| Paid / paid in full | Bezahlt / Vollständig bezahlt | Apple for Bezahlt (FinanceKit, PassKit) | |
| Mark as paid / unpaid | Als bezahlt markieren / Als unbezahlt markieren | Apple pattern (Mail: Als gelesen markieren) | |
| Payment / payments | Zahlung / Zahlungen | Apple (PassKit) | |
| Owed | Offener Betrag / Offen | Ours | Never fällig, so it doesn't read as "due" on the same sheet. The payoff plan's chip is Offen (11.5b); owed before the app: Bereits offen. |
| Spending limit | Ausgabenlimit | Ours, from Apple's Kreditlimit | Ours is a cap the user sets, not the bank's credit limit. |
| Interest / yearly rate | Zinsen / Jahreszins | Apple for Zinsen (PassKit) | |
| Alerts (card alerts) | Hinweise / Kartenhinweise | Apple (Calendar, Settings: Hinweise) | Erinnerungen is already the logging reminders. Bills & alerts: Rechnungen & Hinweise (11.5b). |
| Payoff plan | Tilgungsplan | Ours | The standard German term. What is getilgt is the offener Betrag on a card, never the card: wann der offene Betrag auf dieser Karte getilgt ist (11.5d). |
| Bill / bills | Rechnung / Rechnungen | Apple (PassKit) | Also the default category. See "Decided" 2. |
| Subscription / subscriptions | Abo / Abos | Apple (Podcasts, SupportFlow) | Apple's settings say Abonnements; Abo is shorter and what people say. Pro's subscription is also Abo. |
| Recurring / regular | wiederkehrend / regelmäßig | Apple (PassKit: Wiederkehrend) | |
| Pause / paused / resume | Pausieren / Pausiert / Fortsetzen | Ours, Apple for Fortsetzen | Apple's Anhalten is for media; a bill or subscription is pausiert. |

## Categories and goals

| English | German | Source | Notes |
|---|---|---|---|
| Category / categories | Kategorie / Kategorien | Apple | All categories: Alle Kategorien. |
| Uncategorized | Ohne Kategorie | Ours | Apple's Nicht kategorisiert is long for a chart legend. |
| Other | Sonstiges | Apple (Categories) | `category.other`. |
| Goal / goals | Ziel / Ziele | Apple (Health, Workout) | Savings goal: Sparziel. |
| Saved | Gespart | Ours | Apple's Gesichert is for files. "Saved so far: %@" Bisher gespart: %@. |
| Add money / withdraw | Einzahlen / Abheben | Apple for Abheben (PassKit) | |
| Food (dine out) | Restaurants | Ours | Default category: eating out and takeaway. |
| Groceries | Lebensmittel | Ours | Apple's Einkäufe (Reminders) is a shopping list and would sit beside Shopping. |
| Transport | Mobilität | Apple (FinanceKit) | FinanceKit is Apple's money context. |
| Health | Gesundheit | Apple (FinanceKit) | Not Health, which is the app's name. |
| Bills (category) | Rechnungen | Apple | Same word as the bills. |
| Shopping | Shopping | Apple (PassKit) | |
| Entertainment | Unterhaltung | Apple | |
| Education | Bildung | Apple | |
| Utilities | Nebenkosten | Ours | Electricity, water, heating, internet. Apple's Dienstprogramme is the App Store's "Utilities" genre, wrong here. |
| Salary / freelance / business / gift | Gehalt / Honorar / Gewerbe / Geschenk | Apple for Geschenk | Income sources, all nouns. Freiberuflich was shrunk to fit its tile (11.5c). |

## Screens, tabs and settings

| English | German | Source | Notes |
|---|---|---|---|
| Home (tab) | Übersicht | Ours | See "Decided" 3. 49 points wide at tab size, English Home 29. |
| History (tab) | Verlauf | Apple (Safari) | 36 points, as English. |
| Bills & Cards (tab) | Rechnungen | Ours | D39 lets the tab be shorter than the screen. "Rechnungen & Karten" is 109 points at tab size, English 64; Rechnungen is 62. The screen's title stays Rechnungen & Karten. |
| Insights (tab) | Auswertung | Ours | See "Decided" 3. 60 points. |
| Trends | Trends | Apple (Health) | |
| Settings | Einstellungen | Apple | |
| Appearance: light / dark / system | Erscheinungsbild: Hell / Dunkel / System | Apple | |
| Security | Sicherheit | Apple | |
| Face ID / Touch ID / passcode | Face ID / Touch ID / Code | Apple | Face ID and Touch ID keep a no-break space, as Apple's do. |
| Hide amounts | Beträge ausblenden | Apple (Ausblenden) | |
| Notifications / reminders | Mitteilungen / Erinnerungen | Apple | Apple's German says Mitteilungen (about 1,400 strings; Benachrichtigungen about 30). |
| Export / spreadsheet / PDF statement | Exportieren / Tabelle / PDF-Auszug | Apple for the first two | |
| iCloud Sync | iCloud-Synchronisierung | Apple | |
| Delete all data | Alle Daten löschen | Apple (Health) | |
| Privacy Policy / Terms of Use / Terms of Service | Datenschutzerklärung / Nutzungsbedingungen / Nutzungsbedingungen | Ours for the first, Apple (Maps) for the others | Datenschutzerklärung is the legal name under the GDPR. |
| Contact us | Kontakt | Ours | |
| Rate (the app) | Bewerten | Apple (Game Center) | "Rate %@" %@ bewerten. |

## Pro and purchases

| English | German | Source | Notes |
|---|---|---|---|
| Pro | Pro | Apple (keeps "Pro") | A product name, never translated; `AppInfo.proName` is interpolated. |
| Free trial / start free trial | Kostenloses Probeabo / Kostenloses Probeabo starten | Apple (StoreKit, Podcasts) | |
| Monthly / yearly / lifetime | Monatlich / Jährlich / Lebenslang | Apple for the first two | Plan names. Apple's Insgesamt is a total, wrong here. "%@/month" %@/Monat. |
| Subscribe / upgrade | Abonnieren / Upgraden | Apple (PassKit) | |
| Restore purchases | Käufe wiederherstellen | Ours | The usual App Store wording. |
| One-time purchase | Einmalkauf | Ours | |
| Unlimited | Unbegrenzt | Apple | |

## iOS's own names (guides, Siri)

These must match what the user sees in iOS, so they are always Apple's, exactly.

| English | German (Apple) |
|---|---|
| Settings → Accessibility → Touch → Back Tap → Double Tap | Einstellungen → Bedienungshilfen → Tippen → Auf Rückseite tippen → Doppeltippen |
| Action Button | Aktionstaste |
| Control Center / Add a Control | Kontrollzentrum / Steuerelement hinzufügen |
| Home Screen / Lock Screen / Add Widget | Home-Bildschirm / Sperrbildschirm / Widget hinzufügen |
| Allow Access When Locked | Im Sperrzustand Zugriff erlauben |
| Widgets | Widgets |
| Shortcuts (the app) / New Shortcut | Kurzbefehle / Neuer Kurzbefehl |
| Done | Fertig |

11.5b reads the full paths again off the simulator's own Settings in German before writing the guide strings.

## Buttons and common words (Apple)

Close Schließen · Done Fertig · Cancel Abbrechen · Delete Löschen · Edit Bearbeiten · Save Sichern · Add Hinzufügen · Next Weiter · Back Zurück · Continue Weiter · Skip Überspringen · Get started Los geht’s · Unlock Entsperren · Search Suchen · See all Alle anzeigen · Try again Erneut versuchen · Custom Eigene · Optional Optional · On / Off Ein / Aus · Loading… Laden …

Today Heute · Yesterday Gestern · Tomorrow Morgen · This week Diese Woche · This month Dieser Monat · Last month Letzter Monat · This year Dieses Jahr · All time Insgesamt (Game Center's "All Time", 11.5b) · Weekly Wöchentlich · Every 2 weeks Alle 2 Wochen

Save is Sichern, as Apple's German button is (102 times; the Save button is never Speichern, though the word appears in sentences). Continue is Weiter in setup flows and the paywall, as in Apple's account setup; Apple's Fortfahren is for confirmations, and the app has none.

## Style rules

1. **du**, lower case (du, dein, dich), as Apple writes it. Never Sie or Ihr; `catalog.py check de` flags them.
2. **Names stay as they are:** SpendWise (through `AppInfo.name`), Pro, iCloud, Siri, iPhone, Face ID, Touch ID, PDF, CSV, and anything the user typed.
3. **Placeholders** keep their number and type; reorder with positional forms (`%1$@`, `%2$lld`) when German needs another order, as it often does with verbs at the end.
4. **Plurals.** Every string with a count gets German's two forms, one and other: "%lld Tag" / "%lld Tage". After a preposition that takes the dative, the plural changes: "in %lld Tagen". The three `^[…](inflect: true)` keys get the two forms in plain text.
5. **Separators.** `shown.separator` stays " · " and `spoken.separator` ", ", as in English. Apple's German uses " · " too, and Arabic's reason for changing it (it looked like the zero) doesn't apply.
6. **Quotes** are „…“ and the apostrophe ’, as Apple's German writes them (Los geht’s). `check` flags " and a lone “.
7. **Capitals.** German nouns take a capital, every other word only at the start; no English title case. Buttons are infinitives (Ausgabe hinzufügen), as Apple writes them; body text and instructions address the user (Tippe auf **Fertig**).
8. **Ellipsis** after a word has a space before it: Laden …, as Apple's German does.
9. **Digits and amounts** are never written into a string: `Money.format` and the locale give 1.250,50 €.
10. **Menu paths** keep "→" and the guide's "**‹** on iOS 26" stays "**‹**": German runs left to right.
11. **No-break spaces** inside names that must not wrap: Face ID, Touch ID, iOS 17, iOS 26.
12. **Length.** German runs about 30% longer than English, and a compound noun can't wrap. Tab labels at most the width of the English Bills & Cards; buttons, chips and pills flagged from 1.5 × the English. If a string can't fit, use a shorter word or a phrase instead of a long compound, never a smaller font. Rather than shorten a sentence that has room, leave it.
13. **No exclamation marks** where the English has none.
14. **An amount is never a sentence's subject**, because the verb can't agree with every amount („1 € sind noch offen“, „50 € ist fällig“). Make a noun the subject (Der Restbetrag von %@ ist …) or put the amount after a colon (Morgen fällig: %@.) (11.5d).
15. **Card, statement, amount.** A card only names the account; an Abrechnung is fällig; an offener Betrag or Restbetrag is getilgt. "Card due" in a title or Siri phrase is about the Abrechnung (Fälligkeit der Kartenabrechnung; Wann ist die Abrechnung für ${card} fällig), never the card, which would read as its expiry (11.5d).

## Decided 2026-12-10 (Ahmad)

1. **du** (rule 1). Apple's German, and German finance apps, say du.
2. **Bills are Rechnungen**, Apple's word, which has a singular (eine Rechnung) and reads well for rent, electricity and phone. The other choice is Fixkosten, common in German budget apps for regular costs, but it has no singular, so "Add bill" and "Bill reminder" would need other words.
3. **Tab labels Übersicht · Verlauf · Rechnungen · Auswertung.** Home as Übersicht, the usual word in German banking apps (Apple's Home tab is Home or Startseite). Insights as Auswertung, the household-book word (Apple's Einblicke reads as a calque). All four are no wider than the English Bills & Cards at tab size. Their screens keep the full title: Rechnungen & Karten.
4. **Income is Einnahmen**, the pair with Ausgaben, not Apple's FinanceKit word Einkünfte.

## Settled in 11.5c (review)

- **Require Face ID / Touch ID / Passcode:** Face ID anfordern, Touch ID anfordern, Code anfordern, as Apple's own app lock writes it.
- **Preferences** (the Settings section): Voreinstellungen. Apple's Einstellungen is the screen's title.
- **By week / By day** (Insights): Pro Woche / Pro Tag.
- **Due date as a headline:** Zahlungstermin (Verpasse keinen Zahlungstermin); Fälligkeit stays for the date on a card.
- **For example:** z. B., with a no-break space.
- **Every month** stays Jeden Monat: one key, also used as an adverb.

## Settled in 11.5d (second-model review)

- **Custom** (Export's period chip): Frei wählen. The chip sits under Zeitraum, so a bare Eigene has the wrong ending.
- **Purchase terms** give the subscription its own sentence: Dein Abo verlängert sich automatisch, bis du kündigst. Never „…, mit automatischer Verlängerung“ after a price.
- **Bills on the paywall** are erfasst, not automatisiert: the app logs them, it never pays them (lass wiederkehrende Rechnungen automatisch erfassen).
- **Restore purchases** messages say Käufe, never Abo: a restore also brings back Lifetime.
