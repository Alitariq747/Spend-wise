//
//  AmountEntry.swift
//  SpendSnap
//
//  The expense keypad's typing rules (D41). Foundation only, so a scratch
//  harness can compile it with AmountParser.swift.
//

import Foundation

/// The typed text is kept as it is shown: the locale's digits and decimal
/// mark, ungrouped. `AmountParser.parse` reads it and `AmountParser.editString`
/// writes it, so an edit carries on from the saved amount.
enum AmountEntry {
    enum Key: Hashable { case digit(Int), decimal, delete }

    static let maxWholeDigits = 9

    /// The locale's digits 0–9 (Arabic-Indic in Arabic) and its decimal mark.
    static func glyphs(locale: Locale = .current) -> (digits: [String], mark: String) {
        let formatter = NumberFormatter()
        formatter.locale = locale
        let digits = (0...9).map { formatter.string(from: $0 as NSNumber) ?? "\($0)" }
        return (digits, formatter.decimalSeparator ?? ".")
    }

    /// Decimal places `Money` shows for a currency: at least 2, 3 for KWD.
    static func maxDecimals(code: String) -> Int {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.currencyCode = code
        return max(formatter.maximumFractionDigits, 2)
    }

    /// `text` after pressing `key`, or unchanged when the key would break a
    /// rule: one decimal mark, `decimals` places after it, no leading zero,
    /// `maxWholeDigits` before it.
    static func press(_ key: Key, on text: String, decimals: Int, locale: Locale = .current) -> String {
        let (digits, mark) = glyphs(locale: locale)
        let parts = text.components(separatedBy: mark)
        switch key {
        case .delete:
            return String(text.dropLast())
        case .decimal:
            guard parts.count == 1, decimals > 0 else { return text }
            return (text.isEmpty ? digits[0] : text) + mark
        case .digit(let n):
            if parts.count > 1 { return parts[1].count < decimals ? text + digits[n] : text }
            if text == digits[0] { return digits[n] }
            return text.count < maxWholeDigits ? text + digits[n] : text
        }
    }

    /// For the display only: the whole part grouped as the locale groups it
    /// (`125,000`, `125.000`), the decimal part as typed.
    static func grouped(_ text: String, locale: Locale = .current) -> String {
        let mark = glyphs(locale: locale).mark
        guard let whole = text.components(separatedBy: mark).first,
              let value = AmountParser.parse(whole, locale: locale) else { return text }
        let formatter = NumberFormatter()
        formatter.locale = locale
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        let grouped = formatter.string(from: value as NSDecimalNumber) ?? whole
        return grouped + text.dropFirst(whole.count)
    }
}
