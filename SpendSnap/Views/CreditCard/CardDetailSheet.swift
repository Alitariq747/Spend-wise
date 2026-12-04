//
//  CardDetailSheet.swift
//  SpendSnap
//
//  Created by Ahmad Ali Tariq on 06/11/2025.
//

import SwiftUI
import SwiftData

/// One card's statements (5.2b): the statement the tile showed, arrows to
/// step back through older ones, its total, status and limit, and its
/// expenses by day, drawn as History draws them. A closed statement can be
/// marked paid (5.3b, Pro). Below it, the card's payoff plan (5.14, Pro).
struct CardDetailSheet: View {
    /// The statement the payment sheet is open for.
    private struct Paying: Identifiable {
        let cycle: CardCycle
        let total: Decimal
        var id: Date { cycle.start }
    }

    /// What the payoff plan sheet starts from.
    private struct Planning: Identifiable {
        let rest: Decimal
        let firstPayment: Date
        var id: Date { firstPayment }
    }

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject private var storeKit: StoreKitManager
    @Environment(\.dynamicTypeSize) private var typeSize

    @Query(sort: Settings.oldestFirst) private var settingsRow: [Settings]
    @State private var showEditSheet = false
    /// Set by the arrows; nil shows the statement the tile showed.
    @State private var cycleReference: Date? = nil
    @State private var selectedExpense: Expense? = nil
    @State private var paying: Paying? = nil
    @State private var planning: Planning? = nil
    @State private var showGoProSheet = false

    let snapshot: CardSnapShot
    var onClose: (() -> Void)? = nil
    var onExpensesChanged: (() -> Void)? = nil

    private var code: String {
        settingsRow.first?.currencyCode ?? Settings.defaultCurrencyCode
    }

    private var card: CreditCard { snapshot.card }

    private var selectedCycle: CardCycle {
        guard let cycleReference else { return snapshot.cycle }
        return cardCycleAndDue(statementDay: card.statementDay, dueDay: card.dueDay, reference: cycleReference)
    }

    private var openCycle: CardCycle {
        cardCycleAndDue(statementDay: card.statementDay, dueDay: card.dueDay)
    }

    private func step(_ months: Int) {
        cycleReference = cardCycleReference(from: selectedCycle, offsetByMonths: months)
    }

    var body: some View {
        let cycle = selectedCycle
        VStack(spacing: Space.s16) {
            SheetHeader(verbatim: card.name, onClose: { dismiss() }) {
                IconButton("Edit card", systemImage: "pencil") { showEditSheet = true }
            }
            .padding(.horizontal)
            CardCycleExpenses(card: card, cycle: cycle) { expenses in
                ScrollView {
                    VStack(alignment: .leading, spacing: Space.s16) {
                        statementCard(cycle, expenses: expenses)
                        payoffSection
                        if expenses.isEmpty {
                            EmptyState("No card spending in this statement.", systemImage: "creditcard")
                        } else {
                            rows(expenses)
                        }
                    }
                    // Inside the scroll view, so it doesn't clip the card's shadow.
                    .padding([.horizontal, .bottom])
                }
            }
        }
        .padding(.top)
        .background(Color.canvas)
        .sheet(isPresented: $showEditSheet) {
            CardEditSheet(card: card, onDelete: { onClose?() })
        }
        .sheet(item: $selectedExpense) { expense in
            ExpenseForm(editing: expense, onDelete: { onExpensesChanged?() })
        }
        .sheet(item: $paying) { p in
            StatementPaymentSheet(card: card, statement: p.cycle, total: p.total, code: code)
        }
        .sheet(item: $planning) { p in
            PayoffPlanSheet(card: card, rest: p.rest, firstPayment: p.firstPayment, code: code)
        }
        .sheet(isPresented: $showGoProSheet) {
            GoProSheet()
        }
    }

    // MARK: - Payoff plan

