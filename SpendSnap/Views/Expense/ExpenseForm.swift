import SwiftUI
import SwiftData

/// The one expense form, for adding (in a month) and editing. Amount first,
/// on its own keypad, the merchant optional, the date and payment as pills,
/// then the category tiles. Adding, a switch at the top turns it into the
/// income form (4.1, D43): note, date and source tiles, the same keypad.
/// It edits income too (4.2).
struct ExpenseForm: View {
    @Environment(\.modelContext) private var ctx
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \CategoryEntity.name) private var categories: [CategoryEntity]
    @Query(sort: \CreditCard.name) private var cards: [CreditCard]
    @Query(sort: Settings.oldestFirst) private var settingsRow: [Settings]

    private let expense: Expense?
    private let income: Income?
    private let onDelete: (() -> Void)?
    private let allowedDates: ClosedRange<Date>

    @State private var amountText: String
    @State private var merchant: String
    @State private var date: Date
    @State private var method: PaymentMethod
    @State private var card: CreditCard?
    @State private var category: CategoryEntity?
    @State private var kind = Kind.expense
    @State private var source = IncomeSource.salary
    @State private var showCalendar = false
    @State private var showDeleteConfirm = false
    @State private var failure: Failure?
    @FocusState private var typingMerchant: Bool

    /// Adding in `month`, starting on the last day it allows.
    init(month: Date) {
        let dates = Self.dates(in: month)
        self.init(nil, nil, onDelete: nil, dates: dates, date: dates.upperBound)
    }

    init(editing expense: Expense, onDelete: (() -> Void)? = nil) {
        self.init(expense, nil, onDelete: onDelete, dates: Self.dates(in: expense.date, keeping: expense.date),
                  date: expense.date)
    }

    init(editing income: Income, onDelete: (() -> Void)? = nil) {
        self.init(nil, income, onDelete: onDelete, dates: Self.dates(in: income.date, keeping: income.date),
                  date: income.date)
        _amountText = State(initialValue: AmountParser.editString(income.amount))
        _merchant = State(initialValue: income.note)
        _kind = State(initialValue: .income)
        _source = State(initialValue: income.source)
    }

    private init(_ expense: Expense?, _ income: Income?, onDelete: (() -> Void)?,
                 dates: ClosedRange<Date>, date: Date) {
        self.expense = expense
        self.income = income
        self.onDelete = onDelete
        allowedDates = dates
        _amountText = State(initialValue: expense.map { AmountParser.editString($0.amount) } ?? "")
        _merchant = State(initialValue: expense?.merchant ?? "")
        _date = State(initialValue: date)
        _method = State(initialValue: expense?.method ?? .cash)
        _card = State(initialValue: expense?.card)
        _category = State(initialValue: expense?.category)
    }

    /// The month's first day up to today, never a day still to come. An entry
    /// already dated later (saved before this rule) keeps its date and can
    /// only move back, so opening it never changes it.
    private static func dates(in month: Date, keeping existing: Date? = nil) -> ClosedRange<Date> {
        let range = monthRange(for: month)
        let upper = max(range.lowerBound, min(Date(), range.upperBound), existing ?? .distantPast)
        return range.lowerBound...upper
    }

    private var isAdding: Bool { expense == nil && income == nil }
    private var currencyCode: String { settingsRow.first?.currencyCode ?? Settings.defaultCurrencyCode }
    private var amount: Decimal? { AmountParser.parse(amountText).flatMap { $0 > 0 ? $0 : nil } }
    private var canSave: Bool {
        kind == .income ? amount != nil : amount != nil && category != nil && (method == .cash || card != nil)
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(onClose: { dismiss() }) {
                IconButton(!isAdding ? "Save changes" : kind == .income ? "Add income" : "Add expense",
                           systemImage: "checkmark",
                           prominent: true, action: save)
                    .disabled(!canSave)
            }
            .padding(.horizontal, Space.margin)
            if isAdding { // an expense can't become income: they're different models (D27)
                Picker("Entry type", selection: $kind) {
                    Text("Expense").tag(Kind.expense)
                    Text("Income").tag(Kind.income)
                }
                .pickerStyle(.segmented)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge) // the system shows the large content viewer
                .padding(.horizontal, Space.margin)
                .padding(.top, Space.s8)
            }
            ScrollView {
                VStack(spacing: Space.s12) {
                    AmountDisplay(text: amountText, code: currencyCode)
                        .dynamicTypeSize(...DynamicTypeSize.xxxLarge) // already ~80 points; leaves room for the tiles
                        .padding(.top, isAdding ? Space.s8 : Space.s24) // the switch takes the rest
                        .onTapGesture { typingMerchant = false }
                    TextField(text: $merchant) {
                        kind == .income ? Text("Add a note") : Text("Add a merchant or note")
                    }
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.ink)
                        .focused($typingMerchant)
                        .onChange(of: merchant) { _, new in
                            if new.count > 40 { merchant = String(new.prefix(40)) } // capped as you type
                        }
                    pills
                    Group {
                        if kind == .income {
                            IncomeSourceRow(selected: $source)
                        } else {
                            CategoryTileRow(categories: categories, selected: $category)
                        }
                    }
                    .padding(.top, Space.s8)
                    if !isAdding {
                        Button { showDeleteConfirm = true } label: {
                            (kind == .income ? Text("Delete income") : Text("Delete expense"))
                                .font(.headline)
                                .foregroundStyle(.coralText)
                                .frame(maxWidth: .infinity, minHeight: Space.touchTarget)
                                .contentShape(.rect) // the whole row, not just the words
                        }
                        .buttonStyle(.pressable)
                        .padding(.vertical, Space.s16)
                        // An action sheet, as Calendar and Contacts confirm a delete the user chose.
                        .confirmationDialog(kind == .income ? Text("Delete this income?") : Text("Delete this expense?"),
                                            isPresented: $showDeleteConfirm, titleVisibility: .visible) {
                            Button(role: .destructive, action: delete) {
                                kind == .income ? Text("Delete Income") : Text("Delete Expense")
                            }
                            Button("Cancel", role: .cancel) {}
                        } message: {
                            Text("This can't be undone.")
                        }
                    }
                }
                .padding(.horizontal, Space.margin)
            }
            .scrollDismissesKeyboard(.interactively)
            // The keyboard stands in for the keypad while a merchant is typed.
            if !typingMerchant {
                AmountKeypad(text: $amountText, decimals: AmountEntry.maxDecimals(code: currencyCode))
                    .padding(Space.margin)
            }
        }
        .padding(.top, Space.s16)
        .presentationBackground(Color.canvas)
        // A full disk is the realistic cause; the error's own text means nothing to a user.
        .alert(failure == .delete ? (kind == .income ? Text("Couldn't Delete Income") : Text("Couldn't Delete Expense"))
                   : kind == .income ? Text("Couldn't Save Income") : Text("Couldn't Save Expense"),
               isPresented: Binding(get: { failure != nil }, set: { if !$0 { failure = nil } })) {
            Button("OK", role: .cancel) {}
        } message: {
            failure == .delete
                ? Text("The expense wasn't deleted. Make sure your iPhone has free storage, then try again.")
                : Text("Your changes weren't saved. Make sure your iPhone has free storage, then try again.")
        }
    }

    /// Side by side, the text capped at the largest standard size with the
    /// large content viewer, so the category tiles fit above the keypad (3.6).
    private var pills: some View {
        HStack(spacing: Space.s8) {
            Button { showCalendar = true } label: {
                Label {
                    Calendar.current.isDateInToday(date)
                        ? Text("Today") : Text(date.formatted(date: .abbreviated, time: .omitted))
                } icon: { Image(systemName: "calendar") }
            }
            .buttonStyle(.chip)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge) // before .popover, so the calendar keeps the user's size
            .accessibilityShowsLargeContentViewer()
            .popover(isPresented: $showCalendar) {
                DatePicker("Date", selection: $date, in: allowedDates, displayedComponents: .date)
                    .datePickerStyle(.graphical)
                    .labelsHidden()
                    .tint(.juniper)
                    .padding()
                    .presentationDetents([.medium])
                    .onChange(of: date) { showCalendar = false }
            }
            if kind == .expense { paymentMenu }
        }
    }

    private var paymentMenu: some View {
        Menu {
            Toggle(isOn: paying(nil)) { Label("Cash", systemImage: "banknote") }
            ForEach(cards) { c in
                Toggle(isOn: paying(c)) { Label(c.name, systemImage: "creditcard") }
            }
            if cards.isEmpty { Text("Add cards in Bills & Cards.") }
        } label: {
            // "Choose a card" when the expense's card was deleted.
            Label { method == .cash ? Text("Cash") : card.map { Text($0.name) } ?? Text("Choose a card") }
                icon: { Image(systemName: method == .cash ? "banknote" : "creditcard") }
        }
        .buttonStyle(.chip)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityShowsLargeContentViewer()
    }

    /// A toggle's binding, so tapping the ticked choice still sets it.
    private func paying(_ choice: CreditCard?) -> Binding<Bool> {
        Binding(
            get: { choice == nil ? method == .cash : method == .card && card?.persistentModelID == choice?.persistentModelID },
            set: { _ in method = choice == nil ? .cash : .card; card = choice }
        )
    }

    private func save() {
        guard canSave, let amount else { return }
        if kind == .income { return saveIncome(amount) }
        let target = expense ?? Expense(amount: amount)
        if expense == nil { ctx.insert(target) }
        let undo = expense.map(Self.restorer)
        target.amount = amount
        target.date = date
        target.monthKey = MonthUtil.monthKey(date)
        target.merchant = merchant.trimmingCharacters(in: .whitespacesAndNewlines)
        target.category = category
        target.method = method
        target.card = method == .card ? card : nil
        if commit(or: .save, undo: undo) { dismiss() }
    }

    /// Money in: its own model (D27), so no spending total, budget or card cycle reads it.
    private func saveIncome(_ amount: Decimal) {
        let target = income ?? Income(amount: amount)
        if income == nil { ctx.insert(target) }
        let undo = income.map(Self.restorer)
        target.amount = amount
        target.date = date
        target.monthKey = MonthUtil.monthKey(date)
        target.note = merchant.trimmingCharacters(in: .whitespacesAndNewlines)
        target.source = source
        if commit(or: .save, undo: undo) { dismiss() }
    }

    private func delete() {
        if let expense { ctx.delete(expense) } else if let income { ctx.delete(income) } else { return }
        if commit(or: .delete) {
            onDelete?()
            dismiss()
        }
    }

    private enum Failure { case save, delete }
    private enum Kind { case expense, income }

    /// Saves, or rolls back and shows the alert, leaving the form open with
    /// what was entered. Without the rollback the context keeps the half-made
    /// change, and the next unrelated save commits what the user was told failed.
    private func commit(or failed: Failure, undo: (() -> Void)? = nil) -> Bool {
        do {
            try ctx.save()
            WidgetRefresh.reloadAll()
            return true
        } catch {
            undo?()
            ctx.rollback()
            failure = failed
            return false
        }
    }

    /// Puts an edited expense's fields back through their setters. Rollback
    /// restores the stored values without telling the views that showed the
    /// unsaved ones, so Home would go on showing an edit that never saved.
    private static func restorer(_ e: Expense) -> () -> Void {
        let (amount, date, key, merchant) = (e.amount, e.date, e.monthKey, e.merchant)
        let (category, method, card) = (e.category, e.method, e.card)
        return {
            (e.amount, e.date, e.monthKey, e.merchant) = (amount, date, key, merchant)
            (e.category, e.method, e.card) = (category, method, card)
        }
    }

    private static func restorer(_ i: Income) -> () -> Void {
        let (amount, date, key, note, source) = (i.amount, i.date, i.monthKey, i.note, i.sourceRaw)
        return { (i.amount, i.date, i.monthKey, i.note, i.sourceRaw) = (amount, date, key, note, source) }
    }
}

extension Expense {
    /// What a list shows: the merchant (saved trimmed), else the category's name.
    var title: String { merchant.isEmpty ? category?.name ?? String(localized: "Uncategorized") : merchant }
}
