//
//  PayoffPlanSheet.swift
//  SpendSnap
//
//  A card's payoff plan (5.14, D20, Pro): what's owed from before, the yearly
//  rate and the monthly payment, typed on the expense form's keypad, with the
//  result updating as each value changes.
//

import SwiftUI
import SwiftData

extension CreditCard {
    /// What's left on this card's part-paid statements, from their payment rows
    /// and card spending (`PayoffBalance`). Expenses are only read for a
    /// statement with a partial payment.
    var partPaidRest: Decimal {
        let rows = statementPayments ?? []
        return Dictionary(grouping: rows, by: \.statementKey).reduce(Decimal.zero) { sum, group in
            guard let latest = StatementPayment.latest(group.value), !latest.paidInFull, latest.amountPaid > 0,
                  let cycle = PayoffBalance.statement(forKey: group.key, statementDay: statementDay, dueDay: dueDay)
            else { return sum }
            let total = (expenses ?? []).filter { $0.payment == .card && $0.date >= cycle.start && $0.date < cycle.end }
                .reduce(Decimal.zero) { $0 + $1.amount }
            return sum + PayoffBalance.rest(total: total, payments: group.value.map(\.statusPayment))
        }
    }
}

/// When a plan clears the card, or that it never does.
struct PayoffSummary: View {
    let result: PayoffPlan.Result
    let code: String
    var alignment: HorizontalAlignment = .leading

    var body: some View {
        VStack(alignment: alignment, spacing: Space.s4) {
            switch result {
            case .nothingOwed:
                Text("Nothing owed on this card.")
                    .foregroundStyle(Color.inkSecondary)
            case let .paidOff(payments, last, interest):
                let month = last.formatted(Date.FormatStyle(calendar: MonthUtil.gregorian).month(.wide).year())
                Text("Paid off by \(month)", comment: "The month a card's last planned payment falls in")
                    .font(.statusSentence)
                    .foregroundStyle(Color.ink)
                Group {
                    if interest > 0 {
                        Text("^[\(payments) payment](inflect: true) · \(Money.format(interest, code: code)) interest")
                    } else {
                        Text("^[\(payments) payment](inflect: true) · no interest")
                    }
                }
                .foregroundStyle(Color.inkSecondary)
            case .never:
                Text("At this payment it never clears. Pay more each month.")
                    .foregroundStyle(Color.coralText)
            }
        }
        .multilineTextAlignment(alignment == .center ? .center : .leading)
        .accessibilityElement(children: .combine)
    }
}

struct PayoffPlanSheet: View {
    private enum Field { case owed, rate, payment }

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var ctx

    let card: CreditCard
    /// Left on part-paid statements, added to what's owed from before.
    let rest: Decimal
    let firstPayment: Date
    let code: String

    @State private var owedText: String
    @State private var rateText: String
    @State private var paymentText: String
    @State private var field: Field
    @State private var confirmRemove = false
    @State private var failed = false

    init(card: CreditCard, rest: Decimal, firstPayment: Date, code: String) {
        (self.card, self.rest, self.firstPayment, self.code) = (card, rest, firstPayment, code)
        func prefill(_ value: Decimal) -> String { value > 0 ? AmountParser.editString(value) : "" }
        _owedText = State(initialValue: prefill(card.amountOwed))
        _rateText = State(initialValue: prefill(card.yearlyRate))
        _paymentText = State(initialValue: prefill(card.plannedPayment))
        _field = State(initialValue: card.plannedPayment > 0 ? .payment : .owed)
    }

