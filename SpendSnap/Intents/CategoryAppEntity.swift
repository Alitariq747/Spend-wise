//
//  CategoryAppEntity.swift
//  SpendSnap
//
//  A category as Siri and Shortcuts see it (8.3), matched across devices by
//  its `stableID` and shown with its own symbol. Log Expense (8.4) asks with
//  this list when it can't tell the category.
//

import AppIntents
import SwiftData

struct CategoryAppEntity: AppEntity {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Category"
    static let defaultQuery = CategoryAppQuery()

    let id: UUID
    let name: String
    let symbol: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)", image: .init(systemName: symbol))
    }

    /// `nil` until `IdentityBackfill` gives the category a `stableID`.
    init?(_ category: CategoryEntity) {
        guard let id = category.stableID else { return nil }
        self.id = id
        name = category.name
        symbol = category.displaySymbol
    }
}

struct CategoryAppQuery: EntityStringQuery {
    @MainActor
    func entities(for identifiers: [UUID]) async throws -> [CategoryAppEntity] {
        try categories().filter { identifiers.contains($0.id) }
    }

    @MainActor
    func suggestedEntities() async throws -> [CategoryAppEntity] {
        try categories()
    }

    @MainActor
    func entities(matching string: String) async throws -> [CategoryAppEntity] {
        let text = string.trimmingCharacters(in: .whitespacesAndNewlines)
        return try categories().filter { $0.name.localizedStandardContains(text) }
    }

    /// Most used in the last 90 days first, as the expense form's tiles;
    /// ties by name; Other always last, so it never becomes the habit.
    @MainActor
    private func categories() throws -> [CategoryAppEntity] {
        guard let ctx = SharedStore.container?.mainContext else { return [] }
        let uses = ctx.categoryUses()
        return try ctx.fetch(FetchDescriptor<CategoryEntity>())
            .sorted { a, b in
                if a.isOther != b.isOther { return b.isOther }
                let (ua, ub) = (uses[a.persistentModelID] ?? 0, uses[b.persistentModelID] ?? 0)
                return ua != ub ? ua > ub : a.name.localizedStandardCompare(b.name) == .orderedAscending
            }
            .compactMap(CategoryAppEntity.init)
    }
}
