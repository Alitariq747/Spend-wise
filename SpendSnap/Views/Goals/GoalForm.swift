//
//  GoalForm.swift
//  SpendSnap
//
//  Creating a savings goal (7.3, D19) and editing or deleting one (7.4): the
//  target on the expense form's keypad, a name, an optional date, and a symbol
//  and tone from the category picker (D40). Money goes in from the detail.
//

import SwiftUI
import SwiftData

struct GoalForm: View {
    @Environment(\.modelContext) private var ctx
    @Environment(\.dismiss) private var dismiss
    @Query(sort: Settings.oldestFirst) private var settingsRow: [Settings]

    private let goal: SavingsGoal?
    private let onDelete: () -> Void
    @State private var amountText: String
    @State private var name: String
    @State private var symbol: String
    @State private var tone: CategoryTone
    @State private var hasDate: Bool
    @State private var date: Date
    @State private var confirmDelete = false
    /// The symbol picker takes the keypad's place, so it has the room it needs.
    @State private var pickingLook = false
    @State private var saveFailed = false
    @FocusState private var typingName: Bool

    /// A new goal, or `goal` to edit; `onDelete` runs after it's deleted.
    init(editing goal: SavingsGoal? = nil, onDelete: @escaping () -> Void = {}) {
        self.goal = goal
        self.onDelete = onDelete
        _amountText = State(initialValue: goal.map { AmountParser.editString($0.targetAmount) } ?? "")
        _name = State(initialValue: goal?.name ?? "")
        _symbol = State(initialValue: goal?.displaySymbol ?? SavingsGoal.defaultSymbol)
        _tone = State(initialValue: goal?.displayTone ?? SavingsGoal.defaultTone)
        _hasDate = State(initialValue: goal?.targetDate != nil)
        _date = State(initialValue: goal?.targetDate ?? Calendar.current.date(byAdding: .year, value: 1, to: .now) ?? .now)
    }

    private var currencyCode: String { settingsRow.first?.currencyCode ?? Settings.defaultCurrencyCode }
    private var amount: Decimal? { AmountParser.parse(amountText).flatMap { $0 > 0 ? $0 : nil } }
    private var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var canSave: Bool { amount != nil && !trimmedName.isEmpty }

    /// From tomorrow: a goal due today has nothing left to plan. An edited
    /// goal keeps a date already gone by.
    private var dateRange: ClosedRange<Date> {
        let cal = Calendar.current, today = cal.startOfDay(for: .now)
        let lower = cal.date(byAdding: .day, value: 1, to: today)!
        return min(lower, goal?.targetDate ?? lower)...cal.date(byAdding: .year, value: 50, to: today)!
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(goal == nil ? "New goal" : "Edit goal", onClose: { dismiss() }) {
                IconButton(goal == nil ? "Add goal" : "Save changes", systemImage: "checkmark", prominent: true, action: save)
                    .disabled(!canSave)
            }
            .padding(.horizontal, Space.margin)
            ScrollView {
                VStack(spacing: Space.s12) {
                    Button {
                        typingName = false
                        pickingLook.toggle()
                    } label: {
                        CategorySymbol(systemImage: symbol, tone: tone.pair, size: 56)
                    }
                    .buttonStyle(.pressable)
                    .accessibilityLabel("Symbol and colour")
                    .accessibilityValue(Text(tone.name))
                    .padding(.top, Space.s8)
                    AmountDisplay(text: amountText, code: currencyCode, label: "Target")
                        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                        .onTapGesture { typingName = false; pickingLook = false }
                    TextField("Name, like New car or Holiday", text: $name)
                        .multilineTextAlignment(.center)
                        .foregroundStyle(.ink)
                        .focused($typingName)
                        .onChange(of: name) { _, new in if new.count > 40 { name = String(new.prefix(40)) } }
                    dateChips
                    if pickingLook {
                        SymbolPicker(symbol: $symbol, tone: $tone)
                            .padding(.top, Space.s8)
                    }
                    if goal != nil { deleteButton }
                }
                .padding(.horizontal, Space.margin)
            }
            .scrollDismissesKeyboard(.interactively)
            if !typingName && !pickingLook {
                AmountKeypad(text: $amountText, decimals: AmountEntry.maxDecimals(code: currencyCode))
                    .padding(Space.margin)
            }
        }
        .padding(.top, Space.s16)
        .presentationBackground(Color.canvas)
        .onChange(of: typingName) { _, typing in if typing { pickingLook = false } }
        .confirmationDialog(Text("Delete this goal?"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("Delete Goal", role: .destructive, action: delete)
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("The money recorded in it goes too. Your spending doesn't change.")
        }
        .alert("Couldn't Save Goal", isPresented: $saveFailed) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your changes weren't saved. Make sure your iPhone has free storage, then try again.")
        }
    }

    /// No date until one is added; then the date and a way to take it off.
    @ViewBuilder private var dateChips: some View {
        if hasDate {
            ViewThatFits(in: .horizontal) {
                HStack(spacing: Space.s8) { dateChip; noDateChip }
                VStack(spacing: Space.s4) { dateChip; noDateChip }
            }
        } else {
            chip("Add a date", systemImage: "calendar.badge.plus") { hasDate = true }
        }
    }

    private var dateChip: some View {
        DateChip(date: $date, range: dateRange) { Text("By \($0.formatted(date: .abbreviated, time: .omitted))") }
    }

    private var noDateChip: some View {
        chip("No date", systemImage: "xmark") { hasDate = false }
    }

    private func chip(_ title: LocalizedStringKey, systemImage: String, action: @escaping () -> Void) -> some View {
        Button(action: action) { Label(title, systemImage: systemImage) }
            .buttonStyle(.chip)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .accessibilityShowsLargeContentViewer()
    }

    private var deleteButton: some View {
        Button { confirmDelete = true } label: {
            Text("Delete goal")
                .font(.headline)
                .foregroundStyle(.coralText)
                .frame(maxWidth: .infinity, minHeight: Space.touchTarget)
                .contentShape(.rect)
        }
        .buttonStyle(.pressable)
        .padding(.vertical, Space.s8)
    }

    private func save() {
        guard canSave, let amount else { return }
        let target = goal ?? SavingsGoal(name: trimmedName, emoji: "", targetAmount: amount)
        if goal == nil { ctx.insert(target) }
        let undo = goal.map(Self.restorer)
        (target.name, target.targetAmount, target.targetDate) = (trimmedName, amount, hasDate ? date : nil)
        (target.symbolName, target.toneRaw) = (symbol, tone.rawValue)
        do {
            try ctx.save()
            WidgetRefresh.reloadAll()
            dismiss()
        } catch {
            undo?() // rollback alone doesn't redraw views that showed the unsaved values
            ctx.rollback()
            saveFailed = true
        }
    }

    private static func restorer(_ g: SavingsGoal) -> () -> Void {
        let (name, target, date, symbol, tone) = (g.name, g.targetAmount, g.targetDate, g.symbolName, g.toneRaw)
        return { (g.name, g.targetAmount, g.targetDate, g.symbolName, g.toneRaw) = (name, target, date, symbol, tone) }
    }

    /// Its contributions go with it (`.cascade`).
    private func delete() {
        guard let goal else { return }
        ctx.delete(goal)
        do {
            try ctx.save()
            WidgetRefresh.reloadAll()
            dismiss()
            onDelete()
        } catch {
            ctx.rollback()
            saveFailed = true
        }
    }
}
