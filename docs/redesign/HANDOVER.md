# SpendWise 2.4 redesign: hand-over

Written Friday 11 December 2026, about 17:20, by the session that did the design work. Everything needed to carry on is here, in `CLAUDE.md`, and in the project's memory notes. `redesign-directions.md` beside this file is the round-by-round history; this file wins where they differ.

## Where things stand

- **The design is chosen in all but a word.** Ahmad said "I think dial at the bottom would be a better choice" and asked for past days to be reachable from the dial. Both were drawn and work in a throwaway app. He was then asked "Lock in the dial at the bottom?" and has **not answered yet**; he asked for a fresh session instead.
- **No SpendWise code and no docs have been changed by this work.** The uncommitted changes in the repo are the 11.5d translation review (plus `GoProSheet.swift` and `SettingsView.swift`). Leave them alone. Ahmad should commit them in Xcode before any redesign code starts.
- **Next:** get his yes, then propose the decision (D52), the new Appendix D values and the build steps in chat, and write them into the docs once he agrees. Drafts of all three are below.

## The deadline

2.4 goes to Apple **Monday 14 or Tuesday 15 December**. He was advised to leave the redesign for 2.5 and decided against it. Don't reopen that; protect the date by cutting redesign scope.

Plan he has seen and not objected to:
- **Fri night:** he picks, and commits what's waiting.
- **Sat:** the new Home and Add screen, and the six faults.
- **Cut line, Sat night:** if Home and Add aren't both running, ship only those two, the icon and the fixes; other screens just take the new colours.
- **Sun:** the other screens and the icon. He settles the app's name (Q1, overdue).
- **Mon:** 11.6 rename, TestFlight checks, App Store screenshots. **Tue:** submit.

Also still open for 2.4: 11.7 (Islamic-calendar month labels), all of Phase 12, the TestFlight checklist in `BUILD_ORDER.md`.

## What Ahmad has said, in his words

1. "Act as a very senior and an expert designer… the app must look good. It must not look like an AI slop." He isn't a designer: plain words, no homework, bring finished things to react to.
2. On the first dial: "we have a lot of information to show to the user on the home screen… income and the goals and what's coming up… at a glance. If we go with the dial, we won't be able to do that. And the day scrolling… doesn't really provide anything meaningful at the glance, because the user can always do that with the history tab." Categories may leave Home: "showing all the categories is something that can be done in the separate… sheet."
3. On the dashboard (dial at the top): "it looks good, but… it's a long button [that says Add expense]. I think that won't be the right caption for it because we add income as well from the same button. So… the one with the dial at the bottom looks more appropriate." And: "will we be able to scroll the dial and see any past day?"

The lesson: a new idea must carry what the screen already shows, never replace it. Before redesigning a screen, list what it shows today and where else the app shows it.

## The chosen design

Pictures: `redesign-draft/` here, and the canvas https://claude.ai/artifact/UXM7aPRsf5CoBJx4GXGV4t (pages: Dial at the bottom, Home second round, First round). Source of every drawing: `redesign-draft/src/` (real SwiftUI). `Road.swift` is the chosen Home, `Dial.swift` the Add screen (`DialAdd`) and colours, `Dash.swift` the rows (`Topics`, `DueRow`, `GoalBit`) and the Categories screen (`CatsScreen`), `Stubs.swift` the icon (`DialIcon`).

### Home, top to bottom, one screen with no scrolling on an iPhone 17 Pro
1. Header: "December ⌄" left; eye and gear right, plain symbols, no circles. 20-point margins.
2. **Coming up**, "See all": the next three as plain rows, 45 tall, hairlines inset 72. Left column is the date ("13 Sun"), then a tiny card in the card's colour for a card due, the name, "in 2 days" (amber when within 3 days), and the amount.
3. **Goals**, "New goal": two columns, name, percent, a 7-point bar in Juniper, "Rs235,000 saved".
4. **Categories** as one row: "2 nearly used up" in amber, chevron, pushes the Categories screen.
5. **The dial**, pinned at the bottom behind the tab bar: a black dome, radius 330, full-bleed, 285 tall above the tab bar.
   - Rim: 31 ticks, one a day, over a 74° arc (±37°), radius 296. Past ticks white, coming ones 28% white. White dots outside the rim on days with bills or card dues. The green needle with the day's number is the chosen day; when that isn't today, a small green dot marks today.
   - Inside the rim, a 13-point arc: budget used, white on 13% white. It runs on the same scale as the days, so **white past the green needle means spending is ahead of the month**.
   - Centre: the amount left (64 semibold, "Rs" 26 at 55% white), "left of Rs120,000".
   - Below: Income left (green), **the + button in the middle** (60, white circle, black plus, no words), Spent right.
   - The system tab bar floats over the black. A light glass bar reads fine there.

