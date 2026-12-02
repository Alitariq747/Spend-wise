//
//  EarliestDataMonth.swift
//  SpendSnap
//

import Foundation
import SwiftData

extension ModelContext {
    /// The earliest month with an expense, income or a budget, for a screen's
    /// month menu (`MonthTitleMenu`); today when the store has none.
    func earliestDataMonth() -> Date {
        var expenses = FetchDescriptor<Expense>(sortBy: [SortDescriptor(\.date)])
        expenses.fetchLimit = 1
        var income = FetchDescriptor<Income>(sortBy: [SortDescriptor(\.date)])
        income.fetchLimit = 1
        var budgets = FetchDescriptor<Budget>(predicate: #Predicate { $0.monthKey != "" },
                                              sortBy: [SortDescriptor(\.monthKey)])
        budgets.fetchLimit = 1
        let firstBudget = (try? fetch(budgets))?.first.flatMap { MonthUtil.date(fromKey: $0.monthKey) }
        return [(try? fetch(expenses))?.first?.date, (try? fetch(income))?.first?.date, firstBudget].compactMap { $0 }.min() ?? Date()
    }
}
