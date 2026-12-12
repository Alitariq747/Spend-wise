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
    @Query(sort: \SavingsGoal.createdAt) private var goals: [SavingsGoal]
    @Environment(\.dynamicTypeSize) private var typeSize
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.selectTab) private var selectTab
    @EnvironmentObject private var storeKit: StoreKitManager
    
    @State private var selectedMonth = Date()
    @State private var showAddBudget: Bool = false
    @State private var showAddCategorySheet: Bool = false
    @State private var showSettings = false
    @State private var showAllCategories = false

  
    @State private var budgetForMonth: Decimal = 0
    @State private var monthExpenses: [Expense] = []
    /// A sum, not rows, so "Delete all data" leaves nothing stale behind.
    @State private var incomeThisMonth: Decimal = 0
    /// The earliest month with an expense or a budget, for the month menu.
    @State private var earliestMonth = Date()
    
    @State private var chosenCategory: CategoryEntity? = nil
    /// "Coming up" (5.11); nil hides it (no card and no active bill).
    @State private var upcoming: [UpcomingEntry]? = nil
    @State private var openedCard: CardSnapShot? = nil
    @State private var editingRule: RecurringRule? = nil
    @State private var showGoProSheet = false
    @State private var showGoalForm = false
    @State private var openedGoal: SavingsGoal? = nil
    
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
                    HStack(spacing: Space.s8) {
                        HideAmountsButton() // 7.2a
                        IconButton("Settings", systemImage: "gearshape") { showSettings = true }
                    }
                }

                HomeHeadline(budget: budgetForMonth, spent: spentThisMonth, month: selectedMonth,
                             todaySpent: todayTotal, weekSpent: weekToDateTotal, income: incomeThisMonth,
                             code: settingsRow.first?.currencyCode ?? Settings.defaultCurrencyCode,
                             onEditBudget: { showAddBudget = true })
                    .padding(.bottom, Space.s8)

                // About today, so only on the current month.
                if isViewingCurrentMonth, let upcoming {
                    UpcomingSection(entries: upcoming, code: currencyCode,
                                    onSeeAll: { selectTab(.cards) }, onOpen: open)
                }

                categoriesSection

                if isViewingCurrentMonth {
                    GoalsSection(goals: goals, code: currencyCode, onNew: newGoal) { openedGoal = $0 }
                }
            }
            .padding()
        }
        .clearsFloatingAddButton()
    }
        .overlay(alignment: .bottomTrailing) { FloatingAddButton(month: selectedMonth) }
        .onChange(of: selectedMonth) {
            fetchBudget()
            fetchExpenses()
            fetchIncome()
        }
        .sheet(isPresented: $showAddBudget, onDismiss: { fetchBudget() }) {
            AddBudgetSheet(month: selectedMonth, onSave: {
                fetchBudget()
            })
        }
        .followsCurrentMonth($selectedMonth, holding: showAddBudget || showAddCategorySheet || showAllCategories
                             || chosenCategory != nil)
        .followsCategoryMerge($chosenCategory)
        .sheet(item: $chosenCategory, content: { cat in
            let spent = categoryTotals[cat] ?? 0
            CategoryDetailSheet(category: cat, spent: spent, expenses: filteredExpenses(for: cat), onDataChanged: { fetchExpenses() }, activeMonth: selectedMonth)
        })
        .sheet(isPresented: $showAddCategorySheet, content: {
            AddCategorySheet(activeMonth: selectedMonth)
        })
        .presentationDetents([.large])
        .navigationTitle("")
        .sheet(item: $openedCard) { snap in
            CardDetailSheet(snapshot: snap, onClose: { openedCard = nil })
        }
        .sheet(item: $editingRule) { RecurringRuleForm(rule: $0) }
        .sheet(isPresented: $showGoProSheet) { GoProSheet() }
        .sheet(isPresented: $showGoalForm) { GoalForm() }
        .sheet(item: $openedGoal) { GoalDetailSheet(goal: $0) }
        .navigationDestination(isPresented: $showAllCategories) {
            CategoriesView(month: selectedMonth, budget: budgetForMonth)
        }
        .navigationDestination(isPresented: $showSettings) {
            SettingsView()
                .navigationTitle("Settings")
                .navigationBarTitleDisplayMode(.large)
        }
        .onAppear {
            fetchBudget()
            fetchExpenses()
            fetchIncome()
            fetchEarliestMonth()
            fetchUpcoming()
        }
        // "in 2 days" moves on overnight without a save.
        .onChange(of: scenePhase) { _, phase in if phase == .active { fetchUpcoming() } }
        // These caches hold objects fetched by hand, so they survive a delete
        // that `@Query` would have swept. Drop them before a body can read one.
        .onReceive(NotificationCenter.default.publisher(for: .spendWiseDidDeleteAllData)) { _ in
            monthExpenses = []
            incomeThisMonth = 0
            budgetForMonth = 0
            chosenCategory = nil
            upcoming = nil
            openedCard = nil
            editingRule = nil
            openedGoal = nil
            selectedMonth = Date()
            earliestMonth = Date()
        }
        // Any save too: bills logged on foreground (5.8) arrive while this screen shows.
        .onReceive(NotificationCenter.default.publisher(for: .spendWiseDidCloseAddExpense)
            .merge(with: NotificationCenter.default.publisher(for: .spendWiseDataDidChange))) { _ in
            fetchBudget() // it can arrive by sync (12.0d)
            fetchExpenses()
            fetchIncome()
            fetchEarliestMonth()
            fetchUpcoming()
        }

    }
    
    private func fetchBudget() {
       
            budgetForMonth = Budget.amount(for: MonthUtil.monthKey(selectedMonth), in: ctx)
       
    }
    
    private func fetchEarliestMonth() {
        earliestMonth = ctx.earliestDataMonth()
    }

    private func fetchExpenses() {
        let key = MonthUtil.monthKey(selectedMonth)
        var desc = FetchDescriptor<Expense>(predicate: #Predicate { $0.monthKey == key })
        desc.sortBy = [.init(\.date, order: .reverse)]
        monthExpenses = (try? ctx.fetch(desc)) ?? []
    }

    private func fetchUpcoming() {
        upcoming = ctx.upcomingEntries()
    }

    /// A card due opens its statement; a bill opens its form, behind Pro as in the Bills list.
    private func open(_ entry: UpcomingEntry) {
        if let card = entry.card, let cycle = entry.cycle {
            openedCard = CardSnapShot(card: card, cycle: cycle)
        } else if let rule = entry.rule {
            Task { await storeKit.requirePro({ editingRule = rule }, otherwise: { showGoProSheet = true }) }
        }
    }

    /// One goal is free; another needs Pro (D24). Goals already made stay
    /// whatever happens to Pro, and two devices that each made the free one
    /// offline keep both.
    private func newGoal() {
        if goals.isEmpty { showGoalForm = true; return }
        Task { await storeKit.requirePro({ showGoalForm = true }, otherwise: { showGoProSheet = true }) }
    }

    private func fetchIncome() {
        incomeThisMonth = Income.total(for: MonthUtil.monthKey(selectedMonth), in: ctx)
    }
}

#Preview {
    HomeView()
        .environmentObject(StoreKitManager())
}
