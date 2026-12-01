//
//  HomeView.swift
//  SpendSnap
//
//  Created by Ahmad Ali Tariq on 30/09/2025.
//

import SwiftUI
import SwiftData

struct HomeView: View {
    @Environment(\.modelContext) private var ctx
    @Query(sort: \CategoryEntity.name) private var categories: [CategoryEntity]
    @Query(sort: Settings.oldestFirst) private var settingsRow: [Settings]
    @Environment(\.dynamicTypeSize) private var typeSize
    
    @State private var selectedMonth = Date()
    @State private var showAddBudget: Bool = false
    @State private var showAddCategorySheet: Bool = false
    @State private var showSettings = false
    @State private var showAllCategories = false

  
    @State private var budgetForMonth: Decimal = 0
    @State private var monthExpenses: [Expense] = []
    /// The earliest month with an expense or a budget, for the month menu.
    @State private var earliestMonth = Date()
    
    @State private var chosenCategory: CategoryEntity? = nil
    
    private var categoryTotals:[CategoryEntity: Decimal] {
        totalsByCategory(_expenses: monthExpenses)
    }
    
    private var spentThisMonth: Decimal {
        monthExpenses.reduce(0 as Decimal) { $0 + $1.amount }
    }
    
    var monthKey: String {
        MonthUtil.monthKey(selectedMonth)
    }

    
    private var isViewingCurrentMonth: Bool {
        MonthUtil.monthKey(selectedMonth) == MonthUtil.monthKey(Date())
    }

    private var todayTotal: Decimal {
        guard isViewingCurrentMonth else { return 0 }
        return monthExpenses
            .filter { Calendar.current.isDateInToday($0.date) }
            .reduce(0 as Decimal) { $0 + $1.amount }
    }

    private var weekToDateTotal: Decimal {
        guard isViewingCurrentMonth,
              let interval = Calendar.current.dateInterval(of: .weekOfYear, for: Date())
        else { return 0 }
        return monthExpenses
            .filter { interval.contains($0.date) }
            .reduce(0 as Decimal) { $0 + $1.amount }
    }
    
    private func filteredExpenses(for category: CategoryEntity) -> [Expense] {
        monthExpenses.filter { $0.category?.persistentModelID == category.persistentModelID }
    }
    
    private var currencyCode: String {
        settingsRow.first?.currencyCode ?? Settings.defaultCurrencyCode
    }

    /// The header's trailing slot is the action, as everywhere else; the
    /// assignment line sits under the title. Home shows the six categories that
    /// most need attention; "All categories" pushes the rest (3.9a).
    private var categoriesSection: some View {
        VStack(alignment: .leading, spacing: Space.s12) {
            VStack(alignment: .leading, spacing: 2) {
                SectionHeader(title: "Categories", size: .large,
                              actionTitle: categories.isEmpty ? nil : "All categories",
                              action: { showAllCategories = true })
                CategoryAssignmentLine(budget: budgetForMonth, categories: categories,
                                       monthKey: monthKey, code: currencyCode)
            }
            if categories.isEmpty {
                EmptyState("Add a category to see where your money goes.", systemImage: "square.grid.2x2",
                           actionTitle: "New category") { showAddCategorySheet = true }
            } else {
                let first = CategoryGrid.attentionFirst(categories, totals: categoryTotals, monthKey: monthKey)
                CategoryGrid(categories: Array(first.prefix(6)), totals: categoryTotals,
                             monthKey: monthKey, code: currencyCode) { chosenCategory = $0 }
            }
        }
    }

