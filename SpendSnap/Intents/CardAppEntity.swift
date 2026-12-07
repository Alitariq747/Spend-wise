//
//  CardAppEntity.swift
//  SpendSnap
//
//  A card as Siri and Shortcuts see it (8.3), matched across devices by its
//  `stableID`. Log Expense (8.4) and "When is my card due?" (8.6) use it.
//

import AppIntents
import SwiftData

struct CardAppEntity: AppEntity {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "Card"
    static let defaultQuery = CardAppQuery()

    let id: UUID
    let name: String
    let last4: String

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)",
                              subtitle: last4.isEmpty ? nil : "•••• \(last4)",
                              image: .init(systemName: "creditcard"))
    }

    /// `nil` until `IdentityBackfill` gives the card a `stableID`.
    init?(_ card: CreditCard) {
        guard let id = card.stableID else { return nil }
        self.id = id
        name = card.name
        last4 = card.last4
    }
}

struct CardAppQuery: EntityStringQuery {
    @MainActor
    func entities(for identifiers: [UUID]) async throws -> [CardAppEntity] {
        try cards().filter { identifiers.contains($0.id) }
    }

    @MainActor
    func suggestedEntities() async throws -> [CardAppEntity] {
        try cards()
    }

    /// A name ("HBL") or the last 4 ("4321").
    @MainActor
    func entities(matching string: String) async throws -> [CardAppEntity] {
        let text = string.trimmingCharacters(in: .whitespacesAndNewlines)
        return try cards().filter { $0.name.localizedStandardContains(text) || (!$0.last4.isEmpty && $0.last4 == text) }
    }

    /// The default payment card (6.7) first, then by name.
    @MainActor
    private func cards() throws -> [CardAppEntity] {
        guard let ctx = SharedStore.container?.mainContext else { return [] }
        let all = try ctx.fetch(FetchDescriptor<CreditCard>())
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
        let settings = try ctx.fetch(FetchDescriptor<Settings>(sortBy: Settings.oldestFirst)).first
        let defaultID = settings?.defaultPayment(from: all).card?.stableID
        let ordered = all.filter { $0.stableID == defaultID } + all.filter { $0.stableID != defaultID }
        return ordered.compactMap(CardAppEntity.init)
    }
}
