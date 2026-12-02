//
//  ExpenseHelpers.swift
//  SpendSnap
//
//  Created by Ahmad Ali Tariq on 10/10/2025.
//

import Foundation


func totalsByCategory(_expenses: [Expense]) -> [CategoryEntity: Decimal] {
    var dict: [CategoryEntity: Decimal] = [:]
    for e in _expenses {
        if let cat = e.category {                
            dict[cat, default: 0] += e.amount
        }
    }
    return dict
}
