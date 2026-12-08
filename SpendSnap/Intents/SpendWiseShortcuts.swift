//
//  SpendWiseShortcuts.swift
//  SpendSnap
//
//  The App Shortcuts (8.5): ready in Siri, Spotlight, the Shortcuts app and
//  the Action Button as soon as the app is installed. Every phrase names the
//  app through `.applicationName`, which follows the display name, so a
//  rename (11.6) carries over. The phrases are translated in
//  `AppShortcuts.xcstrings` (11.2), where every phrase in every language must
//  keep `${applicationName}`, or iOS drops it.
//

import AppIntents

struct SpendWiseShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        AppShortcut(
            intent: LogExpenseIntent(),
            phrases: [
                "Log an expense in \(.applicationName)",
                "Add an expense in \(.applicationName)",
                "\(.applicationName) log expense",
            ],
            shortTitle: "Log Expense",
            systemImageName: "plus.circle"
        )
        AppShortcut(
            intent: SpentThisMonthIntent(),
            phrases: [
                "How much have I spent this month in \(.applicationName)",
                "How much have I spent in \(.applicationName)",
                "\(.applicationName) spending this month",
            ],
            shortTitle: "Spent This Month",
            systemImageName: "chart.bar"
        )
        AppShortcut(
            intent: BudgetLeftIntent(),
            phrases: [
                "How much budget is left in \(.applicationName)",
                "How much is left in my \(.applicationName) budget",
                "\(.applicationName) budget left",
            ],
            shortTitle: "Budget Left",
            systemImageName: "gauge.with.dots.needle.33percent"
        )
        // Phrases naming a card know the cards from `updateAppShortcutParameters()`,
        // which `RootTabView` calls after launch, foreground and every save.
        AppShortcut(
            intent: CardDueIntent(),
            phrases: [
                "When is my \(\.$card) due in \(.applicationName)",
                "When is my \(\.$card) card due in \(.applicationName)",
                "When is my card due in \(.applicationName)",
                "\(.applicationName) card due date",
            ],
            shortTitle: "Card Due Date",
            systemImageName: "creditcard"
        )
    }
}
