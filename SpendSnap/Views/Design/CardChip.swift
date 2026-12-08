//
//  CardChip.swift
//  SpendSnap
//

import SwiftUI

/// A card's colour as a small chip (5.2a), never a full-colour card. Home's
/// "Coming up" uses it too (5.11).
/// The onboarding intro draws one from a colour alone (6.8).
/// Larger in the card form (10.2), at a card's proportions.
struct CardChip: View {
    let color: CardColor
    var width: CGFloat = 36

    init(card: CreditCard) { color = card.color }
    init(color: CardColor, width: CGFloat = 36) { (self.color, self.width) = (color, width) }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: width / 7, style: .continuous)
        shape.fill(color.gradient)
            .overlay(shape.strokeBorder(Color.ink.opacity(0.14), lineWidth: 1))
            .frame(width: width, height: width * 2 / 3)
            .accessibilityHidden(true)
    }
}
