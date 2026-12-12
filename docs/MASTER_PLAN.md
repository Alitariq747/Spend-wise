# SpendWise Growth Master Plan — v2.4 "Relaunch"

> Single source of truth for the relaunch: decisions, scope, ASO, launch and metrics.
> Started 2026-10-24. Scope widened on 2026-11-10 (D15–D24). Audit decisions and the step-by-step build order added on 2026-11-18 (D25–D35, [BUILD_ORDER.md](BUILD_ORDER.md)). Spanish and receipt scanning dropped on 2026-11-22 (D36, D37). Free vs Pro redrawn on 2026-12-05 (D44). Redesign added on 2026-12-11 (D52). Update the **Decision log** and tick the checklists as work lands.

**Contents:** 1. Where we are · 2. Goals · 3. Decision log · 4. Positioning · 5. Free vs Pro & pricing · 6. v2.4 scope · 7. Build order & timeline · 8. Naming · 9. ASO & metadata · 10. Screenshots & icon · 11. App Review & release checklist · 12. Launch & growth · 13. Measurement · 14. Risks · 15. Open questions · 16. Out of scope · Appendix A–D

---

## 1. Where we are (baseline, 2026-10-24)

Live since 2026-08-25 as **"SpendWise: Budgets & Cards"** (App Store id `6756066717`), built from commit `80917e6` ("version2.3"), which the upgrade test in [docs/upgrade-test](upgrade-test/README.md) builds. No update since 2026-08-26.

| Metric (launch → 2026-10-24) | Value | Read |
|---|---|---|
| Impressions | 974 (~16/day) | Almost invisible in search |
| Product page views | 63 (6.5% tap-through) | OK |
| First-time downloads | 18 (28.6% of page views) | Close to the ~33% finance benchmark |
| Paying users / MRR | ~1 / $3 | Too small to judge |
| Ratings | 0 | No social proof |

**Why growth stalled:**
1. **Not discoverable.** The app is outside the top ~190 US results for every generic term, and #13 for its own name: 20+ other apps are called "SpendWise".
2. **Hard paywall on the core action.** Adding the first expense requires a subscription ([HomeView.swift:92](../SpendSnap/Views/Home/HomeView.swift), [HistoryView.swift:56](../SpendSnap/Views/History/HistoryView.swift)). So there are no free users, no ratings and no word of mouth.
3. **Slow first expense.** No default categories are created, and onboarding asks for nothing.
4. **Listing problems.** Screenshots show personal data in Rs on the US store. The icon is generic. "Never miss a card due date" is promised, but there are no due-date alerts.

---

## 2. Goals

Initial targets for **2027-01-31**. Reset them after two weeks of 2.4 data.

| Metric | Baseline | Target |
|---|---|---|
| Impressions / day (all stores) | ~16 | 150+ |
| Page view → download | 28.6% | ≥ 30% |
| Ratings | 0 | 50+ (avg ≥ 4.5) |
| Download → trial start | n/a | ≥ 15% |
| Release cadence | none since Aug | an update every 2–4 weeks after 2.4 |

**Timing anchor:** January is the biggest month for budgeting-app downloads. 2.4 must be live before 2026-12-28.

---

## 3. Decision log

