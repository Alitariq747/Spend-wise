//
//  HistoryView.swift
//  SpendSnap
//
//  Created by Ahmad Ali Tariq on 30/09/2025.
//

import SwiftUI
import SwiftData

/// The month's expenses as days, newest first, each with its total (3.10).
struct HistoryView: View {
    @Environment(\.modelContext) private var ctx
    @Environment(\.addExpense) private var addExpense
    @Query(sort: Settings.oldestFirst) private var settingsRow: [Settings]

    private var currencyCode: String {
        settingsRow.first?.currencyCode ?? Settings.defaultCurrencyCode
    }

    @State private var selectedMonth = Date()
    /// The earliest month with an expense or a budget, for the month menu.
    @State private var earliestMonth = Date()
    @State private var monthExpenses: [Expense] = []
    @State private var selectedExpense: Expense? = nil

    /// The month's expenses by day on the Gregorian calendar, so a day never
    /// straddles two `monthKey`s; newest day first, newest first within it.
    private var days: [(day: Date, expenses: [Expense])] {
        let cal = MonthUtil.gregorian
        let grouped = Dictionary(grouping: monthExpenses) { cal.startOfDay(for: $0.date) }
        return grouped.keys.sorted(by: >).map { ($0, grouped[$0] ?? []) }
    }

    var body: some View {
        List {
            MonthTitleMenu(month: $selectedMonth, earliest: earliestMonth)
                .listRowSeparator(.hidden)
                .listRowBackground(Color.canvas)

            if monthExpenses.isEmpty {
                EmptyState("No expenses in \(MonthTitleMenu.title(selectedMonth)).", systemImage: "list.bullet",
                           actionTitle: "Add expense") { addExpense(selectedMonth) }
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.canvas)
            }

            ForEach(days, id: \.day) { day in
                Section {
                    ForEach(day.expenses, id: \.id) { exp in
                        HistoryRow(expense: exp, code: currencyCode) { selectedExpense = exp }
                            .listRowBackground(Color.canvas)
                            .listRowSeparatorTint(Color.hairline)
                    }
                } header: {
                    HistoryDayHeader(day: day.day, total: day.expenses.reduce(0) { $0 + $1.amount },
                                     code: currencyCode)
                        .padding(.horizontal, Space.s16)
                        .background(Color.canvas)
                        .listRowInsets(EdgeInsets())
                }
            }
        }
        .listStyle(.plain)
        .scrollContentBackground(.hidden)
        .background(Color.canvas)
        .clearsFloatingAddButton()
        .overlay(alignment: .bottomTrailing) { FloatingAddButton(month: selectedMonth) }
        // Refetch on close: an edit may have moved the expense to another month.
        .sheet(item: $selectedExpense, onDismiss: { fetchExpenses() }) { expense in
            ExpenseForm(editing: expense, onDelete: { fetchExpenses() })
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
            selectedExpense = nil
            selectedMonth = Date()
            earliestMonth = Date()
        }
        .onReceive(NotificationCenter.default.publisher(for: .spendWiseDidCloseAddExpense)) { _ in
            fetchExpenses()
            earliestMonth = ctx.earliestDataMonth()
        }
        .navigationTitle("")
        .toolbar(.hidden, for: .navigationBar)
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
