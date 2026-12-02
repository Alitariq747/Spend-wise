import Foundation

/// What Insights says about a month's money in against its money out (4.4b).
/// Foundation only.
enum IncomeSummary: Equatable {
    /// The share of income not spent, rounded down, so it reads 100 only when
    /// nothing was spent. 0 means under 1%.
    case kept(percent: Int)
    case overspent(by: Decimal)
    case even

    /// `nil` for a month with no income, which shows no card.
    init?(income: Decimal, spent: Decimal) {
        guard income > 0 else { return nil }
        if spent == income {
            self = .even
        } else if spent > income {
            self = .overspent(by: spent - income)
        } else {
            var exact = (income - spent) * 100 / income
            var whole = Decimal()
            NSDecimalRound(&whole, &exact, 0, .down)
            self = .kept(percent: NSDecimalNumber(decimal: whole).intValue)
        }
    }
}
