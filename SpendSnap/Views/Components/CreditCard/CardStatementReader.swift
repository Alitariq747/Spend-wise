//
//  CardStatementReader.swift
//  SpendSnap
//
//  A card's open cycle and last statement with its status (5.1), from two
//  live `CardCycleExpenses` queries and the card's `StatementPayment` rows.
//

import SwiftUI
import SwiftData

struct CardStatementSummary {
    /// The cycle still collecting spending, and what is on it so far.
    let open: CardCycle
    let openSpent: Decimal
    /// The last closed statement (`cardLastStatement`), its total and status.
    let statement: CardCycle
    let status: StatementStatus
    /// D25: the statement until the end of its due date, then the open cycle.
    let showsStatement: Bool
}

extension CreditCard {
    /// This card's payments for one statement, matched by `StatementStatus.key`.
    func payments(for statement: CardCycle, calendar: Calendar = MonthUtil.gregorian) -> [StatementPayment] {
        let key = StatementStatus.key(for: statement, calendar: calendar)
        return (statementPayments ?? []).filter { $0.statementKey == key }
    }

    func statementStatus(
        for statement: CardCycle,
        total: Decimal,
        now: Date = Date(),
        calendar: Calendar = MonthUtil.gregorian
    ) -> StatementStatus {
        StatementStatus(
            total: total,
            payments: payments(for: statement, calendar: calendar)
                .map { .init(amount: $0.amountPaid, inFull: $0.paidInFull) },
            due: statement.due,
            now: now,
            calendar: calendar
        )
    }
}

/// Hands `content` a card's `CardStatementSummary`, kept live as its expenses
/// and payments change. `now` is read when the view is built.
struct CardStatementReader<Content: View>: View {
    let card: CreditCard
    var now: Date = Date()
    @ViewBuilder let content: (CardStatementSummary) -> Content

    var body: some View {
        let cal = MonthUtil.gregorian
        let open = cardCycleAndDue(statementDay: card.statementDay, dueDay: card.dueDay, reference: now, calendar: cal)
        let statement = cardLastStatement(statementDay: card.statementDay, dueDay: card.dueDay, reference: now, calendar: cal)
        let showsStatement = cardStatementToShow(statementDay: card.statementDay, dueDay: card.dueDay, reference: now, calendar: cal).isClosed
        CardCycleExpenses(card: card, cycle: open) { openExpenses in
            CardCycleExpenses(card: card, cycle: statement) { statementExpenses in
                let total = statementExpenses.reduce(Decimal.zero) { $0 + $1.amount }
                content(CardStatementSummary(
                    open: open,
                    openSpent: openExpenses.reduce(Decimal.zero) { $0 + $1.amount },
                    statement: statement,
                    status: card.statementStatus(for: statement, total: total, now: now, calendar: cal),
                    showsStatement: showsStatement
                ))
            }
        }
    }
}
