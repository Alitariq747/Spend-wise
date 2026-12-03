//
//  RecurrenceSchedule.swift
//  SpendSnap
//
//  When a bill or regular income falls due (5.7). Foundation only. Every
//  occurrence is counted from the start, never from the one before, so a rule
//  on the 31st comes back to the 31st after a short month, and one on 29 Feb
//  falls on 28 Feb in other years and on 29 Feb again in leap years.
//

import Foundation

enum RecurrenceSchedule {
    /// The `n`th occurrence (0 is the start), at the start of its day.
    static func occurrence(_ n: Int, from start: Date, every frequency: RecurringFrequency,
                           calendar cal: Calendar = MonthUtil.gregorian) -> Date {
        let first = cal.startOfDay(for: start)
        switch frequency {
        case .weekly: return cal.date(byAdding: .day, value: 7 * n, to: first) ?? first
        case .biweekly: return cal.date(byAdding: .day, value: 14 * n, to: first) ?? first
        case .monthly, .yearly:
            let months = frequency == .monthly ? n : 12 * n
            let month = cal.dateComponents([.year, .month], from: first)
            guard let monthStart = cal.date(from: month),
                  let shifted = cal.date(byAdding: .month, value: months, to: monthStart) else { return first }
            return cal.clampedDate(fromYearMonth: cal.dateComponents([.year, .month], from: shifted),
                                   day: cal.component(.day, from: first))
        }
    }

    /// The first occurrence on or after `day`.
    static func next(onOrAfter day: Date, from start: Date, every frequency: RecurringFrequency,
                     calendar cal: Calendar = MonthUtil.gregorian) -> Date {
        let first = cal.startOfDay(for: start), target = cal.startOfDay(for: day)
        guard target > first else { return first }
        // A guess at or just before `target`, then forward one at a time.
        var n: Int
        switch frequency {
        case .weekly, .biweekly:
            n = (cal.dateComponents([.day], from: first, to: target).day ?? 0) / (frequency == .weekly ? 7 : 14)
        case .monthly: n = (cal.dateComponents([.month], from: first, to: target).month ?? 0) - 1
        case .yearly: n = (cal.dateComponents([.year], from: first, to: target).year ?? 0) - 1
        }
        n = max(0, n)
        while occurrence(n, from: start, every: frequency, calendar: cal) < target { n += 1 }
        return occurrence(n, from: start, every: frequency, calendar: cal)
    }

    /// Every occurrence after the day `after` (from the start when `nil`) up to
    /// and including the day `through`, oldest first. 5.8 logs one entry for each.
    static func occurrences(after: Date?, through: Date, from start: Date, every frequency: RecurringFrequency,
                            calendar cal: Calendar = MonthUtil.gregorian) -> [Date] {
        let end = cal.startOfDay(for: through)
        var day = after.flatMap { cal.date(byAdding: .day, value: 1, to: cal.startOfDay(for: $0)) } ?? start
        var dates: [Date] = []
        while true {
            let date = next(onOrAfter: day, from: start, every: frequency, calendar: cal)
            guard date <= end, let following = cal.date(byAdding: .day, value: 1, to: date) else { return dates }
            dates.append(date)
            day = following
        }
    }
}
