//
//  SubscriptionTotals.swift
//  SpendSnap
//
//  What subscriptions cost a month and a year (5.12). Foundation only. The
//  yearly total is exact, and the monthly one is it ÷ 12, rounded only when
//  shown, so 12 months always make the year.
//

import Foundation

enum SubscriptionTotals {
    static func timesPerYear(_ frequency: RecurringFrequency) -> Int {
        switch frequency {
        case .weekly: 52
        case .biweekly: 26
        case .monthly: 12
        case .yearly: 1
        }
    }

    static func yearly(_ items: [(amount: Decimal, frequency: RecurringFrequency)]) -> Decimal {
        items.reduce(Decimal.zero) { $0 + $1.amount * Decimal(timesPerYear($1.frequency)) }
    }

    static func monthly(_ items: [(amount: Decimal, frequency: RecurringFrequency)]) -> Decimal {
        yearly(items) / 12
    }
}
