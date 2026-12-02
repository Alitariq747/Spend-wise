//
//  CreditCardList.swift
//  SpendSnap
//
//  Created by Ahmad Ali Tariq on 03/11/2025.
//

import SwiftUI

/// The card tiles, keyed by each card's own identity, so two cards with the
/// same name both show.
struct CreditCardList: View {
    let creditCards: [CreditCard]
    let onSelect: (CreditCard) -> Void

    var body: some View {
        VStack(spacing: Space.s12) {
            ForEach(creditCards) { card in
                CCView(card: card) { onSelect(card) }
            }
        }
    }
}
