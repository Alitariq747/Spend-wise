//
//  Money.swift
//  SpendSnap
//
//  The one way an amount becomes display text. Foundation only, so the
//  widgets can share it and a scratch harness can compile it on its own.
//

import Foundation

enum Money {

    /// Set by the app to hide amounts (7.2a); the widgets leave it, so they
    /// always show them.
    static var isHidden: () -> Bool = { false }
    /// What a hidden amount shows: no digits and no symbol.
    static let hiddenText = "•••"

    /// An amount as the user's locale writes money, with the app's own symbol
    /// for `code` (`Rs`, not `PKR`): grouping, decimal mark, numerals and the
    /// symbol's position all follow the locale. Whole amounts drop the
    /// decimals (`₨1,250`); others show at least two (`$12.50`, `₨0.50`,
    /// `¥1,250.50`), or three for three-decimal currencies (`KD 1.250`).
    /// `hideable: false` is for amounts that show while hidden: the one being
    /// typed, and notifications, which like widgets are left alone (D42).
    static func format(_ amount: Decimal, code: String, locale: Locale = .current, hideable: Bool = true) -> String {
        if hideable, isHidden() { return hiddenText }
        let formatter = formatter(code: code, locale: locale, whole: isWhole(amount))
        return formatter.string(from: amount as NSDecimalNumber) ?? "\(amount)"
    }

    /// Money in, with a plus sign where the locale puts its minus
    /// ("+Rs150,000", "+150.000 Rs"), with the same direction marks, so the
    /// sign comes first in Arabic too (11.3; it was a "+" glued on the left).
    static func signed(_ amount: Decimal, code: String, locale: Locale = .current, hideable: Bool = true) -> String {
        if hideable, isHidden() { return hiddenText } // no "+" either (7.2a)
        let formatter = formatter(code: code, locale: locale, whole: isWhole(amount), signed: true)
        return formatter.string(from: amount as NSDecimalNumber) ?? "+\(amount)"
    }

    /// Whether the locale writes the symbol before the number ("Rs 44",
    /// "$44") or after it ("44 €" in German, "44 Rs" in Arabic, which reads
    /// right to left), for a layout that places the symbol itself (11.3).
    static func symbolFirst(code: String, locale: Locale = .current) -> Bool {
        let text = format(1, code: code, locale: locale, hideable: false)
        guard let symbol = text.range(of: CurrencyUtil.symbol(for: code)),
              let digit = text.firstIndex(where: \.isNumber) else { return true }
        return symbol.lowerBound < digit
    }

    private static func isWhole(_ amount: Decimal) -> Bool {
        var value = amount
        var rounded = Decimal()
        NSDecimalRound(&rounded, &value, 0, .plain)
        return rounded == amount
    }

    private static var cache: [String: NumberFormatter] = [:]
    private static let lock = NSLock()

    /// Formatters are costly to build, so one is kept per currency, locale
    /// and whole/fractional. Each is configured once and never changed after,
    /// so a cached one is safe to use from any thread.
    private static func formatter(code: String, locale: Locale, whole: Bool, signed: Bool = false) -> NumberFormatter {
        let key = "\(code)|\(locale.identifier)|\(whole)|\(signed)"
        lock.lock()
        defer { lock.unlock() }
        if let cached = cache[key] { return cached }

        let formatter = NumberFormatter()
        formatter.locale = locale
        formatter.numberStyle = .currency
        formatter.currencyCode = code
        // Arabic text around a Latin symbol with a sign in it reorders the
        // symbol itself ("E£" showed as "£E"), so in a right-to-left
        // language it is kept as one left-to-right run (11.3).
        let symbol = CurrencyUtil.symbol(for: code)
        formatter.currencySymbol = locale.language.characterDirection == .rightToLeft ? "\u{2066}\(symbol)\u{2069}" : symbol
        formatter.roundingMode = .halfUp
        // At least 2 decimals for a fractional amount, even for currencies
        // the system writes without (PKR, JPY): a typed 12.5 must not show
        // as 13. Three-decimal currencies (KWD) keep their 3.
        let digits = whole ? 0 : max(formatter.maximumFractionDigits, 2)
        formatter.minimumFractionDigits = digits
        formatter.maximumFractionDigits = digits
        if signed {
            formatter.positivePrefix = formatter.negativePrefix.replacingOccurrences(of: formatter.minusSign, with: formatter.plusSign)
            formatter.positiveSuffix = formatter.negativeSuffix.replacingOccurrences(of: formatter.minusSign, with: formatter.plusSign)
        }
        cache[key] = formatter
        return formatter
    }
}
