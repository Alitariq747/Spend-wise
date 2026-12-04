# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project

SpendSnap (user-facing name "SpendWise") — a SwiftUI + SwiftData iOS expense tracker with a WidgetKit extension. Xcode project (no SPM manifest, no third-party dependencies), iOS 17.6+, iPhone-only, Swift 5 language mode.

## Build

```bash
xcodebuild -project SpendSnap.xcodeproj -scheme SpendSnap -destination 'platform=iOS Simulator,name=iPhone 17 Pro' -derivedDataPath .derivedData build
```

Swap the scheme for `SpendWiseWidgetsExtension` to build the widget target. `.derivedData/` is the repo-local, gitignored derived data path — always pass `-derivedDataPath .derivedData` so incremental builds reuse it.

There is **no test target and no tests** in this project. Verification is: build succeeds, then run in the simulator. For any model change, also run the upgrade test (`docs/upgrade-test/run.sh old`, then `new`, then `clean`), which checks that a store from the live 2.3 build upgrades with every row intact.

## Working in steps

Ahmad works in small chunks. These rules apply to every code change, whether it comes from `docs/BUILD_ORDER.md` or from a new request:

- **Size.** A step adds or changes at most ~150 lines of Swift. The hard limit is 200. Count the insertions from `git diff --numstat`. Deletions, String Catalog data, asset JSON, `project.pbxproj` and docs don't count.
- **Split before coding.** If a step or request would go over the limit, split it into sub-steps (`3.5a`, `3.5b`…) without being asked. Each sub-step must build and run on its own. Write the sub-steps into `docs/BUILD_ORDER.md` first, then do them one at a time.
- **Plan first.** Start each step with a short plan in chat: files, approach, estimated size, and how it will be checked. Wait for Ahmad's go-ahead before writing code.
- **Finish cleanly.** A step is done when:
  - both targets build
  - its **Done when** line has been checked
  - it is ticked in `docs/BUILD_ORDER.md`, and its box in `docs/MASTER_PLAN.md` §6 is ticked when it completes a feature
  - this file is updated if the step changed something it describes

  Each step should be committable on its own. **Ahmad commits every step himself in Xcode, and sets the version and build number there too.** Never run `git commit` or edit `MARKETING_VERSION`/`CURRENT_PROJECT_VERSION`; end a step by saying it is ready to commit, with a suggested message.
- **Pure logic without a test target.** Parsers, date maths, payoff maths and CSV building live in Foundation-only files. Check them by compiling the file with a throwaway `main.swift` in the scratchpad (`swiftc File.swift main.swift -o check && ./check`) and running the step's cases.
- **Cold starts.** Each step in `BUILD_ORDER.md` is written so a fresh session can pick it up. Read the step, the decisions it cites, and the files it names.

## Targets and file membership

Two targets: `SpendSnap` (app) and `SpendWiseWidgetsExtension` (widget bundle).

The project uses Xcode's **file-system-synchronized groups** (`PBXFileSystemSynchronizedRootGroup`). A new `.swift` file dropped into `SpendSnap/` or `SpendWiseWidgets/` is picked up by its own target automatically — no pbxproj edit needed.

**But** files the widget target shares from the app folder are listed explicitly as `membershipExceptions` in `SpendSnap.xcodeproj/project.pbxproj` (search for `Exceptions for "SpendSnap" folder in "SpendWiseWidgetsExtension" target`). Today that list is all of `Models/` plus `Services/AppInfo.swift`, `Services/CurrencyHelpers.swift`, `Services/DateUtils.swift` and `Services/Money.swift`.

If widget code needs another app file, it must be added to that exception list or the widget target won't compile.

`AppInfo` (`Services/AppInfo.swift`) is the one home for the user-facing app name, Pro name, App Store id, support email and legal URLs. User-facing text uses `AppInfo.name`/`AppInfo.proName`, never a literal "SpendWise". Internal identifiers (bundle IDs, `SpendWise://`, the App Group, the CloudKit container) stay literal and never change with a rename.

## Strings and languages

Each target has its own String Catalog: `SpendSnap/Localizable.xcstrings` and `SpendWiseWidgets/Localizable.xcstrings`. Languages are English (source), Arabic (`ar`) and German (`de`). Every new user-facing string goes through a catalog: SwiftUI literals (`Text("…")`, button titles) are extracted automatically; a string held in a plain `String` is not, and needs `String(localized:)` or `LocalizedStringResource`.