### Sliding to another day
The dial doesn't scroll, because all 31 days are already on it. A finger slides along the rim; each new day gives a selection haptic and the number rolls.
- **Past day:** the rows above become that day's entries (income too, in green) under its name, with "Back to today". The arc, the amount left, income and spent become what they were at the end of that day ("was left on Saturday 5"). That replay is what History can't show.
- **Coming day:** the bills due then, or "Nothing due"; the dial's figures stay as today's.
- Checked with a real drag in the simulator. Earlier months stay in the month menu.
- Suggested to nobody yet: + on a past day could log to that day.

### Add screen (`DialAdd`)
A full-height sheet: close button, an Expense / Income switch as a menu in the title, the amount at 92 points, the merchant, then the black dome (radius 400) filling the bottom. On its rim, category symbols turn under a green needle, with the chosen name above. Below, a 4×4 grid of 80-point round keys: digits dark grey; right column delete, the date ("FRI 11"), the payment (a small card), and a green tick to save. Digits stay left to right in every language (D41).

### Categories screen
An open list: name, "Rs1,800 left", a 7-point bar; nearly used up first, in amber; no icons or cards; categories without a budget show what was spent.

### Icon, first idea
A black knob on a pale ground with a ring of small ticks and one green pointer. An earlier version looked like a loading spinner and another like a robot face; both were dropped.

### Values used
| | Light | Dark |
|---|---|---|
| page | `#F0F1F3` | `#08090A` |
| ink | `#0E0F11` | `#F3F4F5` |
| secondary text | `#63676E` | `#9A9EA6` |
| tertiary | `#9297A0` | `#6E737B` |
| hairline, bar track | `#D9DCE1` | `#24262A` |
| dome, top to bottom | `#26282B` → `#0C0D0E` | `#1F2124` → `#121315` |
| needle, income on black, save key | `#4ED3AE` | `#4ED3AE` |
| links, goal bars, income on the page | `#1F6F62` | `#4ED3AE` |
| amber text / fill | `#9A5B00` / `#E2A23B` | `#F0B45A` / `#F0B45A` |

Type is SF Pro, not Rounded: section heads 20 bold, rows 17 medium, small 14, hero 64–92 semibold with slightly tight tracking (never in Arabic). Amounts in lists drop the currency sign. The page is cool grey on purpose: warm cream reads as AI-made.

