//
//  SpendingQuestionIntents.swift
//  SpendSnap
//
//  "How much have I spent this month?" and "How much budget is left?" for
//  Siri and Spotlight (8.5), answered without opening the app from the same
//  figures as Home: the month's expenses by `monthKey`, `Budget.amount(for:in:)`
//  and `BudgetPace`. They say amounts aloud, so the phone must be unlocked;
//  logging (8.4) needn't be.
//

import AppIntents
import SwiftData

struct SpentThisMonthIntent: AppIntent {
    static let title: LocalizedStringResource = "Spent This Month"
    static let description = IntentDescription("Says how much you’ve spent this month.")
    static let openAppWhenRun = false
    static let authenticationPolicy: IntentAuthenticationPolicy = .requiresAuthentication

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let month = try MonthFigures.current()
        return .result(dialog: "You’ve spent \(month.text(month.spent)) this month.")
    }
}

struct BudgetLeftIntent: AppIntent {
    static let title: LocalizedStringResource = "Budget Left"
    static let description = IntentDescription("Says how much of this month’s budget is left.")
    static let openAppWhenRun = false
    static let authenticationPolicy: IntentAuthenticationPolicy = .requiresAuthentication

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        let month = try MonthFigures.current()
        let pace = BudgetPace(budget: month.budget, spent: month.spent, month: month.date,
                              now: month.date, calendar: MonthUtil.gregorian)
        let budget = month.text(month.budget)
        switch pace.status {
        case .noBudget:
            return .result(dialog: "No budget is set. You’ve spent \(month.text(month.spent)) this month.")
        case .over:
            return .result(dialog: "You’re \(month.text(-pace.left)) over your \(budget) budget.")
        case .onTrack, .fast:
            return .result(dialog: "\(month.text(pace.left)) left of \(budget). \(Self.days(pace, month))")
        }
    }

    /// Home's days-left caption (3.8) as a sentence.
    private static func days(_ pace: BudgetPace, _ month: MonthFigures) -> String {
        if pace.daysLeft <= 1 { return String(localized: "Last day of the month.") }
        guard let perDay = pace.perDay else { return String(localized: "\(pace.daysLeft) days left.") }
        return String(localized: "\(pace.daysLeft) days left, about \(month.text(perDay)) a day.")
    }
}

/// This month's spending and budget, read as Home reads them.
struct MonthFigures {
    let date: Date
    let spent: Decimal
    let budget: Decimal
    let code: String

    /// Spoken, so never hidden: Siri isn't covered by Hide amounts (7.2a).
    func text(_ amount: Decimal) -> String { Money.format(amount, code: code, hideable: false) }

    @MainActor
    static func current(now: Date = .now) throws -> MonthFigures {
        guard let ctx = SharedStore.container?.mainContext,
              let settings = try ctx.fetch(FetchDescriptor<Settings>(sortBy: Settings.oldestFirst)).first,
              settings.onboardingComplete else { throw LogExpenseError.notSetUp }
        let key = MonthUtil.monthKey(now)
        let expenses = try ctx.fetch(FetchDescriptor<Expense>(predicate: #Predicate { $0.monthKey == key }))
        return MonthFigures(date: now, spent: expenses.reduce(0) { $0 + $1.amount },
                            budget: Budget.amount(for: key, in: ctx), code: settings.currencyCode)
    }
}