`xcodebuild` does not write new strings back into the catalogs. After a build, refresh them from the build's `.stringsdata`:

```bash
bash -c 'D=.derivedData/Build/Intermediates.noindex/SpendSnap.build/Debug-iphonesimulator
for p in SpendSnap/Localizable.xcstrings:SpendSnap SpendWiseWidgets/Localizable.xcstrings:SpendWiseWidgetsExtension; do
  f=( $(ls $D/${p##*:}.build/Objects-normal/arm64/*.stringsdata | grep -v /Generated) )
  xcrun xcstringstool sync "${p%%:*}" --stringsdata "${f[@]}"
done'
```

Building once in Xcode does the same.

## Data layer

SwiftData with **CloudKit private sync** over an **App Group** shared store (`group.ahmad.SpendWise`, container `iCloud.com.ahmad.SpendWise`). Models: `Expense`, `CategoryEntity`, `CategoryMonthlyBudget`, `Budget`, `CreditCard`, `Settings`, plus (from 2.4) `Income`, `RecurringRule`, `StatementPayment`, `SavingsGoal`, `GoalContribution`. New models store enum values as raw `String`s (`sourceRaw`, `kindRaw`…) with a computed accessor that falls back on unknown values; the raw values are permanent once the CloudKit schema is deployed.

CloudKit imposes hard constraints on every model — **all stored properties must have defaults, relationships must be optional, and `@Attribute(.unique)` is forbidden.** Adding a non-optional property without a default silently breaks container creation at launch.

Consequences that shape the code:

- **Boot fallback** (`SpendSnapApp.swift`): `AppBootController` builds the container with `cloudKitDatabase: .automatic`; on failure it retries with `.none`, and only then shows an error screen. Schema changes must be added in *both* `AppBootController.models` and `SpendWiseWidgets/WidgetModelContainer.swift`, and the two lists must stay identical: the widget opens the same file, and a list missing a model could migrate that model's table away.
- **`Settings` is a singleton by convention, not by constraint.** Because uniqueness can't be enforced, duplicate rows appear (e.g. two devices insert one before first sync). Every reader — app and both widget processes — must fetch with `FetchDescriptor<Settings>(sortBy: Settings.oldestFirst)` and take `.first`, so all processes agree on the same row. `SettingsReconciler.reconcile(in:)` merges duplicates into the oldest row; it runs on `AppEntryView` appearance and again whenever the live `@Query` count rises above 1.
- **Stable ids.** `CreditCard` and `CategoryEntity` carry `stableID: UUID?` for anything that must point at a row across devices (Siri entities, `Settings.defaultCardID`). It is optional and not named `id` on purpose: a non-optional default gives every migrated row, and every row synced from a 2.3 device, the same value, and a field named `id` would replace SwiftData's identity in `ForEach`. `IdentityBackfill.run(in:)` fills `nil` ids at launch and on every foreground, and never changes a set one. Readers must handle `nil`.
- **Category symbols (D40).** `CategoryEntity` and `SavingsGoal` carry `symbolName`/`toneRaw` (`nil` until the user picks). Read a category's look only through `displaySymbol`/`displayTone` (`Models/CategoryLook.swift`): the stored value, then the seeded default's by `systemKey`, then the nearest symbol for its 2.3 emoji and the tone for its 2.3 colour, then `tag` in Stone. That fallback is worked out when shown and never saved, so rows from 2.3 devices get it too. `emoji` and `colorHex` are still written, because 2.3 devices read them.
- **Rules for new models** (on top of the CloudKit rules above):
  - A model whose rows must be matched across devices (Siri entities, recurrence keys, a stored default) gets `stableID: UUID? = nil`, set in `init`. Never a non-optional `UUID = UUID()` default, and never a field named `id`.
  - Enum values are stored as raw `String`s with a computed accessor that falls back on unknown values.
  - Every relationship is optional, has an inverse, and has a deliberate delete rule (`.nullify` to keep the other side, `.cascade` when it means nothing alone).
  - Field names, types and raw values are permanent once the CloudKit schema is in Production. Additions are fine; renames, removals and type changes are not.
  - Check every model change with the upgrade test (`docs/upgrade-test/README.md`).
  - Then upload it to CloudKit's Development schema and check it, before the schema is deployed again (below).
