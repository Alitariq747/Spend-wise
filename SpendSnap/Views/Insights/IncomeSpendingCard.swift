import SwiftUI

/// Money in against money out for the month (4.4b): Home's Income · Spent ·
/// Net row, so the two always agree, then both as bars on one scale and one
/// sentence, never coloured (D38). Insights shows it only for a month with income.
/// A second sentence says what went into goals (7.4a), which no total counts.
struct IncomeSpendingCard: View {
    let income: Decimal
    let spent: Decimal
    /// Money into goals this month less withdrawals.
    var goals: Decimal = 0
    let code: String

    var body: some View {
        VStack(alignment: .leading, spacing: Space.s16) {
            HomeMoneyFlow(income: income, spent: spent, code: code, topRule: false)
            // The row above reads the same amounts, so VoiceOver skips the bars.
            VStack(spacing: Space.s8) {
                bar(income, tint: .juniper)
                bar(spent, tint: .ink)
            }
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: Space.s4) {
                if let summary = IncomeSummary(income: income, spent: spent) { sentence(summary) }
                if goals > 0 {
                    Text("You've put \(Money.format(goals, code: code)) into your goals.")
                } else if goals < 0 {
                    Text("You've taken \(Money.format(-goals, code: code)) out of your goals.")
                }
            }
            .font(.subheadline)
            .foregroundStyle(Color.inkSecondary)
            .fixedSize(horizontal: false, vertical: true)
        }
        .surfaceStyle()
    }

    /// The larger amount fills the track; a small one still shows as a dot.
    private func bar(_ amount: Decimal, tint: Color) -> some View {
        let top = max(income, spent)
        let fraction = top > 0 ? NSDecimalNumber(decimal: amount / top).doubleValue : 0
        return Capsule().fill(Color.hairline)
            .frame(height: 6)
            .overlay(alignment: .leading) {
                GeometryReader { geo in
                    Capsule().fill(tint)
                        .frame(width: amount > 0 ? max(6, geo.size.width * fraction) : 0)
                }
            }
    }

    private func sentence(_ summary: IncomeSummary) -> Text {
        switch summary {
        case .kept(let percent):
            Text("You've kept \(SpendingBreakdownCard.percentText(percent)) of your income.")
        case .overspent(let by):
            Text("You've spent \(Money.format(by, code: code)) more than came in.")
        case .even:
            Text("You've spent exactly what came in.")
        }
    }
}
