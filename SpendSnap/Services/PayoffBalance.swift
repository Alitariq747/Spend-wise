//
//  PayoffBalance.swift
//  SpendSnap
//
//  Where a card's payoff plan starts (5.14). Foundation only. The balance is
//  what's owed from before plus the rest of each part-paid statement, worked
//  out when shown and never stored, so undoing a payment can't count twice.
//

import Foundation

enum PayoffBalance {
    /// The statement a payment row's key names (its closing date), or nil when
    /// none of this card's statements closes then: the statement day changed.
    static func statement(forKey key: String, statementDay: Int, dueDay: Int,
                          calendar: Calendar = MonthUtil.gregorian) -> CardCycle? {
        let parts = key.split(separator: "-").compactMap { Int($0) }
        guard parts.count == 3,
              let end = calendar.date(from: DateComponents(year: parts[0], month: parts[1], day: parts[2])),
              let dayBefore = calendar.date(byAdding: .day, value: -1, to: end) else { return nil }
        let cycle = cardCycleAndDue(statementDay: statementDay, dueDay: dueDay, reference: dayBefore, calendar: calendar)
        return StatementStatus.key(for: cycle, calendar: calendar) == key ? cycle : nil
    }

    /// What's left on one statement when it is part paid, else 0, by the same
    /// rule as its status (only the latest payment counts).
    static func rest(total: Decimal, payments: [StatementStatus.Payment]) -> Decimal {
        let status = StatementStatus(total: total, payments: payments, due: .distantFuture, now: .distantPast,
                                     calendar: Calendar(identifier: .gregorian))
        return status.isPartlyPaid ? status.remaining : 0
    }

    /// The plan's first payment: the last statement's due date while it is
    /// still due, otherwise the open cycle's.
    static func firstPayment(last: StatementStatus, lastDue: Date, openDue: Date) -> Date {
        if case .dueIn = last.state { return lastDue }
        return openDue
    }
}