- **CloudKit schema upload.** Development only learns a field when a record carrying it syncs, so empty optionals and models with no rows would be left out of a deploy to Production. A DEBUG-only launch argument uploads every model and field from `AppBootController.models` (`Services/CloudKitSchemaInit.swift`), using a throwaway store; it never opens the real store. The simulator must be signed into iCloud. Run it after any model change:

  ```bash
  xcrun simctl launch --console-pty 'iPhone 17 Pro' com.ahmad.SpendWise -initCloudKitSchema
  ```

  It prints `CloudKitSchemaInit OK: …` or the error. Check the result with `xcrun cktool export-schema --team-id 8Q2JY29B23 --container-id iCloud.com.ahmad.SpendWise --environment development` (Ahmad's management token is saved in the keychain with `cktool save-token`): every model is a `CD_<Model>` record type and every stored property a `CD_<name>` field.
- **Never run an Xcode debug build of 2.4 on a phone that holds real data.** Debug builds sync with CloudKit's Development environment, real data lives in Production, and the app would push the local store into Development. Use the simulator, or TestFlight builds (Production) once the schema is deployed.
- Widgets open the same store with `cloudKitDatabase: .none` (read-only view of shared data), falling back to an in-memory container so the widget never crashes.

### monthKey

`Expense`, `Budget`, and `CategoryMonthlyBudget` all carry a denormalized `monthKey` string (`"yyyy-MM"`), and month-scoped fetching is done by `#Predicate { $0.monthKey == key }` rather than date ranges. The key is produced by `MonthUtil.monthKey` using a locale-pinned (`en_US_POSIX`) Gregorian formatter.

A month's budget is read only through `Budget.amount(for:in:)` (`Models/Budget.swift`): the month's own `Budget` row, else `Settings.defaultMonthlyBudget` (the "every month" budget, D26), else 0. Home, Insights and the widgets all use it. The budget sheet's "Every month" writes the default and deletes that month's own rows; "This month" updates the month's row and deletes any duplicates.

CloudKit can't keep one `Budget` row per month, so two devices saving the same month before syncing leave two. `Budget.preferred(_:)` picks the one to use everywhere: newest `updatedAt` (set on create and every edit; `nil` on rows from 2.3), then the higher amount, then `id`. `BudgetReconciler.reconcile(in:)` keeps that row and deletes the rest, at launch and on every foreground. `CategoryMonthlyBudget` has the same problem: a category's budget for a month is read only through `CategoryEntity.budget(for:)` (`Models/CategoryMonthlyBudget.swift`), which takes `CategoryMonthlyBudget.preferred(_:)` (the same rule, without `id`), else the category's every-month `monthlyBudget`. There is no launch cleanup for it: the category edit sheet leaves a month with at most one row when it saves. `Budget.carryOverLatest(in:)` runs at launch and, while the default is 0, copies the latest month's budget up to the current month into it, for stores upgraded from 2.3.

**Use `MonthUtil.gregorian`, never `Calendar.current`, for any arithmetic whose result feeds or buckets a `monthKey`** — a user in a Hijri/Buddhist region would otherwise shift the month out from under the key. `MonthUtil.gregorian` pins only the calendar identifier and inherits `firstWeekday`/`timeZone` from the user's settings.

## View patterns

`AppEntryView` → `OnboardingView` (until `settings.onboardingComplete`) → `RootTabView`, a `TabView` on the system tab bar with four tabs (Home, History, Bills & Cards, Insights; D39). Settings is pushed from a button in Home's header. Tab labels are keyed strings (`tab.home`…) so a language can shorten one without changing the screen's title. Appearance (`.light`/`.dark`/`.system`) is applied once at `RootTabView` via `preferredColorScheme`.

Design tokens (D38, values in `docs/MASTER_PLAN.md` Appendix D) are colour sets in `Assets.xcassets/Tokens`, used through Xcode's generated symbols (`Color.canvas`, `.foregroundStyle(.ink)`), plus `Views/Design/Tokens.swift`: `Radius.control`/`.surface` (`.controlRect`/`.surfaceRect` shapes), `Space`, `.surfaceShadow()`, `Font.screenTitle`/`.statusSentence`/`.sectionHeader`/`.smallLabel`/`.amount(_:)`, `.amountFont(size:)` and `TonePair`. New and restyled UI uses only these; the older colours (`light`, `dark`, `darker`) and radii go as each screen is rebuilt. They are app-only; widgets don't have them yet. Components built from them live beside them in `Views/Design/`: `.buttonStyle(.primary/.secondary/.pressable)`, `IconButton` (an icon-only button must have a title; VoiceOver reads it; `prominent: true` is a sheet's confirm action, a Juniper checkmark in `SheetHeader`'s trailing slot opposite Close, as in the expense form), `SheetHeader` (`SheetHeader(verbatim:)` for a title the user wrote, such as a card's name, which must never be looked up as a translation key), `.surfaceStyle()`, `SectionHeader` (its action has a 44-point hit area that takes no room; title and action stack at accessibility sizes), `.buttonStyle(.chip)`/`.chip(selected:)` (a 44-point hit area), `EmptyState` (one symbol, one sentence, one button; the button is left out only where there's nothing useful to do, such as a past card statement), `CategorySymbol` (a category's symbol on its tone's tint; `ProgressRing` draws it too), `CategoryTile` (a 58-point tile to pick a category, built on `PickTile`, which the income form's source tiles also use; the expense form's `CategoryTileRow` shows the 8 most used and "All categories"), `SymbolPicker` (tones and symbols, inline in the category sheets; goals reuse it), `CategoryGrid` (`Views/Home/`: the category tiles in two columns, one at accessibility sizes, plus `attentionFirst` and `CategoryAssignmentLine`; Home shows the first 6 in attention order and "All categories" pushes `CategoriesView`, every category by name with New Category in the navigation bar), `MonthTitleMenu` (a screen's month as its large title, opening a menu of months back to `ModelContext.earliestDataMonth()`; Home, History and Insights use it), `SettingsRow` (`Views/Design/SettingsRow.swift`: a Settings row as one `.pressable` button, in `.settingsCard()` with `SettingsDivider`s; Settings uses these instead of a `Form`, whose corners, row height, shadow and press can't follow the kit), `AnyLayout.rowOrColumn` (side by side, stacked at accessibility text sizes), and `ProgressBar`/`ProgressRing` (`Progress.swift`). Every bar and ring takes its colour and spoken status from `BudgetStatus` (close from 85%, over above 100%); the screen gives it an `.accessibilityLabel`. Both mirror in right-to-left layouts, as the HIG asks of progress controls. DEBUG-only preview boards there use `Text(verbatim:)` or `LocalizedStringKey(variable)` so their sample text stays out of the String Catalog. Every sheet's close button reads "Close" (`SheetHeader` on new and rebuilt sheets), and any icon-only button not built with `IconButton` gets an `.accessibilityLabel`.

Every amount field reads its text with `AmountParser.parse` and prefills an edit with `AmountParser.editString` (`Services/AmountParser.swift`). Home's headline (`Views/Home/HomeHeadline.swift`) takes its pace, days left and status from `BudgetPace` (`Services/BudgetPace.swift`, Foundation only). It accepts `12,50`, `1.250,00`, Arabic-Indic and Persian digits and stray currency symbols in any locale. Never use `Decimal(string:)` on user input: it ignores the locale. The expense form's amount is typed on `AmountKeypad` (`Views/Expense/`), whose rules live in `Services/AmountEntry.swift`: it keeps the text in the locale's digits and decimal mark, so the same two functions read and prefill it.

Every amount on screen goes through `Money.format(_:code:)` (`Services/Money.swift`) or the `MoneyText` view (style `.inline` by default; `.title` and `.hero` are the large rounded amounts with the symbol at half size): the locale's grouping, decimal mark, numerals and symbol position, with the app's own symbol from `CurrencyUtil`. Never build `"\(symbol)\(amount)"`. Text around an amount is a localized string with the amount interpolated, e.g. `Text("Spent: \(Money.format(spent, code: currencyCode))")`. Arabic numerals only appear once the app ships Arabic strings: until then iOS reports an unlocalized app's locale as English-in-the-region.

Two data-access styles coexist, deliberately:

- `@Query` for lists that should track the store live (categories, cards, the settings row).
- Manual `FetchDescriptor` into `@State` arrays for month-scoped data (`HomeView.monthExpenses`, `CategoriesView`, `HistoryView`, `InsightsView`), refetched on `onAppear` and month change. A sheet doesn't re-run `onAppear` underneath it, so Home, History and Insights also refetch on `.spendWiseDidCloseAddExpense` and `.spendWiseDataDidChange` (any save, including bills logged on foreground), and `CategoriesView` when its detail sheet closes. Don't build a month-filtered `@Query` in a pushed screen's `init`: in `CategoriesView` (3.9a) it re-rendered the screen without end at 100% CPU.

Home's "Coming up" (5.11, `Views/Home/UpcomingSection.swift`), shown on the current month only, is a sideways row of date cards (stacked at accessibility sizes) for active expense bills at `nextDate(today:)` and card dues within 14 days, from `ModelContext.upcomingEntries(now:)`; Home refetches it with its month data and on foreground. Which dues show, their order and amber come from `UpcomingDues` (`Services/`, Foundation only), whose `cardDue` (the next statement still to pay) the card alerts use too, so the two never disagree. A card due opens `CardDetailSheet`, a bill its form through `requirePro`, and "See all" switches tabs through `\.selectTab` (`RootTabView`). A card's colour on a surface is `CardChip` (`CCView.swift`).

Subscriptions (5.12, Pro, `Views/Bills/SubscriptionsView.swift`) are expense rules with `isSubscription` (`isSubscriptionBill`). A "Subscriptions" row under Bills on Bills & Cards, shown when there are any, pushes the screen through `requirePro`: the monthly and yearly totals from `SubscriptionTotals` (`Services/`, Foundation only: the year is amount × 52, 26, 12 or 1, the month is that ÷ 12, rounded only when shown) over the active ones, then `BillsList` with only subscriptions, paused ones listed but not counted.

Home (4.3) adds a month's income only as the Income · Spent · Net row (`HomeMoneyFlow`, `Views/Home/HomeMoneyFlow.swift`), shown when the month has income; the headline, bar and rings stay spending only. A month's income is read through `Income.total(for:in:)` (`Models/Income.swift`), which the budget sheet's hint also uses, and money in is written `Money.signed(_:code:)` ("+Rs150,000") in Juniper.

Insights (4.4a) shows `SpendingBreakdownCard` (`Views/Insights/`): a Swift Charts donut in each category's tone and a legend of amounts and shares of spending, with expenses that have no category as an "Uncategorized" slice, so the legend adds up to the month's spending. Its percents come from `SpendingBreakdown.shares` (`Services/`, Foundation only): largest remainder, so they add up to 100, except that equal amounts always show the same percent. Above it, for a month with income only, `IncomeSpendingCard` (4.4b) reuses Home's `HomeMoneyFlow` row, so the two always agree, and adds bars and a sentence from `IncomeSummary` (`Services/`, Foundation only). Below them, `TrendSections` (`Views/Insights/TrendCards.swift`, 4.4c) shows by week (day ranges 1–7 … 22–end, each against its fair share of the budget, with `ProgressBar` colours), by day (ink bars and the daily share as a dashed line; no status colour, as one big day isn't a problem) and the spending pace (hidden without a budget), all from `MonthTrends` (`Services/`, Foundation only). Their axis text stops at the largest standard size.

