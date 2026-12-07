//
//  CategoryUses.swift
//  SpendSnap
//
//  How often each category was used lately. The expense form's tile row and
//  Siri's category list (8.3) rank by it, so the two never disagree.
//

import Foundation
import SwiftData

extension ModelContext {
    /// Expenses per category over the last `days` days.
    func categoryUses(days: Int = 90) -> [PersistentIdentifier: Int] {
        let since = Calendar.current.date(byAdding: .day, value: -days, to: .now) ?? .distantPast
        let recent = (try? fetch(FetchDescriptor<Expense>(predicate: #Predicate { $0.date >= since }))) ?? []
        return recent.reduce(into: [:]) { counts, expense in
            if let id = expense.category?.persistentModelID { counts[id, default: 0] += 1 }
        }
    }
}
