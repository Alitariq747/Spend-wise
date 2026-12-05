//
//  GoalForm.swift
//  SpendSnap
//
//  Creating a savings goal (7.3, D19): the target on the expense form's
//  keypad, a name, an optional date, and a symbol and tone from the category
//  picker (D40). Adding money comes with the goal's detail in 7.4.
//

import SwiftUI
import SwiftData

struct GoalForm: View {
    @Environment(\.modelContext) private var ctx
    @Environment(\.dismiss) private var dismiss
    @Query(sort: Settings.oldestFirst) private var settingsRow: [Settings]

    @State private var amountText = ""
    @State private var name = ""
    @State private var symbol = SavingsGoal.defaultSymbol
    @State private var tone = SavingsGoal.defaultTone
    @State private var hasDate = false
    @State private var date = Calendar.current.date(byAdding: .year, value: 1, to: .now) ?? .now
    /// The symbol picker takes the keypad's place, so it has the room it needs.
    @State private var pickingLook = false
    @State private var saveFailed = false
    @FocusState private var typingName: Bool

    private var currencyCode: String { settingsRow.first?.currencyCode ?? Settings.defaultCurrencyCode }
    private var amount: Decimal? { AmountParser.parse(amountText).flatMap { $0 > 0 ? $0 : nil } }
    private var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }
    private var canSave: Bool { amount != nil && !trimmedName.isEmpty }

    /// From tomorrow: a goal due today has nothing left to plan.
    private var dateRange: ClosedRange<Date> {
        let cal = Calendar.current, today = cal.startOfDay(for: .now)
        return cal.date(byAdding: .day, value: 1, to: today)!...cal.date(byAdding: .year, value: 50, to: today)!
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader("New goal", onClose: { dismiss() }) {
                IconButton("Add goal", systemImage: "checkmark", prominent: true, action: save)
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

    private func save() {
        guard canSave, let amount else { return }
        let goal = SavingsGoal(name: trimmedName, emoji: "", targetAmount: amount,
                               targetDate: hasDate ? date : nil)
        (goal.symbolName, goal.toneRaw) = (symbol, tone.rawValue)
        ctx.insert(goal)
        do {
            try ctx.save()
            WidgetRefresh.reloadAll()
            dismiss()
        } catch {
            ctx.rollback() // a new row: nothing on screen showed it yet
            saveFailed = true
        }
    }
}
