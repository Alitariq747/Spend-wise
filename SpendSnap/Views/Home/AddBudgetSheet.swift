//
//  AddBudgetSheet.swift
//  SpendSnap
//
//  Home's monthly budget (D26) on the expense form's keypad (10.2): the
//  amount, the month's income as a hint, and whether it's for this month
//  or every month.
//

import SwiftUI
import SwiftData

struct AddBudgetSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var ctx
    @Query(sort: Settings.oldestFirst) private var settingsRows: [Settings]

    let month: Date
    var onSave: (() -> Void)? = nil

    @State private var amountText = ""
    @State private var scope = BudgetScope.everyMonth
    /// The month's income, shown as a hint to budget against (4.3).
    @State private var income: Decimal = 0
    @State private var failed = false

    private var currency: String { settingsRows.first?.currencyCode ?? Settings.defaultCurrencyCode }
    private var monthKey: String { MonthUtil.monthKey(month) }
    private var monthName: String { MonthUtil.fmt.string(from: month) }
    private var amount: Decimal? { AmountParser.parse(amountText).flatMap { $0 > 0 ? $0 : nil } }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader("Monthly budget", onClose: { dismiss() }) {
                IconButton("Save budget", systemImage: "checkmark", prominent: true, action: save)
                    .disabled(amount == nil)
            }
            .padding(.horizontal, Space.margin)
            ScrollView {
                VStack(spacing: Space.s12) {
                    AmountDisplay(text: amountText, code: currency, label: "Monthly budget")
                        .dynamicTypeSize(...DynamicTypeSize.xxxLarge) // as in the expense form
                        .padding(.top, Space.s16)
                    if income > 0 {
                        Text("Income in \(monthName): \(Money.format(income, code: currency))")
                            .font(.footnote)
                            .foregroundStyle(Color.inkSecondary)
                    }
                    VStack(spacing: Space.s8) {
                        Picker("Applies to", selection: $scope) {
                            Text("This month").tag(BudgetScope.thisMonth)
                            Text("Every month").tag(BudgetScope.everyMonth)
                        }
                        .pickerStyle(.segmented)
                        .labelsHidden()
                        Text(scope == .thisMonth ? "Only for \(monthName)." : "For every month that doesn't have its own budget.")
                            .font(.footnote)
                            .foregroundStyle(Color.inkSecondary)
                    }
                    .padding(.top, Space.s16)
                }
                .multilineTextAlignment(.center)
                .padding(.horizontal, Space.margin)
            }
            AmountKeypad(text: $amountText, decimals: AmountEntry.maxDecimals(code: currency))
                .padding(Space.margin)
        }
        .padding(.top, Space.s16)
        .presentationBackground(Color.canvas)
        .onAppear {
            // Open on the month's own budget if it has one, else on "every month".
            let everyMonth = settingsRows.first?.defaultMonthlyBudget ?? 0
            if let own = Budget.preferred(Budget.rows(for: monthKey, in: ctx)) {
                scope = .thisMonth
                amountText = AmountParser.editString(own.amount)
            } else {
                scope = .everyMonth
                amountText = everyMonth > 0 ? AmountParser.editString(everyMonth) : ""
            }
            income = Income.total(for: monthKey, in: ctx)
        }
        // A full disk is the realistic cause, as in the expense form.
        .alert("Couldn't Save Budget", isPresented: $failed) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your changes weren't saved. Make sure your iPhone has free storage, then try again.")
        }
    }

    private func save() {
        guard let amount else { return }
        let own = Budget.rows(for: monthKey, in: ctx)
        let kept = Budget.preferred(own)
        let settings = settingsRows.first
        let old = (settings?.defaultMonthlyBudget, kept?.amount, kept?.updatedAt)
        switch scope {
        case .thisMonth:
            // Keep one row for the month: update the one in use, drop any duplicates.
            if let kept {
                (kept.amount, kept.updatedAt) = (amount, Date())
                for other in own where other !== kept { ctx.delete(other) }
            } else {
                ctx.insert(Budget(monthKey: monthKey, amount: amount))
            }
        case .everyMonth:
            guard let settings else { return }
            settings.defaultMonthlyBudget = amount
            // This month now follows "every month"; other months' own budgets stay.
            for row in own { ctx.delete(row) }
        }
        do {
            try ctx.save()
            WidgetRefresh.reloadAll()
            onSave?()
            dismiss()
        } catch {
            // Back through the setters, so the views notice; rollback restores deleted rows.
            if let settings, let budget = old.0 { settings.defaultMonthlyBudget = budget }
            if let kept, let amount = old.1 { (kept.amount, kept.updatedAt) = (amount, old.2) }
            ctx.rollback()
            failed = true
        }
    }
}

#Preview {
    AddBudgetSheet(month: Calendar.current.date(from: .init(year: 2025, month: 9))!)
}
