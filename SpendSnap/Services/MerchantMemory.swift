//
//  MerchantMemory.swift
//  SpendSnap
//
//  The category for an expense Siri logs (8.2, D47): one the sentence names,
//  else the category of the merchant's most recent expense, else nil, and
//  Siri asks (8.4). Never Other by default, and no bundled merchant list.
//

import Foundation
import SwiftData

enum MerchantMemory {
    /// How far back history looks. Older merchants are asked about once more.
    static let historyLimit = 1000

    /// The sentence's own category, else the merchant's last one, else `nil`.
    static func resolve(_ sentence: ExpenseSentence, categories: [CategoryEntity],
                        in context: ModelContext) -> CategoryEntity? {
        if let id = sentence.category, let named = categories.first(where: { $0.stableID == id }) {
            return named
        }
        guard let merchant = sentence.merchant else { return nil }
        return category(for: merchant, in: context)
    }

    /// The category of the newest expense whose merchant is the same name,
    /// spaced, cased or punctuated any way ("Mc Donald's" is "McDonalds").
    static func category(for merchant: String, in context: ModelContext) -> CategoryEntity? {
        let key = ExpenseSentence.merchantKey(merchant)
        guard !key.isEmpty else { return nil }
        var descriptor = FetchDescriptor<Expense>(
            predicate: #Predicate { $0.merchant != "" },
            sortBy: [SortDescriptor(\.date, order: .reverse)]
        )
        descriptor.fetchLimit = historyLimit
        let recent = (try? context.fetch(descriptor)) ?? []
        return recent.first { $0.category != nil && ExpenseSentence.merchantKey($0.merchant) == key }?.category
    }
}

extension ExpenseSentence.Category {
    /// A category as the parser sees it; `nil` until `IdentityBackfill` gives it a `stableID`.
    init?(_ entity: CategoryEntity) {
        guard let id = entity.stableID else { return nil }
        self.init(id: id, name: entity.name)
    }
}