    var body: some View {
        
        ZStack {
        ScrollView(.vertical, showsIndicators: false) {
            LazyVStack(alignment: .leading, spacing: 18) {
                // Settings lives here, not in a tab (D39). Stacked at accessibility sizes (3.4.1).
                let header = AnyLayout.rowOrColumn(typeSize.isAccessibilitySize, spacing: Space.s8, alignment: .center)
                header {
                    MonthTitleMenu(month: $selectedMonth, earliest: earliestMonth)
                    if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
                    IconButton("Settings", systemImage: "gearshape") { showSettings = true }
                }

                HomeHeadline(budget: budgetForMonth, spent: spentThisMonth, month: selectedMonth,
                             todaySpent: todayTotal, weekSpent: weekToDateTotal,
                             code: settingsRow.first?.currencyCode ?? Settings.defaultCurrencyCode,
                             onEditBudget: { showAddBudget = true })
                    .padding(.bottom, Space.s8)

                categoriesSection
            }
            .padding()
        }
        .clearsFloatingAddButton()
    }
        .overlay(alignment: .bottomTrailing) { FloatingAddButton(month: selectedMonth) }
        .onChange(of: selectedMonth) {
            fetchBudget()
            fetchExpenses()
        }
        .sheet(isPresented: $showAddBudget, onDismiss: { fetchBudget() }) {
            AddBudgetSheet(month: $selectedMonth, onSave: {
                fetchBudget()
            })
            .presentationDetents([ .medium])
        }
        .sheet(item: $chosenCategory, content: { cat in
            let spent = categoryTotals[cat] ?? 0
            CategoryDetailSheet(category: cat, spent: spent, expenses: filteredExpenses(for: cat), onDataChanged: { fetchExpenses() }, activeMonth: selectedMonth)
        })
        .sheet(isPresented: $showAddCategorySheet, content: {
            AddCategorySheet(activeMonth: selectedMonth)
        })
        .presentationDetents([.large])
        .navigationTitle("")
        .navigationDestination(isPresented: $showAllCategories) {
            CategoriesView(month: selectedMonth, budget: budgetForMonth)
        }
        .navigationDestination(isPresented: $showSettings) {
            SettingsView()
                .navigationTitle("Settings")
                .navigationBarTitleDisplayMode(.inline)
        }
        .onAppear {
            fetchBudget()
            fetchExpenses()
            fetchEarliestMonth()
        }
        // These caches hold objects fetched by hand, so they survive a delete
        // that `@Query` would have swept. Drop them before a body can read one.
        .onReceive(NotificationCenter.default.publisher(for: .spendWiseDidDeleteAllData)) { _ in
            monthExpenses = []
            budgetForMonth = 0
            chosenCategory = nil
            selectedMonth = Date()
            earliestMonth = Date()
        }
        .onReceive(NotificationCenter.default.publisher(for: .spendWiseDidCloseAddExpense)) { _ in
            fetchExpenses()
            fetchEarliestMonth()
        }

    }
    
    private func fetchBudget() {
       
            budgetForMonth = Budget.amount(for: MonthUtil.monthKey(selectedMonth), in: ctx)
       
    }
    
    private func fetchEarliestMonth() {
        var expenses = FetchDescriptor<Expense>(sortBy: [SortDescriptor(\.date)])
        expenses.fetchLimit = 1
        var budgets = FetchDescriptor<Budget>(predicate: #Predicate { $0.monthKey != "" },
                                              sortBy: [SortDescriptor(\.monthKey)])
        budgets.fetchLimit = 1
        let firstBudget = (try? ctx.fetch(budgets))?.first.flatMap { MonthUtil.date(fromKey: $0.monthKey) }
        earliestMonth = [(try? ctx.fetch(expenses))?.first?.date, firstBudget].compactMap { $0 }.min() ?? Date()
    }

    private func fetchExpenses() {
        let key = MonthUtil.monthKey(selectedMonth)
        var desc = FetchDescriptor<Expense>(predicate: #Predicate { $0.monthKey == key })
        desc.sortBy = [.init(\.date, order: .reverse)]
        monthExpenses = (try? ctx.fetch(desc)) ?? []
    }
}

#Preview {
    HomeView()
        .environmentObject(StoreKitManager())
}
