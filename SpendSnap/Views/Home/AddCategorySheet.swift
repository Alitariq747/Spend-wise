//
//  AddCategorySheet.swift
//  SpendSnap
//
//  Created by Ahmad Ali Tariq on 17/11/2025.
//

import SwiftUI
import SwiftData

struct AddCategorySheet: View {
    private enum FocusedField {
        case name
        case budget
    }
    
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var storeKit: StoreKitManager
    @State private var showGoPro = false
    
    @Query(sort: Settings.oldestFirst) private var settingsRows: [Settings]
    
    private var currency: String {
        settingsRows.first?.currencyCode ?? Settings.defaultCurrencyCode
    }
    @State private var pickedSymbol = CategoryLook.fallbackSymbol
    @State private var tone = CategoryTone.stone
    @State private var categoryName: String = ""
    @State private var categoryBudget: String = ""
    @FocusState private var focusedField: FocusedField?
    
   

    @State private var budgetScope: BudgetScope = .thisMonth
    let activeMonth: Date
    
    private var activeMonthKey: String {MonthUtil.monthKey(activeMonth)}
    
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
                    
                    if canSave {
                        Button {
                            saveCat()
                        } label: {
                            Text("Create")
                                .font(.system(size: 14, weight: .semibold))
                                .foregroundColor(Color.indigo)
                        }
                    } else {
                        EmptyView()
                    }
                  
                }
                CategorySymbol(systemImage: pickedSymbol, tone: tone.pair, size: 88)
                VStack(alignment: .leading, spacing: 8) {
                    Text("Category name")
                        .font(.system(size: 16, weight: .regular))
                    TextField("Category name", text: $categoryName)
                        .font(.subheadline)
                        .keyboardType(.default)
                        .focused($focusedField, equals: .name)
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
                                .focused($focusedField, equals: .budget)
                           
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
                    CategoryBudgetProRow(current: nil) { upgrade() }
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
        .scrollDismissesKeyboard(.interactively)
        .interactiveDismissDisabled(focusedField != nil)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) {
                Spacer()
                Button("Done") {
                    focusedField = nil
                }
            }
        }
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
    
    private func saveCat() {
        // Without Pro the field isn't shown, and a new category has no budget (D45).
        guard let entered = enteredBudget, !categoryName.trimmingCharacters(in: .whitespaces).isEmpty, categoryName.count <= 20 else {
            return
        }
        let budget = storeKit.hasPro ? entered : .zero
        let category = CategoryEntity(name: categoryName, emoji: CategoryLook.emoji(forSymbol: pickedSymbol),
                                      monthlyBudget: budgetScope == .everyMonth ? budget : .zero, colorHex: tone.legacyHex)
        category.symbolName = pickedSymbol
        category.toneRaw = tone.rawValue
        modelContext.insert(category)
        
        if budgetScope == .thisMonth, budget > 0 {
            let override = CategoryMonthlyBudget(category: category, monthKey: activeMonthKey, amount: budget)
            modelContext.insert(override)
        }
        try? modelContext.save()
        WidgetRefresh.reloadAll()
        dismiss()
    }
}

#Preview {
    AddCategorySheet(activeMonth: .now)
        .environmentObject(StoreKitManager())
}
