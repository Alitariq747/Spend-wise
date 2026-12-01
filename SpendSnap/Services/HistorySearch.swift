//
//  HistorySearch.swift
//  SpendSnap
//
//  What History's search matches (3.11). Foundation only, so a scratch
//  harness can compile it on its own.
//

import Foundation

enum HistorySearch {

    /// Whether an expense matches what was typed: the merchant or the category
    /// name contains it (ignoring case and accents), or it reads as an amount
    /// that matches. An empty query matches nothing; History shows the month then.
    static func matches(_ query: String, merchant: String, category: String?,
                        amount: Decimal, locale: Locale = .current) -> Bool {
        let q = query.trimmingCharacters(in: .whitespaces)
        guard !q.isEmpty else { return false }
        if merchant.localizedStandardContains(q) { return true }
        if let category, category.localizedStandardContains(q) { return true }
        return amountMatches(q, amount: amount, locale: locale)
    }

    /// A whole number matches on the whole part ("12" finds 12 and 12.50, not
    /// 120); a number with a fraction must match exactly ("12.5" finds 12.50).
    /// Text with letters in it is never read as an amount, since `AmountParser`
    /// drops letters and "Store 12" would otherwise find every 12.
    static func amountMatches(_ query: String, amount: Decimal, locale: Locale = .current) -> Bool {
        guard !query.contains(where: \.isLetter),
              let typed = AmountParser.parse(query, locale: locale) else { return false }
        if typed == wholePart(typed) {
            return wholePart(amount) == typed
        }
        return amount == typed
    }

    private static func wholePart(_ value: Decimal) -> Decimal {
        var v = value, out = Decimal()
        NSDecimalRound(&out, &v, 0, .down)
        return out
    }
}
