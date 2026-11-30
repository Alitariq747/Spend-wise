//
//  CategorySymbol.swift
//  SpendSnap
//

import SwiftUI

/// A category's symbol in its tone (D40): the symbol in the tone's ink on a
/// circle in its tint. A fixed size at every text size, like the ring's symbol;
/// hidden from VoiceOver, because the category's name sits beside it.
struct CategorySymbol: View {
    let systemImage: String
    let tone: TonePair
    var size: CGFloat = 40

    var body: some View {
        Image(systemName: systemImage)
            .font(.system(size: size * 0.475, weight: .medium))
            .foregroundStyle(tone.ink)
            .frame(width: size, height: size)
            .background(tone.tint, in: Circle())
            .accessibilityHidden(true)
    }
}

extension CategorySymbol {
    init(_ category: CategoryEntity, size: CGFloat = 40) {
        self.init(systemImage: category.displaySymbol, tone: category.displayTone.pair, size: size)
    }
}
