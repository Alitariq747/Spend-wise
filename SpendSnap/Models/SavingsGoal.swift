//
//  SavingsGoal.swift
//  SpendSnap
//
//  A savings goal and the money put into it (D19). Contributions are never
//  spending: they live outside `Expense` and no total reads them.
//

import Foundation
import SwiftData

@Model
final class SavingsGoal {
    var name: String = ""
    var emoji: String = ""
    /// SF Symbol name and `CategoryTone` raw value (D40), picked in `GoalForm`.
    var symbolName: String? = nil
    var toneRaw: String? = nil
    var targetAmount: Decimal = 0
    /// `nil` = no deadline, so no "save X a month" figure.
    var targetDate: Date? = nil
    var createdAt: Date = Date()

    /// A contribution means nothing without its goal.
    @Relationship(deleteRule: .cascade, inverse: \GoalContribution.goal)
    var contributions: [GoalContribution]? = []

    init(name: String, emoji: String, targetAmount: Decimal, targetDate: Date? = nil) {
        self.name = name
        self.emoji = emoji
        self.targetAmount = targetAmount
        self.targetDate = targetDate
        self.createdAt = Date()
    }

    /// Sum of every contribution, withdrawals included, never below zero: a
    /// deleted deposit, or withdrawals made on two devices offline, could
    /// otherwise leave a goal owing money.
    var savedAmount: Decimal {
        max((contributions ?? []).reduce(0) { $0 + $1.amount }, 0)
    }

    /// A new goal's look, and the one shown for a goal saved without one.
    static let defaultSymbol = "banknote"
    static let defaultTone = CategoryTone.sage

    var displaySymbol: String { symbolName ?? Self.defaultSymbol }
    /// Stone for a tone from a newer version, as categories do.
    var displayTone: CategoryTone { toneRaw.map { CategoryTone(rawValue: $0) ?? .stone } ?? Self.defaultTone }
}

/// One deposit or withdrawal. Each is its own record, so money added on two
/// devices while offline merges instead of one total overwriting the other.
@Model
final class GoalContribution {
    /// Negative for a withdrawal.
    var amount: Decimal = 0
    var date: Date = Date()
    var goal: SavingsGoal?

    init(goal: SavingsGoal, amount: Decimal, date: Date = .now) {
        self.goal = goal
        self.amount = amount
        self.date = date
    }

    /// Money into every goal during `monthKey`'s month less what came out
    /// (7.4a); negative when more came out. Its own month by date, on the
    /// Gregorian calendar `monthKey` uses.
    static func net(forMonth monthKey: String, in context: ModelContext) -> Decimal {
        guard let start = MonthUtil.date(fromKey: monthKey) else { return 0 }
        let end = MonthUtil.addMonths(start, 1)
        let rows = (try? context.fetch(FetchDescriptor<GoalContribution>(
            predicate: #Predicate { $0.date >= start && $0.date < end }))) ?? []
        return rows.reduce(0) { $0 + $1.amount }
    }
}