    /// The balance, payment and when it clears; until a plan is set, a
    /// sentence and "Set up plan". Live, as payments and expenses change.
    private var payoffSection: some View {
        CardStatementReader(card: card) { s in
            let rest = card.partPaidRest
            let first = PayoffBalance.firstPayment(last: s.status, lastDue: s.statement.due, openDue: s.open.due)
            let open = { openPlan(Planning(rest: rest, firstPayment: first)) }
            VStack(alignment: .leading, spacing: Space.s8) {
                SectionHeader(title: "Payoff plan", actionTitle: card.plannedPayment > 0 ? "Edit" : nil, action: open)
                VStack(alignment: .leading, spacing: Space.s12) {
                    if card.plannedPayment > 0 {
                        VStack(spacing: 0) {
                            planRow("Owed", Money.format(card.amountOwed + rest, code: code))
                            SettingsDivider()
                            planRow("Each month", Money.format(card.plannedPayment, code: code))
                            if card.yearlyRate > 0 {
                                SettingsDivider()
                                planRow("Yearly rate", (card.yearlyRate / 100).formatted(.percent))
                            }
                        }
                        if rest > 0 {
                            Text("Includes \(Money.format(rest, code: code)) left on part-paid statements.")
                                .font(.footnote)
                                .foregroundStyle(Color.inkSecondary)
                        }
                        PayoffSummary(result: PayoffPlan.plan(owed: card.amountOwed + rest, yearlyRate: card.yearlyRate,
                                                              payment: card.plannedPayment, firstPayment: first,
                                                              fractionDigits: AmountEntry.maxDecimals(code: code)),
                                      code: code)
                    } else {
                        Text("See when this card will be paid off, and what it costs in interest.")
                            .foregroundStyle(Color.inkSecondary)
                        Button("Set up plan", action: open)
                            .buttonStyle(.secondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .surfaceStyle()
            }
        }
    }

    private func planRow(_ title: LocalizedStringKey, _ value: String) -> some View {
        SettingsRowLabel(title: Text(title), value: Text(verbatim: value), trailing: .none)
    }

    /// The payoff plan is Pro (D20).
    private func openPlan(_ p: Planning) {
        Task { await storeKit.requirePro({ planning = p }, otherwise: { showGoProSheet = true }) }
    }

    // MARK: - Statement

    private func statementCard(_ cycle: CardCycle, expenses: [Expense]) -> some View {
        let total = expenses.reduce(Decimal.zero) { $0 + $1.amount }
        let isOpen = cycle.start == openCycle.start
        let previous = IconButton("Previous statement", systemImage: "chevron.backward") { step(-1) }
        let next = IconButton("Next statement", systemImage: "chevron.forward") { step(1) }
            .disabled(cycle.start >= openCycle.start)
        return VStack(spacing: Space.s16) {
            if typeSize.isAccessibilitySize {
                summary(cycle, isOpen: isOpen, total: total, count: expenses.count)
                HStack { previous; Spacer(); next }
            } else {
                HStack(spacing: Space.s8) {
                    previous
                    summary(cycle, isOpen: isOpen, total: total, count: expenses.count)
                    next
                }
            }
            CardStatementReader(card: card) { s in
                if cycle.start == s.statement.start {
                    StatementPill(kind: .statement(s.status, due: s.statement.due), code: code)
                } else if isOpen {
                    StatementPill(kind: .closes(cycle.end), code: code)
                }
            }
            if !isOpen { payment(cycle, total: total) }
            if card.cycleLimit > 0 {
                VStack(alignment: .leading, spacing: Space.s8) {
                    ProgressBar(fraction: NSDecimalNumber(decimal: total / card.cycleLimit).doubleValue,
                                size: .row, insideSurface: true)
                        .accessibilityLabel(Text("Share of the limit"))
                    Text("of \(Money.format(card.cycleLimit, code: code))")
                        .font(.footnote)
                        .foregroundStyle(Color.inkSecondary)
                }
            }
        }
        .surfaceStyle()
    }

    /// A closed statement's payment: what's paid when part paid ("Paid" for an
    /// older one, which has no pill), and the button that opens the sheet.
    @ViewBuilder
    private func payment(_ cycle: CardCycle, total: Decimal) -> some View {
        let status = card.statementStatus(for: cycle, total: total)
        let recorded = !card.payments(for: cycle).isEmpty
        let isLast = cycle.start == cardLastStatement(statementDay: card.statementDay, dueDay: card.dueDay).start
        if total > 0 || recorded {
            if status.isPartlyPaid {
                Text("\(Money.format(status.paid, code: code)) paid of \(Money.format(status.total, code: code))")
                    .font(.footnote)
                    .foregroundStyle(Color.inkSecondary)
            } else if status.state == .paid && !isLast {
                Text("Paid")
                    .font(.smallLabel)
                    .foregroundStyle(Color.juniper)
            }
            Button {
                Task {
                    await storeKit.requirePro({ paying = Paying(cycle: cycle, total: total) },
                                              otherwise: { showGoProSheet = true })
                }
            } label: {
                recorded ? Text("Change payment") : Text("Mark as paid")
            }
            .buttonStyle(.secondary)
        }
    }

    private func summary(_ cycle: CardCycle, isOpen: Bool, total: Decimal, count: Int) -> some View {
        VStack(spacing: Space.s4) {
            cycle.label(isOpen: isOpen)
                .font(.subheadline)
                .foregroundStyle(Color.inkSecondary)
            MoneyText(total, code: code, style: .title)
            Text("^[\(count) expense](inflect: true)")
                .font(.footnote)
                .foregroundStyle(Color.inkSecondary)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .accessibilityElement(children: .combine)
    }

    // MARK: - Expenses

    /// By day, newest first, with each day's total, as in History.
    private func rows(_ expenses: [Expense]) -> some View {
        let cal = MonthUtil.gregorian
        let days = Dictionary(grouping: expenses) { cal.startOfDay(for: $0.date) }
            .sorted { $0.key > $1.key }
        return VStack(alignment: .leading, spacing: Space.s8) {
            ForEach(days, id: \.key) { day, list in
                VStack(alignment: .leading, spacing: 0) {
                    HistorySectionHeader(day: day, total: list.reduce(Decimal.zero) { $0 + $1.amount }, code: code)
                    ForEach(list, id: \.persistentModelID) { expense in
                        HistoryRow(entry: .expense(expense), code: code) { selectedExpense = expense }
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

#Preview {
    CardDetailSheet(snapshot: CardSnapShot(card: CreditCard(name: "Alfalah", cycleLimit: 20000, statementDay: 5, dueDay: 25), cycle: cardCycleAndDue(statementDay: 5, dueDay: 25)))
        .environmentObject(StoreKitManager())
}
