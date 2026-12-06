//
//  CategoryDetailSheet.swift
//  SpendSnap
//
//  Created by Ahmad Ali Tariq on 11/11/2025.
//

import SwiftUI
import SwiftData

/// One category's month (10.1a): what was spent against its budget, then the
/// month's expenses by day, drawn as History draws them. The pencil opens
/// `CategoryEditSheet`; a row opens the expense form.
struct CategoryDetailSheet: View {
    let category: CategoryEntity
    let spent: Decimal
    let expenses: [Expense]
    var onDataChanged: (() -> Void)? = nil
    let activeMonth: Date

    @Environment(\.dismiss) private var dismiss
    @Query(sort: Settings.oldestFirst) private var settingsRow: [Settings]
    @State private var selectedExpense: Expense? = nil
    @State private var showEditSheet = false

    private var code: String {
        settingsRow.first?.currencyCode ?? Settings.defaultCurrencyCode
    }

    private var budget: Decimal {
        category.budget(for: MonthUtil.monthKey(activeMonth))
    }

    /// `nil` with no budget: no bar, and no left or over line.
    private var fraction: Double? {
        guard budget > 0 else { return nil }
        return NSDecimalNumber(decimal: spent / budget).doubleValue
    }

    private var monthName: String { MonthUtil.fmt.string(from: activeMonth) }

    var body: some View {
        // Deleted from the edit sheet: draw nothing while this sheet closes.
        if category.isDeleted || category.modelContext == nil {
            Color.canvas.ignoresSafeArea()
        } else {
            content
        }
    }

    private var content: some View {
        VStack(spacing: Space.s16) {
            SheetHeader(verbatim: category.name, onClose: { dismiss() }) {
                IconButton("Edit category", systemImage: "pencil") { showEditSheet = true }
            }
            .padding(.horizontal, Space.margin)
            ScrollView {
                VStack(alignment: .leading, spacing: Space.s20) {
                    summary
                    if expenses.isEmpty {
                        EmptyState("No expenses in \(monthName).", systemImage: category.displaySymbol)
                    } else {
                        ExpenseDayList(expenses: expenses, code: code) { selectedExpense = $0 }
                    }
                }
                // Inside the scroll view, so it doesn't clip the surface's shadow.
                .padding(.horizontal, Space.margin)
                .padding(.bottom, Space.s20)
            }
        }
        .padding(.top, Space.s16)
        .presentationBackground(Color.canvas)
        .sheet(item: $selectedExpense) { expense in
            ExpenseForm(editing: expense, onDelete: { onDataChanged?() })
        }
        .sheet(isPresented: $showEditSheet) {
            CategoryEditSheet(category: category, activeMonth: activeMonth, onSaved: {
                onDataChanged?()
                dismiss()
            })
        }
    }

    /// The month, what was spent and of what budget; with a budget, the bar
    /// and what's left or over, as on Home's tile.
    private var summary: some View {
        VStack(alignment: .leading, spacing: Space.s12) {
            CategorySymbol(category, size: 56)
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: monthName)
                    .font(.subheadline)
                    .foregroundStyle(Color.inkSecondary)
                MoneyText(spent, code: code, style: .title)
                    .foregroundStyle(Color.ink)
                (budget > 0 ? Text("spent of \(Money.format(budget, code: code))") : Text("spent · no budget"))
                    .font(.subheadline)
                    .foregroundStyle(Color.inkSecondary)
            }
            .accessibilityElement(children: .combine)
            if let fraction {
                ProgressBar(fraction: fraction, insideSurface: true)
                    .accessibilityLabel("Share of the budget")
                status(fraction)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceStyle()
    }

    /// On track has no colour (D38): amber when close, coral when over.
    private func status(_ fraction: Double) -> some View {
        let words = spent > budget
            ? Text("\(Money.format(spent - budget, code: code)) over")
            : Text("\(Money.format(budget - spent, code: code)) left")
        let color: Color = switch BudgetStatus(fraction: fraction) {
        case .onTrack: .ink
        case .close: .amberText
        case .over: .coralText
        }
        return words
            .font(.amount(.subheadline))
            .foregroundStyle(color)
    }
}

#Preview {
    CategoryDetailSheet(category: previewCategories.first!, spent: 50.00, expenses: previewExpenses, activeMonth: .now)
}
