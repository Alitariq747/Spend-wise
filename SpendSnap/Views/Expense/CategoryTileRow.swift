//
//  CategoryTileRow.swift
//  SpendSnap
//

import SwiftUI
import SwiftData

/// The expense form's category picker (3.6): the most used categories as a row
/// of tiles that scrolls sideways, and "All categories" for the rest.
struct CategoryTileRow: View {
    /// By name.
    let categories: [CategoryEntity]
    @Binding var selected: CategoryEntity?

    @Environment(\.modelContext) private var ctx
    /// Expenses per category over the last 90 days.
    @State private var uses: [PersistentIdentifier: Int] = [:]
    /// Shown first: the category an edit opens with, or one picked from
    /// "All categories", so the selection is never off the end of the row.
    @State private var pinned: CategoryEntity?
    @State private var showAll = false

    private static let rowCount = 8

    var body: some View {
        VStack(alignment: .leading, spacing: Space.s8) {
            SectionHeader(title: "Category", actionTitle: "All categories", action: { showAll = true })
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge) // capped like the tiles, to fit above the keypad
                .accessibilityShowsLargeContentViewer()
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: Space.s8) {
                    ForEach(row) { category in
                        CategoryTile(category: category, selected: isSelected(category)) { selected = category }
                    }
                }
                .padding(.horizontal, Space.margin)
            }
            .padding(.horizontal, -Space.margin) // scrolls to the sheet's edges
        }
        .sensoryFeedback(.selection, trigger: selected)
        .followsCategoryMerge($pinned)
        .onAppear {
            countUses()
            pinned = selected
        }
        .sheet(isPresented: $showAll) {
            AllCategoriesSheet(categories: categories, selected: selected) { picked in
                if !row.contains(where: { $0.persistentModelID == picked.persistentModelID }) { pinned = picked }
                selected = picked
            }
        }
    }

    /// The pinned category, then the most used; ties and unused ones by name.
    private var row: [CategoryEntity] {
        let pinnedID = pinned?.persistentModelID
        let ranked = categories.enumerated()
            .filter { $0.element.persistentModelID != pinnedID }
            .sorted { a, b in
                let (ua, ub) = (uses[a.element.persistentModelID] ?? 0, uses[b.element.persistentModelID] ?? 0)
                return ua != ub ? ua > ub : a.offset < b.offset
            }
            .map(\.element)
        let head = pinned.flatMap { p in categories.contains { $0.persistentModelID == p.persistentModelID } ? [p] : nil } ?? []
        return Array((head + ranked).prefix(Self.rowCount))
    }

    private func isSelected(_ category: CategoryEntity) -> Bool {
        category.persistentModelID == selected?.persistentModelID
    }

    private func countUses() {
        let since = Calendar.current.date(byAdding: .day, value: -90, to: .now) ?? .distantPast
        let recent = (try? ctx.fetch(FetchDescriptor<Expense>(predicate: #Predicate { $0.date >= since }))) ?? []
        uses = recent.reduce(into: [:]) { counts, expense in
            if let id = expense.category?.persistentModelID { counts[id, default: 0] += 1 }
        }
    }
}

/// Every category as tiles, by name. A pick closes it.
private struct AllCategoriesSheet: View {
    let categories: [CategoryEntity]
    let selected: CategoryEntity?
    let pick: (CategoryEntity) -> Void
    @Environment(\.dismiss) private var dismiss

    private let columns = [GridItem(.adaptive(minimum: 66), spacing: Space.s8)]

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader("All categories", onClose: { dismiss() })
                .padding(.horizontal, Space.margin)
            ScrollView {
                LazyVGrid(columns: columns, spacing: Space.s16) {
                    ForEach(categories) { category in
                        CategoryTile(category: category,
                                     selected: category.persistentModelID == selected?.persistentModelID) {
                            pick(category)
                            dismiss()
                        }
                    }
                }
                .padding(Space.margin)
            }
        }
        .padding(.top, Space.s16)
        .presentationDetents([.medium, .large])
        .presentationBackground(Color.canvas)
    }
}
