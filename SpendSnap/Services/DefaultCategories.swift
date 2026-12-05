//
//  DefaultCategories.swift
//  SpendSnap
//
//  The categories a new user starts with (6.4): the `Category` cases plus
//  Other. An upgraded store that already has categories gets only Other.
//

import Foundation
import SwiftData

enum DefaultCategories {

    /// Runs once per synced `Settings` row, after onboarding: a second device
    /// on the same iCloud has had the onboarding's time to receive the user's
    /// categories before this decides the store is new.
    @MainActor
    static func seedIfNeeded(in context: ModelContext) {
        guard let settings = try? context.fetch(FetchDescriptor<Settings>(sortBy: Settings.oldestFirst)).first,
              settings.onboardingComplete, !settings.hasSeededDefaultCategories else { return }
        seed(in: context, settings: settings)
    }

    /// After "Delete all data": the store has no categories, so the full set comes back.
    @MainActor
    static func reseed(in context: ModelContext) {
        guard let settings = try? context.fetch(FetchDescriptor<Settings>(sortBy: Settings.oldestFirst)).first
        else { return }
        seed(in: context, settings: settings)
    }

    @MainActor
    private static func seed(in context: ModelContext, settings: Settings) {
        let existing = (try? context.fetch(FetchDescriptor<CategoryEntity>())) ?? []
        if existing.isEmpty {
            for category in Category.allCases {
                context.insert(make(category))
            }
            context.insert(makeOther())
        } else if !existing.contains(where: { $0.systemKey == otherKey }) {
            if let other = adoptableOther(in: existing) {
                other.systemKey = otherKey
                other.isSystemOther = true
            } else {
                context.insert(makeOther())
            }
        }
        settings.hasSeededDefaultCategories = true

        do {
            try context.save()
            WidgetRefresh.reloadAll()
        } catch {
            context.rollback()
            #if DEBUG
            print("DefaultCategories: save failed — \(error)")
            #endif
        }
    }

    static let otherKey = "other"

    /// A 2.3 row that already plays Other's part, so the user doesn't get two.
    private static func adoptableOther(in categories: [CategoryEntity]) -> CategoryEntity? {
        let names: Set<String> = ["other", otherName.lowercased()]
        func normalized(_ name: String) -> String {
            name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        }
        return categories.first { $0.isSystemOther && $0.systemKey.isEmpty }
            ?? categories.first { $0.systemKey.isEmpty && names.contains(normalized($0.name)) }
    }

    private static func make(_ category: Category) -> CategoryEntity {
        let row = CategoryEntity(name: name(of: category), emoji: category.emoji, colorHex: category.colorHex)
        row.systemKey = category.rawValue
        row.symbolName = category.symbolName
        row.toneRaw = category.tone.rawValue
        return row
    }

    private static func makeOther() -> CategoryEntity {
        let look = CategoryLook.seeded(otherKey)
        let row = CategoryEntity(name: otherName, emoji: "📁",
                                 colorHex: (look?.tone ?? .stone).legacyHex, isSystemOther: true)
        row.systemKey = otherKey
        row.symbolName = look?.symbol
        row.toneRaw = look?.tone.rawValue
        return row
    }

    /// Written once, in the user's language at the time; renamed like any other category.
    private static var otherName: String {
        // Its own key: the income source "Other" may need another form (Arabic agrees in gender).
        String(localized: "category.other", defaultValue: "Other",
               comment: "A default category: anything that fits no other category.")
    }

    private static func name(of category: Category) -> String {
        switch category {
        case .food: String(localized: "Dine out", comment: "A default category: restaurants and takeaway.")
        case .groceries: String(localized: "Groceries", comment: "A default category.")
        case .transport: String(localized: "Transport", comment: "A default category: fuel, taxis, fares.")
        case .health: String(localized: "Health", comment: "A default category: doctors, pharmacy.")
        case .bills: String(localized: "Bills", comment: "A default category: invoices and subscriptions.")
        case .shopping: String(localized: "Shopping", comment: "A default category: clothes and other buys.")
        case .entertainment: String(localized: "Entertainment", comment: "A default category: films, games, outings.")
        case .education: String(localized: "Education", comment: "A default category: courses and books.")
        case .utilities: String(localized: "Utilities", comment: "A default category: electricity, gas, water, internet.")
        }
    }
}
