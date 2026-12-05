//
//  PlanSavings.swift
//  SpendSnap
//
//  The Yearly plan's badge on the paywall (6.2): its price per month and what
//  it saves against twelve months of Monthly, from the live store prices.
//  Foundation only.
//

import Foundation

enum PlanSavings {
    struct Badge: Equatable {
        /// Yearly ÷ 12, unrounded: the store's price format rounds it when shown.
        let perMonth: Decimal
        /// Whole percent saved, rounded down so the badge never overstates it.
        let percent: Int
    }

    /// Nil when a price is missing or Yearly saves less than 1%.
    static func yearly(monthly: Decimal?, yearly: Decimal?) -> Badge? {
        guard let monthly, let yearly, monthly > 0, yearly > 0 else { return nil }
        let twelveMonths = monthly * 12
        guard yearly < twelveMonths else { return nil }
        var saved = (twelveMonths - yearly) / twelveMonths * 100
        var whole = Decimal()
        NSDecimalRound(&whole, &saved, 0, .down)
        let percent = NSDecimalNumber(decimal: whole).intValue
        guard percent >= 1 else { return nil }
        return Badge(perMonth: yearly / 12, percent: percent)
    }
}
