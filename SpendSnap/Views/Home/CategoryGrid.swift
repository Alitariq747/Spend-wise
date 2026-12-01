//
//  CategoryGrid.swift
//  SpendSnap
//

import SwiftUI

/// Categories as tiles (3.9): Home's first six and the Categories screen's
/// full list (3.9a) share this grid. Two columns, one at accessibility sizes.
struct CategoryGrid: View {
    let categories: [CategoryEntity]
    let totals: [CategoryEntity: Decimal]
    let monthKey: String
    let code: String
    let onSelect: (CategoryEntity) -> Void

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let columns = Array(repeating: GridItem(.flexible(), spacing: Space.s12, alignment: .top),
                            count: typeSize.isAccessibilitySize ? 1 : 2)
        LazyVGrid(columns: columns, spacing: Space.s12) {
            ForEach(categories, id: \.self) { cat in
                HomeCategoryTile(category: cat, spent: totals[cat] ?? 0,
                                 budget: cat.budget(for: monthKey), code: code) { onSelect(cat) }
            }
        }
    }

    /// Home's order (3.9a): over budget, then close, then the most spent this
    /// month, then by name, so what needs attention is in the first six.
    static func attentionFirst(_ categories: [CategoryEntity], totals: [CategoryEntity: Decimal],
                               monthKey: String) -> [CategoryEntity] {
        func rank(_ category: CategoryEntity) -> Int {
            let budget = category.budget(for: monthKey)
            guard budget > 0 else { return 2 }
            switch BudgetStatus(fraction: NSDecimalNumber(decimal: (totals[category] ?? 0) / budget).doubleValue) {
            case .over: return 0
            case .close: return 1
            case .onTrack: return 2
            }
        }
        return categories.map { ($0, rank($0), totals[$0] ?? 0) }
            .sorted { a, b in
                if a.1 != b.1 { return a.1 < b.1 }
                if a.2 != b.2 { return a.2 > b.2 }
                return a.0.name.localizedStandardCompare(b.0.name) == .orderedAscending
            }
            .map(\.0)
    }
}

/// The month's budget less what its categories are given (3.9). Hidden with no
/// month budget or no category budget, when there's nothing to compare. Words
/// only, no colour: over-assigning spends nothing, and amber and coral already
/// mean close and over budget (D38).
struct CategoryAssignmentLine: View {
    let budget: Decimal
    let categories: [CategoryEntity]
    let monthKey: String
    let code: String

    var body: some View {
        let assigned = categories.reduce(0 as Decimal) { $0 + $1.budget(for: monthKey) }
        if budget > 0, assigned > 0 {
            line(budget - assigned)
                .font(.footnote)
                .foregroundStyle(Color.inkSecondary)
        }
    }

    private func line(_ left: Decimal) -> Text {
        if left > 0 { return Text("\(Money.format(left, code: code)) not assigned") }
        if left < 0 { return Text("\(Money.format(-left, code: code)) more assigned than your budget") }
        return Text("Your whole budget is assigned.")
    }
}
