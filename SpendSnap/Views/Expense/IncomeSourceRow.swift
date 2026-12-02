//
//  IncomeSourceRow.swift
//  SpendSnap
//

import SwiftUI

/// The income form's source picker (4.1): the five fixed sources (D32) as
/// tiles, in the place the expense form shows its categories.
struct IncomeSourceRow: View {
    @Binding var selected: IncomeSource

    var body: some View {
        VStack(alignment: .leading, spacing: Space.s8) {
            SectionHeader(title: "Source")
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge) // capped like the tiles, to fit above the keypad
                .accessibilityShowsLargeContentViewer()
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(alignment: .top, spacing: Space.s8) {
                    ForEach(IncomeSource.allCases) { source in
                        PickTile(symbol: source.symbol, title: String(localized: source.name),
                                 tone: .sage, selected: source == selected) { selected = source }
                    }
                }
                .padding(.horizontal, Space.margin)
            }
            .padding(.horizontal, -Space.margin) // scrolls to the sheet's edges
        }
        .sensoryFeedback(.selection, trigger: selected)
    }
}

extension IncomeSource {
    var name: LocalizedStringResource {
        switch self {
        case .salary: "Salary"
        case .business: "Business"
        case .freelance: "Freelance"
        case .gift: "Gift"
        case .other: LocalizedStringResource("Other", comment: "An income source: money from anywhere else.")
        }
    }

    var symbol: String {
        switch self {
        case .salary: "briefcase"
        case .business: "storefront"
        case .freelance: "laptopcomputer"
        case .gift: "gift"
        case .other: "ellipsis"
        }
    }
}
