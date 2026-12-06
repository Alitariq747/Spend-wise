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
    let activeMonth: Date
    let onSaved: (() -> Void)?

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var storeKit: StoreKitManager
    @Query(sort: Settings.oldestFirst) private var settingsRows: [Settings]
    @Query(filter: #Predicate<CategoryEntity> { $0.systemKey == "other" }) private var otherRows: [CategoryEntity]
    @State private var draft: CategoryDraft
    @State private var showDeleteConfirm = false
    @State private var deleteFailed = false
    @State private var saveFailed = false

    private var currency: String {
        settingsRows.first?.currencyCode ?? Settings.defaultCurrencyCode
    }

    private var activeMonthKey: String { MonthUtil.monthKey(activeMonth) }

    init(category: CategoryEntity, activeMonth: Date, onSaved: (() -> Void)? = nil) {
        self.category = category
        self.activeMonth = activeMonth
        self.onSaved = onSaved
        var draft = CategoryDraft(name: category.name, symbol: category.displaySymbol, tone: category.displayTone)
        // The month's own budget if it has one, else the every-month default.
        if let override = CategoryMonthlyBudget.preferred(category.budgetRows(for: MonthUtil.monthKey(activeMonth))) {
            (draft.budget, draft.scope) = (AmountParser.editString(override.amount), .thisMonth)
        } else {
            (draft.budget, draft.scope) = (AmountParser.editString(category.monthlyBudget), .everyMonth)
        }
        _draft = State(initialValue: draft)
    }

    var body: some View {
        CategoryFormLayout(title: "Edit category", saveTitle: "Save changes", draft: $draft,
                           currencyCode: currency, savedBudget: savedBudget, onSave: saveCategory) {
            if !category.isOther { deleteButton } // where deleted categories' expenses go (D28)
        }
        .alert("Couldn't Save Category", isPresented: $saveFailed) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your changes weren't saved. Make sure your iPhone has free storage, then try again.")
        }
        .alert("Couldn't Delete Category", isPresented: $deleteFailed) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Nothing was deleted. Please try again.")
        }
    }

    private var deleteButton: some View {
        Button { showDeleteConfirm = true } label: {
            Text("Delete category")
                .font(.headline)
                .foregroundStyle(.coralText)
                .frame(maxWidth: .infinity, minHeight: Space.touchTarget)
                .contentShape(.rect) // the whole row, not just the words
        }
        .buttonStyle(.pressable)
        .confirmationDialog(Text("Delete \u{201C}\(category.name)\u{201D}?"),
                            isPresented: $showDeleteConfirm, titleVisibility: .visible) {
            Button("Delete Category", role: .destructive, action: deleteCategory)
            Button("Cancel", role: .cancel) {}
        } message: {
            Text(verbatim: deleteMessage)
        }
    }

    /// The budget the category already has for this month, shown without Pro.
    private var savedBudget: Text? {
        let amount = category.budget(for: activeMonthKey)
        guard amount > 0 else { return nil }
        let money = Money.format(amount, code: currency)
        return category.budgetRows(for: activeMonthKey).isEmpty ? Text("\(money) every month") : Text("\(money) this month")
    }

    private func saveCategory() {
        // An empty budget is 0: "no budget" every month, or for this month only.
        guard draft.canSave, let newBudget = draft.enteredBudget else { return }
        let undo = Self.restorer(category, CategoryMonthlyBudget.preferred(category.budgetRows(for: activeMonthKey)))
        category.name = draft.trimmedName
        // Only a changed look is written, so editing the name or budget
        // leaves a 2.3 category's emoji and colour as they were.
        if draft.symbol != category.displaySymbol {
            category.symbolName = draft.symbol
            category.emoji = CategoryLook.emoji(forSymbol: draft.symbol)
        }
        if draft.tone != category.displayTone {
            category.toneRaw = draft.tone.rawValue
            category.colorHex = draft.tone.legacyHex
        }
        // Without Pro the budget isn't shown, so every budget row stays as it was (D45).
        if storeKit.hasPro {
            saveBudget(newBudget)
        }
        do {
            try modelContext.save()
            WidgetRefresh.reloadAll()
            onSaved?()
            dismiss()
        } catch {
            undo() // rollback alone doesn't redraw views that showed the unsaved values
            modelContext.rollback()
            saveFailed = true
        }
    }

    /// Puts back what `saveCategory` changes, through the setters.
    private static func restorer(_ c: CategoryEntity, _ override: CategoryMonthlyBudget?) -> () -> Void {
        let (name, symbol, emoji, tone, hex, budget) = (c.name, c.symbolName, c.emoji, c.toneRaw, c.colorHex, c.monthlyBudget)
        let (amount, updatedAt) = (override?.amount, override?.updatedAt)
        return {
            (c.name, c.symbolName, c.emoji, c.toneRaw, c.colorHex, c.monthlyBudget) = (name, symbol, emoji, tone, hex, budget)
            if let override, !override.isDeleted, let amount { (override.amount, override.updatedAt) = (amount, updatedAt) }
        }
    }

    /// Month-aware budget. Sync can leave a month more than one row (3.9):
    /// either scope leaves it with at most one.
    private func saveBudget(_ newBudget: Decimal) {
        let monthRows = category.budgetRows(for: activeMonthKey)
        let kept = CategoryMonthlyBudget.preferred(monthRows)
        switch draft.scope {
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

    /// What happens to the expenses and bills, with Other by its current name.
    private var deleteMessage: String {
        let other = otherRows.first?.name ?? DefaultCategories.otherName
        let count = category.expenses?.count ?? 0
        let expenses = count == 0 ? String(localized: "It has no expenses.")
            : String(localized: "Its \(count) expenses move to \(other).")
        guard !(category.recurringRules ?? []).isEmpty else { return expenses }
        return expenses + " " + String(localized: "Its bills log to \(other) from now on.")
    }

    /// Expenses and bills move to Other (D28); its budgets go with it.
    private func deleteCategory() {
        do {
            try category.deleteKeepingExpenses(in: modelContext)
            onSaved?()
            dismiss()
        } catch {
            deleteFailed = true // rolled back: nothing changed
        }
    }
}

#Preview {
    CategoryEditSheet(category: previewCategories[0], activeMonth: .now)
        .environmentObject(StoreKitManager())
}
