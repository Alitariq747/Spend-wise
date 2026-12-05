//
//  CategoryEditSheet.swift
//  SpendSnap
//
//  Created by Ahmad Ali Tariq on 18/11/2025.
//

import SwiftUI
import SwiftData


struct CategoryEditSheet: View {
    
    let category: CategoryEntity
  
    let onSaved: (() -> Void)?
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var storeKit: StoreKitManager
    @State private var showGoPro = false
    
    @Query(sort: Settings.oldestFirst) private var settingsRows: [Settings]
    
    private var currency: String {
        settingsRows.first?.currencyCode ?? Settings.defaultCurrencyCode
    }
    @State private var pickedSymbol: String
    @State private var tone: CategoryTone
    @State private var categoryName: String
    @State private var categoryBudget: String
    
   

    @State private var budgetScope: BudgetScope
    @State private var showDeleteConfirm: Bool = false
    
    let activeMonth: Date
    
    private var activeMonthKey: String {MonthUtil.monthKey(activeMonth)}
    
    init(category: CategoryEntity,
         activeMonth: Date,
         onSaved: (() -> Void)? = nil) {
        self.category = category
        self.activeMonth = activeMonth
        self.onSaved = onSaved

        // 1) basic fields straight from category
        _pickedSymbol = State(initialValue: category.displaySymbol)
        _tone = State(initialValue: category.displayTone)
        _categoryName = State(initialValue: category.name)

        // 2) figure out month-specific vs default budget
        let key = MonthUtil.monthKey(activeMonth)
        if let override = CategoryMonthlyBudget.preferred(category.budgetRows(for: key)) {
            // this month has its own override
            _categoryBudget = State(initialValue: AmountParser.editString(override.amount))
            _budgetScope = State(initialValue: .thisMonth)
        } else {
            // fall back to default monthlyBudget
            _categoryBudget = State(initialValue: AmountParser.editString(category.monthlyBudget))
            _budgetScope = State(initialValue: .everyMonth)
        }
    }


