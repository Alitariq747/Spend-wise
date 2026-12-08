//
//  WeeklySpentWidget.swift
//  SpendWiseWidgetsExtension
//
//  Created by Ahmad Ali Tariq on 27/11/2025.
//
//  This week's spending (10.4) against a week's share of the month's budget:
//  the budget ÷ the month's days × 7, decided 2026-12-08.
//

import Foundation
import WidgetKit
import SwiftUI

struct WeekSpentWigetView: View {
    let entry: MonthOverviewEntry

    /// A week's share of the budget, in whole units; 0 with no budget.
    private var weekBudget: Decimal {
        let days = MonthUtil.gregorian.range(of: .day, in: .month, for: entry.date)?.count ?? 30
        var share = entry.budgetAmount / Decimal(days) * 7, whole = Decimal()
        NSDecimalRound(&whole, &share, 0, .plain)
        return max(whole, 0)
    }

    var body: some View {
        let budget = weekBudget
        let code = entry.currencyCode
        VStack(alignment: .leading, spacing: 2) {
            Text("This week")
                .font(.smallLabel)
                .foregroundStyle(Color.inkSecondary)
            Text(verbatim: Money.format(entry.weekSpent, code: code))
                .font(.amount(.title2))
                .foregroundStyle(Color.ink)
                .lineLimit(1)
                .minimumScaleFactor(0.6)
                .widgetAccentable()
            Group {
                if budget <= 0 {
                    Text("spent this week")
                } else if entry.weekSpent > budget {
                    Text("\(Money.format(entry.weekSpent - budget, code: code)) over").foregroundStyle(Color.coralText)
                } else {
                    Text("of \(Money.format(budget, code: code))")
                }
            }
            .font(.footnote)
            .foregroundStyle(Color.inkSecondary)
            .lineLimit(1)
            Spacer(minLength: Space.s8)
            if budget > 0 {
                ProgressBar(fraction: NSDecimalNumber(decimal: entry.weekSpent / budget).doubleValue, insideSurface: true)
                    .accessibilityLabel(Text("Week's budget used"))
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge) // a widget never grows
        .containerBackground(Color.surface, for: .widget)
    }
}

struct WeeklySpentWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "WeeklySpentWidget", provider: MonthOverviewProvider()) { entry in
            WeekSpentWigetView(entry: entry)
        }
        .configurationDisplayName("Weekly Spending")
        .description("Shows how much you spent this week")
        .supportedFamilies([.systemSmall])
    }
}

#Preview(as: .systemSmall) {
    WeeklySpentWidget()
} timeline: {
    MonthOverviewEntry(date: .now, currencyCode: "PKR", budgetAmount: 80000, spent: 52300, weekSpent: 12000)
    MonthOverviewEntry(date: .now, currencyCode: "PKR", budgetAmount: 80000, spent: 52300, weekSpent: 21000)
    MonthOverviewEntry(date: .now, currencyCode: "PKR", budgetAmount: 0, spent: 52300, weekSpent: 12000)
}
