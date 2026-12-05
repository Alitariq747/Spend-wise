//
//  GoalPlan.swift
//  SpendSnap
//
//  What a savings goal still needs (7.4). Foundation only.
//

import Foundation

struct GoalPlan: Equatable {
    enum State: Equatable {
        case reached
        /// No date, so no monthly figure.
        case noDate
        /// The date has gone by with money still to save.
        case past
        /// Save `perMonth` in each of `months` months, this one and the target's included.
        case monthly(perMonth: Decimal, months: Int)
    }

    /// What's left to save, never below 0.
    let remaining: Decimal
    let state: State

    /// The months counted are this one through the target's, both included,
    /// on `calendar` (pass `MonthUtil.gregorian`). The monthly figure is
    /// rounded up to whole units, so saving it always gets there.
    static func plan(target: Decimal, saved: Decimal, date: Date?, today: Date = .now,
                     calendar: Calendar) -> GoalPlan {
        let remaining = max(target - saved, 0)
        guard remaining > 0 else { return GoalPlan(remaining: 0, state: .reached) }
        guard let date else { return GoalPlan(remaining: remaining, state: .noDate) }
        guard date >= calendar.startOfDay(for: today) else { return GoalPlan(remaining: remaining, state: .past) }
        let now = calendar.dateComponents([.year, .month], from: today)
        let end = calendar.dateComponents([.year, .month], from: date)
        let months = (end.year! - now.year!) * 12 + (end.month! - now.month!) + 1
        return GoalPlan(remaining: remaining, state: .monthly(perMonth: roundUp(remaining / Decimal(months)), months: months))
    }

    private static func roundUp(_ value: Decimal) -> Decimal {
        var input = value, result = Decimal()
        NSDecimalRound(&result, &input, 0, .up)
        return result
    }
}
