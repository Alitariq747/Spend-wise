//
//  CategoriesView.swift
//  SpendSnap
//

import SwiftUI
import SwiftData

/// Every category for one month (3.9a), pushed from Home's "All categories":
/// the same tiles as Home, by name, with New Category in the navigation bar.
/// Pushed rather than a sheet, because a tile opens the detail sheet and the
/// HIG asks for one sheet at a time. The month's expenses are fetched by hand,
/// like Home's: an `@Query` built in `init` re-rendered this pushed screen
/// without end. They are refetched when the detail sheet changes them.
struct CategoriesView: View {
    let month: Date
    let budget: Decimal

    @Query(sort: \CategoryEntity.name) private var categories: [CategoryEntity]
    @Query(sort: Settings.oldestFirst) private var settingsRow: [Settings]
    @Environment(\.modelContext) private var ctx
    @State private var expenses: [Expense] = []

    @State private var chosenCategory: CategoryEntity?
    @State private var showAddCategory = false

    private var monthKey: String { MonthUtil.monthKey(month) }
    private var code: String { settingsRow.first?.currencyCode ?? Settings.defaultCurrencyCode }

    var body: some View {
        let totals = totalsByCategory(_expenses: expenses)
        ScrollView {
            VStack(alignment: .leading, spacing: Space.s12) {
                VStack(alignment: .leading, spacing: 2) {
                    // iOS 26 shows the month as the navigation subtitle.
                    if #unavailable(iOS 26) {
                        Text(verbatim: MonthTitleMenu.title(month))
                            .font(.subheadline)
                            .foregroundStyle(Color.inkSecondary)
                    }
                    CategoryAssignmentLine(budget: budget, categories: categories, monthKey: monthKey, code: code)
                }
                CategoryGrid(categories: categories, totals: totals, monthKey: monthKey, code: code) {
                    chosenCategory = $0
                }
            }
            .padding(.horizontal) // the system margin, in line with the large title
            .padding(.bottom, Space.s24)
        }
        .background(Color.canvas)
        .navigationTitle("Categories")
        .monthSubtitle(MonthTitleMenu.title(month))
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("New Category", systemImage: "plus") { showAddCategory = true }
            }
        }
        .onAppear { fetchExpenses() }
        // A cache fetched by hand: drop it before a body can read a deleted row.
        .onReceive(NotificationCenter.default.publisher(for: .spendWiseDidDeleteAllData)) { _ in
            expenses = []
            chosenCategory = nil
        }
        .onReceive(NotificationCenter.default.publisher(for: .spendWiseDataDidChange)) { _ in fetchExpenses() }
        .followsCategoryMerge($chosenCategory)
        .sheet(item: $chosenCategory, onDismiss: { fetchExpenses() }) { cat in
            CategoryDetailSheet(category: cat, spent: totals[cat] ?? 0,
                                expenses: expenses.filter { $0.category?.persistentModelID == cat.persistentModelID },
                                onDataChanged: { fetchExpenses() }, activeMonth: month)
        }
        .sheet(isPresented: $showAddCategory) {
            AddCategorySheet(activeMonth: month)
        }
    }
}

extension CategoriesView {
    private func fetchExpenses() {
        let key = monthKey
        expenses = (try? ctx.fetch(FetchDescriptor<Expense>(predicate: #Predicate { $0.monthKey == key }))) ?? []
    }
}

private extension View {
    @ViewBuilder func monthSubtitle(_ title: String) -> some View {
        if #available(iOS 26, *) {
            navigationSubtitle(Text(verbatim: title))
        } else {
            self
        }
    }
}