    var body: some View {
        let symbol = CurrencyUtil.symbol(for: currency)
        ScrollView {
            LazyVStack(spacing: 18) {
                HStack {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(Color(.systemGray))
                            .padding(8)
                            .background(Color(.secondarySystemBackground), in: Circle())
                    }
                    .accessibilityLabel("Close")
                    Spacer()
                    
                    HStack(spacing: 8) {
                        if canSave {
                            Button {
                                saveCategory()
                            } label: {
                                Text("Edit")
                                    .font(.system(size: 14, weight: .semibold))
                                    .foregroundColor(Color.indigo)
                            }
                        } else {
                            EmptyView()
                        }
                        Button {
                          showDeleteConfirm = true
                        } label: {
                            Image(systemName: "trash")
                                .font(.system(size: 12, weight:.semibold))
                                .foregroundStyle(Color(.systemGray))
                                .padding(6)
                                .background(Color(.secondarySystemBackground), in: Circle())
                        }
                        .accessibilityLabel("Delete category")
                        .buttonStyle(.plain)
                    }
                }
                CategorySymbol(systemImage: pickedSymbol, tone: tone.pair, size: 88)
                VStack(alignment: .leading, spacing: 8) {
                    Text("Category name")
                        .font(.system(size: 16, weight: .regular))
                    TextField("Category name", text: $categoryName)
                        .font(.subheadline)
                        .keyboardType(.default)
                        .padding(.horizontal)
                        .padding(.vertical, 14)
                        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
                    
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                
                // Setting or changing a category budget is Pro (D45).
                if storeKit.hasPro {
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Budget (optional)")
                            .font(.system(size: 16, weight: .regular))
                        HStack {
                            Text(verbatim: symbol)
                                .font(.subheadline)
                            TextField("200", text: $categoryBudget)
                                .font(.subheadline)
                                .keyboardType(.decimalPad)
                           
                        }
                        .padding(.horizontal)
                        .padding(.vertical, 14)
                        .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Applies")
                            .font(.system(size: 16, weight: .regular))
                        HStack {
                            Button {
                                budgetScope = .thisMonth
                            } label: {
                                Text("This month")
                                    .font(budgetScope == .thisMonth ? .headline : .subheadline)
                                    .foregroundStyle(budgetScope == .thisMonth ? Color.indigo : Color(.systemGray2))
                            }
                            .padding(.vertical, 14)
                            .frame(maxWidth: .infinity)
                            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
                      
                            Button {
                                budgetScope = .everyMonth
                            } label: {
                                Text("All months")
                                    .font(budgetScope == .everyMonth ? .headline : .subheadline)
                                    .foregroundStyle(budgetScope == .everyMonth ? Color.indigo : Color(.systemGray2))
                            }
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 14)
                            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
                        
                        }
                   
                   
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                } else {
                    CategoryBudgetProRow(current: savedBudget) { upgrade() }
                }

                SymbolPicker(symbol: $pickedSymbol, tone: $tone)
            }
        }
        .padding(12)
        .presentationDetents([.large])
        .sheet(isPresented: $showGoPro) {
            GoProSheet()
                .presentationDetents([.large])
        }
        .sheet(isPresented: $showDeleteConfirm) {
            VStack(spacing: 16) {
                Capsule()
                    .frame(width: 40, height: 4)
                    .foregroundColor(Color(.systemGray4))
                    .padding(.top, 8)

                Text("Delete this category?")
                    .font(.headline)

                Text("This will delete this category and all expenses assigned to it. This action cannot be undone.")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .multilineTextAlignment(.center)

                HStack(spacing: 12) {
                    Button("Cancel") {
                        showDeleteConfirm = false
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))

                    Button("Delete") {
                        deleteCategory()
                    }
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 10)
                    .background(Color.red, in: RoundedRectangle(cornerRadius: 12))
                    .foregroundColor(.white)
                }
                .padding(.bottom, 8)
            }
            .padding(.horizontal, 16)
            .presentationDetents([.height(200)])
            .presentationDragIndicator(.hidden)
        }
        .scrollDismissesKeyboard(.interactively)
    }
    
    /// The budget the category already has for this month, shown without Pro.
    private var savedBudget: Text? {
        let amount = category.budget(for: activeMonthKey)
        guard amount > 0 else { return nil }
        let money = Money.format(amount, code: currency)
        return category.budgetRows(for: activeMonthKey).isEmpty ? Text("\(money) every month") : Text("\(money) this month")
    }

    private func upgrade() {
        Task { await storeKit.requirePro({}, otherwise: { showGoPro = true }) }
    }

    /// The budget field's value: 0 when left empty (no budget), nil when it isn't a valid amount.
    private var enteredBudget: Decimal? {
        let text = categoryBudget.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return 0 }
        guard let amount = AmountParser.parse(text), amount >= 0 else { return nil }
        return amount
    }

    private var canSave: Bool {
        let hasName = !categoryName.trimmingCharacters(in: .whitespaces).isEmpty
        return enteredBudget != nil && hasName
    }
    
    private func saveCategory() {
        // An empty budget is 0: "no budget" every month, or for this month only.
        guard let newBudget = enteredBudget,
              !categoryName.trimmingCharacters(in: .whitespaces).isEmpty,
              categoryName.count <= 20 else {
            return
        }

     
        category.name = categoryName.trimmingCharacters(in: .whitespacesAndNewlines)
        // Only a changed look is written, so editing the name or budget
        // leaves a 2.3 category's emoji and colour as they were.
        if pickedSymbol != category.displaySymbol {
            category.symbolName = pickedSymbol
            category.emoji = CategoryLook.emoji(forSymbol: pickedSymbol)
        }
        if tone != category.displayTone {
            category.toneRaw = tone.rawValue
            category.colorHex = tone.legacyHex
        }

        // Without Pro the budget isn't shown, so every budget row stays as it was (D45).
        if storeKit.hasPro {
            saveBudget(newBudget)
        }

        try? modelContext.save()
        WidgetRefresh.reloadAll()
        onSaved?()
        dismiss()
    }

    /// Month-aware budget. Sync can leave a month more than one row (3.9):
    /// either scope leaves it with at most one.
    private func saveBudget(_ newBudget: Decimal) {
        let monthRows = category.budgetRows(for: activeMonthKey)
        let kept = CategoryMonthlyBudget.preferred(monthRows)
        switch budgetScope {
        case .everyMonth:
            // This value becomes the default, so the month drops its own rows.
            category.monthlyBudget = newBudget
            monthRows.forEach { modelContext.delete($0) }

        case .thisMonth:
            monthRows.filter { $0 !== kept }.forEach { modelContext.delete($0) }
            if let override = kept {
                override.amount = newBudget
                override.updatedAt = Date()
            } else {
                let override = CategoryMonthlyBudget(
                    category: category,
                    monthKey: activeMonthKey,
                    amount: newBudget
                )
                modelContext.insert(override)
            }
        }
    }

    private func deleteCategory() {
        let descriptor = FetchDescriptor<Expense>()
        if let expenses = try? modelContext.fetch(descriptor) {
            for exp in expenses {
                if exp.category === category {
                    modelContext.delete(exp)
                }
            }
        }
          
        
        modelContext.delete(category)
        try? modelContext.save()
        // Deleting a category deletes its expenses, so the month and week
        // totals move even though no expense screen was involved.
        WidgetRefresh.reloadAll()
        onSaved?()
        dismiss()
    }

}

#Preview {
    CategoryEditSheet(category: previewCategories[0], activeMonth: .now)
        .environmentObject(StoreKitManager())
}
