import Foundation

/// A month's spending over time, for Insights' trend cards (4.4c). Foundation only.
enum MonthTrends {
    /// Days 1–7, 8–14, 15–21, or 22 to the month's last day.
    struct Span: Equatable {
        let days: ClosedRange<Int>
        let spent: Decimal
        /// The span's fair share of the budget: budget × its days ÷ the month's days.
        let target: Decimal
    }

    /// Spending per day of `month` (index 0 is day 1); a date in another month is skipped.
    static func daily(_ entries: [(date: Date, amount: Decimal)], month: Date, calendar: Calendar) -> [Decimal] {
        let days = calendar.range(of: .day, in: .month, for: month)?.count ?? 0
        var perDay = Array(repeating: Decimal(0), count: days)
        for entry in entries where calendar.isDate(entry.date, equalTo: month, toGranularity: .month) {
            let day = calendar.component(.day, from: entry.date)
            if (1...days).contains(day) { perDay[day - 1] += entry.amount }
        }
        return perDay
    }

    static func spans(daily: [Decimal], budget: Decimal) -> [Span] {
        let days = daily.count
        guard days >= 22 else { return [] }
        return [1...7, 8...14, 15...21, 22...days].map { range in
            Span(days: range,
                 spent: daily[(range.lowerBound - 1)...(range.upperBound - 1)].reduce(0, +),
                 target: budget * Decimal(range.count) / Decimal(days))
        }
    }

    /// The running total at the end of each day.
    static func running(_ daily: [Decimal]) -> [Decimal] {
        var total = Decimal(0)
        return daily.map { total += $0; return total }
    }

    /// How many of the month's days have begun: all of a past month's, up to
    /// today in this month, none of a future month's.
    static func daysSoFar(month: Date, now: Date, calendar: Calendar) -> Int {
        let days = calendar.range(of: .day, in: .month, for: month)?.count ?? 0
        if calendar.isDate(now, equalTo: month, toGranularity: .month) { return calendar.component(.day, from: now) }
        return now > month ? days : 0
    }
}
