# Build Order — v2.4 relaunch

> [MASTER_PLAN.md](MASTER_PLAN.md) says **what** ships in 2.4. This file says **in what order** we build it, as small numbered steps done one at a time.
> Created 2026-11-18. It replaces the week-by-week table in MASTER_PLAN §7, whose dates are stale: no 2.4 code had landed by Nov 18.
> On 2026-11-22, D36 and D37 dropped Spanish and receipt scanning: step 11.6 and all of Phase 9 are gone, leaving 85 steps. On 2026-11-24, step 1.4 (CloudKit schema in Development) was added, making 86, and step 11.7 (month labels on the Islamic calendar), making 87. On 2026-11-25, step 2.5a (one budget row per month) was added, making 88. On 2026-11-27, the design work (D38–D41) added steps 3.4a and 3.4b (category symbols) and split 3.5 into 3.5a and 3.5b (the keypad), and D42 added step 7.2a (hide amounts), making 92. On 2026-12-01, step 3.5c (Save in the expense form's header) was added, making 93, and step 3.9a (the Categories screen), making 94. On 2026-12-02, step 4.4 was split into 4.4a–4.4c (about 380 lines, not 130), making 96. Later that day, step 5.2 was split into 5.2a and 5.2b (about 250 lines, not 120), making 97.
> Tick a step when it lands. The rules for step size and workflow are in [CLAUDE.md → Working in steps](../CLAUDE.md#working-in-steps).

**Contents:** How a step works · Status board · Decisions this order builds on · Phases 0–12 · Ahmad's track · Slip order · Schedule check

---

## How a step works

1. Take the first unticked step, or a ⇄ step in a separate session.
2. Claude posts a short plan in chat (files, approach, estimated size, how it will be checked). Ahmad says go.
3. Claude builds it. A step adds or changes about 150 lines of Swift at most, never more than 200. Anything bigger is split into `3.5a`, `3.5b`… and written into this file before coding starts.
4. Both targets build, and the step's **Done when** line is checked in the simulator or with a scratch harness.
5. Tick the box here. When a feature's last step lands, tick its box in MASTER_PLAN §6 too. Claude says the step is ready to commit, and Ahmad commits it in Xcode. He also sets the version and build number there.

Sizes are estimates of added or changed Swift lines. Deletions, String Catalog data, asset JSON, `project.pbxproj` and docs don't count.

**Tags**
- **⇄** needs only the steps it names, so it can run in a parallel session.
- **Pro** is gated with `requirePro` (built in 2.8).
- **✂** is on the slip list.

---

## Status board

| Phase | Steps | Target finish | Done |
|---|---|---|---|
| 0 Groundwork | 3 | Nov 19 | 3 |
| 1 Data model | 4 | Nov 19 | 4 |
| 2 Fixes and shared building blocks | 9 | Nov 21 | 9 |
| 3 Design kit and core screens | 17 | Nov 24 | 17 |
| 4 Income | 6 | Nov 25 | 6 |
| 5 Bills & Cards | 15 | Nov 28 | 3 |
| 6 Free tier and first run | 11 | Nov 30 | 0 |
| 7 Everyday tools | 6 | Dec 1 | 0 |
| 8 Fast logging | 11 | Dec 3 | 0 |
| 9 Receipt scanning: dropped (D37) | 0 | — | — |
| 10 Polish | 4 | Dec 4 | 0 |
| 11 Languages and rename | 7 | Dec 4 | 0 |
| 12 Release prep | 4 | Dec 7 | 0 |
| **Total** | **97** | Freeze Dec 4, submit Dec 7 | **42** |

Phases run in order: Bills & Cards (the riskiest sync work) comes before the free tier, as MASTER_PLAN §7 decided. Phase 10 can run alongside 8 in a parallel session.

---

## Decisions this order builds on

All of these are recorded in MASTER_PLAN §3. The ones added for this build:
- **D25** A card shows its last closed statement until that statement's due date.
- **D26** The monthly budget gets an "every month" default. A month's own budget overrides it.
- **D27** Income is its own model, so 2.3 devices on the same iCloud never count it as spending.
- **D28** Deleting a category moves its expenses to "Other".
- **D29** Five tabs: Cards becomes "Bills & Cards", goals live on Home, and the + button offers Expense and Income.
- **D30** The design kit comes before any new screen. Existing screens are restyled in the step where they gain features.
- **D31** Merchant memory uses the merchant's most recent expense, then a bundled list. No new model.
- **D32** Income sources are a fixed list: Salary, Business, Freelance, Gift, Other.
- **D33** Card-alert lead days are set per device.
- **D35** Free users can add cards as payment methods. Cycles, alerts, mark-as-paid and payoff are Pro.
- **D36** No Spanish in 2.4. The languages are English, Arabic and German.
- **D37** No receipt scanning in 2.4, so no camera permission and no Scan in the + menu.
- **D38** The visual language is "a quiet ledger": neutral, ink actions, Juniper as the one signature colour, amber and coral only for attention. Every token value, the motion rules and the design canvas links are in MASTER_PLAN Appendix D.
- **D39** Four tabs. Settings moves to a button on Home.
- **D40** SF Symbols replace emoji for categories and goals, through new `symbolName` and `toneRaw` fields.
- **D41** The expense form has its own keypad.
- **D42** An eye button on Home hides every amount, per device.
- **D43** One + opens the form on Expense; Expense / Income is a switch at the top of the form, not a menu on the +.

**Still open:** **Q9**, whether the free card widgets show due dates to free users (MASTER_PLAN §15). It is needed before step 6.1.

---

## Phase 0 — Groundwork (nothing changes for users)

- [x] **0.1 Version number and dead code** · ~10 lines
  - Set `MARKETING_VERSION` to 2.4 for both targets (it is 1.0 today) and bump the build number. Ahmad does this himself in Xcode.
  - Delete the unused `ExpenseCard`, `CategoryMacroCard`, `TabPill` (with `InsightsTab` and its one `@State`), `CompactHeader`, `UnlockPro`, `UpgradeToPro`, `CurrencyUtil.format`, `format2`, `round2` and `idealToDate`.
  - Keep the unused `Settings.proUnlocked` and `iCloudSyncOn` fields: 2.3 devices still sync them, and removing them gains nothing.
  - *Done when:* both targets build and the app behaves exactly as before.
- [x] **0.2 One home for the app's name and links** · ~60 lines
  - Add an `AppInfo` type shared with the widget target. It holds:
    - the display name and Pro name
    - the App Store id and write-review URL
    - the support email
    - the terms and privacy URLs
  - Replace the 8 hard-coded "SpendWise" texts in onboarding, notifications, the paywall, Settings and widget descriptions.
  - Internal identifiers stay as they are: bundle IDs, `SpendWise://`, the CloudKit container and the App Group.
  - *Done when:* "SpendWise" appears in Swift code only in `AppInfo` and internal identifiers, so the rename (11.6) is a one-line change.
- [x] **0.3 String Catalogs** · ~10 lines
  - Add `Localizable.xcstrings` to the app and widget folders, and add `ar` and `de` to the project's known regions. Extraction is already on (`SWIFT_EMIT_LOC_STRINGS`).
  - `xcodebuild` doesn't write strings back, so the catalogs are filled with `xcstringstool sync` from the build's `.stringsdata` (command in CLAUDE.md → Strings and languages).
  - *Done when:* both catalogs list their target's strings and both targets build. From here on, every new user-facing string goes through a catalog.

## Phase 1 — Data model (one pass)

Every new model and field lands here, before any feature uses it. Each one:
- follows the CloudKit rules in CLAUDE.md
- is added to both schema lists
- if it is a new model file, is added to the widget target's `membershipExceptions`

Relationships are optional and have inverses, because CloudKit requires both.

- [x] **1.1 New fields on existing models** · ~110 lines
  - `CreditCard` gains `stableID`, `last4`, `amountOwed`, `yearlyRate` and `plannedPayment`.
  - `CategoryEntity` gains `stableID` and `systemKey`: empty for the user's own categories, and `food`, `other`… for seeded ones.
  - `Expense` gains `recurrenceKey`.
  - `Settings` gains `defaultMonthlyBudget`, `defaultPaymentMethodRaw` and `defaultCardID`, and `SettingsReconciler` merges them.
  - `stableID` is `UUID?`, `nil` by default, set in `init`. It is not called `id`, because that would replace SwiftData's identity in `ForEach`. A non-optional default would also give every migrated row, and every row synced from a 2.3 device, the same value.
  - `IdentityBackfill` gives a fresh id to any card or category whose `stableID` is `nil`. It runs at launch and on every foreground, because 2.3 devices keep creating rows without one. It never changes an id that is set. Readers must handle `nil` until it runs.
  - *Done when:* a 2.3 install with real data upgrades with every expense, budget, card and category intact, and every card and category has a distinct `stableID`.
- [x] **1.2 Income, recurring rules, statement payments** · ~120 lines
  - Enum-backed fields are stored as raw `String`s, so a value from a newer version reads as a fallback instead of failing to decode. The raw values are permanent once deployed.
  - `Income`: `amount`, `date`, `monthKey` (set in `init`), `sourceRaw` (`salary`, `business`, `freelance`, `gift`, `other`; D32), `note`, `recurrenceKey`.
  - `RecurringRule` holds:
    - `stableID: UUID?`, set in `init`. Recurrence keys are built from it. A rule with no id generates nothing, so two rules can never share keys and have the 5.9 cleanup delete each other's entries.
    - `name`, `amount`, and `kindRaw` (`expense`, `income`)
    - `frequencyRaw` (`weekly`, `biweekly`, `monthly`, `yearly`) and `startDate`, which also fixes the day of the month
    - optional `category` and `card`, `paymentMethodRaw`, `incomeSourceRaw`
    - `isSubscription`, `reminderDays: Int?` (`nil` means no reminder, `0` means on the day), `isActive`, `createdAt`
    - `generatedThrough: Date?`: how far entries have been created, so a deleted entry stays deleted and a resumed rule skips the paused months
  - Deleting a card or category clears its link on a rule (`.nullify` inverses on both).
  - `StatementPayment`: `card` (deleting a card deletes its payments), `statementKey` (the closing date as a POSIX Gregorian `yyyy-MM-dd` string, so every device groups it the same), `amountPaid`, `paidInFull`, `paidAt`.
  - All three go into both schema lists and the widget's `membershipExceptions`. The lists must match: the widget opens the same file, and a list missing a model could migrate that model's table away.
  - *Done when:* both targets build, the schema lists match, and a 2.3 store upgrades straight to 1.2 with all data intact. A debug check shows that deleting a card and a category clears a rule's links and deletes the card's payment.
- [x] **1.3 Savings goals, and delete-all for every new model** · ~90 lines
  - `SavingsGoal`: name, emoji, target, optional target date, created at.
  - `GoalContribution`: amount (negative for a withdrawal), date, goal.
  - "Delete all data" also removes the five new models, deleting children before parents.
  - *Done when:* delete-all leaves no rows of any model, and the app shows its empty state without crashing.
- [x] **1.4 CloudKit schema in Development** · ~40 lines · needs 1.3
  - CloudKit's Development database only gains a field when a record carrying it syncs. Empty optionals (`defaultCardID`) and models with no rows yet (everything from 1.2 and 1.3) would be missing, so deploying them to Production would leave them out.
  - A DEBUG-only launch argument, `-initCloudKitSchema`, calls Apple's `initializeCloudKitSchema()` on an `NSPersistentCloudKitContainer` built from the same SwiftData models. It uploads placeholder records for every model and field, then deletes them. It only works against Development.
  - With the argument, the app does not boot normally: it never opens the real store or starts sync. It uses a throwaway store in the temp folder, shows the result and stops. Without the argument nothing changes, and release builds don't contain it.
  - Ahmad signs the simulator into iCloud. Claude runs the app with the argument.
  - Run it again whenever a later step adds a field or model, before deploying again.
  - *Done when:* the CloudKit console's Development schema shows every model from both schema lists, with every field, including `defaultCardID` and the 1.2 and 1.3 models.

**Milestone: CloudKit schema to Production (12.3).** Once Phase 1 is done and checked, including 1.4, Ahmad deploys the schema. It must happen before TestFlight 1, because TestFlight builds sync against Production. After deploying, fields can be added but never renamed, removed or retyped.

## Phase 2 — Fixes and shared building blocks

- [x] **2.1 One amount parser for every input** · ~100 lines · ⇄ needs 0.1
  - Follows the user's locale. Accepts `12.50`, `12,50`, `1,250.00`, `1.250,00`, Arabic-Indic and Persian digits, and a stray currency symbol.
  - Used by the expense, budget, category and card fields, which use three different parsers today.
  - *Done when:* a harness gives:
    - 12.5 for `12,50` in de_DE
    - 1250 for `1.250,00` in de_DE
    - 12.5 for `١٢٫٥٠` in ar_SA
    - 1500 for `1,500` in en_US

    Each field saves those values in the simulator.
- [x] **2.2 One money formatter: app screens** · ~110 lines
  - `Money.format(_:code:)` and a `MoneyText` view: the app's currency symbols, thousands separators, sensible decimals, and the user's numerals.
  - It replaces the 23 hand-built `"\(symbol)\(amount)"` strings.
  - *Done when:* every screen shows grouped amounts, such as `Rs 1,250` and `$12.50`, and an Arabic locale shows Arabic numerals.
- [x] **2.3 One money formatter: widgets** · ~50 lines
  - Share the formatter with the widget target. It replaces the widget strings, which glue the symbol to a raw number.
  - *Done when:* all three widgets show the same amounts as the app.
- [x] **2.4 Cards show the statement that is actually due** · ~100 lines · D25
  - The cycle helper also returns the last closed statement: its period, total and due date. The card tile and the Credit Cards widget show that bill until its due date passes, then the next one.
  - Card views fetch only that card's expenses for the dates shown. Today four views load every expense in the store.
  - *Done when:* with statement day 1 and due day 21:
    - from 1 to 21 Aug, the card shows July's total due 21 Aug
    - on 22 Aug, it moves to 21 Sep

    Checked with a harness, then in the simulator.
- [x] **2.5 The monthly budget carries over** · ~120 lines · D26
  - The budget sheet gets "This month / Every month":
    - Every month writes `Settings.defaultMonthlyBudget`.
    - This month writes a `Budget` row for that month only.
  - One `monthlyBudget(for:)` helper (the month's row, else the default) feeds Home, Insights and both budget widgets.
  - On upgrade, if no default is set, the latest month's budget becomes the default.
  - *Done when:* an "every month" budget saved in November shows in December untouched, and a "this month" change in December leaves November and January alone.
- [x] **2.5a One budget row per month, last edit wins** · ~60 lines · model change
  - Found in 2.5: CloudKit can't enforce one `Budget` row per month, so two devices saving the same month before they sync leave two rows. Today a month shows an arbitrary one, and the budget sheet can edit a different row from the one Home shows.
  - `Budget` and `CategoryMonthlyBudget` gain `updatedAt: Date? = nil`, set on create and on every edit. Optional on purpose: migrated rows and rows from 2.3 devices have no real time.
  - One rule picks a month's row everywhere: newest `updatedAt`, rows without one last, then the higher amount, then the `id`. `Budget.amount`, the budget sheet and the cleanup all use it, so the app and the widgets agree.
  - `BudgetReconciler` runs at launch and on every foreground: for each month with more than one `Budget` row it keeps the rule's pick and deletes the rest. "This month" does the same for its month when it saves.
  - Category budgets only get the field here. Reading and cleaning them up is in 3.9.
  - *Done when:*
    - with two rows for one month, the newer shows on Home, Insights and the widgets, and the older is gone after the next launch
    - a "this month" save sets `updatedAt` and leaves one row for that month
    - the upgrade test passes, and the schema upload shows `CD_updatedAt` on `CD_Budget` and `CD_CategoryMonthlyBudget`
- [x] **2.6 Reminders stop wiping other notifications** · ~50 lines
  - Changing the reminder level removes only the logging reminders, by identifier. Today it removes every pending notification.
  - This starts the one `NotificationScheduler` that the card and bill alerts (5.4, 5.5, 5.10) extend.
  - *Done when:* a test alert stays pending after the reminder level changes, checked by listing pending requests in a debug build.
- [x] **2.7 Small fixes** · ~50 lines
  - A category can be created without a budget, and its row then shows spending with no percentage.
  - Silver and platinum cards get dark text. White text on light metal is unreadable in the live screenshots. (Measured in 2.7: silver, gold and rose gold had white text; platinum was already dark. The text colour is now picked against both ends of the gradient.)
  - *Done when:* both work in the simulator, in light and dark mode.
- [x] **2.8 One Pro check, plus Lifetime** · ~110 lines
  - `StoreKitManager.hasPro` is true for an active `sw1`/`sw2` or the Lifetime non-consumable `sw_lifetime`. It replaces `hasActiveSubscription`.
  - One `requirePro` helper refreshes entitlements if needed, then runs the action or shows `GoProSheet`. It replaces the three hand-written gates, with no change in behaviour yet.
  - Add Lifetime ($39.99) to `SpendWise Pro.storekit`, and fix the file's stale yearly price ($29.99, should be $19.99).
  - *Done when:*
    - monthly and yearly still unlock Pro
    - a Lifetime purchase made in Xcode's StoreKit transaction manager unlocks it
  - Also in 2.8: Settings shows "Lifetime" for a Lifetime owner, with no badge or chevron and no tap action. The Manage badge stays when a subscription is active alongside Lifetime, so it can be cancelled. The unused `hasAnyActiveSubscription()` was deleted.
  - Checked in Xcode with the local `.storekit` file. Xcode's transaction manager can't expire a subscription on demand (cancelling only stops renewal), so the lapse was simulated by deleting the transaction, which `currentEntitlements` treats the same way. Pro locked on the next foreground. A Lifetime refund locks it at once.
    - an expired subscription locks it again

## Phase 3 — Design kit and core screens (D30, D38–D41)

The look is set by D38. MASTER_PLAN Appendix D holds every token value and the motion rules, and links the "SpendWise Redesign" design canvas: build to its rows "v2 · A quiet ledger" and "v2.1 · Symbols, rings, date cards" (read them with the Artifact tool).

- [x] **3.1 Design tokens** · ~90 lines · D38
  - A colour set in the asset catalog, in light and dark: canvas, surface, sunken, hairline, ink, ink secondary, ink tertiary, Juniper, amber and coral (text and fill shades), with the values in MASTER_PLAN Appendix D.
  - The eight category tones (Sand, Sage, Cocoa, Mist, Lilac, Butter, Rose, Stone), each a tint and an ink, in light and dark.
  - A type scale on the system text styles, so text follows the user's text size, plus SF Pro Rounded for amounts.
  - Two corner radii (14, 22, continuous), spacing in steps of 4, screen margins of 20, and one shadow. Today there are 7 radii and 3 accent colours.
  - *Done when:* a SwiftUI preview (not shipped) shows every token in light and dark mode, at default and largest text size.
  - Built in 3.1: 29 colour sets in `Assets.xcassets/Tokens` (Appendix D's twelve, plus `hairlineInset` for dividers inside a surface, plus a tint and an ink for each tone), used through Xcode's generated symbols (`Color.canvas`, `.foregroundStyle(.inkSecondary)`). `Views/Design/Tokens.swift` holds `Radius`, `Space`, `.surfaceShadow()`, the `Font` styles, `.amountFont(size:)` (scales with text size) and `TonePair`. The board is `Views/Design/TokensPreview.swift` (DEBUG only, verbatim strings). It was checked by rendering it to PNG with `ImageRenderer` in a scratch build, and sampled pixels match Appendix D exactly. Notes for 3.3: at the largest text size the 60-point hero amount runs out of width, so the amount display needs `minimumScaleFactor`; a fixed 58-point symbol tile is too small for a scaled symbol.
- [x] **3.2 Components, part 1** · ~130 lines
  - Surface style, primary (ink) and secondary buttons, a sheet header with a labelled close button (replacing the three `Text("X")` buttons), a section header, and `MoneyText` sizes with the currency symbol at half size in ink tertiary.
  - A pressable button style that shrinks to 97% while held.
  - Every icon-only button gets an accessibility label. Today the whole app has 2.
  - *Done when:* previews show each component in light mode, dark mode and large text.
  - Split in three. The first estimate (~200 lines) was low: the components alone came to ~240 before the preview board.
  - [x] **3.2a Buttons and sheet header** · ~160 lines
    - New code only; no screen changes. `Views/Design/Buttons.swift`: a press effect (97% with a short spring, a slight fade under Reduce Motion), `.pressable`, `.primary` (ink fill) and `.secondary` (sunken fill) button styles, and `IconButton`, which takes a required title that VoiceOver speaks. `Views/Design/SheetHeader.swift`: close on the leading side (an xmark in a sunken circle, 44 points, spoken "Close"), an optional title, an optional trailing action.
    - *Done when:* a DEBUG-only board shows each component in light mode, dark mode and the largest text size, rendered to PNG as in 3.1, and VoiceOver reads the close button as "Close".
    - Built in 3.2a (178 lines): `.primary` and `.secondary` are one `FilledButtonStyle` (54 tall, radius 14; the canvas draws 16, but tokens allow only 14 and 22). `IconButton` is a `Label` with `.iconOnly`, so VoiceOver and the large content viewer get the title for free. Icons stay 16 points at every text size, as in the system nav bar. In `SheetHeader` the two sides take equal widths so the title stays centred, and at the largest text size it truncates rather than run into the trailing action. The board is `Views/Design/ComponentsPreview.swift`. Checked as PNG renders (light, dark, largest text) and in the simulator's accessibility tree: the close buttons read "Close", icon buttons their titles, and sheet titles are headings. The press shrink was not checked on screen: a held press can't be captured in the background.
  - [x] **3.2b Surface, section header, MoneyText** · ~140 lines
    - `.surfaceStyle()` (radius 22, the one shadow in light mode, a hairline in dark mode) and `SectionHeader` (`.small` footnote label or `.large` title, an optional Juniper action on the trailing side).
    - `MoneyText` gets an optional style. `.title` (28) and `.hero` (60) are rounded, with the symbol at half size in ink tertiary wherever the locale puts it, and shrink to fit at the largest text size (the 3.1 note). The default `.inline` is unchanged, so existing call sites don't move.
    - *Done when:* the same board shows them in light mode, dark mode and the largest text size, with a symbol-first currency (PKR) and a symbol-last one (EUR in `de_DE`).
    - Built in 3.2b (124 lines): `Views/Design/Surface.swift` and `MoneyText(_:code:style:)`. `MoneyText` finds the app's symbol in the formatted string and shrinks only that part, so the formatting is still `Money.format`'s. The surface's shadow sits on its background shape: on the whole view it also put a faint halo around every piece of text inside (seen in the first render). Checked as PNG renders in `en_PK` and `en_DE` (light, dark, largest text) and in the accessibility tree: section titles are headings, and a hero amount is one text element. Note for the screens: at the largest text size a row with a name and an amount side by side truncates, so rows need to stack at accessibility sizes.
  - [x] **3.2c Wire in** · ~40 lines
    - The three `Text("X")` sheets (expense detail, add card, edit card) use `SheetHeader`. Every icon-only button gets an accessibility label. The four sheets that already use an xmark get the "Close" label but keep their look until their screens are restyled.
    - *Done when:* the simulator's accessibility tree shows no unlabelled button and no close button read as "X" on any screen, and the new strings are in the String Catalog.
    - Built in 3.2c (32 lines): the three sheets' Save/Create and trash buttons sit in `SheetHeader`'s trailing slot with their old look. Seven close buttons (four xmark, three `x.circle`: Go Pro, reminders, widgets info) read "Close"; 18 other icon-only buttons got labels. The category colour circles (20, not 15) read "Color 1"…"Color 20" and mark the chosen one as selected; real colour names come with the tones in 3.4a. A scan of every `Button` whose label is only an image finds 27 unlabelled at 3.2b and none now. Checked in the accessibility tree on Home, History, Cards, card detail, add and edit card, expense detail, category detail and edit, currency, reminders and widgets. Not opened on screen: Add Category and Go Pro (this simulator has Pro); their labels are the same one-line change. The History and category-detail row ⋯ buttons are about 3 points tall and missing from the tree's element list, though a hit test there finds "Expense details". They are also far below 44 points; the rows become tappable when those screens are rebuilt.
- [x] **3.3 Components, part 2** · ~150 lines
  - A chip, a progress bar with close and over states and an optional even-pace mark, a progress ring around a category symbol, an empty state (one symbol, one sentence, one button), and a large amount display.
  - *Done when:* previews show each component in light mode, dark mode, large text and Arabic (right to left).
  - Split in two: 3.2 came to ~330 lines against a ~130 estimate, and five components plus right-to-left checks would pass 200.
  - [x] **3.3a Progress bar and ring** · ~145 lines
    - `Views/Design/Progress.swift`. `BudgetStatus`: on track below 85%, close from 85% to 100% (Rs0 left is close), over above 100%. On track uses the caller's colour (ink for bars, the tone's ink for rings), close `amberFill`, over `coralFill`. It also gives the VoiceOver value with words ("97%, close to the limit", "130%, over budget", "No budget"), because colour alone says nothing to VoiceOver.
    - `ProgressBar`: `.hero` 6 tall, `.row` 4; track `hairline`, or `hairlineInset` inside a surface; the fill is clamped, so an over bar is full and coral. An optional even-pace mark (2×16, ink tertiary). Laid out with leading alignment and no raw offsets, so it fills from the right in Arabic.
    - `ProgressRing`: 56, stroke 4, radius 25, around a 40 circle in the tone's tint with the symbol in the tone's ink. Track is the tone tint in light mode and `hairline` in dark (the v2.1 boards). `nil` means no budget: track only. It starts at the top and fills clockwise, and counter-clockwise in Arabic: the HIG says to flip controls that show progress. The symbol is not flipped. Ring and symbol keep a fixed size at every text size, like the 16-point icons in 3.2a; the text beside them scales.
    - Changes to the value animate with a short spring; under Reduce Motion they set without growing. "Grow from zero the first time a month is shown" is the screen's job (Home shows 0 until the month loads), so a lazy grid recreating a cell on scroll doesn't replay it.
    - *Done when:* the board shows bars (0, 50 with pace at 60, 90, 100, 130, pace at both ends) and rings (on track, close, over, no budget, several tones) in light, dark, the largest text size and Arabic, rendered to PNG; sampled pixels match the fills; each bar and ring is one accessibility element whose value has the status words.
    - Built in 3.3a (176 lines: 144 in `Progress.swift`, 32 on the board): `BudgetStatus`, `ProgressBar(fraction:pace:size:insideSurface:)` and `ProgressRing(fraction:tone:systemImage:)`. The over state keeps the percent in its spoken value ("130%, over budget"). At 0% the ring's arc is hidden rather than removed, so it can grow from there (a round cap at 0 would draw a dot). The board has an Arabic preview. Checked as PNG renders (light, dark, largest text, right to left in light and dark): bars fill from the right and pace marks mirror in Arabic; rings fill clockwise in English and counter-clockwise in Arabic; SF Symbols swaps in its own right-to-left cart and leaves the fork and fuel pump unflipped; bars and rings keep their size at the largest text. Sampled pixels match Appendix D exactly: ink, amber and coral fills, `hairline` and `hairlineInset` tracks, the tone tint as the ring track in light mode and `hairline` in dark. Accessibility was read from inside the app (a scratch dump of the elements): each bar and ring is one element with the screen's label and values such as "90%, close to the limit" and "No budget". The simulator's Mac-side tree leaves out elements with no traits, so these don't appear there; VoiceOver on iOS still reads them. The spring was not checked on screen: a PNG can't show motion.
  - [x] **3.3b Chip and empty state** · ~110 lines
    - The large amount display left this step (2026-11-28). The hero amount is `MoneyText`'s `.hero` from 3.2b, which already shrinks to fit. The typed amount in the expense form shows raw keystrokes in the user's digits (D41), so it is built with the keypad in 3.5b.
    - `Views/Design/Chip.swift`: `.buttonStyle(.chip)` / `.chip(selected:)` for any `Button` (a `Label`, or a card swatch and text). A `sunken` capsule drawn 40 tall (the canvas pills) inside a 44-point hit area (the HIG minimum), 15-point text, padding 14. Selected is an ink fill with canvas text, like `.primary`, plus the `.isSelected` trait. The 3.2a press; one line, growing taller at large text sizes.
    - `Views/Design/EmptyState.swift`: `EmptyState(_:systemImage:actionTitle:action:)` on `ContentUnavailableView` (the HIG pattern): the symbol in ink tertiary, one sentence in ink secondary, one compact button. A plain `VStack` with the same look and reading order if `ContentUnavailableView` won't take the fonts on iOS 17.
    - *Done when:* the board shows chips (unselected, selected, icon, card swatch, disabled) and an empty state with a long sentence in light, dark, the largest text size and Arabic, rendered to PNG; sampled pixels match `sunken` and ink; a chip's frame is at least 44 tall; an in-app accessibility dump reads each chip's title (and "Selected"), and the empty state's symbol, sentence and button in that order.
    - Built in 3.3b (99 lines): `ChipButtonStyle` reuses the 3.2a press (`PressEffect` is now internal). `EmptyState` is on `ContentUnavailableView`, which takes the token fonts and colours on iOS 17. The symbol is hidden from VoiceOver as decoration, so it reads the sentence, then the button (the plan said symbol first). The button is as wide as its title, and falls back to full width and wraps when that doesn't fit: a German title at the largest text size overflowed in the first render. The board adds a German empty state for that case. Checked as PNG renders (light, dark, largest text, right to left in light and dark; the largest size renders at 1×, since at 2× the board is now too tall for `ImageRenderer`). Sampled pixels match `sunken` and ink exactly in both modes. An in-app accessibility dump shows every chip 44 tall, "All" with the selected trait, the disabled chip as not enabled, and the empty states as sentence then button. Note for the screens: at the largest text size a row of chips truncates ("Fo…"), so pill rows need to stack at accessibility sizes. `ContentUnavailableView` takes all the height it's offered, so it belongs as a screen's whole content, not inside a list.
- [x] **3.4 Tab bar and the + button** · ~100 lines · D29, D39
  - Four tabs: Home, History, Bills & Cards, Insights. Settings opens from a button at the top right of Home.
  - Check every label with the real German and Arabic strings. If one doesn't fit, give the tab a shorter label and keep the full screen title.
  - On iOS 26 the system tab bar showed on top of `CustomTabBar` (simulator screenshot, 2026-11-26). Decide in the plan whether to fix the custom bar or move to the system `TabView` bar.
  - One floating + button serves Home and History. It opens the expense form, and becomes an Expense / Income menu once Income (4.1) exists.
  - The widget's `SpendWise://addExpense` link opens the form directly, instead of switching to History.
  - Check every tab with VoiceOver. In 2.6, an accessibility press on the Settings tab didn't switch to it, while the other tabs worked.
  - *Done when:* the tab bar and + look the same on every tab, Settings opens from Home, and the widget's + opens the form.
  - Decided 2026-11-30: the **system `TabView` bar** replaces `CustomTabBar` (Apple's guidelines; Liquid Glass on iOS 26; fixes the iOS 26 overlap and the 2.6 VoiceOver bug; keyboard, right to left and the large content viewer come free). **One add flow in `RootTabView`** presents the form as a sheet (the HIG pattern for creating an item, and the canvas's Add board has a Close button), for the month the tab shows. German and Arabic tab labels are checked with drafts in a scratch build only: five translated strings in the catalog would run the app in German with everything else in English.
  - Split in two (~190 lines). Named 3.4.1 and 3.4.2 because 3.4a and 3.4b are the category-symbol steps below.
  - [x] **3.4.1 Four system tabs, Settings on Home** · ~80 lines
    - `RootTabView`: a `TabView` with `.tabItem` labels (the `Tab` API needs iOS 18): Home, History, Bills & Cards, Insights. Juniper for the selected tab only; each tab's content keeps its current tint. Delete `CustomTabBar.swift` and the keyboard observers; `MainTab` moves into `RootTabView`.
    - A gear `IconButton` ("Settings") at the top right of Home's header pushes `SettingsView` (until 3.8 rebuilds the header).
    - Tab labels go through `String(localized:comment:)`, with a translator note to keep them short; today they are plain `String`s outside the catalog.
    - Scratch check with draft labels: Start / الرئيسية, Verlauf / السجل, Rechnungen & Karten / الفواتير والبطاقات, Analysen / التحليلات, Einstellungen / الإعدادات. A label that doesn't fit gets a shorter tab-only key (D39). Record the drafts and the result here for 11.4.
    - *Done when:* the four tabs switch by tap and with VoiceOver, Settings opens from Home, and the German and Arabic labels fit (or are shortened) on iOS 26 and in the tab bar's large content viewer.
    - Built in 3.4.1 (51 lines): tab labels are keyed (`tab.home`, `tab.history`, `tab.billsAndCards`, `tab.insights`) with a translator comment, so a tab can be shortened in a language without touching the screen title. Settings is pushed from Home with the title "Settings". Checked in the iPhone 17 Pro simulator (iOS 26.5): an accessibility press on each tab switches to it (the 2.6 Settings-tab failure is gone with the tab), Juniper marks the selected tab only, and Settings' controls keep their old tint. Drafts checked in a scratch build: German Start, Verlauf, Rechnungen & Karten, Analysen, Einstellungen; Arabic الرئيسية, السجل, الفواتير والبطاقات, التحليلات, الإعدادات. On iOS 26 every label fits, also on a 375-point iPhone SE (3rd generation, created for the check and deleted). Arabic has room to spare and the bar mirrors. "Rechnungen & Karten" fits but takes a third of the bar and crowds "Verlauf" on the SE. At the largest text size the bar keeps its size and a long press shows the full label in the large content viewer.
    - For 11.4: give `tab.billsAndCards` a shorter German label (a suggestion: "Zahlungen"); the screen keeps "Rechnungen & Karten". iOS 17 and 18 give each tab a quarter of the width, where it would truncate; no iOS 17 or 18 simulator runtime is installed, so that was not seen.
  - [x] **3.4.2 The + button and one add flow** · ~110 lines
    - `Views/Design/FloatingAddButton.swift`: a 56-point ink circle with a "+", the canvas shadow, spoken "Add expense". Bottom-trailing above the tab bar on Home and History only; their scroll content gets bottom margin so it covers no row.
    - `RootTabView` owns the add flow: the Pro gate, the add-a-category prompt and Go Pro (moved from Home and History), and `AddExpenseSheet` in a sheet for the tab's month, inside a `NavigationStack` with a "Close" button until 3.5a rebuilds the form.
    - Home and History drop their own + buttons, push destinations and duplicate sheets, and pass their selected month up. The widget link calls the same flow, so the form opens over whichever tab is showing; History's deep-link binding goes.
    - *Done when:* + looks and sits the same on Home and History and opens the form for that tab's month; saving works; the Pro gate and the empty-categories prompt still work (scratch build with `hasPro` off); `SpendWise://addExpense` opens the form from every tab; VoiceOver reads "Add expense".
    - Built in 3.4.2 (118 lines; about 170 removed from Home and History): the flow is `\.addExpense`, an environment action from `RootTabView`, so `FloatingAddButton(month:)` needs no wiring at each call site; 4.1 can turn it into the Expense / Income menu in one place. A sheet doesn't re-run `onAppear` underneath it, so closing the add sheet posts `.spendWiseDidCloseAddExpense` and Home and History refetch. `.clearsFloatingAddButton()` adds bottom content margin. Also fixed, two lines in today's form: opened for a past month it started on today, outside the month, so Add stayed disabled until the date was changed; it now starts on the month's last day. Checked in the simulator: + sits at the same spot on Home and History (56 points, "Add expense"); a save from Home shows at once on Home and in History; + on History in October opens the form on 31 Oct; `SpendWise://addExpense` opens the form over Bills & Cards in the foreground and over Insights from the background, for the current month. In a scratch build, with Pro off + shows Go Pro, and with categories forced empty it shows the prompt, whose "Add Category" opens Add Category. Not checked on screen: the bottom margin under the last row (scrolling needs full control). The test expense "QA 3.4.2" (Rs123, Groceries, 30 Nov) is in the simulator's store and syncs to CloudKit Development.
- [x] **3.4a Category symbols: the model** · ~80 lines · D40, model change
  - `CategoryEntity` and `SavingsGoal` gain `symbolName: String? = nil` and `toneRaw: String? = nil`, with a `CategoryTone` enum that falls back to Stone on unknown values.
  - Seeded categories get their symbol and tone from `systemKey`. Anything without a symbol shows `tag` in Stone. `emoji` is kept and still written for 2.3 devices.
  - Decided 2026-11-30 (D40 amended): nothing is seeded before 6.4, so every category in a 2.3 store is custom and would show `tag`. A category with no stored symbol shows the nearest SF Symbol for its emoji (the ~87 in `EmojiPickerSheet`) and the tone nearest its `colorHex` (the 20 picker colours by hue). Worked out when shown, never saved: rows synced from a 2.3 device get it too, and a pick in 3.4b wins. Order: stored value, `systemKey`, emoji/colour, `tag` in Stone.
  - Every place that shows a category emoji shows the symbol instead.
  - Run the upgrade test, then the CloudKit schema upload, and check both new fields arrive in Development.
  - *Done when:* a store from 2.3 upgrades with every row intact and its categories show the symbol and tone mapped from their emoji and colour; one with an unmapped emoji shows `tag`, and one with an unmapped colour shows Stone; both new fields are in CloudKit Development.
  - Built in 3.4a (187 lines, over the ~80 estimate: the mapping tables are 45 of them and `CategoryLook.swift` carries its own comments): `Models/CategoryLook.swift` (shared with the widget: added to the exception list) holds `CategoryTone`, the emoji and colour tables, and `displaySymbol`/`displayTone`; `Category` gains `symbolName` and `tone` for 6.4 to seed with; the 2.3 "Other" row and `systemKey` `other` show `square.grid.2x2`. `CategorySymbol` (`Views/Design/`) is the tint circle with the symbol in the tone's ink, hidden from VoiceOver; `ProgressRing` now uses it. Home's category cards, the category list in the expense form and the category detail header show it. Every name was checked against SF Symbols' availability list: all on iOS 17 (`ferriswheel` doesn't exist, so 🎡 is `ticket`). A scratch check maps all 91 emoji (the picker's 81 plus the defaults) and all 29 colours, and passes the order (stored pick wins, unknown stored tone is Stone, `systemKey` before emoji, unmapped emoji `tag`). Upgrade test: user data identical, both columns present on `ZCATEGORYENTITY` and `ZSAVINGSGOAL` and empty (nothing is written); Home after the upgrade shows Dine out cocoa `fork.knife`, Groceries sage `cart`, Other stone `folder`, Transport mist `car` (dark mode), and the detail sheet's header the same. CloudKit: `-initCloudKitSchema` uploaded 11 record types, and `cktool export-schema` (Development) shows `CD_symbolName` and `CD_toneRaw` on both `CD_CategoryEntity` and `CD_SavingsGoal`. Not seen on screen: the expense form's list (the upgraded install has no Pro, and the edit form's ⋯ needs full control; same view as Home) and light mode (same tokens as the 3.3a ring board).
- [x] **3.4b Category symbols: the picker** · ~120 lines · D40
  - A curated grid of about 60 money-related SF Symbols (all on iOS 17) plus the eight tones. It replaces `EmojiPickerSheet` in the add and edit category sheets, and 7.3 reuses it for goals.
  - *Done when:* a new category gets a symbol and tone, and both show on Home and in the expense form.
  - Built in 3.4b (141 lines; `EmojiPickerSheet` and the two 20-colour grids removed): `SymbolPicker(symbol:tone:)` in `Views/Design/` sits inline in the add and edit category sheets, as Reminders does for a list's colour and icon, under an 88-point live `CategorySymbol` preview. Eight tone swatches (the tone's ink, a ring when selected) and 67 symbols in theme order, no headers; the selected tile fills with the tone's ink and the symbol turns canvas (white in light mode, graphite in dark: white on the light dark-mode inks was too faint). A selection haptic on each change. Every symbol has its own spoken name ("Fork and knife", "Tools"…), 67 new strings for 11.4: SF Symbols' own labels read raw names ("cup.and.saucer") or the wrong thing ("Airplane Mode", "Flash") for most. A new category starts on `tag` in Stone and writes `symbolName`, `toneRaw`, and for 2.3 devices `CategoryLook.emoji(forSymbol:)` (🏷️ for the 12 symbols with no 2.3 emoji) and `CategoryTone.legacyHex`. Edit starts from `displaySymbol`/`displayTone` and writes only a changed symbol or tone, so editing a 2.3 category's name or budget leaves its emoji and colour alone. Found while checking: both sheets' `let symbol` (the currency symbol) shadowed the picked symbol, so the preview drew nothing; the state is `pickedSymbol`. Checked: every symbol in SF Symbols 5; a scratch check that all 8 tones and 55 symbols round-trip through the 2.3 fields; in a scratch build with Pro on, "QA 3.4b" created with Lilac and Tools saved `wrench.and.screwdriver`/`lilac`/🏷️/`8B5CF6` and shows on Home and in the expense form's list; a 2.3-mapped category (Groceries) opens on Sage and the cart; light and dark; an in-app accessibility dump reads every tone and symbol by name, 44 and 48 points, with the selected one marked. At this width the eight tones wrap six and two. "QA 3.4b" stays in the simulator's store and syncs to CloudKit Development.
- [x] **3.5a Expense form, part 1: one form for add and edit** · ~150 lines
  - A new `ExpenseForm` built from the kit. The amount comes first and is large, the merchant is optional (capped at 40 characters as you type), and the date and payment method sit in two pills (`.chip`, stacked at accessibility text sizes: the 3.3b note).
  - Add and edit both use it. Delete `AddExpenseSheet` and `ExpenseDetailSheet`, two 300-line copies today.
  - The merchant cap is the last part of MASTER_PLAN §6 "Small fixes" (2.7 did the other two), so tick that box when this step lands.
  - *Done when:* adding and editing work with or without a merchant, and an expense with no merchant shows its category name in lists.
  - Decided 2026-11-30: the payment pill is one menu (Cash and each card, the chosen one ticked), replacing the Cash/Card toggle, the second card menu and the "No cards yet" toast; with no cards it says cards are added in Bills & Cards. Save is a full-width primary button at the bottom ("Add expense" / "Save changes"), as on the SAdd board. With no merchant and no category (the category was deleted) a list shows "Uncategorized".
  - Built in 3.5a (195 lines; `AddExpenseSheet` and `ExpenseDetailSheet`, 634 lines, deleted): `Views/Expense/ExpenseForm.swift`, `ExpenseForm(month:)` and `ExpenseForm(editing:onDelete:)`. `SheetHeader` with Close (and the trash in edit), the amount in the rounded amount font with the symbol at half size in ink tertiary (a decimal-pad text field until 3.5b), the merchant centred and cut to 40 as you type, the date and payment `.chip` pills (`AnyLayout`, stacked at accessibility sizes), today's `CategorySelector` until 3.6. Picking a day closes the calendar. Both modes share one save: it no longer needs a merchant, sets `monthKey`, and on failure rolls back and shows an alert (edit's `try?` is gone; 3.7 still does the forced-failure check). Delete keeps its confirmation, now "This can't be undone." A card expense whose card was deleted reads "Choose a card" and can't save until a card or Cash is picked, as before. `Expense.title` (app-only, in the form's file) is the merchant, else the category name, else "Uncategorized"; History, card detail and category detail rows use it. Checked in a scratch build with Pro on (iPhone 17 Pro, iOS 26.5, dark): an expense added with no merchant saved and showed as "Groceries" at once on Home and in History; edit opened with the trash and "Save changes"; 60 pasted characters stopped at 40; the menu ticked Meezan Visa and the store has `card`/Meezan Visa, date 27 Nov, `monthKey` 2026-11; clearing the merchant and picking Cash stored an empty merchant, `cash` and no card, and History showed "Groceries"; + on History in October opened on 31 Oct with Add disabled until an amount; delete asked first and removed the row; at the largest text size the pills stack. Not seen on screen: light mode (the simulator's app is set to Dark; same tokens as the kit boards), the no-cards menu (this store has cards; it's one `if`), and the save-failure alert (3.7). The QA expense was deleted.
