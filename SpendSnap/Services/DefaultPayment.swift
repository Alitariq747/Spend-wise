//
//  DefaultPayment.swift
//  SpendSnap
//
//  The payment a new expense starts on (6.7): Cash or one card, chosen in
//  Settings. The expense and bill forms read it here, and so will Siri (8.4).
//

import Foundation

extension Settings {
    /// The card only while a card with the stored `stableID` still exists, so a
    /// card deleted here or on another device falls back to Cash with nothing written.
    func defaultPayment(from cards: [CreditCard]) -> (method: PaymentMethod, card: CreditCard?) {
        guard PaymentMethod(rawValue: defaultPaymentMethodRaw) == .card, let id = defaultCardID,
              let card = cards.first(where: { $0.stableID == id }) else { return (.cash, nil) }
        return (.card, card)
    }
}
