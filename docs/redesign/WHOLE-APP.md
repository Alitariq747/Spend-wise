# The other tabs (11 Dec 2026, evening)

Ahmad asked to see every tab and Settings on the canvas before D52 or any build step is written. Drawn and published as the canvas's first page, "The whole app": https://claude.ai/artifact/UXM7aPRsf5CoBJx4GXGV4t#page-app. He locked them in on 11 December, with the chart on Insights. Now D52.

Source: `src/Screens.swift` (real SwiftUI; `build.sh` installs "Draft" on the iPhone 17 Pro simulator; `shot.sh NAME -tab 0..3 [-dark YES] [-ins free|dial] [-end YES]`, or `-screen settings`).

- One number a screen, in 64 pt: Home what's left, Bills & Cards what's still to pay this month (cards due plus bills, a new sum), Insights spending against usual. Plain rows, no cards or tinted circles, 20-point margins; black only for the dial and the Pro panels.
- History: same layout; category symbols lose their tinted circle, and + moves to the top beside search (the floating one covered amounts). A day's total shows only with more than one expense.
- Bills & Cards: each card as a small real card (64 wide), then bills and regular income on Home's date column.
- Insights: 1 more or less than usual (average of the last three months up to the same day; new maths), 2 where it went (bars, green tick = usual; replaces the donut), 3 what you keep by month, 4 where you spend most. Dropped: by week, by day, pace. Pro/free as D45: free sees spent so far and where it went. Alternative drawn: twelve months on a second dial; not my pick, as it covers two fifths of a reading screen.
- Settings: 7 groups become 5; card alerts join reminders.
- Build: Insights is about 300 lines (2 steps), so Sunday grows by about 200 lines. First to drop: where you spend most.

Earlier findings for the steps: Coming up looks only 14 days ahead and one date per bill, so the dial's coming days need a month's dues; past days need income rows, not Home's sum; onboarding's intro uses `UpcomingCard`; `HomeHeadline.swift` holds `AnyLayout.rowOrColumn`, which 17 files use; HANDOVER's tertiary grey `#9297A0` is 2.6:1 on the new page, under the 3:1 it needs. Net and This week become Pro-only in the app if they leave Home.
