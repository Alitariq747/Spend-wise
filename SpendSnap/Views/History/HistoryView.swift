//
//  HistoryView.swift
//  SpendSnap
//
//  Created by Ahmad Ali Tariq on 30/09/2025.
//

import SwiftUI
import SwiftData

/// The month's expenses and income as days, newest first, each with its
/// spending (3.10, 4.2), and a search over every month (3.11).
struct HistoryView: View {
    @Environment(\.modelContext) private var ctx
    @Environment(\.addExpense) private var addExpense
    @Environment(\.dynamicTypeSize) private var typeSize
    @Query(sort: Settings.oldestFirst) private var settingsRow: [Settings]
    /// What the rows and the search name an expense's card and category by (12.0e).
    @Query private var cards: [CreditCard]
    @Query private var categories: [CategoryEntity]

    private var currencyCode: String {
        settingsRow.first?.currencyCode ?? Settings.defaultCurrencyCode
    }

    @State private var selectedMonth = Date()
    /// The earliest month with an expense or a budget, for the month menu.
    @State private var earliestMonth = Date()
    @State private var monthExpenses: [Expense] = []
    @State private var monthIncome: [Income] = []
    @State private var selectedEntry: HistoryEntry? = nil
    @State private var isSearching = false
    @State private var searchText = ""
    /// Every expense and income, newest first, loaded while the search is open.
    @State private var allExpenses: [Expense] = []
    @State private var allIncome: [Income] = []

    /// The month's entries by day on the Gregorian calendar, so a day never
    /// straddles two `monthKey`s; newest day first, newest first within it.
    private var days: [(day: Date, entries: [HistoryEntry])] {
        let cal = MonthUtil.gregorian
        let grouped = Dictionary(grouping: entries(monthExpenses, monthIncome)) { cal.startOfDay(for: $0.date) }
        return grouped.keys.sorted(by: >).map { ($0, grouped[$0] ?? []) }
    }

    private var query: String { searchText.trimmingCharacters(in: .whitespaces) }
    /// Results replace the month only once something is typed.
    private var showsResults: Bool { isSearching && !query.isEmpty }

    /// The matches from every month, by month, newest first.
    private func resultMonths(_ looks: EntryLooks) -> [(month: Date, entries: [HistoryEntry])] {
        let found = entries(allExpenses, allIncome).filter { matches($0, looks) }
        let grouped = Dictionary(grouping: found, by: \.monthKey)
        return grouped.keys.sorted(by: >).compactMap { key in
            MonthUtil.date(fromKey: key).map { ($0, grouped[key] ?? []) }
        }
    }

