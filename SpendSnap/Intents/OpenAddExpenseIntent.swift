//
//  OpenAddExpenseIntent.swift
//  SpendSnap
//
//  The Control Center button's action (8.7): opens the app on a new expense.
//  It is in both targets: the widget extension shows the control, and iOS
//  runs `perform()` in the app, which it opens first. `RootTabView` takes the
//  request and opens the form as the widget's + does.
//

import AppIntents
import Foundation

struct OpenAddExpenseIntent: AppIntent {
    static let title: LocalizedStringResource = "Add Expense"
    static let description = IntentDescription("Opens the app on a new expense.")
    static let openAppWhenRun = true
    // Log Expense (8.4) is the action for Shortcuts; this one is the control's.
    static let isDiscoverable = false

    @MainActor
    func perform() async throws -> some IntentResult {
        AddExpenseRequest.post()
        return .result()
    }
}

/// A request to open the expense form. On a cold launch `perform()` can run
/// before `RootTabView` exists, so the request is also kept, for a few seconds
/// only: a tap during onboarding mustn't open the form minutes later.
@MainActor
enum AddExpenseRequest {
    static let notification = Notification.Name("spendWiseOpenAddExpense")
    static let freshFor: TimeInterval = 10
    private static var requestedAt: Date?

    static func post(now: Date = .now) {
        requestedAt = now
        NotificationCenter.default.post(name: notification, object: nil)
    }

    /// True once for a request still fresh; any request is cleared.
    static func take(now: Date = .now) -> Bool {
        defer { requestedAt = nil }
        guard let requestedAt else { return false }
        return now.timeIntervalSince(requestedAt) < freshFor
    }
}
