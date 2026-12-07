//
//  LeftThisMonthWidget.swift
//  SpendWiseWidgetsExtension
//
//  "Left this month" on the Lock Screen (8.8, free, D21): rectangular and
//  inline. No circular size: Ahmad, 2026-12-07, a shortened amount in a
//  ring didn't read well. Home's figures (3.8): this month's expenses by
//  `monthKey`, `Budget.amount(for:in:)` and `BudgetPace`, shared with the app.
//  Amounts are hidden until the phone is unlocked (`.privacySensitive()`).
//

import SwiftData
import SwiftUI
import WidgetKit

struct LeftThisMonthWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "LeftThisMonthWidget", provider: LeftThisMonthProvider()) { entry in
            LeftThisMonthView(entry: entry)
        }
        .configurationDisplayName("Left This Month")
        .description("What’s left of this month’s budget.")
        .supportedFamilies([.accessoryRectangular, .accessoryInline])
    }
}

struct LeftThisMonthEntry: TimelineEntry {
    let date: Date
    let code: String
    let budget: Decimal
    let spent: Decimal

    var pace: BudgetPace {
        BudgetPace(budget: budget, spent: spent, month: date, now: date, calendar: MonthUtil.gregorian)
    }
}

struct LeftThisMonthProvider: TimelineProvider {
    func placeholder(in context: Context) -> LeftThisMonthEntry {
        LeftThisMonthEntry(date: .now, code: Settings.defaultCurrencyCode, budget: 80000, spent: 52300)
    }

    func getSnapshot(in context: Context, completion: @escaping (LeftThisMonthEntry) -> Void) {
        completion(load() ?? placeholder(in: context))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<LeftThisMonthEntry>) -> Void) {
        let entry = load() ?? placeholder(in: context)
        completion(Timeline(entries: [entry], policy: .after(entry.date.addingTimeInterval(30 * 60))))
    }

    private func load(now: Date = .now) -> LeftThisMonthEntry? {
        guard let container = WidgetModelContainer.shared else { return nil }
        let ctx = ModelContext(container)
        let settings = (try? ctx.fetch(FetchDescriptor<Settings>(sortBy: Settings.oldestFirst)))?.first
        let key = MonthUtil.monthKey(now)
        let expenses = (try? ctx.fetch(FetchDescriptor<Expense>(predicate: #Predicate { $0.monthKey == key }))) ?? []
        return LeftThisMonthEntry(date: now, code: settings?.currencyCode ?? Settings.defaultCurrencyCode,
                                  budget: Budget.amount(for: key, in: ctx),
                                  spent: expenses.reduce(0) { $0 + $1.amount })
    }
}

struct LeftThisMonthView: View {
    let entry: LeftThisMonthEntry
    @Environment(\.widgetFamily) private var family
    @Environment(\.redactionReasons) private var redaction

    var body: some View {
        let pace = entry.pace
        let shown = pace.status == .over ? -pace.left : pace.status == .noBudget ? entry.spent : pace.left
        let amount = Money.format(shown, code: entry.code)
        Group {
            if family == .accessoryInline { inline(pace, amount) } else { rectangular(pace, amount) }
        }
        .containerBackground(for: .widget) {}
        .widgetURL(URL(string: "SpendWise://addExpense"))
    }

    private func rectangular(_ pace: BudgetPace, _ amount: String) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            title(pace)
                .font(.headline)
            Text(verbatim: amount)
                .font(.system(.title3, design: .rounded).weight(.semibold))
                .minimumScaleFactor(0.6)
                .privacySensitive()
            if pace.status == .noBudget {
                Text("No budget set").font(.caption)
            } else {
                Gauge(value: min(max(pace.fraction, 0), 1)) {
                    Text("Budget used")
                }
                .gaugeStyle(.accessoryLinearCapacity)
                .labelsHidden()
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken(pace, amount))
    }

    /// One line, so it can't hide only its amount: locked, it reads the title alone.
    private func inline(_ pace: BudgetPace, _ amount: String) -> some View {
        redaction.contains(.privacy) ? title(pace) : spoken(pace, amount)
    }

    private func title(_ pace: BudgetPace) -> Text {
        switch pace.status {
        case .over: Text("Over budget")
        case .noBudget: Text("Spent this month")
        default: Text("Left this month")
        }
    }

    private func spoken(_ pace: BudgetPace, _ amount: String) -> Text {
        switch pace.status {
        case .over: Text("\(amount) over budget")
        case .noBudget: Text("\(amount) spent this month")
        default: Text("\(amount) left this month")
        }
    }
}
