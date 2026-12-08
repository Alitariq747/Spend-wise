//
//  HomeCategoryTile.swift
//  SpendSnap
//

import SwiftUI

/// One category on Home (3.9, the SHome board): its symbol inside a budget
/// ring, the name, what's left (amber when close, coral when over) and the
/// budget under it. With no budget it shows what was spent and only the ring's
/// track. One VoiceOver button: the name and the words, then the ring's value.
struct HomeCategoryTile: View {
    let category: CategoryEntity
    let spent: Decimal
    let budget: Decimal
    let code: String
    let action: () -> Void

    private var fraction: Double? {
        guard budget > 0 else { return nil }
        return NSDecimalNumber(decimal: spent / budget).doubleValue
    }

    var body: some View {
        Button(action: action) {
            VStack(alignment: .leading, spacing: Space.s12) {
                ProgressRing(fraction: fraction, tone: category.displayTone.pair,
                             systemImage: category.displaySymbol)
                VStack(alignment: .leading, spacing: 2) {
                    Text(category.name)
                        .font(.callout.weight(.semibold))
                        .foregroundStyle(Color.ink)
                        .lineLimit(2)
                    status
                        .font(.amount(.subheadline))
                        .foregroundStyle(statusColor)
                    detail
                        .font(.footnote)
                        .foregroundStyle(Color.inkSecondary)
                }
                .multilineTextAlignment(.leading)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
            .surfaceStyle()
            .contentShape(.surfaceRect)
        }
        .buttonStyle(.pressable)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(ListText.spoken([Text(verbatim: category.name), status + Text(verbatim: " ") + detail]))
        .accessibilityValue(BudgetStatus.accessibilityValue(fraction))
        .accessibilityAddTraits(.isButton)
    }

    private var status: Text {
        guard budget > 0 else { return Text(verbatim: Money.format(spent, code: code)) }
        return spent > budget
            ? Text("\(Money.format(spent - budget, code: code)) over")
            : Text("\(Money.format(budget - spent, code: code)) left")
    }

    private var detail: Text {
        budget > 0 ? Text("of \(Money.format(budget, code: code))") : Text("spent · no budget")
    }

    /// On track has no colour (D38); the words say the rest.
    private var statusColor: Color {
        guard let fraction else { return .ink }
        switch BudgetStatus(fraction: fraction) {
        case .onTrack: return .ink
        case .close: return .amberText
        case .over: return .coralText
        }
    }
}
