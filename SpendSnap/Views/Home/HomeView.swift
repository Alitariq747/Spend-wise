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

    /// The month's budget less what its categories are given (3.9). `nil` hides the
    /// line: with no month budget or no category budget there's nothing to compare.
    private var unassigned: Decimal? {
        let assigned = categories.reduce(0 as Decimal) { $0 + $1.budget(for: monthKey) }
        guard budgetForMonth > 0, assigned > 0 else { return nil }
        return budgetForMonth - assigned
    }

    /// Words only, no colour: over-assigning spends nothing, and amber and coral
    /// already mean close and over budget (D38).
    private func assignmentLine(_ left: Decimal) -> Text {
        if left > 0 { return Text("\(Money.format(left, code: currencyCode)) not assigned") }
        if left < 0 { return Text("\(Money.format(-left, code: currencyCode)) more assigned than your budget") }
        return Text("Your whole budget is assigned.")
    }

    /// The header's trailing slot is the action, as everywhere else; the
    /// assignment line sits under the title. One column at accessibility sizes.
    private var categoriesSection: some View {
        VStack(alignment: .leading, spacing: Space.s12) {
            VStack(alignment: .leading, spacing: 2) {
                SectionHeader(title: "Categories", size: .large,
                              actionTitle: categories.isEmpty ? nil : "New category",
                              action: { showAddCategorySheet = true })
                if let unassigned {
                    assignmentLine(unassigned).font(.footnote).foregroundStyle(Color.inkSecondary)
                }
            }
            if categories.isEmpty {
                EmptyState("Add a category to see where your money goes.", systemImage: "square.grid.2x2",
                           actionTitle: "New category") { showAddCategorySheet = true }
            } else {
                let columns = Array(repeating: GridItem(.flexible(), spacing: Space.s12, alignment: .top),
                                    count: typeSize.isAccessibilitySize ? 1 : 2)
                LazyVGrid(columns: columns, spacing: Space.s12) {
                    ForEach(categories, id: \.self) { cat in
                        HomeCategoryTile(category: cat, spent: categoryTotals[cat] ?? 0,
                                         budget: cat.budget(for: monthKey), code: currencyCode) {
                            chosenCategory = cat
                        }
                    }
                }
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
