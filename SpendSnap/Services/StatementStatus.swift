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
        /// When the row was last saved (`StatementPayment.paidAt`).
        let savedAt: Date

        /// The row that counts when a statement has more than one: two devices
        /// each saved before syncing, and the later save is the user's last
        /// word (5.3). Same time: paid in full, then the larger amount; rows
        /// equal on all three say the same thing. The reconciler keeps it too.
        static func latestIndex(_ payments: [Payment]) -> Int? {
            payments.indices.max { a, b in
                let (x, y) = (payments[a], payments[b])
                if x.savedAt != y.savedAt { return x.savedAt < y.savedAt }
                if x.inFull != y.inFull { return !x.inFull }
                return x.amount < y.amount
            }
        }
    }

    let state: State
    /// The statement's spending.
    let total: Decimal
    /// What has been paid: the total when marked paid in full.
    let paid: Decimal
    var remaining: Decimal { max(total - paid, 0) }
    var isPartlyPaid: Bool { paid > 0 && remaining > 0 }

    /// `payments` are the rows for this statement's key. Each holds the total
    /// paid so far, so only the latest counts, never the sum.
    init(total: Decimal, payments: [Payment], due: Date, now: Date, calendar: Calendar) {
        let total = max(total, 0)
        let latest = Payment.latestIndex(payments).map { payments[$0] }
        let amount = max(latest?.amount ?? 0, 0)
        let paid = latest?.inFull == true ? max(amount, total) : amount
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