History (4.2) shows expenses and income together as `HistoryEntry` values (`Views/History/HistoryRows.swift`); an entry's `spent` is nil for income, so its day and month totals stay spending only. Its search (3.11) also loads every expense and income into `@State` while its field is open, filtered in memory by `HistorySearch` (`Services/`, Foundation only), and refetches after any delete in its edit form, which is `ExpenseForm(editing:)` for either kind.

Those hand-fetched caches hold strong references that a delete does not sweep, so **"Delete all data" posts `.spendWiseDidDeleteAllData`** (defined in `SettingsView.swift`) and every screen holding such a cache clears it in an `onReceive`. Any new screen that caches models by hand must do the same, or SwiftUI will render a body against an invalidated object.

A failed `context.save()` must be rolled back (`ctx.rollback()`), or the next unrelated save commits what the user was told failed. Rollback restores stored values without notifying the views that already showed the unsaved ones, so a form that edits a model puts the old values back through its setters before rolling back (`ExpenseForm`'s `commit(or:undo:)` and `restorer(_:)` are the reference).

"Delete all data" runs `DataWipe.deleteAll(in:)` (`Services/DataWipe.swift`), which deletes every model except `Settings`, children before parents. **A new model must be added to it**, as well as to the two schema lists.

## Widgets

Three static widgets in `SpendWiseWidgets/`: Month Overview (medium), Weekly Spent, Credit Cards (large). Each `TimelineProvider` opens `WidgetModelContainer.shared`, fetches directly, and returns a single entry with a `.after(+30 min)` refresh policy.

Widgets never observe the store, so **any mutation in the app must call `WidgetRefresh.reloadAll()` after `context.save()`** — currency changes, expense/budget/category/card edits. Existing call sites are the reference. It also posts `.spendWiseDataDidChange`, which reschedules the card alerts, so a save that skips it leaves stale alerts as well as stale widgets.

Adding an expense has one entry point: `RootTabView` provides `\.addExpense` (a `(Date) -> Void` in the environment), which runs the Pro gate, the add-a-category prompt, then `ExpenseForm(month:)` (`Views/Expense/`, also the edit form via `ExpenseForm(editing:onDelete:)`) in a sheet for that month, and posts `.spendWiseDidCloseAddExpense` when the sheet closes. Income goes through the same form: when adding, a segmented Expense / Income switch at its top turns it into the income form (D43), which saves an `Income` row; the + stays one button, not a menu. `FloatingAddButton(month:)` (Home and History) calls it. Deep link: widgets use `SpendWise://addExpense`; `RootTabView.onOpenURL` calls the same flow for the current month, over whichever tab is showing.

## Notifications

`NotificationScheduler` (`Services/NotificationScheduler.swift`) schedules every local notification. Each kind owns its identifiers and only removes those, never `removeAllPendingNotificationRequests`, so changing one kind never wipes another. The logging reminders use `expense-reminder-0`…`-9` (unchanged since 2.3, so updated installs find theirs). New kinds (bill reminders) get their own prefix and reuse `requestAuthorizationIfNeeded(onDenied:then:)`.

iOS keeps at most 64 pending requests per app, counting every kind, so **every kind is scheduled by one pass**, `NotificationScheduler.reschedule(in:cardAlerts:lead:)` (5.5): it builds the card alerts and the logging reminders (from the synced `Settings.reminderLevel`), keeps at most 64 through `NotificationBudget` (`Services/`, Foundation only) in priority order (card dues soonest first, card closes, bill reminders soonest first, logging reminders), then replaces its own identifiers. A new kind joins that pass as a group in its place, never schedules beside it. To reschedule after a change that isn't a save, call `NotificationScheduler.requestReschedule()`; the reminders sheet calls `reminderLevelChanged(_:onDenied:)`, which asks for permission first.

Card alerts (5.4, Pro) use `card-alert-<stableID>-<kind>-<days>`. `CardAlertPlan` (`Services/`, Foundation only, taking the statement from `UpcomingDues.cardDue`) decides them: due alerts at the lead days (`CardAlertPlan.Lead`: 1; 3 and 1, the default; or 7 and 1) before the due date of the **next statement still to pay** (the last closed one while it's due and unpaid, for what's left; otherwise the open cycle's, for its spending so far, so a statement that closes while the app stays shut still has alerts), and a close alert the day before the open cycle closes when it has spending; all at 9:00, past times skipped, no overdue alert. The pass never asks for permission, only schedules when already allowed. `RootTabView` runs it a second after launch, foreground, any `.spendWiseDataDidChange` or a change to the alert settings (`.task(id:)`, so a burst of saves runs it once), behind `storeKit.requirePro`, with `cardAlerts: false` without Pro or when the switch is off. Permission is asked right after a card is added (`AddCardSheet`) and when the switch is turned on. Settings → Bills & alerts holds the switch and the lead days, per device (D33) in `@AppStorage` under `CardAlertPlan.Lead.enabledKey`/`storageKey`; without Pro it is one row that opens the paywall, and while notifications are denied a row explains it and opens the app's notification settings.

Bill reminders (5.10, Pro, `billAlerts:` in the pass) use `bill-alert-<stableID>`, one per active expense rule with `reminderDays`, from `BillAlertPlan` (`Services/`, Foundation only): 1, 2, 3 or 7 days before (`BillAlertPlan.choices`; a stored 0, "on the day" from 5.6, means none) at 9:00, for the first due date on or after today whose time is still ahead, ignoring `generatedThrough` (logged isn't paid). The Card Alerts switch doesn't cover them. `RecurringRuleForm` asks for permission after saving a reminder.

## Bills (recurring rules)

A bill or regular income is a `RecurringRule`, added and edited in `RecurringRuleForm` (`Views/Bills/`, 5.6), a kit sheet built from the expense form's parts: `AmountDisplay`, `AmountKeypad`, the tiles, and the `DateChip`/`PaymentChip` both forms share (`Views/Expense/FormChips.swift`). Expense / Income switches only when adding; income rules keep no category, card, subscription flag or reminder, and an expense rule's reminder is 1, 2, 3 or 7 days before (5.10). The start date is limited to a year either side of today. Bills & Cards shows a Bills section under the cards (`BillsList`, `Views/Bills/BillsList.swift`, 5.7): active rules by next date, paused ones last, each opening the form through `requirePro`, with Edit / Pause / Delete on a context menu; pause, resume and delete are also in the edit form and save at once. Adding goes through `requirePro`. When a rule falls due comes only from `RecurrenceSchedule` (`Services/`, Foundation only): every occurrence is counted from the start date on `MonthUtil.gregorian`, so day 31 falls on the last day of shorter months and comes back. A rule's next date is `RecurringRule.nextDate(today:)`, the first occurrence on or after today and after `generatedThrough`; nil while paused. Resuming (`setActive(_:in:)`) sets `generatedThrough` to today, so the paused stretch is never logged. Deleting a rule keeps the entries it already logged. `RecurringEntries.generate(in:)` (`Services/RecurringEntries.swift`, 5.8) logs bills and income when due, at launch and on every foreground from `AppEntryView`: an entry for every occurrence after `generatedThrough` up to today, dated at noon, keyed by `recurrenceKey(_:_:calendar:)` (the rule's `stableID` plus `-yyyy-MM-dd`), skipping a key that already exists, then `generatedThrough` moves to today, so a deleted entry is never logged again. It runs without Pro: Pro gates adding and editing rules, not ones already running. Because it saves while a screen is showing, Home, History and Insights also refetch on `.spendWiseDataDidChange`. Two devices offline on a due day each log it, so `RecurringEntryReconciler` (`Services/`, 5.9) leaves one entry per `recurrenceKey`: at launch and on every foreground before the bills are logged, and when `RecurringDuplicateWatch` (an empty view behind `AppEntryView`) sees the count of generated entries rise. Which copy is kept is `RecurringDuplicates.keeper` (Foundation only): an edited copy (newest `editedAt`) beats an untouched one, otherwise the oldest `createdAt`, then the expense's `id`, so every device keeps the same copy. `Expense` and `Income` set `createdAt` in `init`; anything that saves a user's edit to one sets `editedAt` (`ExpenseForm` does).

## Monetization

`StoreKitManager` (StoreKit 2) is the single source of truth for entitlement. Products `sw1` (monthly), `sw2` (yearly) and `sw_lifetime` (non-consumable), subscription group `21928894`; `SpendWise Pro.storekit` is the local testing configuration.

Pro is **`storeKit.hasPro`**: an active `sw1`/`sw2` or the Lifetime non-consumable `sw_lifetime`. The persisted `Settings.proUnlocked` field exists but is not what gates anything. Every gate goes through `await storeKit.requirePro(action, otherwise: { showGoProSheet = true })`, which loads entitlements first if needed (see `RootTabView.startAddExpense`, `CreditCardView`). `hasLifetime`/`hasSubscription` are only for showing what the user owns (Settings). The paywall is also shown once right after onboarding completes.

Purchases can only be tested by running from Xcode with `SpendWise Pro.storekit` set as the scheme's StoreKit Configuration (not committed). `simctl launch` never uses it.

## Credit card cycles

`cardCycleAndDue(statementDay:dueDay:)` in `DateUtils.swift` derives the current statement window and due date from a card's `statementDay`/`dueDay`, clamping day-of-month to the month's length (`Calendar.clampedDate`). Due date rolls to the following month when `dueDay <= statementDay`. Card spend is the sum of expenses with `date` in `[cycle.start, cycle.end)`.

What a card *shows* comes from `cardStatementToShow(statementDay:dueDay:)`. It returns the last closed statement until the end of its due date, then the open cycle (D25), and `isClosed` says which. The card tile, the card list's snapshot (where the detail sheet opens) and the Credit Cards widget all use it. Card views get their expenses through `CardCycleExpenses(card:cycle:)`, a live `@Query` filtered to one card and one cycle, and never query every expense in the store.

A card's statement status (5.1) is about its **last closed** statement, `cardLastStatement(statementDay:dueDay:)`, whether or not its due date has passed, so it can be overdue. `StatementStatus` (`Services/`, Foundation only) gives *Nothing due* (no spending on it), *Paid*, *Due in N days* (0 is today) or *Overdue*, with paid and remaining. A paid-in-full flag or payments covering the total count as paid, and a payment row holds the total paid so far, so only one row counts, never the sum. Payments are matched by `StatementStatus.key(for:calendar:)`, the statement's closing date (`cycle.end`) as Gregorian `yyyy-MM-dd`. Views get all of it, plus the open cycle's spending, from `CardStatementReader(card:)` (`Views/Components/CreditCard/`), two `CardCycleExpenses` queries that stay live as expenses and payments change.

A statement has one `StatementPayment` (5.3). Write it only through `CreditCard.recordPayment(for:total:amount:inFull:in:)` and `clearPayment(for:in:)` (`Services/StatementPayments.swift`): they update the one row (a second partial payment changes its `amountPaid`, never adds a row), delete any extras, save, roll back on failure and refresh widgets; paying the total or more saves as paid in full. **Latest wins:** `paidAt` is when the row was last saved, and when two devices each saved one before syncing, the row that counts is `StatementStatus.Payment.latestIndex` (newest save, then paid in full, then the larger amount), so a correction made on one phone beats a typo on the other. `StatementStatus` and `StatementPaymentReconciler` (which keeps that row per card and statement and deletes the rest, at launch and every foreground beside `BudgetReconciler`) use the same rule, so the screen never jumps when the cleanup runs. Before the due date a part-paid statement's pill shows what is left ("Due in 3 days · Rs970"), as overdue does. Payments are entered in `StatementPaymentSheet` (`Views/CreditCard/`), opened from "Mark as paid" / "Change payment" on any closed statement in `CardDetailSheet` (Pro); it reuses the expense form's `AmountDisplay` and `AmountKeypad`, and the amount is the total paid so far. The card's amount owed is never written by a payment: the payoff plan (5.14) adds each part-paid statement's rest when shown. Its maths is `PayoffPlan.plan` (`Services/`, Foundation only, 5.13): `yearlyRate` is a percent, a month's interest is it ÷ 12 rounded to the currency's decimals and added before the payment, and a payment that doesn't exceed a month's interest, or needs more than 600 payments, never clears. `CardDetailSheet` shows a Payoff plan section under the statement (5.14, Pro to open), live through `CardStatementReader`: the balance is `amountOwed` plus `CreditCard.partPaidRest` (each part-paid statement's rest, found from its payment key by `PayoffBalance`, `Services/`, Foundation only), the first payment is the last statement's due date while it's due, else the open cycle's, and interest is rounded to `AmountEntry.maxDecimals`. The three values are entered in `PayoffPlanSheet` (`Views/CreditCard/`), a kit sheet whose chips choose what the keypad edits; `AmountDisplay(percent: true)` shows the rate.

A card's tile on Bills & Cards is `CCView` (5.2a): a surface tile with the card's colour as a small chip, never a full-colour card, so status colours read on every card colour. Its status pill is `StatementPill` (`Views/Components/CreditCard/`), which always has words (D38): Overdue in coral, due within 3 days in amber, Paid in Juniper, everything else neutral. `CardDetailSheet` (5.2b) opens on the statement the tile showed, steps back through older ones, shows the same pill for the last statement ("Closes …" for the open cycle, none for older ones), and lists the cycle's expenses with History's `HistorySectionHeader` and `HistoryRow`, so a card's expenses look as they do in History.

## Growth plan

The v2.4 relaunch (rename, freemium, Siri, bills & cards, income and savings goals, Arabic and German, ASO) is planned in `docs/MASTER_PLAN.md`. Read it before product or App Store work, and keep its decision log and checklists current.

The order of work is `docs/BUILD_ORDER.md`: 97 numbered steps in phases 0–12 (Phase 9 was dropped), plus Ahmad's non-code tasks and the slip order. Take the first unticked step unless Ahmad names another.
