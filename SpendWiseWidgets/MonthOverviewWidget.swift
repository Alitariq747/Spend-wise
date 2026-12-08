//
//  MonthOverviewWidget.swift
//  SpendWiseWidgetsExtension
//
//  Created by Ahmad Ali Tariq on 26/11/2025.
//
//  Home's headline in small (10.4): what's left and the days left, the
//  budget bar with the even-pace mark, and a + to log. Figures from `BudgetPace`, as Home.
//

import Foundation
import WidgetKit
import SwiftUI
import SwiftData

struct MonthOverviewEntry: TimelineEntry {
    let date: Date
    /// ISO code (`PKR`), formatted with `Money.format`.
    let currencyCode: String
    let budgetAmount: Decimal
    let spent: Decimal
    /// This calendar week's spending within this month, as Home's This week.
    let weekSpent: Decimal

    var pace: BudgetPace {
        BudgetPace(budget: budgetAmount, spent: spent, month: date, now: date, calendar: MonthUtil.gregorian)
    }
}

struct MonthOverviewWidgetView: View {
    let entry: MonthOverviewEntry
    @Environment(\.widgetRenderingMode) private var renderingMode
    private let addExpenseURL = URL(string: "SpendWise://addExpense")

    var body: some View {
        let pace = entry.pace
        // At the larger text sizes the sentence gives way; the bar and caption
        // still say how it's going.
        ViewThatFits(in: .vertical) {
            layout(pace, sentence: true)
            layout(pace, sentence: false)
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge) // a widget never grows
        .containerBackground(Color.surface, for: .widget)
        .widgetURL(addExpenseURL)
    }

    private func layout(_ pace: BudgetPace, sentence showsSentence: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .top, spacing: Space.s8) {
                VStack(alignment: .leading, spacing: 2) {
                    if showsSentence {
                        sentence(pace)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(Color.ink)
                    }
                    Text(verbatim: Money.format(shown(pace), code: entry.currencyCode))
                        .font(.amount(.title2))
                        .foregroundStyle(pace.status == .over ? Color.coralText : .ink)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .widgetAccentable()
                    // The days left give way when the line is too narrow.
                    ViewThatFits(in: .horizontal) {
                        if pace.status != .noBudget { caption(pace) + Text(verbatim: String(localized: "shown.separator", defaultValue: " · ", comment: "Joins two facts, as in left of Rs80,000 · 9 days left. In Arabic, · looks like the zero ٠, so use another mark.")) + daysLine(pace) }
                        caption(pace)
                    }
                    .font(.footnote)
                    .foregroundStyle(Color.inkSecondary)
                    .lineLimit(1)
                }
                Spacer(minLength: 0)
                if let addExpenseURL {
                    Link(destination: addExpenseURL) { addButton }
                }
            }
            Spacer(minLength: Space.s8)
            if pace.status != .noBudget {
                ProgressBar(fraction: pace.fraction, pace: pace.pace, insideSurface: true)
                    .accessibilityLabel(Text("Budget used"))
            }
        }
    }

    private func shown(_ pace: BudgetPace) -> Decimal {
        pace.status == .over ? -pace.left : pace.status == .noBudget ? entry.spent : pace.left
    }

    private func sentence(_ pace: BudgetPace) -> Text {
        switch pace.status {
        case .onTrack: Text("You're on track.")
        case .fast: Text("You're spending a little fast.")
        case .over: Text("You've gone over this month.")
        case .noBudget: Text("No budget set.")
        }
    }

    private func caption(_ pace: BudgetPace) -> Text {
        let total = Money.format(entry.budgetAmount, code: entry.currencyCode)
        switch pace.status {
        case .over: return Text("over your \(total) budget")
        case .noBudget: return Text("spent this month")
        default: return Text("left of \(total)")
        }
    }

    /// "Last day" avoids "1 days".
    private func daysLine(_ pace: BudgetPace) -> Text {
        pace.daysLeft <= 1 ? Text("Last day of the month") : Text("\(pace.daysLeft) days left")
    }

    @ViewBuilder private var addButton: some View {
        if renderingMode == .fullColor {
            Image(systemName: "plus")
                .font(.body.weight(.semibold))
                .foregroundStyle(Color.canvas)
                .frame(width: 36, height: 36)
                .background(Color.ink, in: Circle()) // as the app's `FloatingAddButton`
                .accessibilityLabel(Text("Add expense"))
        } else {
            // Tinted: one colour, so the plus is cut out of the circle.
            Image(systemName: "plus.circle.fill")
                .resizable()
                .frame(width: 36, height: 36)
                .widgetAccentable()
                .accessibilityLabel(Text("Add expense"))
        }
    }
}

struct MonthOverviewProvider: TimelineProvider {
    func placeholder(in context: Context) -> MonthOverviewEntry {
        MonthOverviewEntry(date: .now, currencyCode: Settings.defaultCurrencyCode,
                           budgetAmount: 80000, spent: 52300, weekSpent: 12000)
    }

    func getSnapshot(in context: Context, completion: @escaping (MonthOverviewEntry) -> Void) {
        completion(loadEntryForCurrentMonth() ?? placeholder(in: context))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<MonthOverviewEntry>) -> Void) {
        let entry = loadEntryForCurrentMonth() ?? placeholder(in: context)
        completion(Timeline(entries: [entry], policy: .after(entry.date.addingTimeInterval(30 * 60))))
    }

    private func loadEntryForCurrentMonth() -> MonthOverviewEntry? {
        guard let container = WidgetModelContainer.shared else { return nil }
        let context = ModelContext(container)
        let now = Date()
        let monthKey = MonthUtil.monthKey(now)
        let settings = (try? context.fetch(FetchDescriptor<Settings>(sortBy: Settings.oldestFirst)))?.first
        let expenses = (try? context.fetch(FetchDescriptor<Expense>(predicate: #Predicate { $0.monthKey == monthKey }))) ?? []
        // Home's This week: the calendar week, within this month's expenses.
        let week = Calendar.current.dateInterval(of: .weekOfYear, for: now)
        return MonthOverviewEntry(
            date: now,
            currencyCode: settings?.currencyCode ?? Settings.defaultCurrencyCode,
            budgetAmount: Budget.amount(for: monthKey, in: context), // D26
            spent: expenses.reduce(0) { $0 + $1.amount },
            weekSpent: expenses.filter { week?.contains($0.date) == true }.reduce(0) { $0 + $1.amount }
        )
    }
}

#Preview(as: .systemMedium) {
    MonthOverviewWidget()
} timeline: {
    MonthOverviewEntry(date: .now, currencyCode: "PKR", budgetAmount: 80000, spent: 52300, weekSpent: 12000)
    MonthOverviewEntry(date: .now, currencyCode: "PKR", budgetAmount: 80000, spent: 84500, weekSpent: 12000)
    MonthOverviewEntry(date: .now, currencyCode: "PKR", budgetAmount: 0, spent: 52300, weekSpent: 12000)
}
