//
//  AddCategorySheet.swift
//  SpendSnap
//
//  Created by Ahmad Ali Tariq on 17/11/2025.
//

import SwiftUI
import SwiftData

struct AddCategorySheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var storeKit: StoreKitManager
    @Query(sort: Settings.oldestFirst) private var settingsRows: [Settings]
    @State private var draft = CategoryDraft()
    @State private var saveFailed = false

    let activeMonth: Date

    private var currency: String {
        settingsRows.first?.currencyCode ?? Settings.defaultCurrencyCode
    }

    var body: some View {
        CategoryFormLayout(title: "New category", saveTitle: "Add category", draft: $draft,
                           currencyCode: currency, onSave: saveCategory) { EmptyView() }
            .alert("Couldn't Save Category", isPresented: $saveFailed) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Your changes weren't saved. Make sure your iPhone has free storage, then try again.")
            }
    }

    private func saveCategory() {
        guard draft.canSave, let entered = draft.enteredBudget else { return }
        // Without Pro the field isn't shown, and a new category has no budget (D45).
        let budget = storeKit.hasPro ? entered : .zero
        let category = CategoryEntity(name: draft.trimmedName, emoji: CategoryLook.emoji(forSymbol: draft.symbol),
                                      monthlyBudget: draft.scope == .everyMonth ? budget : .zero,
                                      colorHex: draft.tone.legacyHex)
        (category.symbolName, category.toneRaw) = (draft.symbol, draft.tone.rawValue)
        modelContext.insert(category)
        if draft.scope == .thisMonth, budget > 0 {
            let key = MonthUtil.monthKey(activeMonth)
            modelContext.insert(CategoryMonthlyBudget(category: category, monthKey: key, amount: budget))
        }
        do {
            try modelContext.save()
            WidgetRefresh.reloadAll()
            dismiss()
        } catch {
            modelContext.rollback() // drops the new rows
            saveFailed = true
        }
    }
}

#Preview {
    AddCategorySheet(activeMonth: .now)
        .environmentObject(StoreKitManager())
}