- [x] **3.5b Expense form, part 2: the keypad** · ~100 lines · D41
  - Digits 0–9, the locale's decimal mark and delete, shown in the user's numerals. Its text goes through `AmountParser`. Digits swap without animation. Every key has an accessibility label.
  - The typed amount display is built here (moved from 3.3b): the keystrokes as typed, about 68 points, rounded, the currency symbol at half size in ink tertiary and a Juniper caret (the "v2.1" Add board).
  - *Done when:* German shows a comma key and saves 1.250,50 correctly, and Arabic shows Arabic-Indic digits and saves the right amount.
  - Decided 2026-12-01 (D41 amended): the display groups the whole part as the locale does (`1,250.50`, `1.250,50`), as on the board; the typed text stays ungrouped. Arabic is checked in a scratch build with one `ar` string, which makes iOS run the app in Arabic. The keypad stays left to right in every language, as iOS's own number pad does.
  - Built in 3.5b (160 lines): `Services/AmountEntry.swift` (Foundation only) holds the rules: the locale's digits and decimal mark from `NumberFormatter`, one mark, `maxDecimals` as `Money` shows them (2, 3 for KWD), no leading zero, 9 whole digits, delete; a key that breaks a rule changes nothing. The text is kept in the user's digits and mark, so `AmountParser.parse` reads it and `editString` prefills it. `Views/Expense/AmountKeypad.swift` holds `AmountKeypad` (3×4 grid, 54 points, rounded 28, fixed size with the large content viewer, `.pressable`, a selection haptic when the text changes, "Decimal point" and "Delete" labels) and `AmountDisplay` (symbol 34 in ink tertiary, amount 68, Juniper caret, grey 0 when empty, `.contentTransition(.identity)`, shrinks to fit, one VoiceOver element "Amount" with the value from `Money.format`). The keypad hides while the merchant is typed, so the keyboard stands in for it; tapping the amount ends the merchant. Checked: a `swiftc` harness passes 31 cases (en_US rules, KWD, the caps, delete, grouping; de_DE `1250,50` → 1250.5 and `1.250,50` shown; ar_SA `١٢٥٠٫٥٠` → 1250.5; `editString` round trips in all three). In the simulator (scratch build, Pro on, keys pressed through accessibility): English showed `1,250.50` after 0 1 2 5 0 . . 5 0 9 5 and saved 1250.5; German showed a comma key and `1.250,50` and saved 1250.5; Arabic ran right to left with ١…٩ on a left-to-right pad, showed ١٬٢٥٠٫٥٠ and saved 1250.5; editing prefilled `1,250.5`, 7 gave `1,250.57` and two deletes `1,250.`; at the largest text size the pad keeps its size. The three QA expenses were deleted in the app.
