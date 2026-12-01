//
//  CategoryMonthlyBudget.swift
//  SpendSnap
//
//  Created by Ahmad Ali Tariq on 17/11/2025.
//

import Foundation

import SwiftData

@Model
final class CategoryMonthlyBudget {
   
    var monthKey: String = ""
    var amount: Decimal = 0
    /// Set on create and on every edit, as on `Budget` (2.5a). `nil` on rows from 2.3.
    var updatedAt: Date? = nil


    var category: CategoryEntity?

    init(category: CategoryEntity, monthKey: String, amount: Decimal) {
        self.category = category
        self.monthKey = monthKey
        self.amount = amount
        self.updatedAt = Date()
    }
}


enum BudgetScope: String, CaseIterable, Identifiable {
    case thisMonth = "This month"
    case everyMonth = "Every month"  
    var id: Self { self }
}

extension CategoryMonthlyBudget {
    /// The row a month uses when it has several (3.9, as `Budget.preferred` in 2.5a):
    /// newest `updatedAt`, rows without one last, then the higher amount. Rows tied
    /// on both hold the same amount, so the budget reads the same whichever wins.
    static func preferred(_ rows: [CategoryMonthlyBudget]) -> CategoryMonthlyBudget? {
        rows.min { a, b in
            let ta = a.updatedAt ?? .distantPast, tb = b.updatedAt ?? .distantPast
            if ta != tb { return ta > tb }
            return a.amount > b.amount
        }
    }
}

extension CategoryEntity {
    /// The month's own budget rows. Normally one or none; CloudKit can't enforce that.
    func budgetRows(for monthKey: String) -> [CategoryMonthlyBudget] {
        (monthlyBudgets ?? []).filter { $0.monthKey == monthKey }
    }

    /// The category's budget for a month: the month's preferred row, else the
    /// "every month" budget. Every screen reads a category's budget through this.
    func budget(for monthKey: String) -> Decimal {
        CategoryMonthlyBudget.preferred(budgetRows(for: monthKey))?.amount ?? monthlyBudget
    }
}
