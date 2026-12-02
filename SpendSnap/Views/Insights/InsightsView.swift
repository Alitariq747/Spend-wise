//
//  InsightsView.swift
//  SpendSnap
//
//  Created by Ahmad Ali Tariq on 30/09/2025.
//

import SwiftUI
import SwiftData

/// The month in cards on the canvas (4.4): spending by category, then the
/// trends, which move onto the kit in 4.4c.
struct InsightsView: View {
    @Environment(\.modelContext) private var ctx
    @Environment(\.addExpense) private var addExpense
    @Query(sort: Settings.oldestFirst) private var settingsRow: [Settings]

    @State private var selectedMonth: Date = Date()
    /// The earliest month with data, for the month menu.
    @State private var earliestMonth = Date()
    @State private var budgetForMonth: Decimal = 0
    @State private var monthExpenses: [Expense] = []

    private var currencyCode: String {
        settingsRow.first?.currencyCode ?? Settings.defaultCurrencyCode
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.s24) {
                MonthTitleMenu(month: $selectedMonth, earliest: earliestMonth)
                if monthExpenses.isEmpty {
                    EmptyState("No spending in \(MonthTitleMenu.title(selectedMonth)).", systemImage: "chart.pie",
                               actionTitle: "Add expense") { addExpense(selectedMonth) }
                } else {
                    VStack(alignment: .leading, spacing: Space.s12) {
                        SectionHeader(title: "Spending by category", size: .large)
                        SpendingBreakdownCard(expenses: monthExpenses, code: currencyCode)
                    }
                    TrendsView(selectedMonth: $selectedMonth, expenses: monthExpenses, budget: budgetForMonth)
                }
            }
            .padding()
        }
        .background(Color.canvas)
        .onAppear {
            fetchBudget()
            fetchExpenses()
            earliestMonth = ctx.earliestDataMonth()
        }
        // These caches hold objects fetched by hand, so they survive a delete
        // that `@Query` would have swept. Drop them before a body can read one.
        .onReceive(NotificationCenter.default.publisher(for: .spendWiseDidDeleteAllData)) { _ in
            monthExpenses = []
            budgetForMonth = 0
            selectedMonth = Date()
            earliestMonth = Date()
        }
        // The empty state's button and the widget's link add over this tab.
        .onReceive(NotificationCenter.default.publisher(for: .spendWiseDidCloseAddExpense)) { _ in
            fetchExpenses()
            earliestMonth = ctx.earliestDataMonth()
        }
        .onChange(of: selectedMonth) {
            fetchBudget()
            fetchExpenses()
        }
    }

    private func fetchBudget() {
        budgetForMonth = Budget.amount(for: MonthUtil.monthKey(selectedMonth), in: ctx)
    }

    private func fetchExpenses() {
        let key = MonthUtil.monthKey(selectedMonth)
        var desc = FetchDescriptor<Expense>(predicate: #Predicate { $0.monthKey == key })
        desc.sortBy = [.init(\.date, order: .reverse)]
        monthExpenses = (try? ctx.fetch(desc)) ?? []
    }
}

#Preview {
    InsightsView()
}