- [x] **3.5c Expense form: Save in the header** · ~30 lines
  - Decided 2026-12-01: Save moves to the sheet header's trailing side, as in Apple's sheets, which frees about 75 points above the keypad. It is a checkmark in a filled Juniper circle opposite the round X (the iOS 26 sheet look), read by VoiceOver as "Add expense" or "Save changes", dimmed until the form can save. The bottom button goes. In edit, delete moves from the header to a "Delete expense" button in coral text at the end of the form, still confirmed first (Calendar and Contacts do the same).
  - *Done when:* add and edit both save from the checkmark, it stays disabled until there is an amount and a category, and edit deletes from the bottom of the form after confirming.
  - Built in 3.5c (23 lines): `IconButton` takes `prominent:` (Juniper fill, icon in canvas, 40% while disabled; canvas on Juniper is 5.5:1 light, 9.2:1 dark), and the form's header puts it opposite Close with the "Add expense" / "Save changes" title. The bottom button is gone; "Delete expense" (coral text, 44 points, `.pressable`) ends the scrolling form in edit and opens the same confirmation. Checked in a scratch build with Pro on: the add form shows X and a dim checkmark read as "Add expense", and pressing it while disabled saved nothing; after 4 2 and a category it turned full Juniper and saved 42; edit showed the checkmark and no trash, 7 made it 427 and the checkmark saved it; "Delete expense" at the end of the form asked first and removed the row; in light mode (scratch build forced light) the disabled checkmark is pale Juniper and the enabled one deep Juniper with a light check. Three category rows now fit above the keypad on an iPhone 17 Pro, up from two. The QA expense was deleted.
