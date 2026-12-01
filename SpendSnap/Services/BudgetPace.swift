//
//  BudgetPace.swift
//  SpendSnap
//

import Foundation

/// Where a month's spending stands against its budget (3.8): the even pace,
/// the days left and the status Home's headline puts into words.
/// Foundation only; pass `MonthUtil.gregorian`, as month arithmetic must.
struct BudgetPace: Equatable {
    enum Status: Equatable { case onTrack, fast, over, noBudget }

    let status: Status
    /// The share of the month an even pace has used by today, 0…1: days so far
    /// including today over the month's days. 1 for a past month.
    let pace: Double
    /// Spent over budget; 0 with no budget.
    let fraction: Double
    /// Days left including today; 0 for a past month.
    let daysLeft: Int
    /// About how much a day is left, in whole units; only this month, under budget.
    let perDay: Decimal?
    /// Left of the budget; negative when over.
    let left: Decimal
    let isPast: Bool

    /// Spending this far past the even-pace amount, as a share of the budget,
    /// still counts as on track, so one big purchase early on doesn't flip it.
    static let leeway: Decimal = 0.05

    init(budget: Decimal, spent: Decimal, month: Date, now: Date, calendar: Calendar) {
        let interval = calendar.dateInterval(of: .month, for: month)
            ?? DateInterval(start: month, duration: 0)
        let days = calendar.range(of: .day, in: .month, for: month)?.count ?? 30
        let today = calendar.startOfDay(for: now)
        isPast = today >= interval.end
        let elapsed = isPast ? days
            : today < interval.start ? 0
            : (calendar.dateComponents([.day], from: interval.start, to: today).day ?? 0) + 1
        pace = Double(elapsed) / Double(days)
        daysLeft = isPast ? 0 : days - elapsed + 1
        left = budget - spent
        fraction = budget > 0 ? NSDecimalNumber(decimal: spent / budget).doubleValue : 0

        if budget <= 0 {
            status = .noBudget
        } else if spent > budget {
            status = .over
        } else if spent * Decimal(days) <= budget * (Decimal(elapsed) + Self.leeway * Decimal(days)) {
            // In whole days: `Decimal(pace)` would carry the Double's rounding.
            status = .onTrack
        } else {
            status = .fast
        }

        if status == .onTrack || status == .fast, !isPast, daysLeft > 0 {
            var share = left / Decimal(daysLeft), whole = Decimal()
            NSDecimalRound(&whole, &share, 0, .down)
            perDay = whole
        } else {
            perDay = nil
        }
    }
}
