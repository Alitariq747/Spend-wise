//
//  BillAlertPlan.swift
//  SpendSnap
//
//  When a bill's reminder fires (5.10). Foundation only. A reminder is always
//  a day or more before the due date, at 9:00 like the card alerts, so it
//  comes before the app logs the bill (5.8). A time already past is never
//  sent: the reminder goes to the first due date whose time is still ahead.
//

import Foundation

enum BillAlertPlan {
    /// The days before a due date a bill can be reminded. A stored value
    /// outside these (such as 0, "on the day", which 5.6 offered) is none.
    static let choices = [1, 2, 3, 7]
    static let hour = 9

    struct Alert: Equatable {
        let daysBefore: Int
        let fireDate: Date
        /// The due date, at the start of its day.
        let date: Date
    }

    /// The reminder for the first due date on or after today whose reminder is
    /// still ahead of `now`; nil without a reminder.
    static func alert(start: Date, every frequency: RecurringFrequency, daysBefore: Int?,
                      now: Date, calendar cal: Calendar = MonthUtil.gregorian) -> Alert? {
        guard let days = daysBefore, choices.contains(days) else { return nil }
        var day = cal.startOfDay(for: now)
        // At most 7 days ahead and a week apart, so the third due date is always far enough.
        for _ in 0..<4 {
            let date = RecurrenceSchedule.next(onOrAfter: day, from: start, every: frequency, calendar: cal)
            guard let before = cal.date(byAdding: .day, value: -days, to: date),
                  let fire = cal.date(bySettingHour: hour, minute: 0, second: 0, of: before),
                  let following = cal.date(byAdding: .day, value: 1, to: date) else { return nil }
            if fire > now { return Alert(daysBefore: days, fireDate: fire, date: date) }
            day = following
        }
        return nil
    }
}