- [x] **3.6 Expense form, part 3: category and payment** · ~120 lines
  - A row of category symbol tiles, most used first, with "All categories" for the rest. The selected tile fills with its tone, turns its symbol white and gives a light haptic.
  - The payment method (cash or a card) is preselected from `Settings`. It is Cash until 6.7 adds the setting.
  - *Done when:* after typing an amount, an expense takes three taps to log.
  - Found in 3.5b: with the keypad pinned, the vertical category list gets about two rows on an iPhone 17 Pro, and at the largest text size only the amount, merchant and date pill fit above the pad. The tile row replaces the list; it needs to fit above the keypad without scrolling.
  - Decided 2026-12-01: a "Category" section header with "All categories" on its trailing side (the board's "Most used first" label goes; the order speaks for itself), then the 8 most used categories in a row that scrolls sideways. Most used is the count of expenses over the last 90 days, ties and unused categories in name order; the category an edit opens with, or one picked from "All categories" that isn't in the row, goes first, so the selection always shows (tapping a tile in the row never reorders it). "All categories" opens a sheet with every category as tiles in a grid, by name; a pick closes it. The tile is 58 points with `Radius.control` corners and the name under it (Appendix D); selected, it fills with the tone's ink and the symbol turns canvas, not white (white was too faint on the light dark-mode inks in 3.4b). Tiles keep their size at every text size (the name capped, with the large content viewer), so the row fits above the keypad at the largest size. `CategorySelector` and `CategoryPill` are deleted. The payment pill already starts on Cash; 6.7 adds the default.
  - Decided 2026-12-01 (3.5a's stacked pills reversed): at accessibility text sizes the stacked date and payment pills pushed the tiles under the keypad. The pills stay side by side at every size, their text capped at the largest standard size with the large content viewer, like the tiles, the row's header and the keypad. The amount display is capped there too (about 80 points; it grew to about 1.5 times that).
  - Built in 3.6 (166 lines; `CategorySelector` and `CategoryPill`, 90 lines, deleted): `Views/Design/CategoryTile.swift` (58-point tile, `Radius.control`, the name at caption size capped at xxxLarge and shrinking to 80% before it truncates, one VoiceOver button with the category's name and Selected, the large content viewer) and `Views/Expense/CategoryTileRow.swift` (`SectionHeader` "Category" / "All categories" capped the same way, the row of 8, a selection haptic, the usage count from one fetch of the last 90 days' expenses, and the private `AllCategoriesSheet`: `SheetHeader`, an adaptive grid, medium and large detents). `ExpenseForm` swaps in the row, puts the cap on each pill (before `.popover`, so the calendar keeps the user's size) and on `AmountDisplay`. Checked in a scratch build with Pro on (iPhone 17 Pro, iOS 26.5): in light mode the row showed Dine out ×3, Groceries ×3… (tied at 6 uses, so by name); 4 2, the Groceries tile (Sage fill, canvas symbol, semibold name) and the checkmark saved 42/`2026-12`/cash/Groceries, three taps after the amount; the next form put that Groceries first (7 uses); "All categories" opened the grid, and picking QA 3.4b (0 uses) closed it with QA 3.4b first and selected; dark and Arabic (one `ar` string) ran the row right to left; an expense saved in QA NoBudget (outside the 8) opened in edit with it first and selected, and an in-app accessibility dump read it as traits 9 (button, selected), the others 1, "Category" as a heading, tiles 66 by 79–83 points. Largest standard size: the row fits, names whole. Largest accessibility size: before the pill and amount caps the row sat entirely under the keypad; after them it fits with the names clear. The two QA expenses were deleted in the app.
- [x] **3.7 Expense form, part 4: delete and errors** · ~80 lines
  - Edit mode deletes only after confirming. A failed save rolls back and tells the user what went wrong and what to do. Saving has done this since 3.5a; the confirmed delete still runs `try? ctx.save()`, so a failed delete closes the form as if it worked and leaves the delete pending for a later save.
  - Decided 2026-12-01: save and delete share one failure path: roll back, keep the form open with what was entered, and show an alert. "Couldn't Save Expense" / "Your changes weren't saved. Make sure your iPhone has free storage, then try again." and "Couldn't Delete Expense" / "The expense wasn't deleted. Make sure your iPhone has free storage, then try again.", each with OK (title-style titles, as Apple's alerts use; the error's own text means nothing to a user). The delete confirmation becomes an action sheet (`confirmationDialog`), as Calendar and Contacts do for a destructive action the user chose: "Delete this expense?", "This can't be undone.", "Delete Expense" (destructive) and Cancel. The checkmark's stray selected trait comes from the `checkmark` symbol itself (SwiftUI marks it as a selection mark; with `arrow.up` the button reports no selected trait), so `IconButton` removes `.isSelected`: an icon button is an action, never a state.
  - *Done when:* delete asks first, and a save forced to fail leaves no half-saved expense.
  - Found in 3.6: the header checkmark (`IconButton(prominent: true)`) reports the selected trait (traits 265: not enabled, selected, button; Close reports 1), so VoiceOver reads "Add expense, selected". It is in the 3.5c build too. Find where it comes from and remove it.
  - Built in 3.7 (53 lines): `ExpenseForm` saves and deletes through `commit(or:undo:)`: save, reload widgets, or roll back and set `failure` (`.save`/`.delete`), which drives one alert; the form stays open with what was entered, and a failed delete doesn't call `onDelete` or close. Found while checking: `ModelContext.rollback()` restores the stored values but doesn't notify the views that showed the unsaved ones, so after a failed edit Home went on showing ₨99 for an expense still 9 in the store, until the next refetch. An edit now captures the expense's fields before writing them, and on failure puts them back through their setters before the rollback (`restorer(_:)`), so every view that redrew with the unsaved values redraws back. The confirmation is a `confirmationDialog` on the "Delete expense" button (on iOS 26 a popover from it, with no Cancel row: tapping outside cancels, as in Apple's apps). `IconButton` removes `.isSelected`. Checked in a scratch build with Pro on and a `-qaFailSave` argument that makes the first save after launch throw `CocoaError(.fileWriteOutOfSpace)` once the change is in the context: add (55, Dine out) showed "Couldn't Save Expense", the store kept 74 rows, OK left 55 and Dine out in the form, and after closing and adding 9 Groceries only that one was stored; edit (9 Groceries made 99 Dine out, and 1 Dine out made 15 Groceries) showed the alert, the store kept the old values through a later save, and with the fix Home showed the old ones after closing; delete showed "Couldn't Delete Expense" after the popover closed, the form stayed open, and the row survived a later save. Normal deletes removed their rows and closed the form. An in-app accessibility dump reads the checkmark as 257 (button, not enabled) in add and 1 in edit, with no selected trait; Close stays 1. The action sheet was seen in light and dark. The QA expenses were deleted in the app; the store is back to its 74 rows.
- [x] **3.8 Home, part 1: the headline** · ~120 lines
  - A status sentence ("You're on track." / "You've gone over this month."), then a large "left to spend" (coral when over) with the budget under it, a progress bar with an even-pace mark, and a Today / This week row without boxes. The budget comes from 2.5.
  - *Done when:* Home reads at a glance in light and dark, over and under budget, and with no budget set.
  - Found in 3.4.1: at the largest text size today's header (logo, month picker, edit budget, and now Settings) crushes the month name into a one-letter column. The rebuilt header needs to stack at accessibility sizes.
  - Decided 2026-12-01: one step, not split, though it runs past the 200-line limit (Ahmad's call). `Services/BudgetPace.swift` (Foundation only) works out the even pace (days so far including today over the month's days, on `MonthUtil.gregorian`), days left including today, about how much a day is left, and a status: on track while spent is at most the even-pace amount plus 5% of the budget (so one big purchase early in the month doesn't flip it), a little fast above that but within budget, over above the budget, no budget at 0. `HomeHeadline` shows, this month with a budget: "You're on track." / "You're spending a little fast." / "You've gone over this month.", then "N days left · about ₨X a day" (just "N days left" when over), the hero amount left ("left of ₨70,000") or the overspend in coral ("over your ₨70,000 budget"), the bar with the pace mark, "₨X spent" under it and "Even pace today" at its end; with no budget: "No budget set.", the hero is what was spent ("spent this month"), no bar. A past month: "You stayed within budget." / "You went over budget." with the bar but no pace mark, or "No budget was set." with what was spent ("spent in November"); no days line and no Today / This week row. The sentence is never coloured; only the bar and the overspend use amber or coral. A Juniper "Edit budget" / "Set a budget" text button replaces the pencil and opens `AddBudgetSheet`. Today / This week: two columns between hairlines, no boxes, stacked at accessibility sizes (Income joins with the income phase). The header is the month as a large title with a chevron (`MonthTitleMenu` in `Views/Design/`, the year added when it isn't this year), a menu of months newest first from the earliest month with an expense or a budget, and Settings on the right; at accessibility sizes the title sits above the buttons. The 💸 emoji and `MonthlyOverview` go. History and Insights keep `MonthPicker` until they are rebuilt.
  - Built in 3.8 (313 lines, past the limit by Ahmad's choice; `MonthlyOverview`, 135 lines, deleted): `Services/BudgetPace.swift`, `Views/Home/HomeHeadline.swift`, `Views/Design/MonthTitleMenu.swift`, `AnyLayout.rowOrColumn` (in the headline's file), `MonthUtil.date(fromKey:)`; `HomeView` gets the new header and the headline, and fetches the earliest month with an expense or a budget for the menu (on appear, after the add sheet closes, reset by "Delete all data"). Found while checking: the on-track test compared against `Decimal(pace)`, whose Double rounding put spending exactly at the leeway's edge on day 1 into "a little fast"; it now compares in whole days. "Edit budget" had a 19-point hit area because its 44-point frame sat outside the button; the frame is on the label now. Checked: a `swiftc` harness passes 24 cases (day 1, mid-month, last day, 28/29/30/31-day months, on pace, at and past the leeway, at and over budget, no budget, past months, decimal amounts). In a scratch build with Pro on, a `-qaBudget` argument and a `-qaMonth` start month (iPhone 17 Pro, iOS 26.5, 1 December): with nothing spent, "You're on track.", 31 days and about ₨2,258 a day, ₨70,000 left; after a ₨3,000 expense ₨67,000 left and about ₨2,161 a day, Today and This week ₨3,000; with ₨30,000 "You're spending a little fast." and about ₨870 a day, the bar still ink; with ₨2,000 "You've gone over this month.", "31 days left", ₨1,000 in coral and a coral bar; with no budget "No budget set.", ₨3,000 "spent this month", "Set a budget", no bar; all in light and dark. November: ₨200,000 "You stayed within budget." with no pace mark, days line or Today row; its own ₨70,000 "You went over budget." ₨40,663.75 in coral; no budget "No budget was set." ₨110,663.75 "spent in November". The menu (full control) listed December (ticked) to September 2026 and picking October showed its ₨65,000 budget. "Edit budget" opened the budget sheet (cancelled; the save path is unchanged). Largest accessibility size: the title above Settings, the sentence and days line wrapping, Today and This week stacked. Arabic: mirrored, the bar filling from the right with the mark mirrored, Arabic-Indic digits. An in-app accessibility dump: the month a pop-up button, the sentence a heading, the hero one element ("₨67,000 left of ₨70,000"), "Edit budget" 44 tall, the bar "Budget used. Even pace today: 3%". The QA expense was deleted in the app; budgets untouched.
- [x] **3.9 Home, part 2: categories** · ~100 lines
  - A two-column grid of category tiles: the symbol inside a progress ring in its tone (amber when close, coral when over), the name, and what's left. A category without a budget shows spending only, with no ring.
  - A line shows how much of the monthly budget isn't assigned to any category.
  - A category's month budget uses 2.5a's rule (newest `updatedAt`) when a month has more than one `CategoryMonthlyBudget` row, and the category edit sheet keeps one row per month when it saves.
  - *Done when:* with a 100,000 budget and 70,000 assigned to categories, Home shows 30,000 unassigned.
  - Decided 2026-12-01: one step, not split (Ahmad's call). "New category" moves to the section header's trailing side in Juniper text, where every screen keeps its section action ("See all", "All categories"); text, not a +, so it isn't read as a second add-expense button. The assignment line therefore moves from the board's trailing slot to a footnote under the "Categories" title: "₨30,000 not assigned", "₨5,000 more assigned than your budget", or "Your whole budget is assigned.", hidden when the month has no budget or no category has one. No colour in any case: over-assigning spends nothing, and amber and coral already mean close and over budget (the HIG: "Avoid using the same color to mean different things."). Tapping a tile opens `CategoryDetailSheet`, unchanged. With no categories, an `EmptyState` replaces the grid and the header drops its action.
  - Built in 3.9 (173 lines; `CategorySpendingCard`, 108 lines, deleted): `CategoryMonthlyBudget.preferred(_:)` (newest `updatedAt`, rows without one last, then the higher amount; no `id` to break a tie, and rows tied on both hold the same amount) and `CategoryEntity.budgetRows(for:)` / `budget(for:)` (the month's preferred row, else `monthlyBudget`) in `Models/CategoryMonthlyBudget.swift`; Home, `CategoryDetailSheet` and `CategoryEditSheet` read through them. The edit sheet opens on the preferred row; saving "This month" updates it and deletes the month's other rows, and "All months" deletes every row of the month (it deleted only the first). `Views/Home/HomeCategoryTile.swift`: a surface tile with `ProgressRing`, the name, "₨X left" (amber text when close) or "₨X over" (coral), "of ₨Y", or what was spent and "spent · no budget" with only the ring's track; one VoiceOver button, the ring's status as its value. Home's grid is two columns, one at accessibility sizes, in name order. Found while checking: `SectionHeader`'s action had a 19-point hit area; it now has a 44-point one that takes no extra room (so the expense form's header keeps its height above the keypad), and the title and action stack at accessibility sizes, where "Categories" had broken into "Cate-gories". Checked in a scratch build (iPhone 17 Pro, iOS 26.5) with scratch flags for the budget, the start month, a grid-only Home, opening a category's sheet and putting chosen tiles first: December with `-qaBudget 100000` and Kaffee set to ₨6,000 for this month through the edit sheet (64,000 + 6,000 assigned) showed "₨30,000 not assigned"; 65,000 showed "₨5,000 more assigned than your budget", 70,000 "Your whole budget is assigned.", no budget hid the line. November (₨70,000, 51,000 assigned) showed "₨19,000 not assigned", Groceries "₨2,200 over" with a coral ring, Dine out on track in its tone, no-budget tiles with the track only, tiles in a row the same height, in light and dark. A second Kaffee row for November (₨1,111, `updatedAt` a day ago) beside the 2.3-style row (₨2,000, no `updatedAt`): the detail sheet and the edit sheet read ₨1,111; saving ₨1,400 "This month" left one row (sqlite), and the tile showed "₨137 left" in amber at 90%. "All months" with an empty field removed December's row and left Kaffee's default at 0. Largest accessibility size: one column, header stacked. Arabic (one `ar` string): mirrored, rings counter-clockwise, Arabic-Indic digits. Empty state seen with a scratch flag. An in-app accessibility dump read "Kaffee, ₨137 left of ₨1,400" with value "90%, close to the limit" (button), the line as text, "New category" 48 points tall. Kaffee's November budget was put back to ₨2,000; no other data changed.
- [x] **3.9a Categories screen** · ~120 lines
  - Decided 2026-12-01, after 3.9 was committed: "New category" on Home gave a rare task Home's space. Home shows at most 6 tiles, the ones needing attention first: over budget, then close (85% and up), then the most spent this month, then by name. The header's trailing action becomes "All categories" (the expense form's words), shown whenever a category exists, and pushes a Categories screen onto Home's navigation stack. Pushed, not a sheet: a tile opens the detail sheet and Edit another on top, and the HIG asks for one sheet at a time. The screen has a large "Categories" title with the month under it, the assignment line, every category as the same tiles in the same grid, by name, and a + in the navigation bar ("New Category") that opens `AddCategorySheet` for that month. Home's empty state keeps its "New category" button.
  - *Done when:* with more than 6 categories, Home shows 6 with any over or close ones first; "All categories" opens every category by name; + adds a category that appears there; a tile opens its detail sheet.
  - Built in 3.9a (181 lines, about 35 of them moved from `HomeView`): `Views/Home/CategoryGrid.swift` holds the grid, `attentionFirst` (over, close, most spent, name) and `CategoryAssignmentLine`; `Views/Home/CategoriesView.swift` is the pushed screen (large title, the month as the iOS 26 navigation subtitle or a line under the title before iOS 26, the system margin so the tiles line up with the title, a system toolbar + labelled "New Category", the detail sheet, `AddCategorySheet` for the month); `HomeView` shows `attentionFirst(...).prefix(6)` and pushes the screen with `navigationDestination`. Found while checking: the first build gave the screen a month-filtered `@Query` built in `init`, and pushing it hung the app at 100% CPU (`CategoriesView.body` re-running without end; removing the subtitle didn't help, removing the query did). It now fetches the month's expenses by hand like Home, refetches when the detail sheet changes or closes, and clears on "Delete all data". Checked in a scratch build (iPhone 17 Pro, iOS 26.5, November, 15 categories, Kaffee given a ₨1,400 row so it is close): Home showed Groceries (over, coral) and Kaffee (90%, amber) first, then Groceries ₨27,200 twice and Dine out twice; tapping "All categories" pushed the screen (Back returned to Home), every category by name with "₨19,600 not assigned" and "November" under the title, in light and dark; + opened the add sheet and "QA 3.9a" was saved (sqlite) and listed on the screen; a tile opened its detail sheet with its expenses. Largest accessibility size: one column. Arabic: mirrored, Back on the right and + on the left. An in-app accessibility dump read the + as "New Category" and the tiles as on Home. The QA category and Kaffee's extra row were removed; Kaffee's November budget is ₨2,000 again.
- [x] **3.10 History, grouped by day** · ~130 lines
  - A section per day with that day's total. The whole row is tappable (today only the small "…" is). Add an empty state.
  - *Done when:* a month of 40 expenses reads as days with totals, and tapping anywhere on a row opens it.
  - Decided 2026-12-01: History takes `MonthTitleMenu` in place of `MonthPicker`, and days are split on `MonthUtil.gregorian`, so a day never straddles two `monthKey`s. A `List` (plain), not a `ScrollView`: History is rows of text, which the HIG gives to lists, and a list brings sticky day headers, row reuse, the system's tap highlight and separators, and what 3.11's `.searchable` and 4.2's income rows expect. Home stays a `ScrollView` because it is a dashboard.
  - Built in 3.10 (177 lines; the old list, 58 lines, deleted): `Views/History/HistoryRows.swift` holds `HistoryDayHeader` ("Today", "Yesterday", else "Mon, 24 Nov"; the day's total at the trailing end; canvas behind it so pinned rows don't show through; one heading for VoiceOver, "Saturday, 21 November, ₨34,100.50"; stacked at accessibility sizes) and `HistoryRow` (one button: `CategorySymbol`, or `tag` in Stone with no category; the title; the category and Cash or the card's name, just how it was paid when the title is already the category; the amount, under the title at accessibility sizes). `HistoryView` is a plain `List` on the canvas: the month title as its first row, an `EmptyState` ("No expenses in December.", "Add expense" through `\.addExpense`) for an empty month, then a section per day. It refetches when the edit sheet closes, since an edit can move an expense to another month, and "Delete all data" also resets the month and the menu's earliest month. Home's earliest-month fetch moved to `ModelContext.earliestDataMonth()` (`Services/EarliestDataMonth.swift`) for both screens. Found while checking: at the largest text size the day header broke into "Yester-day" and split the total mid-number, so it stacks there; and the rows lost the button trait (`children: .ignore` on a `Button` inside a `List` row drops it), so it is added back. Checked in a scratch build (iPhone 17 Pro, iOS 26.5) with 14 QA expenses seeded into November (42 in all): the month read as days with totals matching sqlite (30 Nov ₨1,400.50, 27 Nov ₨1,300.50, 24 Nov ₨2,463.50, 9 Nov ₨1,501.50); scrolling pinned each day's header over its rows; real taps on the symbol, the middle of a row, the amount and the trailing edge each opened that expense; the menu listed December to September 2026 with November ticked, October loaded its days, and December showed the empty state, whose button ran the add flow (the paywall, Pro being off in that build); a row with no merchant showed "Groceries" over "Cash", and one with no category the `tag` symbol and "Uncategorized · Cash"; light, dark, Arabic (mirrored, Arabic-Indic digits) and the largest accessibility size. An in-app accessibility dump read the rows as buttons (full width, 92 points tall), the day headers as headings and the month as a pop-up button. The QA expenses were deleted in the app; the store is back to 18, 28 and 28 rows for September to November.
- [x] **3.11 Search in History** · ~120 lines · D17, free
  - `.searchable` over every month: merchant, category name and amount.
  - *Done when:* typing filters the list, clearing restores it, and the screen still clears its cache on `.spendWiseDidDeleteAllData`.
  - Decided 2026-12-01 (D17 amended): search covers every month, not only the selected one ("when did I last pay X?"). A magnifying-glass `IconButton` beside the month title opens the system field (`searchable(isPresented:)`), and the navigation bar shows only while searching, so History keeps 3.10's look. Once something is typed, results from every month replace the month's days, grouped by month ("November", "September 2025") with the matches' total, each row with its date ("24 Nov · Groceries · Cash"); no matches is `ContentUnavailableView.search`. Text matches merchant and category name ignoring case and accents; text without letters is read by `AmountParser`, a whole number matching the whole part ("12" finds 12 and 12.50, not 120) and a fraction matching exactly. The + hides while searching.
  - Built in 3.11 (182 lines): `Services/HistorySearch.swift` (Foundation only) holds the matching rules. `HistoryDayHeader` became `HistorySectionHeader` with `init(day:)` and `init(month:)`; `HistoryRow` takes `showsDate`. `HistoryView` loads every expense when the search opens and filters in memory on each keystroke (no predicate on the optional category); it refetches when the edit or add sheet closes and at once after a delete, so no list keeps a deleted row; closing the search empties that cache and the text, and "Delete all data" clears both and closes the search. The Search button hides while the field is open. Checked: a `swiftc` harness passes 32 cases (case, accents both ways, category, empty and blank, "12" against 12, 12.50, 120 and 1.20, "12.5", "1,250", "1.250,50" in de_DE, "١٢٥٠" and "١٢٥٠٫٥" in ar_SA, an Arabic category, "Store 12" not read as an amount, "₨12", "12."). In a scratch build (iPhone 17 Pro, iOS 26.5): "imtiaz" found November ₨18,900, October and September, and "Groc" November ₨81,600 through the category, as sqlite sums; "metro" November ₨29,700 and September ₨36,000; "1200" the three October Shell rows; "zzzq" the no-results view. Pressing Search opened the field with the + hidden, typing filtered, a September result opened its form and the results stayed after closing it, Clear text restored the month and Close the normal screen with the +. Deleting a seeded QA expense from the results removed its row and took November's total from ₨10,006.50 to ₨8,606. Light, dark, Arabic ("١٢٠٠" found ₨1,200.50 and the Shell rows, mirrored), and the largest accessibility size (results and the idle header stacked). An in-app accessibility dump read the rows as buttons with their dates, the month headers as headings ("November, ₨29,700") and the field's value. Not seen: iOS 17 and 18, where `searchable` may place the field differently (only the iOS 26.5 runtime is installed); check on TestFlight. The QA expenses were deleted in the app; the store is back to 18, 28 and 28 rows.
- [x] **3.12 Settings, regrouped on the kit** · ~120 lines
  - Restyle Settings into Plan, Preferences, Security, Bills & alerts, Data, Shortcuts and General, so that later steps (5.5, 6.7, 7.2, 7.5, 8.10) add their rows in place.
  - *Done when:* every existing row still works in its new section.
  - Decided 2026-12-01: one step, not split, though it runs past the 200-line limit (Ahmad's call). Hand-built surface cards, not a `Form`: a scratch prototype of both on the iPhone 17 Pro showed the `Form` with no shadow in light mode, no hairline border in dark, the system's corner radius (about 26 on iOS 26, 10 on iOS 17–18, not settable) instead of 22, rows about 52 points tall instead of 44, and a grey highlight instead of the 97% press. Security and Bills & alerts stay hidden until 7.2 and 5.5 give them a row (an empty card looks broken); their place is marked in the code. "Shortcuts" becomes "Widgets & Shortcuts", holding the Widgets row until 8.10 adds its guide. Currency, Reminders and the widget guide stay sheets, restyled later with the other sheets.
  - Built in 3.12 (325 lines; the 9 row views in `Views/Components/Settings/`, 320 lines, and about 286 lines of the old screen deleted): `Views/Design/SettingsRow.swift` holds `SettingsRowLabel` (title, a value in ink secondary, a trailing chevron, `arrow.up.right`, pop-up mark or Juniper action word, coral for destructive; at least 44 points; the value and the action word go under the title at accessibility sizes; the chevron and arrow mirror right to left), `SettingsRow` (the whole row one `.pressable` button), `SettingsDivider` and `.settingsCard()`. `SettingsView` is a large "Settings" title (Home's push now uses `.large`) over Plan (SpendWise Pro with "Not active · Upgrade", "Active · Manage", or "Lifetime" as a label; Restore Purchases with a spinner), Preferences (Currency by code, Appearance as a `Menu` whose label is the whole row, Reminders by name instead of emoji), Widgets & Shortcuts (Widgets), Data (iCloud Sync, a button only when there's something to explain; Delete All Data in coral) and General (Privacy Policy, Terms of Use, Contact Us, Rate SpendWise). The 💸 header goes. Currency, Appearance and Reminders save through `saveSetting`: on failure the old value goes back through its setter, the context rolls back and "Couldn't Save Setting" explains (they used `try?` before). Status text goes through the String Catalog. Found while checking: at the largest text size the action word beside the title broke "Spend-Wise" and "Up-grade", so it goes under the value there; and in Arabic the chevrons pointed right, so they flip. Checked in a scratch build (iPhone 17 Pro, iOS 26.5) with hooks to open Settings, force Pro and force one failed save, tapping each row on its title: Currency opened the sheet and INR saved (sqlite) and showed, then back to PKR; Reminders opened its sheet and Quiet saved; Widgets opened the guide; SpendWise Pro opened the paywall (Pro off) and read "Active · Manage" with no Restore row (Pro on); Restore Purchases showed its spinner and reached the Apple Account sign-in, which was cancelled; iCloud Sync (unavailable here) showed its note; the Appearance menu opened from the title and from the value, ticked Dark, and Light saved (sqlite) before Dark was put back; Delete All Data opened its confirmation, dismissed without deleting; Rate SpendWise showed the review prompt; Privacy Policy and Terms of Use opened their pages in Safari. With a forced failure, picking INR showed the alert and kept PKR, and a later save left PKR in the store. Light (shadows), dark (hairlines), Arabic (mirrored, chevrons pointing left) and the largest accessibility size (title, status and action stacked). An in-app accessibility dump read each row as one button with its value ("Currency, PKR"), Appearance as a pop-up button, the section titles as headings, rows 51 points tall. Not seen: Contact Us, a `mailto:` link the simulator has no Mail app for (unchanged call; check on a device). Settings ended as they started: PKR, Dark, Quiet; no data changed.

## Phase 4 — Income (D27, D18, free)

- [x] **4.1 Log income** · ~120 lines
  - The form gets an Expense / Income switch, shown only when adding. Income has an amount, a date, source tiles (D32, Salary preselected) and an optional note. The amount, date and note carry across the switch.
  - The + stays one button and opens the form on Expense (D43, replacing the menu D29 planned).
  - *Done when:* income saves as an `Income` row and no spending number anywhere changes.
  - Built in 4.1 (134 lines): one form, `ExpenseForm`, with a `kind` switch shown only when adding; income mode swaps the payment pill for nothing and the category row for `IncomeSourceRow` (Salary preselected, Sage tiles), and saves through the same `commit(or:)`. `CategoryTile`'s body became `PickTile(symbol:title:tone:selected:action:)` so source tiles match. The switch costs a row, so the amount's top padding drops from 24 to 8 when adding, which keeps the tile names above the keypad at the largest text size. Checked in the iPhone 17 Pro simulator with Pro forced on: amount and note carried across the switch, a freelance income saved with the right `monthKey`, expense count and total unchanged, Home and History counted only the test expense, and the edit form has no switch. One QA income row (Rs 5,000, Freelance, 2026-12-02) is left in the simulator for 4.2.
- [x] **4.2 Income in History** · ~90 lines
  - Income rows sit among each day's expenses, marked as money in. Tap one to edit or delete it, and search finds them too.
  - Day totals stay spending only.
  - *Done when:* income appears on the right day, edits and deletes, and leaves the day totals unchanged.
  - Built in 4.2 (192 lines, kept as one step at Ahmad's request though over the ~150 target): History lists `HistoryEntry` values (`Views/History/HistoryRows.swift`), an expense or an income, newest first by time within each day. `spent` is nil for income, so day and search-month headers add spending only and show no total when a section holds only income. An income row shows the source's symbol on Sage, the note or else the source name, "Source · Income" or "Income", and the amount as a localized `+%@` in Juniper. `ExpenseForm(editing: Income)` edits and deletes income, with its own `restorer` for a failed save. Search matches income by note, source name and amount through the unchanged `HistorySearch`. `earliestDataMonth()` counts income too. Checked in the iPhone 17 Pro simulator (Pro forced on): the income sat beside a Rs 12 expense under a Rs 12 day total; an edit to Rs 6,000 / Gift and a move to 1 December landed under Yesterday with no total; search found it by "gift", "bonus" and "6000"; a forced failed save kept Rs 6,000 / Gift on screen and in the store, also after a later save; delete removed it; the expense count and total matched before and after; the row stacks at the largest text size. The test rows were deleted. Also fixed in 4.2: editing could move an expense (and now income) to a day after today within its month; edits now stop at today like adding does (`ExpenseForm.dates(in:keeping:)`), and an entry already dated later keeps its date and can only move back. Checked: a November edit still allows the whole month, a December edit only up to today.
- [x] **4.3 Income on Home** · ~80 lines
  - A line under the headline shows money in, money out and net for the month. "Left to spend" stays budget minus spending.
  - The budget sheet shows this month's income as a hint.
  - *Done when:* adding income changes only the in and net figures.
  - Decided 2026-12-02: the SHome board's third "Income" column in the Today / This week strip had no net and vanished in past months, so instead a row of its own in the same style, Income · Spent · Net, directly under that strip (sharing its hairline), alone in past months, and hidden for a month with no income so people who don't log income see no change. Income is `+` in Juniper; net keeps its sign in ink, never coral, since earning less than you spent isn't an overspend.
  - Built in 4.3 (134 lines): `Views/Home/HomeMoneyFlow.swift` holds the row and the pieces Today / This week now share with it (`HomeFigureStrip`, `HomeFigureDivider`, `HomeFigure`: one VoiceOver element per figure, one line that shrinks to 70% before truncating, stacked at accessibility sizes), plus `Money.signed(_:code:)`, which History's income rows now use too. `Income.total(for:in:)` sums a month. Home keeps only the sum in `@State` (refetched on appear, month change and the add sheet closing; zeroed on "Delete all data"), so no income row is held by hand. The budget sheet shows "Income in December 2026: Rs150,000" under the amount when there is any. Checked in a scratch build (iPhone 17 Pro, iOS 26.5) with QA income seeded (Rs150,000 in December; Rs20,000 and Rs1,500.50 in November): before and after the seed, the hero, bar, Today / This week and category tiles were unchanged; December read +Rs150,000 · Rs0 · +Rs150,000 and November +Rs21,500.50 · Rs110,663.75 · −Rs89,163.25, as sqlite sums; months without income showed no row; a Rs1,000 income added through the form showed at once (+Rs151,000), and deleting it in History brought Home back to +Rs150,000 on return; the budget sheet showed the hint in December and none in September; light, dark, Arabic (mirrored, Arabic-Indic digits) and the largest accessibility size (figures stacked, none cut). Seen, not changed: in Arabic a negative net reads "٨٩,١٦٣٫٢٥-" (the `ar_SA` formatter's trailing minus, as `Money.format` does everywhere); look again in 11.3. The QA income was deleted; the store is back to no income and 18, 28 and 28 expenses for September to November.
**4.4 Insights restyle, with income vs spending** · Pro (gate lands in 6.1). Insights cards built from the kit, a category legend with amounts and percentages, and a new income-vs-spending card. Split on 2026-12-02 into three sub-steps: restyling four cards and adding a fifth is about 380 lines. Decided then: "Actual VS Target" (a green/red band saying what Home's bar and pace mark already say) becomes a "Spending pace" line; the income card covers the selected month only (a 6-month comparison could come later).

- [x] **4.4a Insights on the kit: spending by category** · ~140 lines
  - The screen on the canvas with `MonthTitleMenu` as its large title (earliest month from `earliestDataMonth()`), `SectionHeader`s and `surfaceStyle` cards. Spending card: a donut (`SectorMark`) in each category's tone with the month's total in the middle, and a legend of `CategorySymbol`, name, amount and percent of spending, largest first. Expenses with no category get an "Uncategorized" row in Stone (`totalsByCategory` skips them today). Slices are shares of spending, not of the budget. An empty month shows an `EmptyState`. Delete `PieChart` and `OverviewView`; the trend cards stay as they are until 4.4c.
  - *Done when:* the legend's amounts add up to the month's spending (sqlite), the percentages add up to 100, and equal amounts show the same percent (when equal amounts can't share the last points, each shows its nearest whole percent, so the total may read 99 or 101).
  - Built in 4.4a (198 lines; `OverviewView`, `PieChart` and the now unused `MonthPicker`, about 190 lines, deleted): `Services/SpendingBreakdown.swift` (Foundation only) turns totals into shares, largest first, each percent rounded down and the missing points given to the largest remainders, by whole groups of equal amounts; when a group can't all take a point, it and every smaller remainder round to the nearest whole. `Views/Insights/SpendingBreakdownCard.swift` draws the donut (`SectorMark`, inner radius 64%, 1.5° gaps so same-tone neighbours stay apart, each slice in its tone's ink, Stone for Uncategorized) with the total and "spent" in the hole, and a legend row per slice: a 32-point `CategorySymbol` (`tag` in Stone for Uncategorized), the name, the amount and the percent ("<1%" for a share that rounds to nothing); at accessibility sizes the amount and percent go under the name and the percent under the amount. The donut is hidden from VoiceOver apart from one label for the total ("₨110,663.75 spent"); each legend row reads as one element ("Groceries, ₨27,200, 25%"). The hole's text is capped at the largest standard text size, as the donut can't grow. `InsightsView` is a `ScrollView` on the canvas: `MonthTitleMenu`, then "Spending by category" and the card, then the old trend cards until 4.4c; a month with no spending shows only an `EmptyState` ("No spending in December.", "Add expense" through `\.addExpense`); it refetches when the add sheet closes, and "Delete all data" also resets its month and menu. Found while checking: the first rounding gave three identical Transport shares 3%, 3% and 2%, which led to the equal-amounts rule; at the largest text size the amount and percent on one line cut "₨27,200" to "₨27,20"; the hole's text was sized from the plot's width (the whole card) rather than the donut, so it touched the ring. Checked: a `swiftc` harness passes 14 cases (thirds, seven equal shares, a share under 1%, zero amounts, empty, decimals, 99.4% rounding up, November's duplicates, remainders .6/.6/.5, a pair of equal shares at the cut). In a scratch build (iPhone 17 Pro, iOS 26.5) an in-app accessibility dump read every legend row: November's 14 rows add up to ₨110,663.75 and October's 13 to ₨114,652.25, both as sqlite sums, with Uncategorized (₨800; ₨15,500, second at 13%) included; October's percents total 100, November's 101 (three equal Transport shares at 2.58% each read 3%, the documented tie case); equal amounts read equal percents. December showed the empty state, and its button ran the add flow (the paywall, Pro being off in that build). Light, dark, Arabic (mirrored, Arabic-Indic digits and percent sign, the donut drawn the other way round) and the largest accessibility size (rows stacked, nothing cut). No data changed.
- [x] **4.4b Income vs spending card** · ~90 lines
  - Income · Spent · Net for the month, read through `Income.total(for:in:)` like Home's row; income (Juniper) and spending (ink) as two bars on one scale; one sentence: "You kept 38% of your income." or "You spent Rs8,000 more than came in." A month with no income gets one quiet sentence pointing to the +.
  - Decided 2026-12-02: the card is Home's `HomeMoneyFlow` row with the bars and sentence under it, so the two can't drift. A month with no income hides the card, as Home hides its row (Insights has no +, and the + opens on Expense, D43), replacing the sentence above. The card comes first, above "Spending by category". The empty state shows only for a month with neither spending nor income.
  - *Done when:* the card matches Home's row for the same month.
  - Built in 4.4b (107 lines): `Services/IncomeSummary.swift` (Foundation only) picks the sentence: kept (the share of income not spent, rounded down, so 100% only when nothing was spent; "<1%" under 1%), overspent by an amount, or even; `nil` with no income. `Views/Insights/IncomeSpendingCard.swift` is `HomeMoneyFlow` (no top rule inside the card), then income in Juniper and spending in ink as 6-point bars on one scale (the larger fills the track; a small amount still shows as a dot), hidden from VoiceOver since the row reads the same amounts, then the sentence in ink secondary: "You've kept 23% of your income.", "You've spent ₨89,163.25 more than came in." or "You've spent exactly what came in." (the "You've" form reads right for the month in progress and for a past one). The 4.4a legend's "<1%" became `SpendingBreakdownCard.percentText(_:)`, shared by both. `InsightsView` sums the month's income through `Income.total(for:in:)` on appear, month change and the add sheet closing, and zeroes it on "Delete all data". Checked: a `swiftc` harness passes 12 cases (no income, kept 38%, 38.9% down to 38, nothing spent, 99.99% not 100, under 1%, even, even with paisa, overspent, overspent by a paisa, kept with paisa). In a scratch build (iPhone 17 Pro, iOS 26.5) with QA income seeded (₨150,000 in October and December, ₨21,500.50 in November): Insights and Home showed the same row for each month (November +₨21,500.50 · ₨110,663.75 · −₨89,163.25; October +₨150,000 · ₨114,652.25 · +₨35,347.75, "kept 23%"; December +₨150,000 · ₨0 · +₨150,000, "kept 100%", with only this card and no empty state); September, with no income, had no card. Light, dark, Arabic (mirrored, the bars growing from the right) and the largest accessibility size (the row stacked, the sentence wrapped). An in-app accessibility dump read the header as a heading, each figure as one element ("Income, +₨150,000") and the sentence, with no bars. The QA income was deleted; the store is back to no income.
- [x] **4.4c Trend cards on the kit** · ~150 lines
  - By week, with rows labelled by day range ("1–7" … "22–31": "Week 4" held 8–10 days, and the labels weren't localizable); by day, as Swift Charts bars with the daily target as a line when there's a budget; and "Spending pace", spent so far in ink against a dashed even-pace line, replacing "Actual VS Target". Colours from `BudgetStatus` (ink, amber from 85%, coral over); no green, blue or red left. Each chart gets a VoiceOver summary and mirrors right to left. Delete `TrendsView`, `DailyBurn`, `WeeklyBarRow`, `PaceBandChart` and helpers left unused.
  - Decided 2026-12-02: by day is ink bars with the daily share of the budget as a dashed line, not `BudgetStatus` colours, since one day above the daily average (rent, a big shop) is not a problem and D38 keeps colour for money that needs attention; the week rows and the pace line keep their status colours. Each week range's target is its fair share of the budget (budget × its days ÷ the month's days), not a quarter. Highest / Lowest goes. With no budget, the week rows show amounts without bars and the pace card is hidden. One step, though about 195 lines (Ahmad's call), checked closely.
  - *Done when:* no system green, blue or red is left on Insights, each chart reads in VoiceOver, and the week totals add up to the month's spending.
  - Built in 4.4c (197 lines; `TrendsView`, `DailyBurn`, `WeeklyBarRow`, `PaceBandChart`, `TrendAnalysisHelpers` and `fourWeekTotals`, 480 lines, deleted): `Services/MonthTrends.swift` (Foundation only) gives spending per day on `MonthUtil.gregorian` (another month's date skipped), the four day ranges with fair-share targets, running totals, and how many days have begun (all of a past month, up to today, none of a future month). `Views/Insights/TrendCards.swift` holds `TrendSections` and three cards: by week (range over amount, a row `ProgressBar` only with a budget; one VoiceOver element, "Days 8 to 14, ₨30,600, 187%, over budget"), by day (6-point ink bars for the days so far, the daily share as a dashed `RuleMark`), and spending pace (the running total from day 0 in the month's status colour, a dashed even-pace line to the budget, and a key). Axes: days 1, 8, 15, 22 (29 was cut off in 30-day months), short amounts ("40K", "٤٠ ألف") trailing, hairline grid, text capped at the largest standard size. Found while checking: the bars didn't draw at all (`width: .ratio` only works on a category axis; now `.fixed(6)`); the last x label was cut in 30-day months; at the largest text size the week amounts broke mid-number, the axis labels overlapped and the pace key ran off the card. Also found: the scratch cleanup first deleted every expense whose merchant starts with "QA", which would have taken four older October rows; it was narrowed to the two rows seeded here before it ran. Checked: a `swiftc` harness passes 56 checks (28-, 29-, 30- and 31-day months and their last range, targets adding up to the budget, the first and last instant of a month, two entries on a day, the months either side and the same month a year earlier skipped, paisa, running totals, days so far for past, current, first-day, last-day, future and leap months, a large fractional budget). In a scratch build (iPhone 17 Pro, iOS 26.5) the week rows matched sqlite's local-time sums for September, October and November (November ₨26,650.75 / ₨30,600 / ₨52,150 / ₨1,263, ranges to 30 and 31), against fair shares (163% of ₨16,333.33); two QA expenses in December (₨14,000 and ₨500) gave the amber case ("92%, close to the limit") and lines stopping at day 2; the daily bars sat on November's spending days with day 21 (₨33,000) tallest; the pace line was coral over budget and ink on track, the even-pace line ending at the month's budget; with the budget forced to 0 the rows had no bars, the chart no dashed line and the pace card was gone; August showed only the empty state. Light, dark, Arabic (charts mirrored, the axis on the left, Arabic-Indic digits and "ألف") and the largest accessibility size (rows stacked, axes capped, the key stacked). VoiceOver: the headings, each week row with its status, the daily share; Swift Charts groups the bars and pace points into its own ranges ("10 to 15: 29,700 to 0, decreases"), with audio graphs, rather than one element a day. No system green, blue or red is left on Insights. Not seen: a 375-point phone. The QA expenses were deleted; the store is back to 18, 28 and 28 rows for September to November and no income.

## Phase 5 — Bills & Cards

- [x] **5.1 Statement status** · ~100 lines · ⇄ needs 1.2, 2.4
  - For each card: the open cycle's spending, the last statement's total and due date, and a status of *Paid*, *Due in N days* or *Overdue*, read from `StatementPayment` rows.
  - Decided 2026-12-02: a statement with no spending is *Nothing due*, a fourth status, rather than *Paid*.
  - *Done when:* a harness covers paid, partly paid, due today, overdue, and a statement day of 31 in February.
  - Built in 5.1 (153 lines; over the estimate for the reader view, so 5.2 only draws): `cardLastStatement` in `DateUtils.swift` is always the cycle before the open one, overdue or not (`cardStatementToShow` now calls it, unchanged in behaviour). `Services/StatementStatus.swift` (Foundation only) gives *Nothing due*, *Paid*, *Due in N days* (0 is today) or *Overdue* by calendar days, with paid, remaining and partly paid; paid-in-full or payments covering the total count as paid; duplicate rows from two devices count once, the larger amount, matching 5.3's reconciler; negative totals and payments count as 0. `StatementStatus.key(for:calendar:)` is `cycle.end` as Gregorian `yyyy-MM-dd` in ASCII digits, whatever calendar is passed. `Views/Components/CreditCard/CardStatementReader.swift` adds `CreditCard.payments(for:)`/`statementStatus(for:total:)` and `CardStatementReader`, which gives a view the open cycle and its spending, the statement and its status from two `CardCycleExpenses` queries. No user-facing strings yet; 5.2 words them. Checked: a `swiftc` harness passes 56 checks (paid in full by flag with amount 0, exact, overpaid, partly paid before and after due, a paisa short, duplicate partials and a duplicate in full, nothing due with and without a payment, negative values, due today at 00:00 and 23:59, overdue from 00:00 the day after, 40 days either way, statement day 31 in February 2026 and leap 2028 including on the 28th itself and the day before, statement 31 / due 31, statement 25 / due 5 over the year end, DST spring and fall in New York, the key in 8 time zones from UTC−11 to UTC+14 and with an Islamic calendar), plus 951,328 comparisons over every day and two hours of 2026–2028 in Karachi and New York, statement days 1–31 against 7 due days: the refactored `cardStatementToShow` matched the old one exactly, the last statement always ended where the open cycle began, the due date fell on or after its close and within two months, and the key always equalled the close date. Three planted bugs (due today as overdue, summing duplicates, keying by the start date) each failed it. In a scratch build (iPhone 17 Pro, iOS 26.5, in-memory store) five seeded cards gave the expected summaries for 2 December 2026: overdue 7 days at ₨1,570 with boundaries right (5 Oct 00:00 in, 5 Nov 00:00 in the open cycle, a cash expense and one the evening before left out); partly paid ₨600 of ₨1,570 with a payment keyed to another statement ignored; paid in full; due today with duplicate ₨30 and ₨40 payments counting ₨40; and nothing due with another card's spending in the window not counted. A payment, an added expense and a delete each updated the reader live (paid; overdue ₨120; nothing due). The real build was reinstalled after.
- **5.2 Card tiles and card detail on the kit** · split on 2026-12-02 into 5.2a and 5.2b (about 250 lines, not 120)
  - Decided 2026-12-02: a card tile is a kit surface tile with the card's colour as a small card chip beside its name, not the full gradient card, so status colours and `ProgressBar` read on every card colour and the light cards no longer need an edge of their own (the chip gets a hairline).
- [x] **5.2a Card tiles and the Bills & Cards screen** · ~130 lines
  - The tile, from `CardStatementReader` (5.1): the card chip, name and last four digits; the amount D25 shows (the closed statement until its due date, then the open cycle) with a label saying which; a `ProgressBar` against the limit, with "Rs400 over the limit" in place of the emoji; a status pill: *Overdue* with the amount left (coral), *Due today* / *Due in N days* within 3 days (amber), *Due 25 Dec* (neutral), *Paid* (Juniper), *Nothing due* (neutral), or *Closes 5 Dec* once the due date has passed and the statement is settled (neutral). Today the due pill is always red.
  - The whole tile is one `.pressable` button that opens the detail sheet (the ⋯ button goes), and one VoiceOver element: name, amount, share of the limit, status.
  - The card list uses each card's own identity (`ForEach(cards)`). Today it is keyed by name, so two cards with the same name clash.
  - The screen: "Bills & Cards" in `.screenTitle` on the canvas, an Add card `IconButton`, and `EmptyState` with no cards.
  - *Done when:* each status looks distinct in light and dark mode, platinum and silver chips are visible in light mode, and two cards with the same name both show.
  - Built in 5.2a (157 lines; `NoCardView` and the `blueCard` image it alone used deleted): `CCView` is the surface tile, from `CardStatementReader` (which gained `showsStatement`, D25's choice). The chip is 36×24 in the card's gradient with a 1-point edge of ink at 14%, which shows on platinum and silver in light mode and on graphite and midnight blue in dark mode (a hairline edge was too faint there). The amount is `MoneyText` `.title` with "Statement 25 Oct – 25 Nov" or "This cycle so far"; the bar is a row `ProgressBar` only when the card has a limit; the pill words are "Overdue · Rs10,500" (the amount left), "Due today", "Due tomorrow", "Due in 3 days", "Due 20 Dec", "Paid", "Nothing due" and "Closes 5 Dec". At accessibility sizes the pill goes under the name and becomes a rounded rectangle (a capsule turned into a blob once its text wrapped), the chip sits at the top, and the limit line stacks. VoiceOver reads each tile as one button: "B, ₨18,000, Statement 25 Oct – 25 Nov, 90% of the limit, Due in 3 days". The screen is "Bills & Cards" on the canvas with an Add card `IconButton` (under the title at accessibility sizes, as on Home) and `EmptyState`. A partly paid statement's remainder shows only when overdue; 5.3 words the rest once payments can be made. Checked in a scratch build (iPhone 17 Pro, iOS 26.5, in-memory store, 2 December 2026): eleven cards, one per status, one over its limit (coral bar, "₨5,000 over the limit"), one at 90% (amber bar), one with no limit (no bar), platinum and silver, and two named "HBL"; all show, each pill distinct in light and dark, with the bars mirrored and Arabic dates in a right-to-left render. The in-app accessibility dump read every tile as one button with its status, and the heading and Add card. Live at the largest accessibility size, a four-line card name and a two-line pill wrap cleanly; at the default size a long name wraps beside its pill. A tile tap opened the detail sheet on the statement the tile shows. Found while checking: `ImageRenderer` drew a tile with last four digits at a tiny amount, which the live screen did not; only live screenshots were trusted for sizing after that. The real build was reinstalled after.
- [x] **5.2b Card detail sheet on the kit** · ~120 lines
  - `SheetHeader` (Close, the card's name, an Edit card `IconButton`), the statement's status line as on the tile, the statement arrows as `IconButton`s with each cycle's total, expense rows with `CategorySymbol` on the kit's type, and `EmptyState` for a cycle with no spending.
  - *Done when:* the sheet uses only kit tokens and components, reads in VoiceOver, and stepping through statements shows each one's total and expenses, in light, dark and Arabic.
  - Built in 5.2b (213 lines, over the 200-line limit; kept as one step, Ahmad's call: about 40 are the status pill moving out of `CCView` into `StatementPill.swift`, which counts as new lines; the step removed 194). `CardDetailSheet` is rebuilt: `SheetHeader(verbatim:)` (new, so a card's name is never looked up as a translation key) with Close and an Edit card `IconButton`; a surface card with Previous / Next statement `IconButton`s (44 points, `chevron.backward`/`.forward` so they flip in right-to-left; Next disabled on the open cycle), "Statement 25 Oct – 25 Nov" or "This cycle so far", the total in `MoneyText` `.title` and "3 expenses" (inflected: "1 expense"), `StatementPill` for the last statement and "Closes 25 Dec" for the open cycle (none for older ones), and the limit bar; then the cycle's expenses by day with History's `HistorySectionHeader` and `HistoryRow`. `EmptyState`'s button is now optional (decided 2026-12-02: a past statement has nothing useful to do), and an empty statement shows "No card spending in this statement." `CCView` uses `StatementPill.forTile` and `CardCycle.label(isOpen:)`. Checked live in a scratch build (iPhone 17 Pro, iOS 26.5, in-memory store, 2 December 2026) on a card with statement day 25 and due day 5: it opened on 25 Oct – 25 Nov at $19,700, 3 expenses, "Due in 3 days", 98% amber bar, with 10 Nov ($1,200) and 1 Nov ($18,500) day groups; Previous gave 25 Sep – 25 Oct at $2,300 and 2 expenses with no pill, then 25 Aug – 25 Sep with the empty state and no button; three Nexts gave this cycle at $750, "1 expense", "Closes 25 Dec", the day labelled "Yesterday", and Next dimmed and inert. Changing an expense from $1,200 to $2,200 in the store updated the total to $20,700, the day total, and the bar to coral. The accessibility dump read Close, the card's name as a heading, Edit card, both arrows by name, the summary as one element, the pill, the bar as "98%, close to the limit" and each day and row. Dark mode, the largest accessibility size (the summary stacks above the arrows) and forced right-to-left (Close and Edit swap, the bar fills from the right, Previous on the right with its chevron pointing right) all checked. Found while checking: the card's shadow was clipped at its edges because the side padding sat outside the scroll view; moved inside. With `ar_SA` the statement dates show on the Islamic calendar ("14 Jmd.I – 15 Jmd.II"), which 11.7 already allows for single dates and card cycles. The real build was reinstalled after.
- [x] **5.3 Mark a statement as paid** · ~130 lines · Pro
  - On the card, mark a statement "Paid in full" or enter a partial amount.
  - There is one `StatementPayment` per card per statement. If two devices each create one, a reconciler modelled on `SettingsReconciler` keeps the **latest** (decided 2026-12-03, below) and deletes the rest.
  - *Done when:* paying shows *Paid*, and two devices on one iCloud account that both mark the same statement end up with one record, the one saved last. The two-device part is checked on TestFlight 1 (this Mac can't run two simulators at once; decided 2026-12-03); 5.3a checks the rule with seeded duplicates.
  - Split on 2026-12-03 into 5.3a and 5.3b: the payment form is a kit sheet like every other form, not the system menu and alert (Ahmad, so every feature feels the same), which took the step to ~190 lines.
  - [x] **5.3a Payment rules, duplicate cleanup, pill words** · ~90 lines
    - `StatementStatus`: `Payment` gains `savedAt`; a pure `latest(_:)` picks the row that counts (newest save, then paid in full, then the larger amount), and the status counts only it.
    - `CreditCard.recordPayment(for:total:amount:inFull:in:)` and `clearPayment(for:in:)` (`Services/StatementPayments.swift`, not the model file, which the widget compiles): update the one row and set `paidAt` to now, or insert one; delete any extra rows; an amount at or above the total saves as paid in full; save, `rollback()` on failure, `WidgetRefresh.reloadAll()`. Nothing calls them until 5.3b.
    - `StatementPaymentReconciler` (`Services/`), like `BudgetReconciler`: per card and statement key keeps `latest`, deletes the rest; at launch and every foreground in `AppEntryView`.
    - `StatementPill`: before the due date, a part-paid statement reads "Due in 3 days · Rs970" (also today, tomorrow and a date).
    - *Done when:* a harness passes latest-wins (30 saved after 40 counts 30), the tie-breaks, part paid, in full and overpaid; a scratch build with seeded duplicates keeps only the newest row after launch, and a seeded part payment shows "Due in 3 days · ₨970" on the tile and in the sheet.
    - Built in 5.3a (150 lines, over the ~90 estimate: the save-and-rollback helper and the reconciler's per-card grouping took more than planned). `Services/StatementPayments.swift` holds `StatementPayment.statusPayment`/`latest`, the record and clear functions and `StatementPaymentReconciler` (grouped by card and key, so two cards closing the same day keep a row each; rows with no card are left alone). `StatementPill` adds "Due today · Rs970", "Due tomorrow · …", "Due in 3 days · …" and "Due 25 Dec · …" when part paid. Checked: a `swiftc` harness passes 19 checks (30 saved after 40 counts 30 in either order, a 6,000 typo fixed to 600 later, a later partial beating an earlier in full and the reverse, same-time ties to in full then the larger, no rows, unpaid, 600 of 1,570, exact, overpaid, in full with amount 0, a paisa short, negative, nothing due, overdue and due today part paid); a planted largest-wins rule failed 5 of them. In a scratch build (iPhone 17 Pro, iOS 26.5, in-memory store, 3 December 2026) ten seeded cards: 10 rows became 9 after launch, each duplicate pair keeping its newest (600 not 6,000; in full over an older 300; an older statement's 200 over 100) with two cards closing the same day kept apart; record 600 then 800 left one row of 800, record then clear left none, the exact total saved as paid in full, 0 was refused. The tiles read "Due in 2 days · $970", "Paid", "Due in 2 days" (the older statement's payment doesn't touch the last one), "Due in 2 days · $770", "Due 25 Dec · $600" (neutral), "Due tomorrow · $300", "Due today · $350" (amber) and "Overdue · $970"; the sheet showed the same pill, and at the largest accessibility size the longer pill wraps into its rounded rectangle. The real build was reinstalled after.
  - [x] **5.3b Payment sheet** · ~100 lines · Pro
    - In `CardDetailSheet`, every closed statement with spending (or a recorded payment) gets "Mark as paid", or "Change payment" once one is recorded, behind `storeKit.requirePro` (Go Pro sheet otherwise). The open cycle gets none.
    - It opens a kit sheet (`SheetHeader` with Close and a prominent checkmark, as in the expense form): the statement and its total, a "Paid in full" button that saves at once, an amount field "Paid so far" prefilled with `AmountParser.editString` (read with `AmountParser.parse`; empty or 0 saves nothing), and "Mark as unpaid" when a payment exists. It calls 5.3a's functions.
    - The sheet's statement card shows "Rs600 paid of Rs1,570" when part paid; an older statement shows "Paid" or that line, with no pill.
    - *Done when:* on the last statement, paid in full, then 600, then 800, then unpaid each show on the tile and in the sheet; an older statement can be marked; Pro off shows the paywall; after many edits the store holds one row per statement; light, dark, the largest text size, right-to-left and VoiceOver read right.
    - Built in 5.3b (160 lines, over the ~100 estimate: the sheet came to 111 with its unpaid confirmation and save-failed alert). `Views/CreditCard/StatementPaymentSheet.swift`: `SheetHeader("Statement payment")` with Close and a prominent Save payment checkmark (dimmed while the amount is empty or 0), the statement and "Total $1,570", the expense form's `AmountDisplay` and `AmountKeypad` prefilled with what's paid, "Total paid on this statement so far", a `.secondary` "Paid in full" that saves at once, and a coral "Mark as unpaid" (only with a payment; an action sheet confirms "The $600 recorded for it will be removed."). Its row takes taps across the full width (`.contentShape(.rect)`; `.pressable` alone only takes taps on the words, found while checking, the accessibility frame went from 99 to 296 points wide; the expense form's "Delete expense" / "Delete income" button had the same gap and got the same line, Ahmad's call; "Set a budget" and `SettingsRow` already set a shape). `CardDetailSheet` shows "Mark as paid" / "Change payment" (`.secondary`) on every closed statement with spending or a payment, behind `storeKit.requirePro` with `GoProSheet` otherwise, plus "$600 paid of $1,570" when part paid and a Juniper "Paid" on an older paid statement (which has no pill). Checked in a scratch build (iPhone 17 Pro, iOS 26.5, in-memory store, 3 December 2026, statement day 25, due day 5): on 25 Oct – 25 Nov ($1,570) 600 gave "Due in 2 days · $970", "$600 paid of $1,570" and "Change payment"; reopening prefilled 600, 800 gave $770; Paid in full gave "Paid" and reopened at 1,570; Mark as unpaid asked first, then went back to "Due in 2 days" and "Mark as paid". The older 25 Sep – 25 Oct ($2,300) showed "Paid", then "$1,000 paid of $2,300", never a pill; the open cycle had no button. Afterwards the store held one row (the older statement's 1,000). Pro off opened the paywall. Dark mode with forced right-to-left mirrored the header (Close on the right, checkmark on the left) and the amount as the expense form does. At the largest accessibility size the summary scrolls above the fixed keypad, with "Paid in full" just below the fold, and the title truncates to "Stateme…" as `SheetHeader` does for long titles. VoiceOver was checked through the Mac accessibility tree (every button named: Close, Save payment, Paid in full, Mark as unpaid, the keypad's digits, Decimal point and Delete), not the in-app dump. The real build was reinstalled after. The two-device check waits for TestFlight 1 (above).
  - What 5.1 and 5.2 already rely on (added 2026-12-02, so a fresh session keeps them):
    - Write `statementKey` with `StatementStatus.key(for:calendar:)` on `MonthUtil.gregorian`, the statement's closing date (`cycle.end`); `CreditCard.payments(for:)` matches on it.
    - The one row holds the total paid so far: a second partial payment updates that row's `amountPaid`, never adds a row.
    - The tile and the card sheet read status through `CardStatementReader` and show it with `StatementPill`.
    - The reconciler runs at launch and on every foreground beside `BudgetReconciler` in `AppEntryView`. `StatementPayment` is already in both schema lists and in `DataWipe`.
    - As with every save: `WidgetRefresh.reloadAll()` after it, and `ctx.rollback()` when it fails.
  - Decided 2026-12-03 (the three questions left open on 2026-12-02):
    - **Which statements.** Any closed statement can be marked paid, changed or marked unpaid, not only the last: a statement missed before the next one closed would otherwise stay unpaid for good. The open cycle can't (nothing is billed yet). The last statement keeps its pill; an older one shows no due or overdue pill, only a quiet line once marked ("Paid", "Rs600 paid · Rs970 left").
    - **The amount is the total paid so far, not each payment.** The field is prefilled with what's recorded (`AmountParser.editString`); paying Rs200 more means changing 600 to 800. Saving the same figure twice can't count twice. Mark as unpaid deletes the statement's rows (every row for the key, so a duplicate can't keep it paid).
    - **Latest wins, not largest.** Two rows for one statement mean two devices saved before syncing; the later save is the user's latest word, and it can correct a typo made on the other device, which largest can't (6,000 typed on one phone, fixed to 600 on the other, would stay 6,000). It matches `Budget.preferred`. `paidAt` becomes "when this record was last saved": set on create and on every edit, so no model change. Tie-break: same `paidAt`, the larger amount (paid in full counts as the total); rows equal on both say the same thing, so which one is kept doesn't matter. `StatementStatus` must use the same rule, or the screen would show the largest row until the reconciler runs and then jump: `StatementStatus.Payment` gains `savedAt`, the status counts the latest row, the 5.1 harness's duplicate cases change to expect it (30 saved after 40 counts 30), and CLAUDE.md's "the larger amount, not the sum" is reworded.
    - **The amount owed is worked out, never stored.** 5.3 doesn't touch `CreditCard.amountOwed`. Adding a partial payment's rest to a stored figure would mean subtracting the old rest on every edit and undo, and two devices doing that at once could lose or double it. 5.14 adds the rest of each part-paid statement when it's shown (moved there, below).
    - **The pill before the due date.** A part-paid statement shows what is still to pay, as overdue already does: "Due in 3 days · Rs970", "Due tomorrow · Rs970", "Due today · Rs970". An unpaid one stays "Due in 3 days" (the tile's total already says the amount). The sheet adds "Rs600 paid of Rs1,570".
- [ ] **5.4 Card alerts** · ~140 lines · Pro
  - A due alert 3 days and 1 day before the due date (D33), plus "Statement closes tomorrow: Rs X this cycle".
  - Only the next occurrence per card is scheduled, and paid statements are skipped. Alerts are rescheduled on every foreground and after any change to a card or payment.
  - *Done when:* a card due in 3 days has a pending alert, and marking it paid removes the alert.
- [ ] **5.5 Alert settings and the 64-alert limit** · ~80 lines
  - Under Settings → Bills & alerts: alerts on or off, and the lead days. If notification permission is refused, the app explains how to turn it on.
  - The scheduler keeps fewer than 64 pending notifications (the iOS limit), in priority order: card dues, then bills, then logging reminders.
  - *Done when:* with enough cards and bills to pass 64, card alerts are kept and logging reminders are dropped first.
- [ ] **5.6 Recurring rules: the form** · ~140 lines · Pro
  - Create and edit a rule with:
    - name and amount
    - expense or income
    - frequency (weekly, every 2 weeks, monthly, yearly) and start date
    - category or income source
    - cash or card
    - the subscription flag and reminder days
  - *Done when:* a rule saves and edits, and invalid input can't be saved.
- [ ] **5.7 Bills list** · ~100 lines · Pro
  - A Bills section in Bills & Cards lists rules by next due date, each with pause and delete.
  - *Done when:* each rule shows its next date and amount, and a paused rule drops out of Upcoming.
- [ ] **5.8 Create recurring entries** · ~120 lines · date maths ⇄ needs 1.2
  - On launch and on every foreground, each active rule creates an expense or income for every occurrence after `generatedThrough` up to today, then moves `generatedThrough` forward. `recurrenceKey` is the rule's `stableID` plus the occurrence date. Because of `generatedThrough`, an entry the user deleted is not created again. Resuming a paused rule sets `generatedThrough` to today, so the paused months are skipped.
  - Date maths uses `MonthUtil.gregorian`. A day-31 rule falls on the last day of shorter months, and a 29 Feb rule falls on 28 Feb in other years.
  - *Done when:*
    - a harness covers monthly on the 31st, yearly on 29 Feb, and every 2 weeks
    - a rule that started months ago creates one entry per past occurrence, and none on the next launch
- [ ] **5.9 Recurring duplicate cleanup** · ~80 lines
  - Two devices offline at once can create the same occurrence. A reconciler removes entries that share a `recurrenceKey`, keeping the oldest. It runs on appear and whenever counts change.
  - *Done when:* a duplicate inserted in a debug build is removed on the next launch, and two simulators that both create an occurrence end up with one after sync.
- [ ] **5.10 Bill reminders** · ~70 lines · Pro
  - The scheduler adds each rule's next occurrence, at its lead time, below card alerts in priority.
  - *Done when:* a bill due in 2 days with a 2-day reminder has a pending alert, and pausing the rule removes it.
- [ ] **5.11 Upcoming on Home** · ~90 lines
  - A "Coming up" row of date cards (month and day, name, amount, "in 2 days" in amber when 3 days or fewer) for bills and card dues in the next 14 days, soonest first. Card dues show the card's colour. Tapping a card opens it. Users with neither don't see the section.
  - *Done when:* a bill and a card both due this week appear in date order.
- [ ] **5.12 Subscriptions view** · ~100 lines · Pro, D15 · totals ⇄
  - Lists the rules flagged as subscriptions, with each one's next charge date.
  - Shows a monthly and a yearly total: weekly × 52 ÷ 12, every 2 weeks × 26 ÷ 12, yearly ÷ 12.
  - *Done when:* subscriptions of 5 a week, 10 a month and 120 a year show 41.67 a month and 500 a year.
- [ ] **5.13 Payoff maths** · ~60 lines · ⇄ needs nothing · ✂
  - A pure function that works month by month: add a month's interest, then subtract the payment. It returns the number of payments, the payoff date and the total interest, or "never" when the payment doesn't cover a month's interest.
  - *Done when:* a harness gives:
    - 13 payments and about 41,350 interest for 200,000 owed at 36% a year, paying 20,000 a month
    - "never" at 6,000 a month
    - 10 payments and no interest at a 0% rate
- [ ] **5.14 Payoff plan on the card** · ~130 lines · Pro, D20 · ✂
  - The card edit sheet gains amount owed, yearly rate (optional) and planned payment. The card detail shows a Payoff plan section that updates as the payment changes.
  - The balance the plan starts from is `amountOwed` (what the user types, labelled as owed from before, so they don't include a statement's rest in it too) plus the unpaid rest of every part-paid statement, worked out from its `StatementPayment` row and the statement's spending each time it's shown (moved here from 5.3 on 2026-12-03). Changing or undoing a payment changes the balance at once; nothing is ever added twice.
  - *Done when:* the 5.13 example shows the same numbers on screen.

**Milestone: TestFlight 1.** After Phase 5, the first internal build goes out for two-device sync testing (MASTER_PLAN §11).
- [ ] On TestFlight 1, two devices on one iCloud account mark the same statement before syncing (one in airplane mode): after both sync and relaunch, one `StatementPayment` is left, the one saved last (5.3).

## Phase 6 — Free tier and first run

- [ ] **6.1 Free logging, and Pro gates where they belong** · ~100 lines · D35, needs Q9
  - Remove the subscription gate from adding expenses (Home, History and the widget link) and from adding a card (D35).
  - Gate the Pro items from MASTER_PLAN §5 with `requirePro`: past months (the month picker's back arrow), Insights, and the card cycle view. Alerts, mark-as-paid and payoff are already gated in their own steps.
  - *Done when:* a fresh install with no purchase can log, edit and delete expenses and income and add a card, and every Pro entry point opens the paywall.
- [ ] **6.2 Paywall, part 1: plans** · ~130 lines
  - Monthly, Yearly and Lifetime. Yearly is preselected, with its per-month price and saving worked out from the live prices. Lifetime is labelled "one-time purchase".
  - *Done when:* all three plans buy and restore with the local StoreKit file, and at today's prices the badge reads "$1.67/mo · save 44%".
- [ ] **6.3 Paywall, part 2: what it says** · ~100 lines
  - Change the paywall's text:
    - List Pro features only. "Light and dark appearance" and the other free items go.
    - Add a "free forever" line and the trial timeline (today, day 12 reminder, day 14 billed).
    - Replace the top line, which today says logging needs Pro.
  - Price, period, trial terms, Restore, and the Terms and Privacy links stay (MASTER_PLAN §11).
  - *Done when:* nothing on the paywall presents a free feature as Pro.
- [ ] **6.4 Default categories** · ~110 lines
  - On first run, create the `Category` enum's categories plus "Other", each with its `systemKey`, guarded by `hasSeededDefaultCategories`. Existing users who already have categories get only "Other".
  - Also closes a gap from 4.1: with no categories the + shows the add-a-category prompt, so income can't be logged either.
  - *Done when:* a fresh install can log its first expense with zero setup.
- [ ] **6.5 Category duplicate cleanup** · ~90 lines
  - Two devices can both create the defaults. A reconciler merges categories with the same `systemKey` into one, moving their expenses and budgets, and runs the same way `SettingsReconciler` does.
  - *Done when:* two fresh simulators on one iCloud account end up with one set of default categories.
- [ ] **6.6 Deleting a category keeps its expenses** · ~40 lines · D28
  - Move the expenses to Other before deleting, because the category-to-expenses relationship cascades. Other itself can't be deleted, and the warning text changes to match.
  - *Done when:* deleting a category with 5 expenses leaves those 5 expenses under Other.
- [ ] **6.7 Default payment method** · ~60 lines
  - A Settings row to choose Cash or one card. The expense form preselects it, and so does Siri (8.4).
  - *Done when:* choosing a card makes it the form's default, and deleting that card falls back to Cash.
- [ ] **6.8 Onboarding, part 1: intro** · ~120 lines
  - New intro pages built in SwiftUI from real app visuals. They replace the four images with English text baked in, one of which has garbled text.
  - *Done when:* the intro reads correctly in English and mirrors in Arabic.
- [ ] **6.9 Onboarding, part 2: setup** · ~140 lines
  - Currency (defaulting to the device region's, if supported), monthly budget (saved as every month) and default payment method. Every step can be skipped.
  - *Done when:* the choices are saved to `Settings`, and skipping every step still leaves a working app.
- [ ] **6.10 Onboarding, part 3: first card and finish** · ~110 lines
  - An optional first card (name, statement day, due day), free for everyone (D35). Then a "Your plan is ready" summary, then the paywall once, which can be closed.
  - *Done when:* finishing shows the paywall once, and closing it lands on Home with the setup applied.
- [ ] **6.11 Review prompt** · ~50 lines
  - Ask for a review after the 5th logged expense, or at the end of the first week under budget. The counts are kept per device.
  - The Rate us row opens the write-review page.
  - *Done when:* in a debug build, the prompt appears on the 5th expense and not before.

## Phase 7 — Everyday tools

- [ ] **7.1 Face ID lock, part 1** · ~120 lines · D16, free
  - `LocalAuthentication`: Face ID or Touch ID, falling back to the passcode. The app locks on launch and on return from the background, and the app switcher shows a cover instead of data. The setting is stored per device. Add `NSFaceIDUsageDescription`.
  - *Done when:* with the lock on, nothing shows before unlocking, after a cold launch or after backgrounding, and cancelling stays locked with a retry button.
- [ ] **7.2 Face ID lock, part 2** · ~50 lines
  - A toggle under Settings → Security, with a note that widgets and Siri still show amounts. It can't be turned on without a device passcode.
  - *Done when:* on a simulator with no passcode, the toggle explains why it can't be turned on.
- [ ] **7.2a Hide amounts** · ~70 lines · D42, free
  - The eye button at the top right of Home, next to Settings, toggles a per-device setting. While it's on, `MoneyText` and `Money.format` callers on screen show ••• instead of figures, and progress bars and rings stay as they are. The button's symbol changes between `eye` and `eye.slash`, and its VoiceOver label says which state it's in. Widgets and Siri are unchanged.
  - *Done when:* with amounts hidden, Home, History, Bills & Cards, Insights and the forms show no figure, and the setting survives a relaunch.
- [ ] **7.3 Savings goals, part 1** · ~130 lines · D19, D24
  - A Goals section on Home, and a sheet to create a goal: name, symbol (the 3.4b picker), target and optional date.
  - A free user's second goal opens the paywall. A lapsed subscriber keeps their existing goals.
  - *Done when:* a free user can create one goal and is asked to upgrade for a second.
- [ ] **7.4 Savings goals, part 2** · ~140 lines
  - Goal detail shows:
    - progress
    - add or withdraw money (each one its own contribution record)
    - the amount still needed
    - "save X a month to reach it by *date*"
  - Contributions never count as spending.
  - *Done when:* three contributions and a withdrawal show the right total, and two simulators that each add money end up with both contributions.
- [ ] **7.5 CSV export** · ~110 lines · Pro · file builder ⇄ · ✂
  - Columns: ISO date, type, amount, currency code, merchant, category, method, card. Quoting follows RFC 4180, and decimals use `.` whatever the locale. Shared from Settings → Data.
  - *Done when:* a harness checks quotes, commas and line breaks inside merchant names, and an exported file opens correctly in Numbers.

## Phase 8 — Fast logging (Siri, Shortcuts, Control Center, Lock Screen)

- [ ] **8.1 Sentence parser** · ~150 lines · ⇄ needs 2.1
  - Reads a sentence such as "1500 at McDonald's on HBL":
    - the amount
    - the merchant, after "at", "for" or "on"
    - cash, or a card by name or last 4 digits
  - Keywords in English, Arabic and German.
  - *Done when:* a harness passes 30 sample sentences (10 per language), including "Rs 1,500", "15.50" and "١٥٠٠".
- [ ] **8.2 Merchant memory** · ~80 lines · D31
  - A merchant gets the category of its most recent expense. Otherwise it comes from a bundled list of about 100 common merchants (PK, IN, Gulf, US, UK, EU). Otherwise it is Other.
  - *Done when:* after logging "Careem" once as Transport, the next "Careem" picks Transport.
- [ ] **8.3 Cards and categories for Siri** · ~110 lines
  - App entities and queries for cards (by name and last 4) and categories, keyed by the `stableID`s from 1.1.
  - *Done when:* the Shortcuts app lists the user's cards and categories as choices.
- [ ] **8.4 Log Expense intent** · ~140 lines
  - Runs without opening the app:
    1. Asks "What did you spend?"
    2. Parses the answer (8.1).
    3. Picks the category (8.2) and the payment method: the default from 6.7, unless the sentence names a card.
    4. Saves the expense and refreshes the widgets.
    5. Replies "Logged Rs 1,500 · McDonald's · Dining · HBL card".
  - Structured parameters let iOS 27's one-sentence Siri fill it in.
  - *Done when:* the MASTER_PLAN §6.2 sentence logs correctly from the Shortcuts app and from Siri on a device.
- [ ] **8.5 App Shortcuts and spending questions** · ~120 lines
  - App Shortcuts with the app name in every phrase: log an expense, how much I've spent this month, how much budget is left.
  - *Done when:* each phrase works from Siri and from Spotlight.
- [ ] **8.6 "When is my card due?"** · ~70 lines
  - The card is a parameter. The answer gives the date, amount and paid status (from 5.1).
  - *Done when:* asking about a card gives the same date and amount as its tile.
- [ ] **8.7 Control Center button** · ~60 lines · iOS 18+
  - An "Add expense" control in the widget extension that opens the form.
  - *Done when:* on iOS 18 the control opens the form, and on iOS 17 the app builds and runs without it.
- [ ] **8.8 Lock Screen widget: left this month** · ~90 lines · D21, free
  - Circular, rectangular and inline sizes.
  - *Done when:* all three sizes show the same "left" figure as Home.
- [ ] **8.9 Lock Screen widget: next card due** · ~80 lines · free
  - Shows the next card due, or an empty state when there are no cards.
  - *Done when:* it matches the soonest due date on the Cards tab.
- [ ] **8.10 Back Tap and Action Button guide** · ~90 lines
  - A screen under Settings → Shortcuts with the steps to bind the Log Expense shortcut.
  - *Done when:* following the steps on a device logs an expense from a double tap on the back of the phone.
- [ ] **8.11 Siri confirmation with buttons** · ~120 lines · iOS 26+ · ✂
  - An interactive snippet with *Change category* and *Undo*.
  - *Done when:* on iOS 26, both buttons work, and older versions get the spoken reply only.

## Phase 9 — Receipt scanning: dropped (D37)

Dropped on 2026-11-22, with its six steps (9.1–9.6), the camera permission and the 20-receipt test. The number stays so later phase and step numbers don't change.

## Phase 10 — Polish

- [ ] **10.1 Category sheets on the kit** · ~150 lines
  - *Done when:* add and edit category match the new look in light and dark mode.
- [ ] **10.2 Budget and card sheets on the kit** · ~150 lines
  - *Done when:* the budget sheet and the add and edit card sheets match the new look.
- [ ] **10.3 Pickers and info sheets on the kit** · ~120 lines · ✂
  - The currency, reminders and widget info sheets.
  - *Done when:* no screen still uses fixed font sizes or the old colours.
- [ ] **10.4 Home Screen widgets on the kit** · ~120 lines
  - The three existing widgets match the app's new look (store screenshot 6).
  - *Done when:* all three render in light and dark mode on the Home Screen.

## Phase 11 — Languages and rename

- [ ] **11.1 Computed strings localizable** · ~120 lines
  - About 45 enum and computed display strings (categories, reminder levels, appearance, plans, paywall features…) move to `LocalizedStringResource`.
  - Also the 5 logging-reminder titles and bodies in `NotificationScheduler`, which are plain `String`s today.
  - *Done when:* switching the simulator to German shows no English in those places, once 11.5 has filled the catalog.
- [ ] **11.2 Widgets and Siri phrases localizable** · ~60 lines
  - Widget names and descriptions, and the App Shortcut phrases. The widget names and descriptions are already in the widget catalog (their APIs extract them; checked in 0.3), so this is mainly the Siri phrases and any widget text held in plain `String`s.
  - *Done when:* they appear in the catalogs ready for translation.
- [ ] **11.3 Right-to-left pass** · ~100 lines
  - The tab bar, charts, progress bars, card visuals, chevrons and onboarding, checked in Arabic.
  - *Done when:* every screen mirrors correctly in Arabic.
- [ ] **11.4 Arabic draft**
  - Catalog data, reviewed by a native speaker (Q4).
  - Mark keys that are not words as "Don't translate", for example `X`, `0.00` and `💸` (unless 3.2 has removed them already).
  - *Done when:* the app runs fully in Arabic with no truncation.
- [ ] **11.5 German draft**
  - Catalog data, reviewed by a native speaker (Q4). The "Don't translate" marks from 11.4 apply to every language.
  - *Done when:* the app runs fully in German with no truncation.
- [ ] **11.6 Rename** · ~20 lines · needs Q1
  - `AppInfo.name`, the app and widget display names, and the StoreKit display names.
  - *Done when:* the new name shows everywhere a user can see it, and internal identifiers are unchanged.

- [ ] **11.7 Month labels on the Islamic calendar** · ~30 lines
  - Found in 2.1: on a phone set to the Islamic calendar (the default for `ar_SA`), the month header and month picker show a Hijri month ("Jumada II 1448"), but budgets and history are grouped by Gregorian month (`monthKey`). The label doesn't match the dates under it.
  - The cause: `MonthUtil.fmt` formats with the user's calendar. Pin it to `MonthUtil.gregorian`, so headers name the Gregorian month in the user's language and numerals.
  - Single dates (expense rows, the date picker, card cycles) can stay in the user's calendar: they show the right day either way.
  - Budget months stay Gregorian in 2.4. Hijri budget months would mean a second `monthKey` scheme; if wanted, that is 2.5 work.
  - *Done when:* on `ar_SA` with the Islamic calendar, every month header and the month picker name the Gregorian month whose data they show.

## Phase 12 — Release prep

- [ ] **12.1 Privacy and review check**
  - Confirm "Data Not Collected" is still true and the privacy manifest and usage strings are current. Draft the App Review notes (MASTER_PLAN §11).
  - *Done when:* every "Store and review" box in MASTER_PLAN §11 is ticked, and the review notes are ready to paste.
- [ ] **12.2 TestFlight matrix**
  - Run every scenario in the MASTER_PLAN §11 table on TestFlight builds.
  - *Done when:* every row is ticked, or its failure is fixed or moved to 2.5.
- [ ] **12.3 CloudKit schema to Production** · done after Phase 1, before TestFlight 1
  - Ahmad deploys it once Phase 1 is done and checked, after 1.4 has put the full schema into Development. TestFlight builds sync against Production, and sync breaks for live users without it.
  - If a later step adds a field or model, rerun 1.4's launch argument, then deploy again before the next TestFlight build and before submitting.
  - *Done when:* the CloudKit console shows every new model and field in Production, and a TestFlight build syncs against it.
- [ ] **12.4 Keyword check**
  - Remove the keyword of any feature that slipped (MASTER_PLAN §9.2).
  - *Done when:* every keyword in each listing matches a feature in the submitted build.

---

## Ahmad's track

Work only Ahmad can do, and what it holds up.

| What | Needed by | Holds up |
|---|---|---|
| **Q1** Final app name (overdue since Nov 13) | Nov 21 | 11.6, screenshots, metadata, saying the name to Siri before locking it |
| Featuring nomination in App Store Connect | Nov 21 | MASTER_PLAN §12 |
| **Q4** Translation reviewers for AR and DE | Nov 23 | 11.4–11.5 |
| **Q9** Show card due dates in the free widgets to free users? | Nov 28 | 6.1 |
| **Q2** Final prices, and `sw_lifetime` created in App Store Connect | Nov 27 | sandbox test of 6.2 |
| TestFlight internal group, with two devices on one iCloud account | Nov 28 | TestFlight 1 |
| Test devices on iOS 17, 18, 26 and 27 | Dec 1 | checks in Phase 8 |
| Screenshots per listing, with demo data | Dec 5 | submit |
| Optional: a Spanish (Mexico) listing with extra English keywords for the US store (D36) | Dec 5 | nothing |
| CloudKit schema deployed to Production (12.3) | after Phase 1, before Nov 28 | TestFlight 1, submit |
| In-App Event "New Year Budget Reset" | Dec 11 | MASTER_PLAN §12 |

---

## Slip order

D9's rule: anything not solid at code freeze moves to 2.5. If we fall behind, cut from the top of this list first. When a feature is cut, remove the keyword that promises it before submitting.

1. 8.11 Siri confirmation buttons (iOS 26)
2. 10.3 Pickers and info sheets restyle
3. 5.13–5.14 Card payoff. Remove `debt` and `payoff`.
4. 7.5 CSV export

Everything else is the release: the fixes, free logging, paywall, onboarding, income, savings goals, bills, subscriptions, alerts, Face ID, search, Siri logging, the widgets, and English, Arabic and German.

---

## Schedule check

- **The pace needed.** None of the 85 steps (87 since 1.4 and 11.7 were added) had landed by Nov 22, so the Dec 4 freeze needs about 6–7 steps a day, every day.
- **Parallel help.** The ⇄ steps (2.1, 5.1, 5.8, 5.12, 5.13, 7.5, 8.1) can run in parallel sessions.
- **The fallback.** At 4–5 steps a day, the work needs MASTER_PLAN's fallback dates: freeze Dec 11, submit Dec 14. That still leaves two weeks before Dec 28.
- **Dec 2.** 36 of 96 steps done, with the Dec 4 freeze two days off, so it can't hold. The choice between the fallback dates (freeze Dec 11, submit Dec 14) and cutting from the slip order is Ahmad's. Splitting 4.4 added about 250 lines.
- **Checkpoints.** Nov 24 (end of Phase 3) and Nov 30 (end of Phase 6). More than a day behind at a checkpoint means a choice: take the fallback dates, or cut from the slip order.
