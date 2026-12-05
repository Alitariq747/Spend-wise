//
//  RecurringRuleForm.swift
//  SpendSnap
//
//  Adding and editing a bill or regular income (5.6): the expense form's amount,
//  keypad, chips and tiles, plus how often it repeats and, for bills, the
//  subscription flag and a reminder. Entries are created from it in 5.8.
//

import SwiftUI
import SwiftData

struct RecurringRuleForm: View {
    @Environment(\.modelContext) private var ctx
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \CategoryEntity.name) private var categories: [CategoryEntity]
    @Query(sort: \CreditCard.name) private var cards: [CreditCard]
    @Query(sort: Settings.oldestFirst) private var settingsRow: [Settings]

    private let rule: RecurringRule?
    @State private var amountText: String
    @State private var name: String
    @State private var kind: RecurringKind
    @State private var frequency: RecurringFrequency
    @State private var start: Date
    @State private var method: PaymentMethod
    @State private var card: CreditCard?
    @State private var category: CategoryEntity?
    @State private var source: IncomeSource
    @State private var isSubscription: Bool
    @State private var reminderDays: Int?
    @State private var saveFailed = false
    @State private var deleting: RecurringRule?
    @FocusState private var typingName: Bool

    /// Adds a rule, or edits `rule`. `subscription` ticks the flag on a new
    /// rule (the Subscriptions screen's add, 5.12).
    init(rule: RecurringRule? = nil, subscription: Bool = false) {
        self.rule = rule
        _amountText = State(initialValue: rule.map { AmountParser.editString($0.amount) } ?? "")
        _name = State(initialValue: rule?.name ?? "")
        _kind = State(initialValue: rule?.kind ?? .expense)
        _frequency = State(initialValue: rule?.frequency ?? .monthly)
        _start = State(initialValue: rule?.startDate ?? .now)
        _method = State(initialValue: rule?.paymentMethod ?? .cash)
        _card = State(initialValue: rule?.card)
        _category = State(initialValue: rule?.category)
        _source = State(initialValue: rule.flatMap { IncomeSource(rawValue: $0.incomeSourceRaw) } ?? .salary)
        _isSubscription = State(initialValue: rule?.isSubscription ?? subscription)
        // "On the day" (0) is no longer offered (5.10); a rule saved with it shows none.
        _reminderDays = State(initialValue: rule?.reminderDays.flatMap { BillAlertPlan.choices.contains($0) ? $0 : nil })
    }

    private var isExpense: Bool { kind == .expense }
    private var currencyCode: String { settingsRow.first?.currencyCode ?? Settings.defaultCurrencyCode }
    private var amount: Decimal? { AmountParser.parse(amountText).flatMap { $0 > 0 ? $0 : nil } }
    private var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var canSave: Bool {
        guard amount != nil, !trimmedName.isEmpty else { return false }
        return !isExpense || (category != nil && (method == .cash || card != nil))
    }

    /// A year back to a year ahead: a start years ago would have 5.8 create
    /// every entry since. An edited rule keeps a start outside that.
    private var startRange: ClosedRange<Date> {
        let cal = Calendar.current, today = cal.startOfDay(for: .now)
        let lower = cal.date(byAdding: .year, value: -1, to: today)!, upper = cal.date(byAdding: .year, value: 1, to: today)!
        return min(lower, rule?.startDate ?? lower)...max(upper, rule?.startDate ?? upper)
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(onClose: { dismiss() }) {
                IconButton(rule != nil ? "Save changes" : isExpense ? "Add bill" : "Add regular income",
                           systemImage: "checkmark", prominent: true, action: save)
                    .disabled(!canSave)
            }
            .padding(.horizontal, Space.margin)
            if rule == nil { // past entries would stay the other kind, so only when adding
                Picker("Entry type", selection: $kind) {
                    Text("Expense").tag(RecurringKind.expense)
                    Text("Income").tag(RecurringKind.income)
                }
                .pickerStyle(.segmented)
                .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                .padding(.horizontal, Space.margin)
                .padding(.top, Space.s8)
            }
            ScrollView {
                VStack(spacing: Space.s12) {
                    AmountDisplay(text: amountText, code: currencyCode)
                        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                        .padding(.top, Space.s8)
                        .onTapGesture { typingName = false }
                    TextField(text: $name) { isExpense ? Text("Name, like Rent or Netflix") : Text("Name, like Salary") }
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.ink)
                        .focused($typingName)
                        .onChange(of: name) { _, new in if new.count > 40 { name = String(new.prefix(40)) } }
                    chips
                    backfillHint
                    Group {
                        if isExpense {
                            CategoryTileRow(categories: categories, selected: $category)
                        } else {
                            IncomeSourceRow(selected: $source)
                        }
                    }
                    .padding(.top, Space.s8)
                    if rule != nil {
                        Text("Changes apply from the next entry.")
                            .font(.footnote)
                            .foregroundStyle(.inkSecondary)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    if let rule { actions(rule) }
                }
                .padding(.horizontal, Space.margin)
            }
            .scrollDismissesKeyboard(.interactively)
            if !typingName {
                AmountKeypad(text: $amountText, decimals: AmountEntry.maxDecimals(code: currencyCode))
                    .padding(Space.margin)
            }
        }
        .padding(.top, Space.s16)
        .presentationBackground(Color.canvas)
        .task { // a new bill starts on the default payment (6.7), as a new expense does
            if rule == nil, let settings = settingsRow.first { (method, card) = settings.defaultPayment(from: cards) }
        }
        .followsCategoryMerge($category)
        .alert(isExpense ? "Couldn't Save Bill" : "Couldn't Save Income", isPresented: $saveFailed) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your changes weren't saved. Make sure your iPhone has free storage, then try again.")
        }
        .modifier(BillDeleteDialog(rule: $deleting, onDeleted: { dismiss() }))
    }

    /// Pause or resume, and delete (5.7). Both save at once, as the expense
    /// form's delete does; edits not yet saved stay in the form.
    private func actions(_ rule: RecurringRule) -> some View {
        VStack(spacing: 0) {
            actionButton(rule.isActive ? (isExpense ? Text("Pause bill") : Text("Pause income"))
                         : (isExpense ? Text("Resume bill") : Text("Resume income")), color: .ink) {
                saveFailed = !rule.setActive(!rule.isActive, in: ctx)
            }
            actionButton(isExpense ? Text("Delete bill") : Text("Delete income"), color: .coralText) { deleting = rule }
        }
        .padding(.vertical, Space.s8)
    }

    private func actionButton(_ title: Text, color: Color, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            title
                .font(.headline)
                .foregroundStyle(color)
                .frame(maxWidth: .infinity, minHeight: Space.touchTarget)
                .contentShape(.rect)
        }
        .buttonStyle(.pressable)
    }

    /// When it starts and repeats; for a bill also how it's paid, the
    /// subscription flag and reminder. Each row stacks when it doesn't fit.
    private var chips: some View {
        VStack(spacing: Space.s4) {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Space.s8) { startChip; frequencyChip }
                VStack(spacing: Space.s4) { startChip; frequencyChip }
            }
            if isExpense {
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: Space.s8) { payment; subscription; reminder }
                    VStack(spacing: Space.s4) {
                        HStack(spacing: Space.s8) { payment; subscription }
                        reminder
                    }
                }
            }
        }
    }

    /// When adding with a past start, what saving will log (5.8): every
    /// occurrence from the start to today.
    @ViewBuilder private var backfillHint: some View {
        let cal = MonthUtil.gregorian
        if rule == nil, start < cal.startOfDay(for: .now) {
            let dates = RecurrenceSchedule.occurrences(after: nil, through: .now, from: start, every: frequency, calendar: cal)
            if let first = dates.first, let last = dates.last {
                Group {
                    if dates.count == 1 {
                        Text("Logs 1 entry, for \(Self.day(first)).")
                    } else {
                        Text("Logs \(dates.count) entries, from \(Self.day(first)) to \(Self.day(last)).")
                    }
                }
                .font(.footnote)
                .foregroundStyle(.inkSecondary)
                .multilineTextAlignment(.center)
            }
        }
    }

    /// "31 Aug", with the year when it isn't this one.
    private static func day(_ date: Date) -> String {
        let cal = MonthUtil.gregorian, style = Date.FormatStyle(calendar: cal).day().month()
        return date.formatted(cal.isDate(date, equalTo: .now, toGranularity: .year) ? style : style.year())
    }

    private var startChip: some View {
        DateChip(date: $start, range: startRange) { Text("Starts \($0.formatted(date: .abbreviated, time: .omitted))") }
    }

    private var frequencyChip: some View {
        menuChip("How often", value: frequencyName(frequency), systemImage: "repeat") {
            Picker(selection: $frequency) {
                ForEach(RecurringFrequency.allCases) { frequencyName($0).tag($0) }
            } label: {}
        }
    }

    private var payment: some View { PaymentChip(method: $method, card: $card, cards: cards) }

    private var subscription: some View {
        Button { isSubscription.toggle() } label: {
            Label { Text("Subscription") } icon: { if isSubscription { Image(systemName: "checkmark") } }
        }
        .buttonStyle(.chip(selected: isSubscription))
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .accessibilityShowsLargeContentViewer()
    }

    private var reminder: some View {
        menuChip("Reminder", value: reminderName(reminderDays), systemImage: reminderDays == nil ? "bell.slash" : "bell") {
            Picker(selection: $reminderDays) {
                ForEach([nil] + BillAlertPlan.choices.map(Optional.some), id: \.self) { reminderName($0).tag($0) }
            } label: {}
        }
    }

    /// A chip showing the current choice; VoiceOver reads its name, then the choice.
    private func menuChip(_ title: LocalizedStringKey, value: Text, systemImage: String,
                          @ViewBuilder content: () -> some View) -> some View {
        Menu(content: content) { Label { value } icon: { Image(systemName: systemImage) } }
            .buttonStyle(.chip)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .accessibilityShowsLargeContentViewer()
            .accessibilityLabel(Text(title))
            .accessibilityValue(value)
    }

    private func frequencyName(_ frequency: RecurringFrequency) -> Text {
        switch frequency {
        case .weekly: Text("Weekly")
        case .biweekly: Text("Every 2 weeks")
        case .monthly: Text("Monthly")
        case .yearly: Text("Yearly")
        }
    }

    private func reminderName(_ days: Int?) -> Text {
        switch days {
        case nil: Text("No reminder")
        case 1: Text("1 day before")
        case let days?: Text("\(days) days before")
        }
    }

    /// Income keeps no category, card, subscription flag or reminder (5.6).
    private func save() {
        guard canSave, let amount else { return }
        let target = rule ?? RecurringRule(name: trimmedName, amount: amount)
        if rule == nil { ctx.insert(target) }
        let undo = rule.map(Self.restorer)
        (target.name, target.amount, target.kind, target.frequency, target.startDate)
            = (trimmedName, amount, kind, frequency, start)
        target.category = isExpense ? category : nil
        target.paymentMethod = isExpense ? method : .cash
        target.card = isExpense && method == .card ? card : nil
        target.incomeSourceRaw = isExpense ? "" : source.rawValue
        target.isSubscription = isExpense && isSubscription
        target.reminderDays = isExpense ? reminderDays : nil
        do {
            try ctx.save()
            WidgetRefresh.reloadAll()
            if target.reminderDays != nil { // asks the first time; the save above already reschedules
                NotificationScheduler.requestAuthorizationIfNeeded(onDenied: nil, then: NotificationScheduler.requestReschedule)
            }
            dismiss()
        } catch {
            undo?() // rollback alone doesn't redraw views that showed the unsaved values
            ctx.rollback()
            saveFailed = true
        }
    }

    private static func restorer(_ r: RecurringRule) -> () -> Void {
        let (name, amount, kind, frequency, start) = (r.name, r.amount, r.kindRaw, r.frequencyRaw, r.startDate)
        let (category, method, card, source) = (r.category, r.paymentMethodRaw, r.card, r.incomeSourceRaw)
        let (subscription, reminder) = (r.isSubscription, r.reminderDays)
        return {
            (r.name, r.amount, r.kindRaw, r.frequencyRaw, r.startDate) = (name, amount, kind, frequency, start)
            (r.category, r.paymentMethodRaw, r.card, r.incomeSourceRaw) = (category, method, card, source)
            (r.isSubscription, r.reminderDays) = (subscription, reminder)
        }
    }
}
