//
//  HistoryRows.swift
//  SpendSnap
//

import SwiftUI

/// A day's header in History: the day, and its total at the trailing end.
/// Pinned while its rows scroll, so it carries the canvas behind it.
struct HistoryDayHeader: View {
    let day: Date
    let total: Decimal
    let code: String
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        // Stacked at accessibility sizes, where side by side breaks both words.
        let layout = AnyLayout.rowOrColumn(typeSize.isAccessibilitySize, spacing: Space.s4)
        layout {
            Text(verbatim: Self.label(day, template: "EEEMMMd"))
            if !typeSize.isAccessibilitySize { Spacer(minLength: Space.s8) }
            MoneyText(total, code: code)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .font(.smallLabel)
        .foregroundStyle(Color.inkSecondary)
        .padding(.vertical, Space.s8)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: "\(Self.label(day, template: "EEEEMMMMd")), \(Money.format(total, code: code))"))
        .accessibilityAddTraits(.isHeader)
    }

    /// "Today", "Yesterday", or the date without its year ("Mon, 24 Nov").
    static func label(_ day: Date, template: String) -> String {
        let cal = MonthUtil.gregorian
        if cal.isDateInToday(day) { return String(localized: "Today") }
        if cal.isDateInYesterday(day) { return String(localized: "Yesterday") }
        let f = DateFormatter()
        f.calendar = cal
        f.setLocalizedDateFormatFromTemplate(template)
        return f.string(from: day)
    }
}

/// One expense in History. The whole row is the button that opens it.
struct HistoryRow: View {
    let expense: Expense
    let code: String
    let onOpen: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Button(action: onOpen) {
            HStack(alignment: typeSize.isAccessibilitySize ? .top : .center, spacing: Space.s12) {
                symbol
                let layout = AnyLayout.rowOrColumn(typeSize.isAccessibilitySize, spacing: Space.s4)
                layout {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(verbatim: expense.title)
                            .font(.body)
                            .foregroundStyle(Color.ink)
                            .lineLimit(typeSize.isAccessibilitySize ? 3 : 1)
                        Text(verbatim: detail)
                            .font(.subheadline)
                            .foregroundStyle(Color.inkSecondary)
                            .lineLimit(typeSize.isAccessibilitySize ? 3 : 1)
                    }
                    if !typeSize.isAccessibilitySize { Spacer(minLength: Space.s8) }
                    MoneyText(expense.amount, code: code)
                        .font(.body.weight(.medium))
                        .foregroundStyle(Color.ink)
                }
            }
            .padding(.vertical, Space.s4)
            .contentShape(Rectangle())
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: "\(expense.title), \(Money.format(expense.amount, code: code)), \(detail)"))
        .accessibilityHint("Opens the expense")
        // Combining the children inside a List row drops the button trait.
        .accessibilityAddTraits(.isButton)
    }

    @ViewBuilder private var symbol: some View {
        if let category = expense.category {
            CategorySymbol(category)
        } else {
            CategorySymbol(systemImage: CategoryLook.fallbackSymbol, tone: .stone)
        }
    }

    /// "Groceries · Cash"; just how it was paid when the title is already the category.
    private var detail: String {
        let paid = expense.method == .cash ? String(localized: "Cash")
            : expense.card?.name ?? String(localized: "Card")
        guard !expense.merchant.isEmpty else { return paid }
        let category = expense.category?.name ?? String(localized: "Uncategorized")
        return "\(category) · \(paid)"
    }
}
