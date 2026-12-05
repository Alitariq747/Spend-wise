//
//  CategoryDeletion.swift
//  SpendSnap
//
//  Deleting a category keeps its expenses (6.6, D28).
//

import Foundation
import SwiftData

extension CategoryEntity {
    /// Other can't be deleted: it's where a deleted category's expenses go.
    var isOther: Bool { systemKey == DefaultCategories.otherKey }

    /// Moves the expenses and bills to Other, then deletes the category and its
    /// budgets. On a failed save everything is rolled back and the error rethrown.
    @MainActor
    func deleteKeepingExpenses(in ctx: ModelContext) throws {
        guard !isOther else { return }
        let other = try DefaultCategories.other(in: ctx)
        let (movedExpenses, movedRules) = (expenses ?? [], recurringRules ?? [])
        for expense in movedExpenses { expense.category = other }
        for rule in movedRules { rule.category = other } // so what it logs next lands there too
        ctx.delete(self) // budgets cascade: they mean nothing without the category
        do {
            try ctx.save()
        } catch {
            ctx.rollback()
            // Rollback doesn't notify views that drew the moves; setting them back does.
            for expense in movedExpenses { expense.category = self }
            for rule in movedRules { rule.category = self }
            throw error
        }
        WidgetRefresh.reloadAll()
    }
}