    var body: some View {
        let looks = EntryLooks(cards, categories)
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
                let months = resultMonths(looks)
                if months.isEmpty {
                    ContentUnavailableView.search(text: query)
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.canvas)
                }
                ForEach(months, id: \.month) { month in
                    section(HistorySectionHeader(month: month.month, total: total(month.entries), code: currencyCode),
                            month.entries, looks, showsDate: true)
                }
            } else {
                if monthExpenses.isEmpty && monthIncome.isEmpty {
                    EmptyState("No expenses in \(MonthTitleMenu.title(selectedMonth)).", systemImage: "list.bullet",
                               actionTitle: "Add expense") { addExpense(selectedMonth) }
                        .listRowSeparator(.hidden)
                        .listRowBackground(Color.canvas)
                }
                ForEach(days, id: \.day) { day in
                    section(HistorySectionHeader(day: day.day, total: total(day.entries), code: currencyCode),
                            day.entries, looks, showsDate: false)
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
        .sheet(item: $selectedEntry, onDismiss: { refresh() }) { entry in
            switch entry {
            case .expense(let expense): ExpenseForm(editing: expense, onDelete: { refresh() })
            case .income(let income): ExpenseForm(editing: income, onDelete: { refresh() })
            }
        }
        // The field lives in the navigation bar, shown only while searching.
        .searchable(text: $searchText, isPresented: $isSearching,
                    placement: .navigationBarDrawer(displayMode: .always),
                    prompt: Text("Merchant, category or amount"))
        .onChange(of: isSearching) {
            if isSearching { fetchAll() } else { allExpenses = []; allIncome = []; searchText = "" }
        }
        .onChange(of: selectedMonth) { fetchMonth() }
        .followsCurrentMonth($selectedMonth)
        .onAppear {
            fetchMonth()
            earliestMonth = ctx.earliestDataMonth()
        }
        // These caches hold objects fetched by hand, so they survive a delete
        // that `@Query` would have swept. Drop them before a body can read one.
        .onReceive(NotificationCenter.default.publisher(for: .spendWiseDidDeleteAllData)) { _ in
            monthExpenses = []
            monthIncome = []
            allExpenses = []
            allIncome = []
            searchText = ""
            isSearching = false
            selectedEntry = nil
            selectedMonth = Date()
            earliestMonth = Date()
        }
        // Any save too: bills logged on foreground (5.8) arrive while this screen shows.
        .onReceive(NotificationCenter.default.publisher(for: .spendWiseDidCloseAddExpense)
            .merge(with: NotificationCenter.default.publisher(for: .spendWiseDataDidChange))) { _ in
            refresh()
            earliestMonth = ctx.earliestDataMonth()
        }
        .navigationTitle("")
        .toolbar(isSearching ? .visible : .hidden, for: .navigationBar)
    }

    private func section(_ header: HistorySectionHeader, _ entries: [HistoryEntry], _ looks: EntryLooks,
                         showsDate: Bool) -> some View {
        Section {
            ForEach(entries) { entry in
                HistoryRow(entry: entry, looks: looks, code: currencyCode, showsDate: showsDate) { selectedEntry = entry }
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

    /// Spending only; nil when there's none to add up, so the header shows no total.
    private func total(_ entries: [HistoryEntry]) -> Decimal? {
        let spent = entries.compactMap(\.spent)
        return spent.isEmpty ? nil : spent.reduce(0, +)
    }

    /// Both kinds, newest first.
    private func entries(_ expenses: [Expense], _ income: [Income]) -> [HistoryEntry] {
        (expenses.map(HistoryEntry.expense) + income.map(HistoryEntry.income)).sorted { $0.date > $1.date }
    }

    private func matches(_ entry: HistoryEntry, _ looks: EntryLooks) -> Bool {
        switch entry {
        case .expense(let e):
            HistorySearch.matches(query, merchant: e.merchant, category: looks.category(of: e)?.name, amount: e.amount)
        case .income(let i):
            HistorySearch.matches(query, merchant: i.note, category: String(localized: i.source.name), amount: i.amount)
        }
    }

    private func refresh() {
        fetchMonth()
        if isSearching { fetchAll() }
    }

    private func fetchAll() {
        allExpenses = (try? ctx.fetch(FetchDescriptor<Expense>(sortBy: [SortDescriptor(\.date, order: .reverse)]))) ?? []
        allIncome = (try? ctx.fetch(FetchDescriptor<Income>(sortBy: [SortDescriptor(\.date, order: .reverse)]))) ?? []
    }

    private func fetchMonth() {
        let key = MonthUtil.monthKey(selectedMonth)
        var desc = FetchDescriptor<Expense>(predicate: #Predicate { $0.monthKey == key })
        desc.sortBy = [.init(\.date, order: .reverse)]
        monthExpenses = (try? ctx.fetch(desc)) ?? []
        var income = FetchDescriptor<Income>(predicate: #Predicate { $0.monthKey == key })
        income.sortBy = [.init(\.date, order: .reverse)]
        monthIncome = (try? ctx.fetch(income)) ?? []
    }
}

#Preview {
    HistoryView()
        .environmentObject(StoreKitManager())
}
