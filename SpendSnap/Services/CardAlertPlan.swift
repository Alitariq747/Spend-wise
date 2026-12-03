//
//  CardAlertPlan.swift
//  SpendSnap
//
//  Which alerts one card gets (5.4): due alerts for the next statement still to
//  pay, and a statement-close alert for the open cycle. Foundation only.
//

import Foundation

enum CardAlertPlan {
    enum Kind: String {
        case due, close
    }

    struct Alert: Equatable {
        let kind: Kind
        /// Days before the due date or the close.
        let daysBefore: Int
        let fireDate: Date
        /// What's left to pay (due), or spent so far this cycle (close).
        let amount: Decimal
        /// The due date, or the day the statement closes.
        let date: Date
    }

    /// Fixed until 5.5 sets them per device (D33).
    static let dueLeadDays = [3, 1]
    static let hour = 9

    /// `last` is the last closed statement's status (built with the same `now`)
    /// and `lastDue` its due date; `open` is the open cycle and `openSpent` its
    /// spending so far. Only alerts still ahead of `now` are returned.
    static func alerts(last: StatementStatus, lastDue: Date, open: CardCycle, openSpent: Decimal,
                       now: Date, calendar: Calendar) -> [Alert] {
        func at(_ days: Int, before date: Date) -> Date? {
            calendar.date(byAdding: .day, value: -days, to: calendar.startOfDay(for: date))
                .flatMap { calendar.date(bySettingHour: hour, minute: 0, second: 0, of: $0) }
        }
        var alerts: [Alert] = []

        // The next statement still to pay: the last one until it's due, else the open cycle's.
        let next: (amount: Decimal, due: Date)?
        if case .dueIn = last.state {
            next = (last.remaining, lastDue)
        } else {
            next = openSpent > 0 ? (openSpent, open.due) : nil
        }
        if let next {
            for days in dueLeadDays {
                guard let fire = at(days, before: next.due), fire > now else { continue }
                alerts.append(Alert(kind: .due, daysBefore: days, fireDate: fire, amount: next.amount, date: next.due))
            }
        }

        // The day before the open cycle closes (`open.end`, the day the card shows as "Closes").
        if openSpent > 0, let fire = at(1, before: open.end), fire > now {
            alerts.append(Alert(kind: .close, daysBefore: 1, fireDate: fire, amount: openSpent, date: open.end))
        }
        return alerts
    }
}