| # | Date | Decision |
|---|---|---|
| D1 | 2026-10-24 | **Rename the app.** "SpendWise" can't be owned in search. Bundle ID, iCloud container, App Group and subscriptions stay the same. |
| D2 | 2026-10-24 | **Freemium.** Manual logging is free. Pro covers the differentiators (see §5). |
| D3 | 2026-10-24 | **iCloud sync stays free.** It's the user's backup on an iPhone-only app, and gating it risks data loss and 1★ reviews. |
| D4 | 2026-10-24 | **Add a Lifetime option.** Preselect Yearly on the paywall and show the saving. |
| D5 | 2026-10-24 | **No Apple Pay auto-logging.** It can't be tested in Pakistan. |
| D6 | 2026-10-24 | **No SMS / bank-notification logging.** Privacy-first. |
| D7 | 2026-10-24 | **Privacy-first is a hard rule.** All processing is on-device. No third-party AI and no analytics SDKs. The "Data Not Collected" label must stay true. |
| D8 | 2026-10-24 | **Credit card tracking is a core pillar.** It's packaged with recurring bills as **"Bills & Cards"**. |
| D9 | 2026-10-24 | **One big 2.4 release.** Scope in §6. Slip rule: anything not solid at code freeze moves to 2.5. |
| D10 | 2026-10-24 | **Languages for 2.4:** English, **Arabic, German** (app UI + store listing + Siri phrases). Spanish was on this list until D36. |
| D11 | 2026-10-24 | **Siri:** two-step flow on iOS 17–26, one-sentence where iOS 27's Siri supports it. Default payment method plus merchant memory. |
| D12 | 2026-10-24 | **"Mark statement as paid"** is in 2.4. Reminders stop once a cycle is paid. |
| D13 | 2026-10-24 | **Separate metadata per store.** Title, subtitle and keywords are written per localization and checked in AppTweak before release. |
| D14 | 2026-10-24 | **AppTweak quota.** OK to clear Claude's older AppTweak keyword lists to make room for the final metadata check (data is preserved in Appendix A). |
| D15 | 2026-11-10 | **Subscriptions view in 2.4** (Pro), built on recurring bills. "Subscription tracker" is high volume and near-zero difficulty in the US and UK (Appendix A), and the word is already in the keyword fields. |
| D16 | 2026-11-10 | **Face ID app lock in 2.4** (free). It gives the privacy pillar something the user can see. |
| D17 | 2026-11-10 | **Search in History in 2.4** (free). Amended 2026-12-01: it searches every month, not only the selected one, because "when did I last pay X?" is the question search answers. |
| D18 | 2026-11-10 | **Income tracking in 2.4** (free). "Money manager" is the top term in the UK, India, Pakistan and the UAE, and we expect those searchers to want income as well as spending (our inference, not measured). |
| D19 | 2026-11-10 | **Savings goals in 2.4**, moved up from §16. Free vs Pro split: D24. |
| D20 | 2026-11-10 | **Card payoff helper in 2.4** (Pro), moved up from §16. It backs the US "debt" and "payoff" keywords. |
| D21 | 2026-11-10 | **All widgets are free**, Home Screen and Lock Screen. Widget code has no Pro check today, and adding one means sharing entitlement state with the widget process. Closes Q5. |
| D22 | 2026-11-10 | **D5 re-confirmed.** Auto-logging through the Shortcuts Wallet automation was considered and declined: it can't be tested from Pakistan. |
| D23 | 2026-11-10 | **Build starts 2026-11-11.** No 2.4 code had landed by Nov 10, so §7 is re-dated. Freeze (Dec 4) and submit (Dec 7) are unchanged. |
| D24 | 2026-11-11 | **Savings goals: one goal is free, unlimited goals are Pro.** Closes Q7. |
| D25 | 2026-11-18 | **A card shows its last closed statement until that statement's due date.** Today the card jumps to the next cycle on statement day, so for about three weeks a month the bill actually due isn't shown. Found in the 2026-11-11 code audit, like D26–D28. |
| D26 | 2026-11-18 | **The monthly budget gets an "every month" default.** A month's own budget overrides it, the way category budgets already work. Today every month starts at zero. |
| D27 | 2026-11-18 | **Income is its own model**, not a flag on `Expense`. A phone still on 2.3 shares the same iCloud data and would count flagged income as spending. Settles the model choice in §6.8. |
| D28 | 2026-11-18 | **Deleting a category moves its expenses to "Other"**, and Other can't be deleted. Today the expenses are deleted along with the category. |
| D29 | 2026-11-18 | **Five tabs stay.** Cards becomes "Bills & Cards", savings goals live on Home, and the + button offers Expense and Income (Scan was dropped with D37). |
| D30 | 2026-11-18 | **Design kit first.** Shared colours, type, components and accessibility labels come before any new screen. Existing screens are restyled in the step where they gain features (§6.10). |
| D31 | 2026-11-18 | **Merchant memory comes from history.** A merchant gets the category of its most recent expense, else a bundled list of common merchants. No new model, so nothing to reconcile across devices. *Amended by D47: no bundled list; the sentence's category word comes first and Siri asks when neither knows.* |
| D32 | 2026-11-18 | **Income sources are a fixed list:** Salary, Business, Freelance, Gift, Other. |
| D33 | 2026-11-18 | **Card-alert lead days are set per device**, like the Face ID lock (D16). |
| D34 | 2026-11-18 | **Work runs in small steps** of about 150 changed lines, 200 at most, in the order set by [BUILD_ORDER.md](BUILD_ORDER.md). The rules are in CLAUDE.md. |
| D35 | 2026-11-18 | **Free users can add credit cards as payment methods.** Cycles, due-date and statement alerts, mark-as-paid and the payoff plan stay Pro, so the onboarding card step works for everyone. Closes Q8. Amended 2026-12-05 by D44: cycles, due dates and mark-as-paid are free too; alerts and the payoff plan stay Pro. |
| D36 | 2026-11-22 | **Spanish is dropped from 2.4:** app, store listing and Siri phrases. Its keywords couldn't be researched once the AppTweak trial ended, and a listing built on guessed keywords doesn't repay the translation, review and screenshot work. Mexico and Spain keep the English listing. An optional Spanish (Mexico) listing can still carry extra English keywords for the US store (§9.1). Closes Q6. |
| D37 | 2026-11-22 | **Receipt scanning is dropped from 2.4.** It is slower than the logging 2.4 is built around (Siri, Control Center, the + button), most everyday spending has no usable receipt, and the faster extraction needs Apple Intelligence. It removes six build steps, the camera permission and the 20-receipt test. `receipt` and `scanner` leave the keyword fields (§9.2). |
| D38 | 2026-11-27 | **Visual language: "a quiet ledger".** Neutral and spacious, one figure per screen, colour only where money needs attention. Warm off-white canvas (`#F7F6F3`) and white surfaces in light mode; graphite (`#111213`/`#1B1C1E`) in dark mode. Actions are ink (near-black in light, off-white in dark). **Juniper** (`#1F6F62` light, `#63C7B2` dark) is the one signature colour and means "good": income, paid, brand, the selected tab. Amber means close or due, coral means over or an error, and on track has no colour. Eight muted category tones. SF Pro, with amounts in SF Pro Rounded and the currency symbol at half size in a tertiary colour. Corner radii 14 (controls) and 22 (surfaces), spacing in steps of 4, screen margins 20. Full values in Appendix D; drawn on the design canvas linked there. Research behind it: Copilot, Monarch, Dime, YNAB, Luna, Things 3, Structured, Gentler Streak, Flighty, Revolut. |
| D39 | 2026-11-27 | **Four tabs: Home, History, Bills & Cards, Insights.** Settings moves to a button at the top right of Home. "Bills & Cards" is too long for a fifth of the width in German and Arabic. Replaces D29's "five tabs stay"; the rest of D29 holds. If a translated label still doesn't fit, the tab gets a shorter label and the screen keeps the full title. |
| D40 | 2026-11-27 | **SF Symbols replace emoji** for categories and savings goals. `CategoryEntity` and `SavingsGoal` gain `symbolName` and `toneRaw` (one of the eight tones). `emoji` stays and is still written, because 2.3 devices on the same iCloud read it. Seeded categories map by `systemKey`; a custom category without a symbol shows `tag` in Stone until the user picks one. Amended 2026-11-30: no category has a `systemKey` before 6.4, so every category in a 2.3 store is custom; one with no symbol shows the nearest SF Symbol for its emoji (the old picker's fixed set) in the tone nearest its colour, worked out when shown and never saved, so rows from a 2.3 device on the same iCloud get it too. Only an emoji or colour outside those sets falls to `tag` in Stone. The picker is a curated set of about 60 symbols, all available on iOS 17. |
| D41 | 2026-11-27 | **The expense form has its own keypad.** It shows the user's digits and decimal mark (Arabic-Indic digits, a comma in German), feeds `AmountParser`, and swaps digits without animation while typing. Amended 2026-12-01: the display groups the whole part as the locale does; the typed text stays ungrouped. The pad stays left to right in every language. |
| D42 | 2026-11-27 | **Hide amounts (free).** An eye button at the top right of Home, next to Settings, hides every amount in the app (each shows as •••) until tapped again. Stored per device, like the Face ID lock (D16). Widgets and Siri answers are unaffected. For checking money in public or recording the screen. |
| D43 | 2026-12-02 | **One + opens the form; Expense / Income is a switch in it.** The + stays a single button and the form opens on Expense, with a segmented Expense / Income switch at the top (only when adding). Expenses are logged many times a day and income a few times a month, so a menu would add a tap to the common case; the HIG suggests a switch over a two-item pull-down and warns against hiding primary actions in one. Typed amount, date and note carry across the switch. Replaces D29's "the + button offers Expense and Income". |
| D44 | 2026-12-05 | **Free vs Pro redrawn: free records and shows, Pro plans, automates and analyses.** Free adds every month in Home and History (search already reached every month, D17, so a month gate only made the long way round) and a card's cycles, due date, statement status and mark-as-paid (with mark-as-paid in Pro, a free card showed "Overdue" every month with no way to clear it). Pro is Insights (charts and trends, any month), card alerts, the payoff plan, bills and subscriptions, unlimited savings goals and CSV export. Bills and subscriptions are all Pro, with no free count: a count leaves a lapsed user's extra bills and two devices each adding the last free one to sort out. **No cap on logging:** fast logging is the pitch, D2 makes it free, the paywall will say "free forever", and a cap would need checks in Siri, Control Center and the widget's +, which can't see Pro. Research behind it in Appendix B. Amends D35, closes Q9. |
| D45 | 2026-12-05 | **The Pro list is final: Insights is split, category budgets move to Pro, sync stays free.** Moving sync to Pro was researched and declined. The guidelines allow it as one feature among several (4.10 bars charging for iCloud storage itself; 3.1.2(a) lists "cloud support"), and most iCloud-based peers do it (MoneyCoach, Money Pro, Xpenses, Spending Tracker; Tappy by Ahmad's check), but it means opening the store with or without CloudKit and switching while the app runs, the code that has crashed before. One Pro item isn't worth that risk, so **D3 stands**. **Insights:** where the money went (the category donut and its amounts, any month) is free, so the app can say you can always see your Insights; the analysis is Pro: weeks, days, pace, and income against spending. **Category budgets are Pro:** setting or changing one. The monthly budget stays free, and budgets already set keep showing and counting. The best-selling peers charge for charts and planning, not logging (DaTrack: charts, category budgets and recurring bills). **No cap on logging** (D44 stands). **No price cut:** higher-priced apps turn more downloads into trials (RevenueCat 2025), and $19.99 a year is already below Quanto and DaTrack; local prices for Pakistan and India stay with Q2. D44's rule holds: free records and shows, Pro plans, automates and analyses. Research in Appendix B. Amends D44. |
| D46 | 2026-12-06 | **Export is CSV and a PDF statement, for a period the user picks (Pro).** One kit sheet from Settings → Data: a period (This month, Last month, This year, All time, or Custom from and to dates) and a format. **CSV** is data for spreadsheets, taxes or moving apps: one row per expense or income, English column names and values, ISO dates, `.` decimals. **PDF** is a document to print or send, like a bank statement: the period's income, spent and net (there's no account balance to open and close with), spending by category, then every entry by month, in the user's language. Neither includes goal entries, statement payments or bill rules. Researched 2026-12-06: banks (Revolut, Monzo, Apple Card) and trackers (Pocket Clear, Spending Tracker, Wallet) offer PDF and CSV with a period; Money Lover CSV with a period; Copilot, YNAB and Monarch CSV of everything. Built as BUILD_ORDER 7.5a (sheet and CSV) and 7.5b (PDF), so the PDF can slip alone. |
| D47 | 2026-12-07 | **Siri picks the category from the sentence, then history, then asks; no merchant list.** The order is: a category the sentence names (matched against the user's own category names, so it works in any language and for custom categories), then the category of the merchant's most recent expense, then Siri asks with the user's categories as a list, and the answer is remembered through history. Never a silent Other. A bundled brand list was dropped: it would always miss local names in every market, while history learns them after one question. Tappy, by Ahmad's check on 2026-12-07, asks amount, category and an optional note on every log, with no memory; SpendWise asks one question when the merchant is known or the category is said, two the first time for a new merchant. Amends D31. |
| D48 | 2026-12-07 | **No "next card due" Lock Screen widget.** One Lock Screen widget, "Left this month", is enough: more widgets would confuse users. Card due dates already show in Home's "Coming up", the Credit Cards widget, the card alerts and Siri's "When is my card due?". BUILD_ORDER 8.9 is dropped. Amends D21's widget list. |
| D49 | 2026-12-08 | **No Siri confirmation buttons in 2.4.** Siri answers with the spoken reply only ("Logged Rs 1,500 · McDonald's · Dining · HBL card"). The iOS 26 card with *Change category* and *Undo* moves to 2.5: while the app supports iOS 17, Log Expense can only reach it by handing off to a second intent, and on the iOS 26.5 simulator the system never ran that hand-off, and the card itself showed empty. Ahmad: a stable experience over a feature that may not show. BUILD_ORDER 8.11 is dropped. |
| D50 | 2026-12-09 | **Translations are reviewed by agents, not a paid reviewer.** A paid review (about $100–250 for Arabic) is too much for 2.4. Each language gets a glossary checked against Apple's own translations, a draft, script checks, and separate agent passes (blind back-translation, a reviewer, screenshots in context). A native speaker reads only the store set, about 600 words, before submitting: recommended, not blocking. Closes Q4. BUILD_ORDER 11.4 is split into 11.4a–11.4c; 11.5 follows the same way. |
| D51 | 2026-12-10 | **A second model reviews the translations in place of a native reader.** No native Arabic or German speaker is available, and most apps ship machine translations reviewed by machine. So the native read of the store set (D50) is replaced by: a review by a different model (OpenAI's Codex, which didn't draft or review anything so far, so it doesn't share Claude's blind spots) of the store set, every string and the process itself (the screenshots are reviewed again after its fixes), from `docs/localization/codex-review-<lang>.md`, with Codex writing only findings and Claude applying them; a Type to Siri test of every translated phrase on TestFlight 1, which no model can judge; and users' reviews and support email after launch. Once the second review is applied, the strings move from Needs Review to Translated (`catalog.py approve`). The App Store listing, when written, gets the same review. BUILD_ORDER 11.5d. |
| D52 | 2026-12-11 | **The dial.** 2.4 ships a full redesign, so it goes to Apple on Monday 14 or Tuesday 15 December. **Home** is a black dial at the bottom, with coming up, goals and one line for categories as plain rows above it. The dial shows the month as a tick a day and the budget used as an arc on the same scale, so white past the green needle means spending is ahead of the month; it holds what's left, the month's income and spending, and the + button, and sliding along it shows any day. Today, This week, Net and the category tiles leave Home. **Adding** uses round keys on the same dial, with the categories on its rim. **Every other screen** shows at most one large number, then plain rows with no cards or tinted circles; black is only for the dial and the Pro panels. **Bills & Cards** leads with what's left to pay this month, then the cards as small real cards. **Insights** answers four questions: am I spending more than usual (this month against the last three, up to the same day), where did it go, what do I keep, and where do I spend most; the donut, by week, by day and the pace chart go. The free and Pro halves stay as D45 split them: free sees the spending so far and where it went. **History** keeps its layout, with + beside search. **Settings** goes from seven groups to five. The icon is redrawn from the dial. Amends D38 (palette, SF Pro for amounts), D29 and D39 (where + sits), D41 (the expense form's keys) and D45 (what Insights shows). Values in Appendix D, drawings on the canvas linked there, steps R1–R15 in BUILD_ORDER. |

---

## 4. Positioning

**One line:** *The private expense tracker that handles your credit cards: log in seconds, never miss a card or bill due date, and nothing leaves your iPhone.*

**Who it's for:** people who juggle cash, one or more credit cards, and monthly bills, and who won't (or can't) connect a bank. That's strongest where bank-sync apps don't work: Pakistan, India, the Gulf, plus privacy-minded users in the US, UK, Australia and Canada.

**The four pillars**
1. **Fastest manual logging.** Siri, Control Center, Lock Screen widget, Back Tap / Action Button, smart defaults. This is the proven hook: Tappy, launched June 2026, is a top-grossing finance app in India and Pakistan almost entirely on "log without opening the app".
2. **Bills & Cards.** Statement cycles, due-date alerts, mark-as-paid, a payoff plan, recurring bills, subscriptions and upcoming payments. The niche is unowned: dedicated card-tracker apps all have under 60 ratings, and the big card apps (CardPointers, MaxRewards) optimise rewards instead.
3. **Private by design.** No bank login, no account, Face ID lock, Data Not Collected, and everything is processed on the iPhone. Competitors often send entries to cloud AI (Quanto discloses a third-party AI service), so this is a claim most can't honestly copy.
4. **Built for your money.** 49 currencies, plus Arabic and German.

**Expected basics, not pillars (D17–D19):** income tracking, savings goals and search. People searching "money manager" and "savings tracker" expect them, so they ship in 2.4 but don't lead the pitch.

**What the research says about how to sell it** (details in Appendix A):
- Nobody searches for "statement date" or "billing cycle". People search **bills / debt / card manager**.
- Credit-card terms only have meaningful, uncontested volume in the **US** ("card manager" 34/d0, "credit card manager" 25/d9, "credit card tracker" 21/d0).
- **Privacy phrases have no search volume anywhere.** Privacy belongs in screenshots, the description and promo text, not in the title or keyword field.

---

## 5. Free vs Pro & pricing

| Free | Pro |
|---|---|
| Unlimited manual logging of expenses **and income**, with **no monthly cap** (D44) | **Spending trends** (D45, D52): this month against your usual, what you keep of your income, and where you spend most, any month |
| Siri, Shortcuts & Control Center logging | **Category budgets** (D45): setting or changing one |
| Default + custom categories | Card due-date & statement **alerts**, **payoff plan** |
| Monthly budget | Recurring expenses, bill reminders & **Subscriptions view** (all of them; no free count) |
| **Every month** in Home and History, with search (D44) | **Export** as CSV or a PDF statement, any period (D46) |
| **Insights: where your money went**, by category, any month (D45) | **Unlimited savings goals** |
| **Home Screen & Lock Screen widgets** | |
| **One savings goal** | |
| **Face ID app lock, hide amounts** (D42) | |
| **Credit cards:** as payment methods, with cycles, due dates and **mark as paid** (D35, D44) | |
| **iCloud sync** (D3, re-confirmed by D45), light/dark mode, 49 currencies | |

Changed on 2026-11-10, 11 and 18 and 2026-12-05 (D15–D21, D24, D35, D44, D45); new or moved items are in bold. A category budget set before D45, or while Pro was active, keeps showing and counting without Pro. On-device receipt scanning left Pro on 2026-11-22 (D37). The rule since D44: **free records and shows, Pro plans, automates and analyses.** **Widgets carry no Pro check.** The Credit Cards widget reads card data, so it shows an empty state until the user has a card. Due dates are free in the app (D44), so it shows them to free users too (closes Q9). The "next card due" Lock Screen widget was dropped (D48).

**Prices**
- **Today:** $2.99/mo and $19.99/yr, with a 2-week free trial. The products are `sw1` and `sw2` in group `21928894`.
- **New in 2.4:** a Lifetime product at **$39.99**. This is a non-consumable with a new product ID, e.g. `sw_lifetime`.
- **Benchmarks:**
  - DaTrack: £4.99/mo, £29.99/yr, £69.99–99.99 lifetime
  - Fleur: A$9.99/mo, A$49.99–59.99/yr
  - Quanto: $2.99/mo, $24.99/yr, $59.99 lifetime
  - Tappy: ₹79 / ₹499 / ₹1,999
- **Open question Q2:** raise Yearly to $24.99–29.99 in the US, UK, Australia and Canada, and set lower local prices in Pakistan and India. D45 rules out a general price cut.

**Paywall rules**
- Shown once after onboarding, and it can be dismissed. The **+ button always works.**
- Yearly is preselected with a "$1.67/mo · save 44%" badge. Lifetime is clearly labelled as a one-time purchase.
- Show the trial timeline: "Today: full access" → the date of the first payment, with the price. No reminder step until the app sends a reminder (decided 2026-12-05, BUILD_ORDER 6.3).
- The feature list shows Pro features only, and only ones already built: spending trends, category budgets, card alerts, the payoff plan, bills and subscriptions (D45). Unlimited goals and export join it in their own steps. Drop "Light and dark appearance" ([GoProSheet.swift:76](../SpendSnap/Views/Settings/GoProSheet.swift)).
- Copy explains what's free forever and what Pro adds. Tappy shipped this exact change in Oct 2026.

---

## 6. v2.4 scope

Each item has a **Done when** line. Tick the boxes as items land.

### 6.1 Monetization & first run
- [x] **Free logging.** Remove the subscription gate from add-expense in Home and History. Gate the Pro features from §5 instead (redrawn by D44; BUILD_ORDER 6.1).
  - *Done when:* a fresh install with no subscription can log, edit and delete expenses. Every Pro entry point shows `GoProSheet`.
- [ ] **Entitlement model.** `StoreKitManager` grants Pro for an active `sw1`/`sw2` **or** the lifetime non-consumable. Rename `hasActiveSubscription` to `hasPro`.
  - *Done when:* sandbox tests pass for monthly, yearly, lifetime, restore, and a lapsed subscription.
- [x] **Paywall rework** per §5. Done 2026-12-05 in BUILD_ORDER 6.2 (plans and the yearly saving) and 6.3 (Pro list, free-forever line, trial timeline).
- [x] **Default categories on first run.** Seed from the existing `Category` enum plus "Other", using the `hasSeededDefaultCategories` flag. Done 2026-12-05 in BUILD_ORDER 6.4 (seeding after onboarding) and 6.5 (duplicate merge). It must be idempotent across synced devices.
  - *Done when:* a new user can log their first expense with zero setup, and two devices don't produce duplicate categories.
- [x] **Onboarding setup.** Ask for currency (default from `Locale.current.currency` if supported), monthly budget, default payment method, and optionally the first card (statement and due day). Then show "Your plan is ready" and the paywall. Done 2026-12-05 in BUILD_ORDER 6.8–6.10; the default payment is the first card's "Use for new expenses" switch.
  - *Done when:* the steps can be skipped, and values persist to `Settings` and the models.
- [x] **Money formatting everywhere.** Use `.formatted(.currency(code:))` and drop raw `"\(symbol)\(amount)"` interpolation.
  - *Done when:* amounts show thousands separators and correct decimals, and Arabic-locale numerals render correctly.
- [ ] **Faster add-expense form.** Amount first. Merchant optional. Category chips visible without scrolling. Payment method defaults from Settings.
- [x] **Review prompt.** (6.11)
  - Call `requestReview` automatically after the 5th logged expense, or at the end of the first week under budget (rate-limited by iOS).
  - The "Rate us" row opens `https://apps.apple.com/app/id6756066717?action=write-review`.

### 6.2 Fast logging (Siri & system surfaces)
- [x] **`LogExpenseIntent`** (App Intents, runs without opening the app). Done 2026-12-07 in BUILD_ORDER 8.4.
  - Parameters: `text` (String, `requestValueDialog` "What did you spend?"), plus optional structured `amount`, `merchant`, `card` (AppEntity), `category` (AppEntity) and `method` (AppEnum).
- [x] **Text parser** (on-device, deterministic, unit-testable):
  - Amount formats: "1500", "1,500", "15.50", "Rs 1500".
  - Merchant: after "at / for / on".
  - Payment: "cash", a card name, or the last 4 digits.
  - Category: a category the sentence names, by the user's own category names (D47).
  - Must work in English, Arabic and German.
- [x] **Default payment method** (Settings: Cash or a specific card). A card named in the request overrides it. Done in BUILD_ORDER 6.7 and 8.4.
- [x] **Category (D31, D47).** Done in BUILD_ORDER 8.2 and 8.4. A category named in the sentence, else the category of the merchant's most recent expense, else Siri asks "Which category?" with the user's categories as a list; the answer is remembered through history. Never a silent Other, no bundled merchant list, no new model.
- [x] **Confirmation.** Done in BUILD_ORDER 8.4.
  - Siri says "Logged Rs 1,500 · McDonald's · Dining · HBL card".
  - The iOS 26 snippet with *Change category* and *Undo* moved to 2.5 (D49).
- [ ] **App Shortcuts (Siri / Spotlight / Action Button / Back Tap).** Each must include the app name. Logging and the two spending questions done 2026-12-07 in BUILD_ORDER 8.5, the card question in 8.6 the same day; the phrases' translations are 11.2.
  - "Log an expense in *App*"
  - "How much have I spent this month in *App*"
  - "How much budget is left in *App*"
  - "When is my *card* due in *App*" (card as an AppEntity parameter)
  - Phrases localized in EN/AR/DE. Ready for translation 2026-12-08 in BUILD_ORDER 11.2 (`AppShortcuts.xcstrings`); the Arabic and German phrases are 11.4 and 11.5.
- [x] **Control Center "Add expense" control** (iOS 18+, `@available`-gated). Opens straight to add-expense. Built 2026-12-07 in BUILD_ORDER 8.7; iOS 18 and 17 devices are checked on TestFlight 1.
- [x] **Lock Screen widget**: left this month. Free (D21). Built 2026-12-07 in BUILD_ORDER 8.8, rectangular and inline only (Ahmad dropped the circle), amounts `.privacySensitive()`. A "next card due" widget was dropped (D48).
- [x] **Setup guide screen** for Back Tap and the Action Button. Built 2026-12-07 in BUILD_ORDER 8.10, with Siri and the Shortcuts app setup too; the double tap is checked on TestFlight 1.
- *Done when:* "Hey Siri, log an expense in *App*" → "1500 at McDonald's on HBL" logs the correct amount, merchant, category and card, on iOS 17, 18, 26 and 27 test devices, in English and Arabic.
- *iOS 27:* reports say the new Siri can fill App Intent parameters from one sentence (English first, not in the EU at launch). We support it through the structured parameters and verify on device. It's not a release blocker.

### 6.3 Bills & Cards
- [x] **Card due-date alerts:** 3 days and 1 day before the due date (lead days set per device, D33), plus a statement-close alert ("Statement closes tomorrow: Rs X this cycle"). Alerts follow the statement that is actually due (D25).
  - Built in BUILD_ORDER 5.4 (2026-12-03). Since 5.5 (the same day) Settings → Bills & alerts turns them on or off and picks the lead days per device: 1 day, 3 days and 1 day (the default), or 1 week and 1 day before. Free users see a Pro row there.
- [x] **Mark statement as paid** (free since D44).
  - Stored as **one record per card per cycle**, so two devices merge cleanly.
  - Reminders skip paid cycles.
  - The card shows *Nothing due / Paid / Due in N days / Overdue* (*Nothing due* when the statement had no spending, decided 2026-12-02).
  - The record stores the **amount paid so far**: in full, or a partial amount. When two devices each save one, the latest save wins (2026-12-03). The unpaid remainder is not stored: the payoff helper below works it out when shown.
  - Built in BUILD_ORDER 5.3, and paid statements get no due alerts since 5.4 (2026-12-03).
- [x] **Recurring expenses & bill reminders.**
  - New model with frequency (weekly / every 2 weeks / monthly / yearly), next due date, optional card, reminder lead time, an **is-subscription** flag, and whether it creates an expense or income (e.g. salary).
  - Expenses are created automatically on launch or foreground for every occurrence up to today.
  - An "Upcoming bills" section appears on Home.
  - Built in BUILD_ORDER 5.6–5.11 (2026-12-03). Reminders are 1 to 7 days before, never on the day (5.10). Home's section is "Coming up" (5.11): bills and card dues in the next 14 days as date cards, on the current month only.
- [x] **Duplicate safety for recurring.** Each generated `Expense` carries a deterministic `recurrenceKey` (rule ID + occurrence date). A reconciler, modeled on `SettingsReconciler`, removes duplicates after iCloud sync.
  - *Done when:* two devices offline at the same time and then synced end with exactly one expense per occurrence.
  - Built in BUILD_ORDER 5.9 (2026-12-03). Which copy is kept comes from new `createdAt` and `editedAt` fields on `Expense` and `Income`: an edited copy wins (newest edit), otherwise the oldest, so every device keeps the same one. The two-device check is on the TestFlight 1 list.
- [x] **Notification budget.** iOS allows at most 64 pending local notifications per app.
  - Schedule only the next occurrence per card and bill.
  - Reschedule on foreground and after edits.
  - Priority: card due, then bills, then logging reminders.
  - Built in BUILD_ORDER 5.5 (2026-12-03) for card alerts and logging reminders, which one pass schedules together within 64; bill reminders joined that pass in 5.10 (the same day), one per bill, 1 to 7 days before, never "on the day".
- [x] **Subscriptions view (D15, Pro).**
  - A recurring rule can be flagged as a subscription.
  - A Subscriptions screen lists them with the next charge date and shows a monthly and a yearly total.
  - Totals normalise by frequency: weekly × 52 ÷ 12, every 2 weeks × 26 ÷ 12, yearly ÷ 12.
  - *Done when:* subscriptions of 5 a week, 10 a month and 120 a year show 41.67 a month and 500 a year, and each appears in "Upcoming bills".
  - Built in BUILD_ORDER 5.12 (2026-12-04): a screen pushed from a row under Bills on Bills & Cards; paused subscriptions are listed but not counted.
- [x] **Card payoff helper (D20, Pro).**
  - `CreditCard` gains amount owed, yearly rate (optional; 0 for Islamic and 0% cards) and planned monthly payment, all with defaults.
  - One pure function walks month by month (add a month's interest, subtract the payment). It returns the number of payments, the payoff date and the total interest, or "never" when the payment doesn't exceed one month's interest.
  - A "Payoff plan" section in `CardDetailSheet`: enter what's owed, adjust the monthly payment, and see the date and interest update.
  - The plan starts from the amount owed plus the unpaid rest of any partly paid statement, worked out when shown, never stored (so changing or undoing a payment can't count twice; BUILD_ORDER 5.3, 2026-12-03).
  - *Done when:* 200,000 owed at 36% a year with 20,000 a month gives 13 payments and about 41,350 interest; a payment of 6,000 or less shows a "never clears" warning; a zero rate gives 10 payments and no interest.
  - Built in BUILD_ORDER 5.13 and 5.14 (2026-12-04): the values are entered in a kit sheet opened from the card detail's Payoff plan section, not the card edit sheet, with the result updating as they're typed.

### 6.4 Receipt scanning: dropped (D37)
Dropped from 2.4 on 2026-11-22; the reasons are in D37. The section number stays so later references don't change. The app needs no camera permission.

### 6.5 Export: CSV and PDF statement (Pro, D46)
- [x] An export sheet from Settings → Data: period (This month, Last month, This year, All time, Custom from–to), format, and a summary of what's in it, then the share sheet. Done 2026-12-06 in BUILD_ORDER 7.5a (the format switch comes with the PDF in 7.5b).
- [x] CSV: ISO date, type (expense / income), amount, currency code, merchant, category, method, card. RFC 4180 quoting, locale-independent decimals, English column names and values. Done 2026-12-06 in BUILD_ORDER 7.5a.
- [x] PDF statement: the period's income, spent and net, spending by category, then every entry by month; paged, in the user's language, right to left in Arabic. Done 2026-12-06 in BUILD_ORDER 7.5b (entries oldest first, as a bank statement).

### 6.6 Localization (Arabic, German)
- [ ] **String Catalog** for the app and widget targets, **set up first** so every new string is localizable from day one.
- [x] Convert the 56 computed/enum strings to `String(localized:)` / `LocalizedStringResource`. Replace `Text(verbatim:)` interpolations with formatted values. Done 2026-12-08 in BUILD_ORDER 11.1 (most had been converted as the screens were rebuilt; the VoiceOver labels joined with ", " move to 11.3).
- [x] **Right-to-left QA in Arabic:** the tab bar, the Insights charts (donut, day bars, pace line; a first look in 4.4a–c found them mirrored), progress bars, card visuals and onboarding. Done 2026-12-08 in BUILD_ORDER 11.3: every screen, the PDF and the widgets in real Arabic, with seven fixes (amount entry, signed amounts, symbols, number fields, letter-spacing, separators).
- [x] **Onboarding images have baked-in English text** (`problem1–3`, `solution`). Replace them with text-free art and native text. Done 2026-12-05 in BUILD_ORDER 6.8: the intro is three pages drawn from the app's own components, and the images are deleted.
- [x] AI draft translations, then review for AR and DE: agent passes (D50), then a second model's review in place of a native reader (D51) (BUILD_ORDER 11.4a–c, 11.5a–c and 11.5d). Arabic done 2026-12-09 (11.4a–c, record in `docs/localization/ar-review.md`); German done 2026-12-10 (11.5a–c, record in `docs/localization/de-review.md`). The Codex review of both and a last screenshot pass done 2026-12-10 (11.5d, D51); every string approved as Translated, with questions left for a native reader in each record.
- *Done when:* the app runs fully in each language with no truncation, and Arabic mirrors correctly.

### 6.7 Rename
- [ ] Display name for the app and widgets, all in-app "SpendWise" strings, and "SpendWise Pro" → "*Name* Pro".
- [ ] In App Store Connect: app name per localization, the subscription group display name, and product display names.
- [ ] Privacy and terms pages: keep the old URLs working and add new ones. Support email optional.
- [ ] Internal identifiers **don't change**: bundle IDs, the `SpendWise://` URL scheme, the CloudKit container and the App Group.

### 6.8 Income, savings goals & everyday tools (added 2026-11-10)
- [x] **Income tracking (D18, free).** Done 2026-12-02 in steps 1.2 (model and upgrade test), 4.1 (log), 4.2 (History), 4.3 (Home) and 4.4a–c (Insights).
  - The add form gets an Expense / Income switch. Income has an amount, a date and a source from a fixed list (D32): Salary, Business, Freelance, Gift, Other.
  - Home shows income, spent and net for the month. "Left to spend" stays budget-based.
  - History lists income alongside expenses. Budgets, card cycles, the Insights spending charts, widgets and Siri's "how much have I spent" keep counting **spending only**.
  - Income is its own `Income` model (D27), so existing expenses are untouched and 2.3 devices never count income as spending.
  - *Done when:* adding income changes no spending total, budget bar, card cycle or widget figure; Home shows the three numbers; an upgrade from 2.3 leaves existing data untouched.
- [x] **Savings goals (D19).** Done 2026-12-06 in BUILD_ORDER 7.3–7.4; the two-device check is on the TestFlight 1 list.
  - New models: a goal (name, symbol (D40), target amount, optional target date) and its contributions. Each contribution is **its own record**, so money added on two devices merges instead of overwriting.
  - Entry point: a Goals section on Home that opens the goal detail. No new tab.
  - The detail shows progress, the amount still needed, and "save X a month to reach it by *date*".
  - Contributions are not expenses and never count toward spending.
  - Free: one goal. Pro: unlimited (D24). A free user who tries to create a second goal sees `GoProSheet`.
  - A lapsed subscriber keeps every existing goal and can still add money to them, but can't create another.
  - *Done when:* a user can create a goal, add and remove money, and see progress and the monthly amount needed; two devices that add money offline show both contributions after sync.
- [x] **Search in History (D17, free).** `.searchable` over every month, matching merchant, category and amount.
  - *Done when:* typing filters the list and clearing restores it; the screen still clears its cache on `.spendWiseDidDeleteAllData`.
- [x] **Face ID app lock (D16, free).** Done 2026-12-06 in BUILD_ORDER 7.1–7.2.
  - `LocalAuthentication` with `.deviceOwnerAuthentication`: Face ID or Touch ID, falling back to the device passcode.
  - A Settings toggle. The app locks on launch and on return from the background, and covers its content once it is in the background, so the app switcher shows the lock (decided 2026-12-06: not when it is only inactive, so no cover flashes behind system sheets).
  - Stored **per device** (UserDefaults), not in the synced `Settings` row, so one device's lock doesn't lock another.
  - The toggle's footnote says that widgets and Siri answers still show amounts.
  - Add `NSFaceIDUsageDescription`.
  - *Done when:* with the lock on, nothing is visible before authentication on cold launch and after backgrounding; a cancelled or failed check leaves the app locked; a device with no passcode can't turn the lock on.
- [x] **Hide amounts (D42, free).** Done 2026-12-06 in BUILD_ORDER 7.2a. The eye button on Home hides every amount in the app, per device.
  - *Done when:* with amounts hidden, no screen shows a figure, the setting survives a relaunch, and the eye button's VoiceOver label says whether amounts are hidden.

### 6.9 Fixes found in the code audit (2026-11-11)
The checks for each fix are in [BUILD_ORDER.md](BUILD_ORDER.md), steps 2.1–2.7 and 6.6.
- [ ] **Card statement due (D25).** The card, its widget and its alerts show the last closed statement until that statement's due date.
  - *Done when:* with statement day 1 and due day 21, the card shows July's total due 21 Aug from 1 to 21 Aug, then 21 Sep from 22 Aug.
- [x] **Amount entry in every locale.** `12,50`, `1.250,00` and Arabic digits are read correctly in every amount field. Today `12,50` saves as 1250 on phones that use a decimal comma, such as German ones, and Arabic digits can't be saved.
- [x] **The budget carries over (D26).** An "every month" budget applies to new months. On upgrade, the latest month's budget becomes the default.
- [x] **Reminders stop wiping other alerts.** Changing the reminder level removes only the logging reminders.
- [x] **Deleting a category keeps its expenses (D28).** Done 2026-12-05 in BUILD_ORDER 6.6.
- [x] **Small fixes.**
  - A category can be created without a budget.
  - Silver and platinum cards get readable text.
  - A long merchant name is capped as you type instead of silently blocking save.

### 6.10 Design refresh (D29, D30, D38–D41, D52)
- [ ] **The dial redesign (D52).** BUILD_ORDER R1–R15. Where it differs from the list below, D52 wins.
- [ ] **Design kit (D38).**
  - Colour tokens for light and dark.
  - A type scale on the system text styles.
  - Two corner radii (14, 22).
  - Shared components: surface, buttons, sheet header, chips, progress bar, progress ring, category symbol tile, empty state, amount field.
- [ ] **SF Symbols for categories and goals (D40).** A model field, a curated picker, and no emoji left in the UI.
- [ ] **Restyled screens.**
  - Tab bar: four tabs, Settings on Home (D39).
  - Home: a status sentence ("You're on track."), a large "left to spend" with an even-pace mark, the income line, upcoming bills and card dues as date cards, categories as a two-column grid of progress rings, and goals.
  - One expense form: amount first on its own keypad (D41), merchant optional, date and card as pills, category symbol tiles with the most used first.
  - History: grouped by day, with search.
  - Bills & Cards, Insights, Settings and onboarding.
  - The remaining sheets and the Home Screen widgets.
- *Done when:*
  - text follows the phone's text-size setting
  - every icon-only button has an accessibility label
  - no screen sets fonts or colours outside the kit
  - every screen works in light mode, dark mode and Arabic
  - at the largest text size, items that sit side by side stack instead of being cut off
  - motion and haptics follow Appendix D, and Reduce Motion turns movement into fades

---

## 7. Build order & timeline

Re-planned on 2026-11-18 (D34), because no 2.4 code had landed by then. The work is 85 small steps in [BUILD_ORDER.md](BUILD_ORDER.md) (92 until D36 and D37 removed seven). This section keeps the phase order and the dates.

| Target (2026) | Phase or milestone |
|---|---|
| Nov 19 | 0 Groundwork, 1 Data model |
| Nov 21 | 2 Fixes and shared building blocks. Featuring nomination submitted in App Store Connect. |
| Nov 24 | 3 Design kit and core screens. **Checkpoint.** |
| Nov 25 | 4 Income |
| Nov 28 | 5 Bills & Cards (the riskiest sync work), then **TestFlight 1** for two-device testing |
| Nov 30 | 6 Free tier and first run. **Checkpoint.** |
| Dec 1 | 7 Everyday tools |
| Dec 3 | 8 Fast logging, with 10 Polish alongside (9 was dropped, D37) |
| **Fri Dec 4** | 11 Languages and rename. **Code freeze**: anything not solid moves to 2.5 (D9). |
| **Mon Dec 7** | 12 Release prep. **Submit 2.4**, leaving room for one rejection before the holiday review slowdown. |
| by Dec 11 | Submit the In-App Event "New Year Budget Reset" (runs Dec 28 – Jan 15). |
| Late Dec – Jan | Launch push (§12). |

- **Pace.** None of the 85 steps had landed by Nov 22, so freezing on Dec 4 needs about 6–7 a day. At 4–5 a day, use the fallback: freeze Dec 11 and submit Dec 14, which still leaves two weeks before Dec 28.
- **Dec 11.** The redesign (D52) joins 2.4: Dec 12–13 build, Dec 14 rename, TestFlight and screenshots, submit Dec 14 or 15. The cut line is in BUILD_ORDER's slip order.
- **Checkpoints.** Being more than a day behind on Nov 24 or Nov 30 means choosing between the fallback dates and cutting from the slip order in BUILD_ORDER.md.

---

## 8. Naming

**Criteria**
1. **No exact or near match in App Store search** in the US, UK, UAE, Pakistan, India, Australia and Canada.
2. **Short.** The title is 30 characters and ": Expense Tracker" takes 17, so the name must be ≤ 13 characters, ideally ≤ 9.
3. **Siri recognizes it reliably.** Easy to say, not a common dictionary word Siri mishears, and natural inside "log an expense in *Name*".
4. **Works in Arabic and German:** no awkward meaning, pronounceable.
5. **Domain and trademark available.**
6. **Fits the positioning.** Hints at cards, cash or money left is a plus. Avoid "-wise" and "-ly" patterns, which are crowded.

**Process:** Claude proposes 10–15 candidates and pre-checks them against App Store search. Ahmad checks AppTweak, domain and trademark. Pick one by **Nov 21** (Q1).

Already taken or crowded (avoid): CardCycle, Leftly, SpendLoop, Duely, Statement Day, Tallyo. Clear in US search on Oct 24 (verify again): Cashline, Pocketline.

---

## 9. ASO & metadata

### 9.1 Which listing serves which store
Each listing has its own 30-character title, 30-character subtitle and 100-character keyword field. Verify this mapping in App Store Connect.

| Listing | Stores it serves | Notes |
|---|---|---|
| English (U.S.) | US | |
| Spanish (Mexico) | US (second keyword field), Mexico | **Optional (D36).** No Spanish translation in 2.4. If used, it holds extra English keywords for the US store. Many apps do this; Apple doesn't endorse it. |
| English (U.K.) | **UK, India, Pakistan, UAE** (shown as en-GB in AppTweak) | One keyword field must serve all four |
| English (Australia) | Australia | Easiest English market (low difficulty) |
| English (Canada) | Canada | About as hard as the US |
| Arabic | Saudi Arabia, UAE | In Saudi, people search in Arabic |
| German | Germany (+ AT/CH) | |

### 9.2 Drafts (finalize after naming and the final keyword pass)
Character counts were checked on Oct 24. Keyword fields don't repeat title or subtitle words.

| Listing | Title | Subtitle | Keyword field |
|---|---|---|---|
| en-US | *Name*: Expense Tracker | Bills, Budget & Card Due Dates (30) | `organizer,reminder,subscription,money,manager,credit,debt,payoff,spending,planner,finance,cash,daily` (100) |
| en-GB | *Name*: Expense Tracker | Budget Planner & Money Manager (30) | `bill,organiser,reminder,expenses,spending,daily,subscription,savings,card,credit,finance,debt,cash` (98) |
| en-AU | *Name*: Budget Planner | Expense, Bill & Money Tracker (29) | `savings,manager,spending,expenses,finance,card,credit,cash,daily,organiser,reminder,monthly,income` (98) |
| en-CA | *Name*: Expense Tracker | Budget Planner, Bill Organizer (30) | `money,manager,spending,savings,card,credit,debt,reminder,monthly,finance,expenses,subscription` (94) |
| ar | *Name*: تتبع المصاريف (draft) | built around ميزانية / فواتير | themes: مصاريف, ميزانية, فواتير, ادخار, مدير المال, بطاقة ائتمان. Reviewed by a second model (D51), as the app's strings are. |
| de | *Name*: Ausgaben Tracker (draft) | built around Haushaltsbuch / Budget Planer | themes: Kassenbuch (41/d0), Fixkosten (30/d10), Rechnungen (27/d5), Finanzplaner, Kreditkarte. Native review required. |
| es-MX (optional, D36) | English | English | Extra English keywords for the US store, not repeating en-US words. Chosen in the final keyword pass. |

Reasoning behind these choices:
- **en-US:** credit-card terms only belong here. Bill organizer/tracker/reminder are high volume with difficulty ~0.
- **en-GB:** "money manager" is strong in all four stores (UK 45, India 54, Pakistan 41, UAE 49). "Expenses" in the UK is 45/d0, and "organiser" is the British spelling.
- **Credit cards in en-GB, en-AU and en-CA** appear in the keyword field only. "Credit card" searches in those stores mean banks or paying bills.
- **Privacy terms never go in metadata.** They have no search volume.
- **Keywords that now depend on a 2.4 feature (D15, D19, D20):** `subscription` (Subscriptions view), `savings` (savings goals), `debt` / `payoff` (card payoff helper), `income` (income tracking). If one of those features slips to 2.5, take its word out before submitting.
- **What replaced `receipt` / `scanner` (D37, 2026-11-22).** These are drafts for the final keyword pass, with Appendix A data where it exists:
  - en-US: `finance` (finance tracker 44), `cash` and `daily` (cash tracker and daily expense tracker, both 26/d0)
  - en-GB: `finance`, `debt` (UK debt tracker 27) and `cash`
  - en-AU: `monthly` and `income` (no Australian data for either)
  - en-CA: `subscription` (high volume in the US and UK; no Canadian data)

### 9.3 Other listing fields
- **Description:** lead with the four pillars. Spell out what's free and what's Pro, plus the privacy statement. Update the old "logging requires Pro" wording.
- **Promotional text** (editable without review): seasonal hooks, e.g. "New Year budget reset".
- **What's New:** a real changelog every release.
- **Later:** Custom Product Pages tied to keywords (e.g. a "card due dates" page for US card terms). Product Page Optimization tests once traffic allows.

---

## 10. Screenshots & icon

**Screenshots** (one set per listing, 6–8 each). The first three appear in search results:
1. **"Budget privately. No bank login."** Home with a big "left to spend", plus a badge row: Face ID lock · No bank login · No account · Data Not Collected.
2. **"Never miss a card due date."** Cards with a due-date notification and the *Paid* state.
3. **"Log by voice."** A Siri request ("log 1,500 at McDonald's") or the Control Center button.
4. Bills, subscriptions & upcoming payments.
5. **"See when your card is paid off."** The payoff plan with its date and interest.
6. Lock Screen & Home Screen widgets.
7. Insights, income vs spending, and savings goals.
8. 49 currencies · English / العربية / Deutsch.

Rules:
- **Demo data only,** never personal data. Use a currency matching the listing: USD, AUD, CAD, SAR (Arabic), EUR (German). The en-GB set is shared by the UK, Pakistan, India and the UAE, so pick its currency deliberately (Q3).
- **Large, readable UI crops.** Captions carry keywords, since screenshot text is reportedly read for search since mid-2025.

**Icon:**
- Currency-neutral (no "$").
- Distinctive at small size.
- Matches the app's monochrome style.
- Hints at cards or money left.
- A/B test it later via Product Page Optimization (the alternate icon has to ship in the binary).

---

## 11. App Review & release checklist

**iCloud and the data model**
- [ ] **Deploy the CloudKit schema to Production** (new models and fields) once Phase 1 of BUILD_ORDER is done, **before TestFlight 1**: TestFlight builds sync against Production. Deploy again if a later step adds a field.
- [ ] Every new model follows the CloudKit rules: defaults on all properties, optional relationships, no `@Attribute(.unique)`.
- [ ] New models are added to **both** schema lists: [SpendSnapApp.swift](../SpendSnap/SpendSnapApp.swift) and [WidgetModelContainer.swift](../SpendWiseWidgets/WidgetModelContainer.swift).
- [ ] Shared files the widget target needs (intents, entities, models) are added to the widget **membershipExceptions** in `project.pbxproj`.
- [ ] Every mutation calls `WidgetRefresh.reloadAll()` after `save()`. New hand-cached screens observe `.spendWiseDidDeleteAllData`.

**Store and review**
- [ ] Lifetime product created and approved in App Store Connect. Subscription and product display names renamed.
- [x] `NSFaceIDUsageDescription` is present for the app lock (7.1; translated in 11.2). No camera usage string is needed (D37).
- [ ] Privacy label is still "Data Not Collected" and the privacy manifest is up to date.
- [ ] **App Review notes:** what's free vs Pro, how to reach the paywall, the sandbox path, why Face ID is used, and how to try Siri and Control Center.
- [ ] The paywall shows price, period, trial terms, Restore, and Terms/Privacy links. Lifetime is labelled as a one-time purchase.

**TestFlight matrix (1–2 weeks)**

| Scenario | Covered |
|---|---|
| Two devices on the same iCloud account (sync, no duplicate categories or recurring expenses, mark-as-paid merge, savings contributions merge) | [ ] |
| A 2.3 device and a 2.4 device on one iCloud account: 2.3 doesn't crash on income, rules or payments and doesn't show them; editing a card on 2.3 keeps its 2.4 fields (`stableID`, `last4`, payoff values); cards and categories created on 2.3 get a `stableID` on 2.4 after a foreground | [ ] |
| iOS 17 (no Control Center control), iOS 18, iOS 26, iOS 27 (new Siri) | [ ] |
| Fresh install vs upgrade from 2.3 with existing data (every card and category gets its own id; the latest month's budget becomes the every-month default) | [ ] |
| Free user vs subscriber vs lifetime vs lapsed subscriber | [ ] |
| English, Arabic (RTL), German | [ ] |
| Notifications: due, statement, bills, reminders, and the 64-pending limit | [ ] |
| Income: adding income changes no spending total, budget bar, card cycle or widget figure | [ ] |
| App lock: cold launch, return from background, cancelled check, device with no passcode | [ ] |
| Card payoff: the §6.3 worked example, a zero rate, and a payment too small to clear | [ ] |
| Widgets work for a free user, a subscriber, a lifetime owner and a lapsed subscriber | [ ] |

---

## 12. Launch & growth

**In the App Store (free)**
- In-App Event **"New Year Budget Reset"** (Dec 28 – Jan 15). Events appear in search results.
- **Featuring nomination** for 2.4. Angles: privacy, Siri / App Intents, Arabic support.
- The review prompt (§6.1) builds rating velocity. DaTrack reached ~790 ratings in each of the US and UK in 7 months.

**Outside the App Store (cheap first)**
- **Reddit:** r/iosapps, r/AppHookup (Lifetime launch discount), r/budget. Also Product Hunt and Indie Hackers.
- **Gulf expat communities** (Facebook / WhatsApp groups) for the Arabic and English launch.
- **Short videos** explaining "statement date vs due date", a real point of confusion, with the app as the answer.
- **A free statement / due-date calculator** on ahmadtariq.co with a Smart App Banner and campaign link.
- **Cross-promotion** from Circa. **Offer codes** for creators and newsletters.

**Paid**
- **Apple Search Ads:** no US spend until conversion is proven. US finance runs ~$3.80 per tap and ~$7 per install, versus ~$17 first-year net per payer. Use it for keyword popularity data. Small tests in the UAE and Pakistan after 2.4.

**Tracking:** a campaign link (`pt` / `ct`) per channel so App Store Connect attributes downloads.

---

## 13. Measurement

Built-in and private (no SDKs, D7). Review every **Monday**.
- **App Store Connect → App Analytics:** impressions and page views by **source** (Search / Browse / Web / App referrer) and by **country**. Also conversion rate, first-time downloads, sessions, retention (opt-in users), crashes, campaign links.
- **App Store Connect → Subscriptions:** trial starts, trial → paid, renewals, refunds, lifetime purchases.
- **Ratings** count and average per country.
- **Keyword ranks:** spot-check the §9 terms in AppTweak (until the trial ends Oct 29), then via Apple Search Ads popularity and manual search.

---

## 14. Risks

| Risk | Mitigation |
|---|---|
| The big release slips past the holiday window | Riskiest work first (§7). Hard freeze Dec 4. Slip rule (D9). |
| Duplicate recurring expenses across devices | Deterministic `recurrenceKey` + reconciler. Two-device TestFlight case. |
| CloudKit Production schema not deployed | Checklist item in §11. Sync breaks for live users without it. |
| Notification limit (64 pending) | Schedule only the next occurrence. Priority order. Reschedule on foreground. |
| Siri mishears the new name | Naming criterion 3. Test phrases on devices before locking the name. |
| Arabic RTL layout bugs / weak translations | Dedicated RTL QA pass (11.3). Agent passes (D50) and a second model's review (D51); users' reviews after launch. |
| App Review rejection (paywall clarity, Face ID string, keyword-stuffed titles) | §11 checklist. Keep titles natural. Detailed review notes. |
| No 2.4 code had landed by Nov 22, so finishing 85 steps by Dec 4 needs about 6–7 a day | Riskiest sync work before the free tier (§7). Checkpoints on Nov 24 and Nov 30. Slip order in BUILD_ORDER.md. Fallback: freeze Dec 11 and submit Dec 14, still two weeks before Dec 28. |
| Income leaks into spending totals | Low since D27: income is a separate model, so no spending total reads it. The TestFlight case in §11 stays. |
| A keyword promises a feature that slipped | Re-check the keyword fields against shipped features at code freeze (§9.2). |
| Upgrading from 2.3 may give every existing card and category the same `id` | A one-time fix gives any shared id a fresh value (BUILD_ORDER step 1.1). Upgrade case in §11. |

---

## 15. Open questions

| # | Question | Owner | Due |
|---|---|---|---|
| Q1 | Final app name | Ahmad (Claude shortlists) | **Nov 21** (overdue; was Nov 13) |
| Q2 | Raise Yearly in US/UK/AU/CA? Lower local prices in PK/IN? (No general price cut: D45.) | Ahmad | Nov 27, before `sw_lifetime` is created in App Store Connect |
| Q3 | Currency for the shared en-GB screenshot set (GBP vs neutral/multi) | Ahmad | screenshot production |
| ~~Q4~~ | ~~Who reviews the Arabic and German translations~~ **Resolved by D50:** agent review, and a native speaker reads the store set; the native read replaced by a second model's review in D51. | Ahmad | done Dec 9 |
| ~~Q5~~ | ~~Lock Screen widgets: Pro or Free?~~ **Resolved by D21:** all widgets are free. | Ahmad | done Nov 10 |
| ~~Q6~~ | ~~Spanish keyword set~~ **Resolved by D36:** Spanish is dropped from 2.4. | Claude | done Nov 22 |
| ~~Q7~~ | ~~Savings goals: one free, or fully free?~~ **Resolved by D24:** one goal free, unlimited in Pro. | Ahmad | done Nov 11 |
| ~~Q8~~ | ~~What can a free user do with cards?~~ **Resolved by D35:** add them as payment methods; cycles, alerts, mark-as-paid and payoff are Pro. Amended by D44: cycles and mark-as-paid are free too. | Ahmad | done Nov 18 |
| ~~Q9~~ | ~~Show card due dates in the free widgets to free users?~~ **Resolved by D44:** yes. Due dates are free in the app too, so the widgets need no Pro check. | Ahmad | done Dec 5 |

---

## 16. Out of scope for 2.4 (candidates for 2.5+)
- In-app quick-type bar ("coffee 4.50"). It reuses the 2.4 parser.
- Payoff across several cards (which to pay first). Rewards / cashback per card.
- Shared or family books, Apple Watch, iPad.
- A trial reminder: a local notification two days before the free trial turns into a payment, which would let the paywall's timeline add a reminder step (left out of 2.4 on 2026-12-05).
- **Moved into 2.4 on 2026-11-10:** savings goals (D19) and the card payoff helper (D20, the first slice of the debt payoff planner).
- **First to move to 2.5 if we fall behind** (the slip order in BUILD_ORDER.md): Siri confirmation buttons, the pickers and info sheets restyle, card payoff, the PDF statement, CSV export.
- **Dropped on 2026-11-22:** Spanish (D36), until there is a keyword source for it, and receipt scanning (D37), unless users ask for it.
- **Not planned (privacy decisions D5–D7):** Apple Pay auto-logging (re-confirmed in D22), SMS / bank-notification logging, cloud AI.

---

## Appendix A — Keyword research (AppTweak, iPhone, 2026-10-24)

Volume is 0–100 (5 = AppTweak's floor, essentially no searches). d = difficulty. Context apps: Tappy (round 1), DaTrack (round 2), CardStack (round 3).

**US (en-US):**
- **Core:** budget app 64/d20 · money manager 50/d10 · expense tracker 49/d10 · receipt scanner 49/d21 · money tracker 45/d11 · finance tracker 44/d20 · spending tracker 42/d20 · budgeting app 41/d20 · budget tracker 40/d20 · personal finance 38/d38 · spending 37 · expense 36/d0 · monthly budget 35 · budget 35 · budget planner 30/d11 · expense manager 30/d0 · simple budget 27 · cash tracker 26/d0 · daily expense tracker 26/d0
- **Bills, cards and debt:** bill organizer **53/d0** · bill tracker **45/d0** · subscription tracker **45/d0** · bill pay 40/d25 · debt 36/d6 · debt tracker 34/d0 · card manager **34/d0** · payment tracker 34/d0 · bill reminder 31/d0 · credit card payoff 28/d12 · debt payoff 27/d0 · bills 26/d4 · credit card manager 25/d9 · credit card tracker 21/d0 · credit card 53/d50 (bank intent)
- **At the floor:** statement date, billing cycle, due date reminder, credit card due date / payment reminder / bill reminder, and every privacy phrase (private / offline / manual / secure budget, budget without bank, no-account).

**UK (en-GB):**
- budget planner 55/d31 · budget 50/d20 · budget tracker 48/d21 · money manager 45/d9 · expenses **45/d0** · expense tracker 44/d12 (DaTrack #1) · money tracker 41/d20 · bill tracker 40/d14 · bills 40 · receipt scanner **40/d0** · spending tracker 39/d20 · subscription tracker 39/d9 · finance tracker 38 · savings tracker 38 · budget app 35 · bill organiser 31 · money planner 29 · debt tracker 27 · debt 27
- Credit-card terms at the floor. "Credit card" autocompletes to banks and bad-credit cards.

**India (en-GB):**
- money manager 54/d11 · expense tracker 53/d8 · expense manager 47/d0 · money tracker 43/d2 · budget tracker 40/d0 · budget 39 · spending tracker 38/d6 · hisab kitab 38/d0 · expense 37 · budget planner 36/d10 · daily expense tracker 36 · finance tracker 34 · personal finance 26
- Credit-card searches are bank or bill-payment intent: credit card 51, credit card payment 35, to bank transfer 33.

**Pakistan (en-GB):**
- khata 46/d42 · money manager 41/d31 · expense tracker 33/d10 · expense manager 30 · expense 29. Most other terms at the floor (small store).

**UAE (en-GB + Arabic):**
- money manager 49/d13 · budget 48/d19 · expense tracker 40/d13 · مصاريف 33/d3 · money tracker 32 · expense manager 31 · budget planner 29 · daily expense tracker 25
- "Credit card" 37 is bank names.

**Saudi Arabia (Arabic):**
- budget 56/d26 · مصاريف 53/d15 · money manager 42/d3 · ميزانية 37/d24 · ادخار 36/d39 · فواتير 29/d0 · expense manager 21. English "expense tracker" is only 5.
- بطاقة (card) autocompletes to loyalty and prepaid brands.

**Australia (en-AU):**
- budget planner 54/d16 · budget 54/d16 · money 53 · money manager 46/d11 · money tracker 40/d8 · savings tracker 40/d4 · expense tracker 38/d5 · budget tracker 38/d8 · bill tracker 38/d2 · budget app 37 · finance tracker 37 · receipt scanner 37 · spending tracker 33/d5 · expenses 31/d4
- Subscription and credit-card terms at the floor.

**Canada (en-CA):**
- budget planner 57/d39 · budget 56/d41 · budget tracker 50/d30 · money manager 50/d23 · spending tracker 48/d25 · expense tracker 44/d19 · receipt scanner 41/d29 · money tracker 40/d18 · savings tracker 38/d12 · budget app 37/d41 · bill tracker 36/d17 · expenses 34/d7 · monthly budget 30 · receipt tracker 30/d5 · bill organizer 29/d4 · expense manager 23/d6

**Germany (German):**
- finanzen 56/d52 · ausgaben tracker 52/d26 · finanzplaner 50/d36 · kreditkarte 49/d71 · sparen 48 · budget 46 · budget planer 43/d32 · kassenbuch 41/d0 · ausgaben 40/d29 · haushaltsbuch 34/d29 · fixkosten 30/d10 · rechnungen 27/d5

## Appendix B — Competitors & benchmarks

| App | Signal | Hook | Pricing | Languages |
|---|---|---|---|---|
| Tappy (Jun 2026) | #12 top-grossing finance app in India, #17 in Pakistan; 535 India ratings | Log without opening the app (Siri, Back Tap, widgets); "free forever" core | ₹79 / ₹499 / ₹1,999 | EN |
| DaTrack (Mar 2026) | Top-50 grossing in UK, Australia, Canada; ~790 ratings each in US and UK | Per-store titles; AI typed entry + receipts | £4.99/mo, £29.99/yr, £69.99–99.99 lifetime | 8 |
| Fleur (2022) | Charts in US, UK, Australia, Canada, Germany | Bills in every subtitle; per-store titles | A$9.99/mo, A$49.99–59.99/yr | 28 |
| Kharcha Book (2022) | #6 top-grossing in Pakistan | Shared khata books | Rs 300/mo, Rs 1,000/yr | EN |
| TapSheet (Jan 2026) | #14 top-grossing in Pakistan, #10 in Canada | Onboarding quiz → plan → hard paywall | $5.99/wk, $9.99/mo, $29.99/yr | EN |
| Quanto (Jan 2026) | UAE #29, India #18 top-grossing | AI entry (third-party AI), Control Center, Siri | $2.99/mo, $24.99/yr, $59.99 lifetime | 13 |
| Card trackers (CardStack, MyCards, Cardsy, DueDate, CardBee…) | All < 60 ratings | Card-only | — | — |
| CardPointers / MaxRewards | 10k / 17k US ratings | Rewards optimisation (different job) | — | — |
| Bills Organizer & Reminder | 25k US ratings | Bills | — | — |

**Per-store title examples:**
- DaTrack: US/UK "Expense Tracker – DaTrack"; AU/CA "Budget Planner: DaTrack"
- Fleur: 4 variants
- Fudget: "Monthly Budget Planner" / "Budget Planner" / "Budget Tracker"

**Free vs Pro in the niche (researched 2026-12-05, for D44).** From store listings, developer pages and reviews. Several splits come from third-party write-ups, and Fleur, Buddy and Cashew publish none.
- **Logging** is free everywhere except hard-paywall apps (Copilot, Monarch, YNAB, TapSheet). A cap on entries is rare and found only in small apps: Budgetpeer (20 a month), Fudget (250 in all). Expense Hunter had a cap and dropped it. Tappy says logging and history are always free; its developer says a 50-expense count in Settings belongs to the Pro trial, and a review complains that logging stopped after about 15 days.
- **Past months:** nobody locks them by month. Goodbudget comes closest, with 1 year of history free and 7 in Premium.
- **Charts and trends** are usually paid: Tappy, DaTrack, Wallet, Monefy.
- **Most apps limit counts, not features:** Spendee 1 wallet and 1 budget, Wallet 3 accounts, Money Lover one each of wallet, budget, recurring item and bill, Monefy 1 account, Bobby about 5 subscriptions.
- **Recurring transactions** are paid in Quanto and DaTrack.
- **Card and bill reminder apps** keep due reminders and mark-as-paid free, and charge for more cards (CardBee) or richer reminders (Payment Calendar, AllPaid).
- **Conversion:** RevenueCat 2026 puts freemium at 2.1% of downloads paying by day 35, against 10.7% behind a hard paywall. A free tier has to leave limits people reach as they use the app.

**Sync, charts and price (researched 2026-12-05, for D45).** From App Store listings, developer pages and RevenueCat's reports.
- **Sync splits by how the app stores data.** Apps that keep data on the phone and sync through iCloud or the user's own Drive mostly charge for it: MoneyCoach, Money Pro, Xpenses and Spending Tracker say so in their listings, Monefy according to reviews, Tappy by Ahmad's check; Amounts and Balance keep it free. Apps with their own accounts and servers keep sync free and charge for limits, sharing and bank links: Spendee, Goodbudget (2 devices free, 5 in Premium), Money Lover, Toshl, Cashew. Bear keeps CloudKit sync in Pro beside other features.
- **The guidelines:** 4.10 forbids monetizing "iCloud storage" itself; 3.1.2(a) lists "cloud support" as a fair use of a subscription. One developer rejected under 4.10 reports Apple asked for the feature to be bundled with others.
- **DaTrack** (top-50 grossing in the UK, Australia and Canada): free is manual logging, calendar, reminders and CSV export; Pro is charts and statistics, budgets by category, recurring expenses and bills, and AI logging.
- **Card reminder apps** that charge do it by card count (kardfolio: 5 free).
- **When people buy:** about 82% of trial starts happen on install day (RevenueCat 2025), so the paywall after onboarding is the main sale. Trials of 17+ days convert at a median 42.5%, against 25.5% for 4 days or less (RevenueCat 2026).
- **Price:** higher-priced apps turned downloads into trials at about twice the rate of low-priced ones, 9.8% against 4.3% (RevenueCat 2025).

## Appendix C — Sources
- RevenueCat, State of Subscription Apps 2026: https://www.revenuecat.com/blog/growth/subscription-app-trends-benchmarks-2026
- Adapty, App Store conversion benchmarks: https://adapty.io/blog/app-store-conversion-rate/
- SplitMetrics, Apple Search Ads benchmarks: https://www.splitmetrics.com/blog/apple-search-ads
- Adapty, Custom Product Pages: https://adapty.io/blog/custom-product-pages-app-store/
- Apple Developer Forums, App Shortcut phrase limits: https://developer.apple.com/forums/thread/779109 · https://developer.apple.com/forums/thread/782605
- WWDC25 interactive snippets / App Intents: https://developer.apple.com/videos/play/wwdc2025/281 · https://developer.apple.com/videos/play/wwdc2025/275
- Siri AI & App Intents in iOS 27: https://www.cultofmac.com/news/siri-ai-third-party-apps-ios-27
- Competitor listings: Tappy https://apps.apple.com/in/app/id6777520962 · DaTrack https://apps.apple.com/gb/app/id6760328162 · Fleur https://apps.apple.com/au/app/id1621020173 · Quanto https://apps.apple.com/us/app/id6749017099 · Kharcha Book https://apps.apple.com/pk/app/id1608360032 · TapSheet https://apps.apple.com/us/app/id6757964945
- AppTweak keyword data: Ahmad's AppTweak workspace (trial), pulled 2026-10-24.
- Free vs Pro research, 2026-12-05 (D44): Tappy https://play.google.com/store/apps/details?id=com.tappy.expenses · Spendee https://millennialmoney.com/spendee-review · Wallet https://www.techradar.com/reviews/wallet-finance-management · Money Lover https://note.moneylover.me/what-special-about-money-lover-premium/ · Goodbudget https://goodbudget.com/help/billing/subscribe-to-goodbudget/ · Bobby https://www.macstories.net/reviews/bobby-subscription-tracking-made-easy/ · CardBee https://apps.apple.com/us/app/cardbee-credit-card-reminder/id6800172529 · Payment Calendar https://apps.apple.com/in/app/payment-calendar-bill-planner/id6779705923 · AllPaid https://lagerland.app/apps/allpaid/ · Budgetpeer https://www.budgetpeer.com/ · Expense Hunter https://apps.apple.com/us/app/expense-hunter-money-tracker/id6752562601 · RevenueCat https://www.revenuecat.com/blog/growth/hard-paywall-vs-freemium
- Sync, charts and price research, 2026-12-05 (D45): App Review Guidelines https://developer.apple.com/app-store/review/guidelines/ · 4.10 forum thread https://developer.apple.com/forums/thread/767043 · Bear https://bear.app/faq/features-and-price-of-bear-pro/ · MoneyCoach https://apps.apple.com/us/app/id989642198 · Money Pro https://apps.apple.com/us/app/id972572731 · Spending Tracker https://apps.apple.com/us/app/id6711355457 · Xpenses https://apps.apple.com/app/id6743875432 · Amounts https://apps.apple.com/us/app/-/id738654899 · Balance https://apps.apple.com/app/id1606536498 · Spendee https://www.spendee.com/premium · Goodbudget https://goodbudget.com/help/mobile-apps/device-limit-reached/ · Toshl https://toshl.com/pricing · Cashew https://cashewapp.web.app/faq.html · DaTrack https://appshunter.io/ios/app/daily-expense-tracker-datrack/id6760328162 · kardfolio https://apps.apple.com/us/app/-/id6759400652 · RevenueCat 2025 https://revenuecat.com/state-of-subscription-apps-2025 · RevenueCat trial length https://www.revenuecat.com/blog/growth/free-trial-length
- Export research, 2026-12-06 (D46): Revolut https://help.revolut.com/help/profile-and-plan/managing-my-account/account-statement-per-chosen-currency/ · Monzo https://monzo.com/help/budgeting-overdrafts-savings/exporting-my-transactions · Monzo Community https://community.monzo.com/t/custom-date-ranges-for-export-bank-statements/50298 · Apple Card https://support.apple.com/en-ae/102284 · Pocket Clear https://pocketclear.app/help/export.html · Spending Tracker https://apps.apple.com/us/app/id548615579 · Money Lover https://moneylover.zendesk.com/hc/en-us/articles/36369130766617 · Wallet https://support.budgetbakers.com/hc/en-us/articles/7151606064018 · Copilot https://help.copilot.money/en/articles/5944414-exporting-your-transaction-data · YNAB https://support.ynab.com/en_us/how-to-export-plan-data-Sy_CouWA9 · Monarch https://help.monarch.com/hc/en-us/articles/15526600975764
- Design research, 2026-11-26/27: App Store screenshots of Copilot, Monarch, Dime, YNAB, Luna, Things 3, Structured, Gentler Streak, Flighty and Revolut; Cecilia Kim, "I'm Launching My First App. Here's How I Designed It (15 steps)" https://www.youtube.com/watch?v=VlMj58MTz0Q ; Calm Technology principles https://en.wikipedia.org/wiki/Calm_technology ; Sketch interview with Gentler Streak https://sketch.com/blog/gentler-streak

---

## Appendix D — Design tokens and feel (D38–D42, D52)

The source of truth for step R1 onwards. The design canvas (Ahmad's private claude.ai artifact): https://claude.ai/artifact/UXM7aPRsf5CoBJx4GXGV4t. Build to its pages "The whole app" and "Dial at the bottom"; on the first, "The other idea: months on a dial" was turned down. The other pages, and the two earlier canvases ([SpendWise Redesign](https://claude.ai/artifact/BAgFj4JUPoYLQJMWPVEPyc), [SpendWise Inspiration](https://claude.ai/artifact/BvPfSGVkqibxoDmv1PsiFX)), are history.

**Colours**

| Token | Light | Dark | Use |
|---|---|---|---|
| canvas | `#F0F1F3` | `#08090A` | screen background. Cool on purpose: warm cream reads as AI-made. |
| surface | `#FFFFFF` | `#141517` | the widgets, and cards on screens not yet redrawn |
| sunken | `#E4E6EA` | `#1C1E21` | fields, pills, icon buttons, segmented control |
| hairline | `#D9DCE1` | `#24262A` | dividers, bar tracks (inside a surface: `#E6E8EC` / `#222428`) |
| ink | `#0E0F11` | `#F3F4F5` | text, primary buttons, on-track bars |
| inkSecondary | `#63676E` | `#9A9EA6` | labels, secondary text |
| inkTertiary | `#858A93` | `#6E737B` | currency symbol on large amounts, chevrons. Large text only (3:1). |
| juniper | `#1F6F62` | `#4ED3AE` | income, paid, links, goal bars, the "usual" mark, selected tab in dark |
| amber (text) | `#9A5B00` | `#F0B45A` | close to limit (from 85%), due within 3 days |
| amber (fill) | `#E2A23B` | `#F0B45A` | bars and rings when close |
| coral (text) | `#B3261E` | `#FF7B6E` | over budget, errors |
| coral (fill) | `#D9483B` | `#FF7B6E` | bars and rings when over |
| dome, top to bottom | `#26282B` → `#0C0D0E` | `#1F2124` → `#121315` | the dial and the Pro panels |
| needle | `#4ED3AE` | `#4ED3AE` | the dial's needle, income on black, the save key |

On track gets no colour. Every status also has words ("Rs800 left", "Rs400 over", "in 2 days", "Paid").

**Category tones** (tint / symbol ink; dark tint is the given colour at 16% opacity)

| Tone | Light tint | Light ink | Dark tint base | Dark ink |
|---|---|---|---|---|
| Sand | `#F1E9DC` | `#7A5A2B` | `rgb(214,180,130)` | `#D9BC8E` |
| Sage | `#E3ECE3` | `#3F6B47` | `rgb(140,190,145)` | `#9CCBA2` |
| Cocoa | `#EEE5DE` | `#6B4A35` | `rgb(190,150,120)` | `#CFAE95` |
| Mist | `#E3E9F1` | `#3A5579` | `rgb(140,165,205)` | `#A6BCDD` |
| Lilac | `#ECE6F2` | `#5E4A80` | `rgb(170,150,205)` | `#BFAEDD` |
| Butter | `#F4EDD3` | `#7A6516` | `rgb(215,195,120)` | `#D9C88A` |
| Rose | `#F3E3E3` | `#8A3B3B` | `rgb(215,140,140)` | `#E0A6A6` |
| Stone | `#E6E8EC` | `#5A5E65` | `rgb(160,164,172)` | `#B3B6BC` |

**Type:** SF Pro everywhere, amounts included, on the system text styles, with `.monospacedDigit()`. A screen's title is about 20 semibold; section heads 20 bold; rows 17 medium, with 14 regular beside or under; the one large number 64 semibold with its currency symbol at 26 (the Add screen's amount 92). Large numbers are tightened slightly (about −2), never in Arabic. Amounts in rows drop the currency symbol; large ones keep it.

**Shape and space:** radii 14 (controls) and 22 (surfaces), `.continuous`; capsules for pills. Spacing in steps of 4 (4, 8, 12, 16, 20, 24, 32, 40), screen margins 20, 44-point touch targets. One shadow in light mode (`0 1 2 / 4%` plus `0 8 24 / 5%` of ink); dark mode uses hairlines instead.

**The dial (D52):** a black dome, radius 330, full width, 285 tall above the tab bar, pinned to the bottom of Home. On its rim, radius 296, a tick a day over 74°; past ticks white, coming ones 28% white; a white dot outside the rim on a day with something due; the green needle and its number on the chosen day, with a small green dot on today when that isn't it. Inside the rim, a 13-point arc of the budget used, white on 13% white. In the middle, what's left; below, income, the + (60, a white circle), spent. On a small iPhone the radius is 300 and the number 52. Over or close to the budget, the arc and number take the dark-mode coral or amber, as the dome is black in both modes; with no budget, the arc is empty and the number is the spending. On the Add screen the radius is 400, the rim holds the categories, and the keys are 80-point circles.

**Rows:** 45–62 tall, no card and no tinted circle, hairlines between them; a date column 72 wide where a row has a date ("13 Sun"); cards as small real cards (64 wide, at a card's proportions, in the card's colour). Bars 7–8 tall. Category symbols stay in History, the Add screen and the pickers, plain.

**Motion and haptics**
- Numbers roll (`.contentTransition(.numericText())`) only when money actually moves, and only after the sheet that changed them has closed. While typing on the keypad, digits swap with no animation.
- Springs are short (about 0.35 s) with little bounce. Pressed rows and cards scale to 97%.
- One haptic per action, never two at once: success on save and on mark-as-paid, warning once when a save crosses 85% or 100%, selection on month change and on picking a category, medium impact on delete.
- Progress bars and rings grow from zero the first time a month is shown, not on every scroll.
- Reduce Motion turns slides and springs into fades and swaps numbers instead of rolling them. Haptics stay.
- Empty states: one symbol, one sentence, one button. Errors say what went wrong, why, and what to do.
