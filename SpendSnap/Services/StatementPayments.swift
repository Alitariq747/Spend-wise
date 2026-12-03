//
//  StatementPayments.swift
//  SpendSnap
//
//  Recording what's been paid on a card statement, and keeping one row per
//  statement (5.3). App only: the widget never writes payments.
//

import Foundation
import SwiftData

extension StatementPayment {
    /// `paidAt` is when the row was last saved, so the latest edit counts.
    var statusPayment: StatementStatus.Payment {
        .init(amount: amountPaid, inFull: paidInFull, savedAt: paidAt)
    }

    /// The row that counts, by `StatementStatus.Payment.latestIndex`.
    static func latest(_ rows: [StatementPayment]) -> StatementPayment? {
        StatementStatus.Payment.latestIndex(rows.map(\.statusPayment)).map { rows[$0] }
    }

    /// Saves, or rolls back after `undo` puts edited values back (rollback
    /// doesn't tell the views that already showed them). Widgets refresh.
    @MainActor
    fileprivate static func commit(_ ctx: ModelContext, undo: (() -> Void)? = nil) -> Bool {
        do {
            try ctx.save()
            WidgetRefresh.reloadAll()
            return true
        } catch {
            undo?()
            ctx.rollback()
            return false
        }
    }
}

extension CreditCard {
    /// Records the total paid so far on one statement: its one row is updated,
    /// or made, and any duplicates go. Paying the total or more counts as paid
    /// in full. Returns false when nothing was saved.
    @MainActor
    @discardableResult
    func recordPayment(for statement: CardCycle, total: Decimal, amount: Decimal, inFull: Bool,
                       in ctx: ModelContext, calendar: Calendar = MonthUtil.gregorian) -> Bool {
        let inFull = inFull || (total > 0 && amount >= total)
        guard amount > 0 || inFull else { return false }
        let rows = payments(for: statement, calendar: calendar)
        var undo: (() -> Void)? = nil
        if let row = StatementPayment.latest(rows) {
            let old = (row.amountPaid, row.paidInFull, row.paidAt)
            undo = { (row.amountPaid, row.paidInFull, row.paidAt) = old }
            (row.amountPaid, row.paidInFull, row.paidAt) = (amount, inFull, Date())
            for other in rows where other !== row { ctx.delete(other) }
        } else {
            let key = StatementStatus.key(for: statement, calendar: calendar)
            ctx.insert(StatementPayment(card: self, statementKey: key, amountPaid: amount, paidInFull: inFull))
        }
        return StatementPayment.commit(ctx, undo: undo)
    }

    /// Marks a statement unpaid: every row for it goes, so a duplicate can't
    /// keep it paid.
    @MainActor
    @discardableResult
    func clearPayment(for statement: CardCycle, in ctx: ModelContext,
                      calendar: Calendar = MonthUtil.gregorian) -> Bool {
        let rows = payments(for: statement, calendar: calendar)
        guard !rows.isEmpty else { return true }
        rows.forEach(ctx.delete)
        return StatementPayment.commit(ctx)
    }
}

/// Leaves one `StatementPayment` per card and statement (5.3).
///
/// Two devices that mark the same statement before syncing leave two rows,
/// which arrive through sync at any time, so this runs at launch and on every
/// foreground, as `BudgetReconciler` does. It keeps `StatementPayment.latest`;
/// the rule is the same on every device, so two devices keep the same row.
enum StatementPaymentReconciler {
    private struct Group: Hashable {
        let card: PersistentIdentifier
        let key: String
    }

    @MainActor
    static func reconcile(in context: ModelContext) {
        guard let all = try? context.fetch(FetchDescriptor<StatementPayment>()) else { return }
        let linked = all.compactMap { row in row.card.map { (Group(card: $0.persistentModelID, key: row.statementKey), row) } }
        var deleted = 0
        for rows in Dictionary(grouping: linked, by: \.0).values where rows.count > 1 {
            let rows = rows.map(\.1)
            guard let keep = StatementPayment.latest(rows) else { continue }
            for row in rows where row !== keep {
                context.delete(row)
                deleted += 1
            }
        }
        guard deleted > 0 else { return }
        if !StatementPayment.commit(context) {
            #if DEBUG
            print("StatementPaymentReconciler save failed")
            #endif
        }
    }
}
