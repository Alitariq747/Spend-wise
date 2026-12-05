import SwiftUI
import Charts

/// Insights' trends on the kit (4.4c): by week, by day, and the spending pace.
/// Only week ranges and the pace line take status colours (D38).
struct TrendSections: View {
    let expenses: [Expense]
    let month: Date
    let budget: Decimal
    let code: String

    var body: some View {
        let cal = MonthUtil.gregorian
        let daily = MonthTrends.daily(expenses.map { ($0.date, $0.amount) }, month: month, calendar: cal)
        let soFar = MonthTrends.daysSoFar(month: month, now: Date(), calendar: cal)
        section("By week") { WeekRows(spans: MonthTrends.spans(daily: daily, budget: budget), code: code) }
        section("By day") {
            DayBars(daily: Array(daily.prefix(soFar)), days: daily.count,
                    share: daily.isEmpty ? 0 : budget / Decimal(daily.count), code: code)
        }
        if budget > 0 {
            section("Spending pace") {
                PaceLine(running: MonthTrends.running(Array(daily.prefix(soFar))), days: daily.count, budget: budget, code: code)
            }
        }
    }

    private func section(_ title: LocalizedStringKey, @ViewBuilder _ card: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: Space.s12) {
            SectionHeader(title: title, size: .large)
            card().surfaceStyle()
        }
    }
}

/// One row per range; bars only with a budget, against the range's fair share.
private struct WeekRows: View {
    let spans: [MonthTrends.Span]
    let code: String
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(spacing: Space.s16) {
            ForEach(spans, id: \.days) { span in
                let fraction = span.target > 0 ? double(span.spent / span.target) : nil
                VStack(alignment: .leading, spacing: Space.s8) {
                    let stacked = typeSize.isAccessibilitySize, layout = AnyLayout.rowOrColumn(stacked, spacing: Space.s8)
                    layout {
                        Text("\(span.days.lowerBound)–\(span.days.upperBound)").font(.subheadline).foregroundStyle(Color.inkSecondary)
                        if !stacked { Spacer(minLength: Space.s8) }
                        MoneyText(span.spent, code: code).font(.amount(.body)).foregroundStyle(Color.ink).lineLimit(1).minimumScaleFactor(0.6)
                    }
                    if let fraction { ProgressBar(fraction: fraction, size: .row, insideSurface: true) }
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text("Days \(span.days.lowerBound) to \(span.days.upperBound), \(Money.format(span.spent, code: code))"))
                .accessibilityValue(fraction.map { BudgetStatus.accessibilityValue($0) } ?? Text(verbatim: ""))
            }
        }
    }
}

/// Ink bars, one per day so far; the daily share of the budget as a dashed line.
private struct DayBars: View {
    let daily: [Decimal], days: Int, share: Decimal, code: String

    var body: some View {
        Chart {
            ForEach(Array(daily.enumerated()), id: \.offset) { i, amount in
                BarMark(x: .value("Day", i + 1), y: .value("Spent", double(amount)), width: .fixed(6))
                    .foregroundStyle(Color.ink)
                    .cornerRadius(2)
                    .accessibilityLabel(Text("Day \(i + 1)"))
                    .accessibilityValue(Text(verbatim: Money.format(amount, code: code)))
            }
            if share > 0 {
                RuleMark(y: .value("Daily share", double(share)))
                    .foregroundStyle(Color.inkTertiary)
                    .lineStyle(StrokeStyle(lineWidth: 1, dash: [4, 3]))
                    .accessibilityLabel(Text("Daily share of your budget"))
                    .accessibilityValue(Text(verbatim: Money.format(share, code: code)))
            }
        }
        .chartXScale(domain: 0.5...(Double(days) + 0.5))
        .trendAxes()
        .frame(height: 180)
    }
}

/// Spent so far against an even pace from nothing to the budget; the line
/// takes the month's status colour, as Home's bar does.
private struct PaceLine: View {
    let running: [Decimal], days: Int, budget: Decimal, code: String
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let colour = BudgetStatus(fraction: double((running.last ?? 0) / budget)).fill(onTrack: .ink)
        VStack(alignment: .leading, spacing: Space.s12) {
            Chart {
                ForEach([0, days], id: \.self) { day in
                    LineMark(x: .value("Day", day), y: .value("Spent", double(budget) * Double(day) / Double(max(days, 1))), series: .value("Line", "pace"))
                        .foregroundStyle(Color.inkTertiary)
                        .lineStyle(StrokeStyle(lineWidth: 1.5, dash: [4, 4]))
                }
                .accessibilityHidden(true)
                ForEach(Array(([0] + running).enumerated()), id: \.offset) { day, total in
                    LineMark(x: .value("Day", day), y: .value("Spent", double(total)), series: .value("Line", "spent"))
                        .foregroundStyle(colour)
                        .lineStyle(StrokeStyle(lineWidth: 2.5, lineCap: .round, lineJoin: .round))
                        .accessibilityHidden(day == 0)
                        .accessibilityLabel(Text("Day \(day)"))
                        .accessibilityValue(Text(verbatim: Money.format(total, code: code)))
                }
            }
            .chartXScale(domain: 0...days)
            .trendAxes()
            .frame(height: 180)
            let key = AnyLayout.rowOrColumn(typeSize.isAccessibilitySize, spacing: Space.s16, alignment: .center)
            key {
                Label { Text("Spent so far") } icon: { Capsule().fill(colour).frame(width: 16, height: 3) }
                Label { Text("Even pace") } icon: {
                    Path { $0.move(to: CGPoint(x: 0, y: 1)); $0.addLine(to: CGPoint(x: 16, y: 1)) }
                        .stroke(Color.inkTertiary, style: StrokeStyle(lineWidth: 1.5, dash: [4, 4])).frame(width: 16, height: 2)
                }
            }
            .font(.footnote).foregroundStyle(Color.inkSecondary)
            .accessibilityElement(children: .combine)
        }
    }
}

private extension View {
    /// Days 1, 8, 15, 22 (where the week ranges start; 29 is cut off in a 30-day month); short amounts ("10K")
    /// trailing, in the locale's digits; hairline grid. Axis text stops at the largest standard size: the chart can't grow.
    func trendAxes() -> some View {
        let hidden = AmountPrivacy.shared.hidden // read while drawing, so the chart follows the eye (7.2a)
        return chartXAxis { AxisMarks(values: [1, 8, 15, 22]) { AxisValueLabel().font(.caption2).foregroundStyle(Color.inkSecondary) } }
        .chartYAxis {
            AxisMarks(position: .trailing) { value in
                AxisGridLine().foregroundStyle(Color.hairline)
                AxisValueLabel { if !hidden, let amount = value.as(Double.self) { Text(amount, format: .number.notation(.compactName)) } }
                .font(.caption2).foregroundStyle(Color.inkSecondary)
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
    }
}

private func double(_ value: Decimal) -> Double { NSDecimalNumber(decimal: value).doubleValue }
