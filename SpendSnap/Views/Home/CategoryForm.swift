//
//  CategoryForm.swift
//  SpendSnap
//
//  What the add and edit category sheets share (10.1): the values being
//  edited, and one layout on the kit, so the two sheets always match.
//

import SwiftUI

/// A category's values while its sheet is open, before they're saved.
struct CategoryDraft {
    static let nameLimit = 20
    var name = ""
    /// The budget field's text.
    var budget = ""
    var scope = BudgetScope.thisMonth
    var symbol = CategoryLook.fallbackSymbol
    var tone = CategoryTone.stone

    var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }

    /// The budget field's value: 0 when left empty (no budget), nil when it isn't a valid amount.
    var enteredBudget: Decimal? {
        let text = budget.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return 0 }
        guard let amount = AmountParser.parse(text), amount >= 0 else { return nil }
        return amount
    }

    var canSave: Bool { !trimmedName.isEmpty && enteredBudget != nil }
}

/// A category sheet: Close and a checkmark, the symbol, the name, the budget
/// (Pro, D45) or what it already is, the symbol picker (D40), then `footer`.
struct CategoryFormLayout<Footer: View>: View {
    let title: LocalizedStringKey
    /// What VoiceOver reads for the checkmark.
    let saveTitle: LocalizedStringKey
    @Binding var draft: CategoryDraft
    let currencyCode: String
    /// The budget the category already has, shown without Pro.
    var savedBudget: Text? = nil
    let onSave: () -> Void
    @ViewBuilder var footer: Footer

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var storeKit: StoreKitManager
    @State private var showGoPro = false
    @FocusState private var typing: Field?

    private enum Field { case name, budget }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(title, onClose: { dismiss() }) {
                IconButton(saveTitle, systemImage: "checkmark", prominent: true, action: onSave)
                    .disabled(!draft.canSave)
            }
            .padding(.horizontal, Space.margin)
            ScrollView {
                VStack(spacing: Space.s20) {
                    CategorySymbol(systemImage: draft.symbol, tone: draft.tone.pair, size: 88)
                        .padding(.top, Space.s8)
                    TextField("Category name", text: $draft.name)
                        .multilineTextAlignment(.center)
                        .focused($typing, equals: .name)
                        .fieldStyle()
                        .onChange(of: draft.name) { _, new in // capped as you type
                            if new.count > CategoryDraft.nameLimit { draft.name = String(new.prefix(CategoryDraft.nameLimit)) }
                        }
                    // Setting or changing a category budget is Pro (D45).
                    if storeKit.hasPro {
                        budgetSection
                    } else {
                        CategoryBudgetProRow(current: savedBudget) {
                            Task { await storeKit.requirePro({}, otherwise: { showGoPro = true }) }
                        }
                    }
                    SymbolPicker(symbol: $draft.symbol, tone: $draft.tone)
                    footer
                }
                .padding(.horizontal, Space.margin)
                .padding(.bottom, Space.s24)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .padding(.top, Space.s16)
        .presentationBackground(Color.canvas)
        .presentationDetents([.large])
        .interactiveDismissDisabled(typing != nil)
        .sheet(isPresented: $showGoPro) {
            GoProSheet().presentationDetents([.large])
        }
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) { // the decimal pad has no return key
                Spacer()
                Button("Done") { typing = nil }
            }
        }
    }

    private var budgetSection: some View {
        VStack(alignment: .leading, spacing: Space.s8) {
            Text("Budget (optional)")
                .font(.smallLabel)
                .foregroundStyle(Color.inkSecondary)
                .accessibilityHidden(true) // the field reads it
            HStack(alignment: .firstTextBaseline, spacing: Space.s4) {
                Text(verbatim: CurrencyUtil.symbol(for: currencyCode))
                    .foregroundStyle(Color.inkTertiary)
                    .accessibilityHidden(true)
                TextField(text: $draft.budget, prompt: Text(verbatim: AmountEntry.glyphs().digits[0])) {
                    Text("Budget (optional)")
                }
                .keyboardType(.decimalPad)
                .focused($typing, equals: .budget)
                .numberFieldAlignment()
            }
            .font(.amount(.body))
            .fieldStyle()
            // The monthly budget sheet's control and words (D26).
            Picker("Applies to", selection: $draft.scope) {
                Text("This month").tag(BudgetScope.thisMonth)
                Text("Every month").tag(BudgetScope.everyMonth)
            }
            .pickerStyle(.segmented)
            .labelsHidden()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