## What moved off Home
Today, This week, Net, "Edit budget" as text, and the six category tiles. Today can be worked out from History and Net is in Insights. **This week would then show only in the widget** (Insights' by-week card is Pro); Ahmad was told and hasn't said whether he'd miss it. Setting the budget needs a new home: tapping the amount on the dial is the natural one.

## Not designed yet
- **Over budget and close to it** (arc and number in the dark-mode coral `#FF7B6E` and amber, as the dome is black in both modes), and **no budget** (show spending, an empty arc, "Set a budget").
- **Earlier months:** no Coming up or goals, so show that month's categories above the dial. Ahmad was told this.
- **A new user** with no bills, goals or income (one drawing exists: `dash` with `NEW=new`).
- **More than three dues or two goals.**
- **VoiceOver** (the dial as one adjustable element), **accessibility text sizes** (the dial must scroll with the page instead of pinning), **right to left** (the HIG wants progress controls mirrored), **Reduce Motion**, **Hide Amounts**, long amounts and other currencies.
- **iPhone SE:** drawn at 375 × 667 but not run on one. All but the Categories row fits, with a smaller dial (radius 300, number 52) and long names needing one line.
- **Free and Pro:** category budgets and bills are Pro, so "2 nearly used up" and bill rows vary.
- History, Bills & Cards, Insights, the other sheets, onboarding, the paywall and widgets in the new style.

## Draft decision, for his approval
> **D52, 11 Dec 2026. The dial.** Home is a black dial at the bottom with everything else as plain rows above it: coming up, goals, and one line for categories. The dial shows the month as 31 ticks and the budget as an arc on the same scale, carries the + button, and slides to any day. The category tiles move to the Categories screen; Today, This week and Net leave Home. Adding uses round keys on the same dial. Amends D38 (palette, SF Pro for amounts, no default cards or tinted circles) and Appendix D.

## Draft build steps (about 8, each ~150 lines or under; pad estimates by half)
1. **Colours and faults:** new token values in **both** catalogs (`SpendSnap` and `SpendWiseWidgets`), Home's background, "Rs" as two letters, 20-point margins, the top fade.
2. **Dial maths**, Foundation only: day to angle, arc fraction, the day under a finger, what was left on a day. Checked with a throwaway `main.swift`.
3. **The dial view**, static, with its states and VoiceOver.
4. **Home around it:** rows, Categories row, + in the dial, the old sections removed.
5. **Sliding to a day.**
6. **Add screen:** round keys and the category rim. `AmountKeypad` is shared by seven other forms (`AddBudgetSheet`, `GoalForm`, `GoalMoneySheet`, `RecurringRuleForm`, `OnboardingSetup`, `StatementPaymentSheet`, `PayoffPlanSheet`), so restyling it restyles them all.
7. **The other screens:** open lists, no tinted circles. `CategorySymbol` and `surfaceStyle()` appear in about 25 files.
8. **Icon, motion and haptics**, "Your plan is ready".

Steps 1–6 are Saturday's, before the cut line.

Code to know: `HomeView`, `HomeHeadline`, `HomeMoneyFlow`, `UpcomingSection`, `GoalsSection`, `CategoryGrid`, `CategoriesView` (`Views/Home/`); `BudgetPace` (pace maths); `UpcomingDues`; `Income.total(for:in:)`; `FloatingAddButton` and `\.addExpense` (`(Date) -> Void`, provided by `RootTabView`); `BudgetStatus`; `Views/Design/`.

## Things learned the hard way
- A black panel under the status bar needs white status text. SwiftUI's `toolbarColorScheme(.dark)` did **not** give it on iOS 26, so the black starts below the header or at the bottom.
- `toolbarColorScheme(.dark, for: .tabBar)` gave white icons on pale glass. Leave the tab bar alone.
- `tabViewBottomAccessory` is the Apple-approved slot for a persistent button, iOS 26 only. Not needed now that + is in the dial. Apple's guidelines say tab bars shouldn't hold actions, so no + in the bar.
- **Don't boot a second simulator.** It exhausted the Mac's process limit. (285 stuck `upload-symbols` processes from his GymFuel project caused it; the restart cleared them, and they'll come back when GymFuel is built.)
- The restart wiped `/private/tmp`, including the sample-data app `qa`. The memory note `simulator-check-techniques` says how to rebuild it. Never seed the real store: it syncs to CloudKit.
- To try the draft: boot the iPhone 17 Pro simulator, then `redesign-draft/build.sh`; opening **Draft** shows the chosen Home. `shot.sh road` screenshots it.
- Mobbin is signed in, in Chrome, on the free plan: five screens per search, about 10 seconds each. Don't pay. Neither browser is signed in to claude.ai, so the canvas can't be checked by looking.

## How to work with him
`CLAUDE.md` rules hold: a short plan first and wait for his go-ahead, ~150 lines of Swift a step (200 at most, or ask), never commit, he sets versions and commits in Xcode, short one-line commit messages. Follow Apple's guidelines and prefer system components; entry flows use the app's own kit sheets; no emoji; never another app's colours. New strings need Arabic and German. No data model changes. Keep Dynamic Type, VoiceOver, right-to-left and Hide Amounts working.
