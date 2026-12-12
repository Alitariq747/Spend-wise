//
//  HistoryRows.swift
//  SpendSnap
//

import SwiftUI
import SwiftData

/// A row in History: an expense, or income (4.2), which no total counts (D27).
enum HistoryEntry: Identifiable {
    case expense(Expense)
    case income(Income)

    var id: PersistentIdentifier {
        switch self {
        case .expense(let e): e.persistentModelID
        case .income(let i): i.persistentModelID
        }
    }

    var date: Date {
        switch self {
        case .expense(let e): e.date
        case .income(let i): i.date
        }
    }

    var monthKey: String {
        switch self {
        case .expense(let e): e.monthKey
        case .income(let i): i.monthKey
        }
    }

    /// What it adds to a day's or month's total: nothing for income.
    var spent: Decimal? {
        if case .expense(let e) = self { e.amount } else { nil }
    }
}

/// The cards and categories History's rows name, read from live queries (12.0e).
///
/// Never read them through `expense.card` or `expense.category`: when a delete
/// syncs in from another device, the link can still lead to a row that is gone,
/// and reading any property of it stops the app. Only the link's id is read here.
struct EntryLooks {
    typealias Category = (name: String, symbol: String, tone: CategoryTone)
    private let cards: [PersistentIdentifier: String]
    private let categories: [PersistentIdentifier: Category]

    init(_ cards: [CreditCard], _ categories: [CategoryEntity]) {
        self.cards = Dictionary(cards.map { ($0.persistentModelID, $0.name) }) { a, _ in a }
        self.categories = Dictionary(categories.map {
            ($0.persistentModelID, ($0.name, $0.displaySymbol, $0.displayTone))
        }) { a, _ in a }
    }

    func card(of e: Expense) -> String? { e.card.flatMap { cards[$0.persistentModelID] } }
    func category(of e: Expense) -> Category? { e.category.flatMap { categories[$0.persistentModelID] } }
}

/// A section header in History: a day (or, in search results, a month) and
/// its spending at the trailing end; none when it holds only income. Pinned while its rows scroll, so it carries
/// the canvas behind it.
struct HistorySectionHeader: View {
    let title: String
    /// What VoiceOver reads for the title ("Monday, 24 November").
    let spokenTitle: String
    let total: Decimal?
    let code: String
    @Environment(\.dynamicTypeSize) private var typeSize

    init(day: Date, total: Decimal?, code: String) {
        title = Self.label(day, template: "EEEMMMd")
        spokenTitle = Self.label(day, template: "EEEEMMMMd")
        (self.total, self.code) = (total, code)
    }

    /// "November", or "November 2025" when it isn't this year.
    init(month: Date, total: Decimal?, code: String) {
        title = MonthTitleMenu.title(month)
        spokenTitle = title
        (self.total, self.code) = (total, code)
    }

