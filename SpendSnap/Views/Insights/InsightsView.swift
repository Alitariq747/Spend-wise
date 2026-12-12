//
//  InsightsView.swift
//  SpendSnap
//
//  Created by Ahmad Ali Tariq on 30/09/2025.
//

import SwiftUI
import SwiftData

/// The month in cards on the canvas (4.4): income and spending (only with
/// income), spending by category, then the trends by week, by day and the pace.
/// Spending by category is free in any month (D45); the income card and the
/// trends are Pro, and without it one card in their place opens the paywall.
struct InsightsView: View {
    @Environment(\.modelContext) private var ctx
    @Environment(\.addExpense) private var addExpense
    @EnvironmentObject private var storeKit: StoreKitManager
    @Query(sort: Settings.oldestFirst) private var settingsRow: [Settings]

    @State private var selectedMonth: Date = Date()
    /// The earliest month with data, for the month menu.
    @State private var earliestMonth = Date()
    @State private var budgetForMonth: Decimal = 0
    @State private var monthExpenses: [Expense] = []
    /// A sum, not rows, as on Home.
    @State private var incomeThisMonth: Decimal = 0
    /// Money into goals less withdrawals (7.4a), fetched with the income.
    @State private var goalsThisMonth: Decimal = 0
    @State private var showGoPro = false

    private var currencyCode: String {
        settingsRow.first?.currencyCode ?? Settings.defaultCurrencyCode
    }

    var body: some View {
        ScrollView {
            insights
        }
        .background(Color.canvas)
        .task {
            if !storeKit.isEntitlementsLoaded { await storeKit.refreshEntitlements() }
        }
        .sheet(isPresented: $showGoPro) {
            GoProSheet()
                .presentationDetents([.large])
        }
        .onAppear {
            fetchBudget()
            fetchExpenses()
            fetchIncome()
            earliestMonth = ctx.earliestDataMonth()
        }
        // These caches hold objects fetched by hand, so they survive a delete
        // that `@Query` would have swept. Drop them before a body can read one.
        .onReceive(NotificationCenter.default.publisher(for: .spendWiseDidDeleteAllData)) { _ in
            monthExpenses = []
            incomeThisMonth = 0
            goalsThisMonth = 0
            budgetForMonth = 0
            selectedMonth = Date()
            earliestMonth = Date()
        }
        // The empty state's button and the widget's link add over this tab.
        // Any save too: bills logged on foreground (5.8) arrive while this screen shows.
        .onReceive(NotificationCenter.default.publisher(for: .spendWiseDidCloseAddExpense)
            .merge(with: NotificationCenter.default.publisher(for: .spendWiseDataDidChange))) { _ in
            fetchBudget() // it can arrive by sync (12.0d)
            fetchExpenses()
            fetchIncome()
            earliestMonth = ctx.earliestDataMonth()
        }
        .followsCurrentMonth($selectedMonth)
        .onChange(of: selectedMonth) {
            fetchBudget()
            fetchExpenses()
            fetchIncome()
        }
    }

    private var insights: some View {
        VStack(alignment: .leading, spacing: Space.s24) {
            MonthTitleMenu(month: $selectedMonth, earliest: earliestMonth)
            if monthExpenses.isEmpty && incomeThisMonth == 0 {
                EmptyState("No spending in \(MonthTitleMenu.title(selectedMonth)).", systemImage: "chart.pie",
                           actionTitle: "Add expense") { addExpense(selectedMonth) }
            }
            // Pro (D45). `hasPro` is false until entitlements load, so nothing Pro
            // flashes for a free user; buying swaps these in without a relaunch.
            if storeKit.hasPro, incomeThisMonth > 0 {
                VStack(alignment: .leading, spacing: Space.s12) {
                    SectionHeader(title: "Income and spending", size: .large)
                    IncomeSpendingCard(income: incomeThisMonth, spent: monthExpenses.reduce(0) { $0 + $1.amount },
                                       goals: goalsThisMonth, code: currencyCode)
                }
            }
            if !monthExpenses.isEmpty {
                VStack(alignment: .leading, spacing: Space.s12) {
                    SectionHeader(title: "Spending by category", size: .large)
                    SpendingBreakdownCard(expenses: monthExpenses, code: currencyCode)
                }
                if storeKit.hasPro {
                    TrendSections(expenses: monthExpenses, month: selectedMonth, budget: budgetForMonth, code: currencyCode)
                }
            }
            if showsProCard {
                trendsProCard
            }
        }
        .padding()
    }

    /// Once entitlements have loaded, so a Pro user never sees it flash, and only
    /// in a month with something the trends or the income card would show.
    private var showsProCard: Bool {
        storeKit.isEntitlementsLoaded && !storeKit.hasPro && (!monthExpenses.isEmpty || incomeThisMonth > 0)
    }

    /// Without Pro (D45): one card in place of the income card and the trends,
    /// saying what they show, with a button to the paywall.
    private var trendsProCard: some View {
        VStack(alignment: .leading, spacing: Space.s12) {
            SectionHeader(title: "Trends", size: .large)
            VStack(alignment: .leading, spacing: Space.s16) {
                Text("See your spending by week and day, your pace against your budget, and income against spending, with Pro.")
                    .font(.body)
                    .foregroundStyle(Color.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                Button("Get Pro") {
                    Task { await storeKit.requirePro({}, otherwise: { showGoPro = true }) }
                }
                .buttonStyle(.secondary)
            }
            .surfaceStyle()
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

    private func fetchIncome() {
        incomeThisMonth = Income.total(for: MonthUtil.monthKey(selectedMonth), in: ctx)
        goalsThisMonth = GoalContribution.net(forMonth: MonthUtil.monthKey(selectedMonth), in: ctx)
    }
}

#Preview {
    InsightsView()
        .environmentObject(StoreKitManager())
}
