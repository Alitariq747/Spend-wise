//
//  CategoryTile.swift
//  SpendSnap
//

import SwiftUI

/// A category to pick (D40, Appendix D): its symbol on a 58-point tile in its
/// tone, the name under it. Selected, the tile fills with the tone's ink and
/// the symbol turns canvas (white was too faint on the light dark-mode inks).
/// The same size at every text size, with the large content viewer, like the
/// keypad, so a row of them fits above it.
struct CategoryTile: View {
    let category: CategoryEntity
    let selected: Bool
    let action: () -> Void

    var body: some View {
        let tone = category.displayTone.pair
        Button(action: action) {
            VStack(spacing: 6) {
                Image(systemName: category.displaySymbol)
                    .font(.system(size: 24, weight: .medium))
                    .foregroundStyle(selected ? Color.canvas : tone.ink)
                    .frame(width: 58, height: 58)
                    .background(selected ? tone.ink : tone.tint, in: .controlRect)
                Text(category.name)
                    .font(.caption.weight(selected ? .semibold : .regular))
                    .foregroundStyle(selected ? Color.ink : .inkSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            }
            .frame(width: 66)
            .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(category.name)
        .accessibilityAddTraits(selected ? [.isButton, .isSelected] : .isButton)
        .accessibilityShowsLargeContentViewer {
            Label(category.name, systemImage: category.displaySymbol)
        }
    }
}