    var body: some View {
        // Stacked at accessibility sizes, where side by side breaks both words.
        let layout = AnyLayout.rowOrColumn(typeSize.isAccessibilitySize, spacing: Space.s4)
        layout {
            Text(verbatim: title)
            if !typeSize.isAccessibilitySize { Spacer(minLength: Space.s8) }
            if let total { MoneyText(total, code: code) }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .font(.smallLabel)
        .foregroundStyle(Color.inkSecondary)
        .padding(.vertical, Space.s8)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: total.map { "\(spokenTitle), \(Money.format($0, code: code))" } ?? spokenTitle))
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

/// One expense or income in History. The whole row is the button that opens
/// it. Income is marked as money in by a plus sign, in Juniper (Appendix D).
struct HistoryRow: View {
    let entry: HistoryEntry
    let looks: EntryLooks
    let code: String
    /// Search results span months, so their rows say which day.
    var showsDate = false
    let onOpen: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Button(action: onOpen) {
            HStack(alignment: typeSize.isAccessibilitySize ? .top : .center, spacing: Space.s12) {
                symbol
                let layout = AnyLayout.rowOrColumn(typeSize.isAccessibilitySize, spacing: Space.s4)
                layout {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(verbatim: title)
                            .font(.body)
                            .foregroundStyle(Color.ink)
                            .lineLimit(typeSize.isAccessibilitySize ? 3 : 1)
                        Text(verbatim: detail)
                            .font(.subheadline)
                            .foregroundStyle(Color.inkSecondary)
                            .lineLimit(typeSize.isAccessibilitySize ? 3 : 1)
                    }
                    if !typeSize.isAccessibilitySize { Spacer(minLength: Space.s8) }
                    Text(verbatim: amount)
                        .font(.body.weight(.medium))
                        .foregroundStyle(entry.spent == nil ? Color.juniper : Color.ink)
                }
            }
            .padding(.vertical, Space.s4)
            .contentShape(Rectangle())
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: ListText.spoken([title, amount, detail])))
        .accessibilityHint(entry.spent == nil ? Text("Opens the income") : Text("Opens the expense"))
        // Combining the children inside a List row drops the button trait.
        .accessibilityAddTraits(.isButton)
    }

    @ViewBuilder private var symbol: some View {
        switch entry {
        case .expense(let expense):
            let category = looks.category(of: expense)
            CategorySymbol(systemImage: category?.symbol ?? CategoryLook.fallbackSymbol, tone: (category?.tone ?? .stone).pair)
        case .income(let income):
            CategorySymbol(systemImage: income.source.symbol, tone: .sage)
        }
    }

    /// The merchant (saved trimmed), else the category's name.
    private var title: String {
        switch entry {
        case .expense(let expense):
            expense.merchant.isEmpty ? looks.category(of: expense)?.name ?? String(localized: "Uncategorized") : expense.merchant
        case .income(let income): income.title
        }
    }

    private var amount: String {
        switch entry {
        case .expense(let expense): Money.format(expense.amount, code: code)
        case .income(let income): Money.signed(income.amount, code: code)
        }
    }

    /// "Groceries · Cash"; just how it was paid when the title is already the
    /// category; "Freelance · Income", or just "Income" when the title is the
    /// source; "24 Nov · " first in search results.
    private var detail: String {
        var parts: [String]
        switch entry {
        case .expense(let expense):
            parts = [expense.payment == .cash ? String(localized: "Cash")
                : looks.card(of: expense) ?? String(localized: "Card")]
            if !expense.merchant.isEmpty {
                parts.insert(looks.category(of: expense)?.name ?? String(localized: "Uncategorized"), at: 0)
            }
        case .income(let income):
            parts = [String(localized: "Income")]
            if !income.note.isEmpty { parts.insert(String(localized: income.source.name), at: 0) }
        }
        if showsDate { parts.insert(Self.shortDate.string(from: entry.date), at: 0) }
        return ListText.shown(parts)
    }

    private static let shortDate: DateFormatter = {
        let f = DateFormatter()
        f.calendar = MonthUtil.gregorian
        f.setLocalizedDateFormatFromTemplate("MMMd")
        return f
    }()
}

/// Expenses by day, newest first, each day with its total, as History draws
/// them. The card and category detail sheets show their expenses with it.
struct ExpenseDayList: View {
    let expenses: [Expense]
    let code: String
    let onOpen: (Expense) -> Void
    @Query private var cards: [CreditCard]
    @Query private var categories: [CategoryEntity]

    var body: some View {
        let looks = EntryLooks(cards, categories)
        let cal = MonthUtil.gregorian
        let days = Dictionary(grouping: expenses) { cal.startOfDay(for: $0.date) }
            .sorted { $0.key > $1.key }
        VStack(alignment: .leading, spacing: Space.s8) {
            ForEach(days, id: \.key) { day, unsorted in
                let list = unsorted.sorted { $0.date > $1.date }
                VStack(alignment: .leading, spacing: 0) {
                    HistorySectionHeader(day: day, total: list.reduce(Decimal.zero) { $0 + $1.amount }, code: code)
                    ForEach(list, id: \.persistentModelID) { expense in
                        HistoryRow(entry: .expense(expense), looks: looks, code: code) { onOpen(expense) }
                            .buttonStyle(.pressable)
                            .padding(.vertical, Space.s4)
                        if expense.persistentModelID != list.last?.persistentModelID {
                            Rectangle().fill(Color.hairline).frame(height: 1)
                                .padding(.leading, 40 + Space.s12)
                        }
                    }
                }
            }
        }
    }
}

extension Income {
    /// What a list shows: the note, else the source's name.
    var title: String { note.isEmpty ? String(localized: source.name) : note }
}
