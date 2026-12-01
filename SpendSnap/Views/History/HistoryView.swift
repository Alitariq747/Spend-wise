//
//  HistoryView.swift
//  SpendSnap
//
//  Created by Ahmad Ali Tariq on 30/09/2025.
//

import SwiftUI
import SwiftData

/// The month's expenses as days, newest first, each with its total (3.10),
/// and a search over every month (3.11).
struct HistoryView: View {
    @Environment(\.modelContext) private var ctx
    @Environment(\.addExpense) private var addExpense
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: Settings.oldestFirst) private var settingsRow: [Settings]

    private var currencyCode: String {
        settingsRow.first?.currencyCode ?? Settings.defaultCurrencyCode
    }

    @State private var selectedMonth = Date()
    /// The earliest month with an expense or a budget, for the month menu.
    @State private var earliestMonth = Date()
    @State private var monthExpenses: [Expense] = []
    @State private var selectedExpense: Expense? = nil
    @State private var isSearching = false
    @State private var searchText = ""
    /// Every expense, newest first, loaded while the search is open.
    @State private var allExpenses: [Expense] = []

    /// The month's expenses by day on the Gregorian calendar, so a day never
    /// straddles two `monthKey`s; newest day first, newest first within it.
    private var days: [(day: Date, expenses: [Expense])] {
        let cal = MonthUtil.gregorian
        let grouped = Dictionary(grouping: monthExpenses) { cal.startOfDay(for: $0.date) }
        return grouped.keys.sorted(by: >).map { ($0, grouped[$0] ?? []) }
    }

    private var query: String { searchText.trimmingCharacters(in: .whitespaces) }
    /// Results replace the month only once something is typed.
    private var showsResults: Bool { isSearching && !query.isEmpty }

    /// The matches from every month, by month, newest first.
    private var resultMonths: [(month: Date, expenses: [Expense])] {
        let matches = allExpenses.filter {
            HistorySearch.matches(query, merchant: $0.merchant, category: $0.category?.name, amount: $0.amount)
        }
        let grouped = Dictionary(grouping: matches, by: \.monthKey)
        return grouped.keys.sorted(by: >).compactMap { key in
            MonthUtil.date(fromKey: key).map { ($0, grouped[key] ?? []) }
        }
    }

    var body: some View {
        List {
            if !showsResults {
                // Stacked at accessibility sizes, as on Home.
                let header = AnyLayout.rowOrColumn(typeSize.isAccessibilitySize, spacing: Space.s8, alignment: .center)
                header {
                    MonthTitleMenu(month: $selectedMonth, earliest: earliestMonth)
                    if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
                    if !isSearching {
                        IconButton("Search", systemImage: "magnifyingglass") { isSearching = true }
                    }
                }
                .listRowSeparator(.hidden)
                .listRowBackground(Color.canvas)
            }

            if showsResults {
                let months = resultMonths
                if months.isEmpty {
                    ContentUnavailableView.search(text: query)
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.canvas)
                }
                ForEach(months, id: \.month) { month in
                    section(HistorySectionHeader(month: month.month, total: total(month.expenses), code: currencyCode),
                            month.expenses, showsDate: true)
                }
            } else {
                if monthExpenses.isEmpty {
                    EmptyState("No expenses in \(MonthTitleMenu.title(selectedMonth)).", systemImage: "list.bullet",
                               actionTitle: "Add expense") { addExpense(selectedMonth) }
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.canvas)
                }
                ForEach(days, id: \.day) { day in
                    section(HistorySectionHeader(day: day.day, total: total(day.expenses), code: currencyCode),
                            day.expenses, showsDate: false)
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Color.canvas)
        .clearsFloatingAddButton()
        // Hidden while searching: the keyboard is up, and the new expense
        // would land in a month the results don't show.
        .overlay(alignment: .bottomTrailing) { if !isSearching { FloatingAddButton(month: selectedMonth) } }
        // Refetch on close: an edit may have moved the expense to another month.
        // A delete refetches at once, so no list keeps the deleted row.
        .sheet(item: $selectedExpense, onDismiss: { refresh() }) { expense in
            ExpenseForm(editing: expense, onDelete: { refresh() })
        }
        // The field lives in the navigation bar, shown only while searching.
        .searchable(text: $searchText, isPresented: $isSearching,
                    placement: .navigationBarDrawer(displayMode: .always),
                    prompt: Text("Merchant, category or amount"))
        .onChange(of: isSearching) {
            if isSearching { fetchAll() } else { allExpenses = []; searchText = "" }
        }
        .onChange(of: selectedMonth) { fetchExpenses() }
        .onAppear {
            fetchExpenses()
            earliestMonth = ctx.earliestDataMonth()
        }
        // These caches hold objects fetched by hand, so they survive a delete
        // that `@Query` would have swept. Drop them before a body can read one.
        .onReceive(NotificationCenter.default.publisher(for: .spendWiseDidDeleteAllData)) { _ in
            monthExpenses = []
            allExpenses = []
            searchText = ""
            isSearching = false
            selectedExpense = nil
            selectedMonth = Date()
            earliestMonth = Date()
        }
        .onReceive(NotificationCenter.default.publisher(for: .spendWiseDidCloseAddExpense)) { _ in
            refresh()
            earliestMonth = ctx.earliestDataMonth()
        }
        .navigationTitle("")
        .toolbar(isSearching ? .visible : .hidden, for: .navigationBar)
    }

    private func section(_ header: HistorySectionHeader, _ expenses: [Expense], showsDate: Bool) -> some View {
        Section {
            ForEach(expenses, id: \.id) { exp in
                HistoryRow(expense: exp, code: currencyCode, showsDate: showsDate) { selectedExpense = exp }
                    .listRowBackground(Color.canvas)
                    .listRowSeparatorTint(Color.hairline)
            }
        } header: {
            header
                .padding(.horizontal, Space.s16)
                .background(Color.canvas)
                .listRowInsets(EdgeInsets())
        }
    }

    private func total(_ expenses: [Expense]) -> Decimal {
        expenses.reduce(0) { $0 + $1.amount }
    }

    private func refresh() {
        fetchExpenses()
        if isSearching { fetchAll() }
    }

    private func fetchAll() {
        allExpenses = (try? ctx.fetch(FetchDescriptor<Expense>(sortBy: [SortDescriptor(\.date, order: .reverse)]))) ?? []
    }

    private func fetchExpenses() {
        let key = MonthUtil.monthKey(selectedMonth)
        var desc = FetchDescriptor<Expense>(predicate: #Predicate { $0.monthKey == key })
        desc.sortBy = [.init(\.date, order: .reverse)]
        monthExpenses = (try? ctx.fetch(desc)) ?? []
    }
}

#Preview {
    HistoryView()
        .environmentObject(StoreKitManager())
}
