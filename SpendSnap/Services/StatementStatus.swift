//
//  StatementStatus.swift
//  SpendSnap
//
//  Where a card's last closed statement stands (5.1): nothing due, paid, due
//  in N days or overdue, and how much is paid and left. Foundation only.
//

import Foundation

struct StatementStatus: Equatable {
    enum State: Equatable {
        /// The statement had no spending, so there is nothing to pay.
        case nothingDue
        case paid
        /// Days until the due date; 0 is due today.
        case dueIn(days: Int)
        /// Days past the due date, 1 or more.
        case overdue(days: Int)
    }

    /// One `StatementPayment` row, reduced to what the status needs.
    struct Payment: Equatable {
        let amount: Decimal
        let inFull: Bool
    }

    let state: State
    /// The statement's spending.
    let total: Decimal
    /// What has been paid: the total when marked paid in full.
    let paid: Decimal
    var remaining: Decimal { max(total - paid, 0) }
    var isPartlyPaid: Bool { paid > 0 && remaining > 0 }

    /// `payments` are the rows for this statement's key. Two devices can each
    /// save one before they sync; they record the same payment, so the larger
    /// amount counts, not the sum (5.3's reconciler keeps that one too).
    init(total: Decimal, payments: [Payment], due: Date, now: Date, calendar: Calendar) {
        let total = max(total, 0)
        let largest = payments.map(\.amount).max() ?? 0
        let inFull = payments.contains { $0.inFull }
        let paid = inFull ? max(largest, total) : max(largest, 0)
        self.total = total
        self.paid = paid

        if total == 0 {
            state = .nothingDue
        } else if paid >= total {
            state = .paid
        } else {
            let days = calendar.dateComponents(
                [.day],
                from: calendar.startOfDay(for: now),
                to: calendar.startOfDay(for: due)
            ).day ?? 0
            state = days >= 0 ? .dueIn(days: days) : .overdue(days: -days)
        }
    }

    /// The `StatementPayment.statementKey` for a statement: its closing date,
    /// `cycle.end`, as Gregorian `yyyy-MM-dd` in ASCII digits. The day is read
    /// in the calendar's time zone, the zone `cycle.end` was built in, so every
    /// device gets the same key for the same statement.
    static func key(for cycle: CardCycle, calendar: Calendar) -> String {
        var gregorian = Calendar(identifier: .gregorian)
        gregorian.timeZone = calendar.timeZone
        let c = gregorian.dateComponents([.year, .month, .day], from: cycle.end)
        return String(format: "%04ld-%02ld-%02ld", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }
}