    private var owed: Decimal { AmountParser.parse(owedText) ?? 0 }
    private var rate: Decimal { AmountParser.parse(rateText) ?? 0 }
    private var payment: Decimal { AmountParser.parse(paymentText) ?? 0 }
    private var text: Binding<String> {
        switch field {
        case .owed: $owedText
        case .rate: $rateText
        case .payment: $paymentText
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader("Payoff plan", onClose: { dismiss() }) {
                IconButton("Save plan", systemImage: "checkmark", prominent: true) { save(owed, rate, payment) }
                    .disabled(payment <= 0 || owed + rest <= 0)
            }
            .padding(.horizontal, Space.margin)
            ScrollView {
                VStack(spacing: Space.s12) {
                    ViewThatFits(in: .horizontal) {
                        HStack(spacing: Space.s8) { chips }
                        VStack(spacing: Space.s4) { chips }
                    }
                    // As the bill form's Expense / Income switch: room for the keypad.
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                    .accessibilityShowsLargeContentViewer()
                    AmountDisplay(text: text.wrappedValue, code: code, percent: field == .rate, label: label)
                        .dynamicTypeSize(...DynamicTypeSize.xxxLarge) // as in the expense form
                        .padding(.top, Space.s8)
                    caption
                        .font(.footnote)
                        .foregroundStyle(Color.inkSecondary)
                        .multilineTextAlignment(.center)
                    if payment > 0 {
                        PayoffSummary(result: PayoffPlan.plan(owed: owed + rest, yearlyRate: rate, payment: payment,
                                                              firstPayment: firstPayment,
                                                              fractionDigits: AmountEntry.maxDecimals(code: code)),
                                      code: code, alignment: .center)
                            .padding(.top, Space.s8)
                    }
                    if card.plannedPayment > 0 { removeButton }
                }
                .padding(.horizontal, Space.margin)
            }
            AmountKeypad(text: text, decimals: field == .rate ? 2 : AmountEntry.maxDecimals(code: code))
                .padding(Space.margin)
        }
        .padding(.top, Space.s16)
        .presentationBackground(Color.canvas)
        .alert(Text("Couldn't Save Plan"), isPresented: $failed) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your changes weren't saved. Make sure your iPhone has free storage, then try again.")
        }
    }

    @ViewBuilder private var chips: some View {
        chip(.owed, "Owed")
        chip(.rate, "Yearly rate")
        chip(.payment, "Each month")
    }

    private func chip(_ f: Field, _ title: LocalizedStringKey) -> some View {
        Button(title) { field = f }
            .buttonStyle(.chip(selected: field == f))
    }

    private var label: LocalizedStringKey {
        switch field {
        case .owed: "Owed from before"
        case .rate: "Yearly rate"
        case .payment: "Paid each month"
        }
    }

    @ViewBuilder private var caption: some View {
        switch field {
        case .owed:
            if rest > 0 {
                Text("Owed from before. \(Money.format(rest, code: code)) left on part-paid statements is added for you.")
            } else {
                Text("What you owed before your statements in the app. Part-paid statements are added for you.")
            }
        case .rate: Text("Yearly interest rate. Leave it at 0 if the card charges none.")
        case .payment:
            Text("Paid each month, from \(firstPayment.formatted(Date.FormatStyle(calendar: MonthUtil.gregorian).day().month()))",
                 comment: "When the plan's payments start, such as from 9 Dec")
        }
    }

    private var removeButton: some View {
        Button { confirmRemove = true } label: {
            Text("Remove plan")
                .font(.headline)
                .foregroundStyle(.coralText)
                .frame(maxWidth: .infinity, minHeight: Space.touchTarget)
                .contentShape(.rect)
        }
        .buttonStyle(.pressable)
        .padding(.top, Space.s8)
        .confirmationDialog(Text("Remove this payoff plan?"), isPresented: $confirmRemove, titleVisibility: .visible) {
            Button(role: .destructive) { save(0, 0, 0) } label: { Text("Remove Plan") }
            Button("Cancel", role: .cancel) {}
        }
    }

    /// Saves the three values, or puts the old ones back and rolls back.
    private func save(_ owed: Decimal, _ rate: Decimal, _ payment: Decimal) {
        let old = (card.amountOwed, card.yearlyRate, card.plannedPayment)
        (card.amountOwed, card.yearlyRate, card.plannedPayment) = (owed, rate, payment)
        do {
            try ctx.save()
            WidgetRefresh.reloadAll()
            dismiss()
        } catch {
            (card.amountOwed, card.yearlyRate, card.plannedPayment) = old // rollback doesn't redraw
            ctx.rollback()
            failed = true
        }
    }
}
