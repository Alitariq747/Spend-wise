//
//  PayoffPlan.swift
//  SpendSnap
//
//  How long a card takes to pay off at a fixed monthly payment (5.13, D20).
//  Foundation only. Month by month: add the month's interest (the yearly rate
//  ÷ 12, rounded as a statement would round it), then take off the payment.
//

import Foundation

enum PayoffPlan {
    /// Past this many payments (50 years) a plan counts as never clearing.
    static let maxPayments = 600

    enum Result: Equatable {
        case nothingOwed
        /// `lastPayment` is the date of the final payment, which is only what was left.
        case paidOff(payments: Int, lastPayment: Date, interest: Decimal)
        /// The payment doesn't exceed a month's interest, or it would take
        /// more than `maxPayments`.
        case never
    }

    /// - Parameters:
    ///   - yearlyRate: a percent, so 36 is 36% a year; 0 for Islamic and 0% cards.
    ///   - firstPayment: the date of the first payment; payment n falls n months
    ///     after it, on the same day (31 falls on the last day of shorter months).
    ///   - fractionDigits: the currency's decimals, to round each month's interest.
    static func plan(owed: Decimal, yearlyRate: Decimal, payment: Decimal, firstPayment: Date,
                     fractionDigits: Int, calendar: Calendar = MonthUtil.gregorian) -> Result {
        guard owed > 0 else { return .nothingOwed }
        let monthlyRate = max(yearlyRate, 0) / 100 / 12
        var balance = owed, interest = Decimal.zero, payments = 0
        while balance > 0 {
            guard payments < maxPayments else { return .never }
            let charge = rounded(balance * monthlyRate, fractionDigits)
            // Interest only falls as the balance does, so this fails on the
            // first month or not at all.
            guard payment > charge else { return .never }
            balance += charge
            balance -= min(payment, balance)
            interest += charge
            payments += 1
        }
        let last = RecurrenceSchedule.occurrence(payments - 1, from: firstPayment, every: .monthly, calendar: calendar)
        return .paidOff(payments: payments, lastPayment: last, interest: interest)
    }

    private static func rounded(_ value: Decimal, _ digits: Int) -> Decimal {
        var value = value, result = Decimal()
        NSDecimalRound(&result, &value, max(digits, 0), .plain)
        return result
    }
}
