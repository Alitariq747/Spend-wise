//
//  StatementPaymentSheet.swift
//  SpendSnap
//

import SwiftUI
import SwiftData

/// Records what's been paid on one closed card statement (5.3b): the total
/// paid so far on the expense form's keypad, paid in full in one tap, or
/// marked unpaid. Saves through `recordPayment`/`clearPayment`, so a
/// statement keeps one row and the latest save counts.
struct StatementPaymentSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var ctx

    let card: CreditCard
    let statement: CardCycle
    let total: Decimal
    let code: String

    @State private var amountText = ""
    @State private var confirmUnpaid = false
    @State private var failed = false

    private var status: StatementStatus { card.statementStatus(for: statement, total: total) }
    private var hasPayment: Bool { !card.payments(for: statement).isEmpty }
    private var amount: Decimal? { AmountParser.parse(amountText).flatMap { $0 > 0 ? $0 : nil } }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader("Statement payment", onClose: { dismiss() }) {
                IconButton("Save payment", systemImage: "checkmark", prominent: true) {
                    guard let amount else { return }
                    finish(card.recordPayment(for: statement, total: total, amount: amount, inFull: false, in: ctx))
                }
                .disabled(amount == nil)
            }
            .padding(.horizontal, Space.margin)
            ScrollView {
                VStack(spacing: Space.s12) {
                    VStack(spacing: Space.s4) {
                        statement.label(isOpen: false)
                        Text("Total \(Money.format(total, code: code))")
                    }
                    .font(.subheadline)
                    .foregroundStyle(Color.inkSecondary)
                    .multilineTextAlignment(.center)
                    .accessibilityElement(children: .combine)
                    AmountDisplay(text: amountText, code: code)
                        .dynamicTypeSize(...DynamicTypeSize.xxxLarge) // as in the expense form
                        .padding(.top, Space.s16)
                    // The total so far, not this payment, so saving twice can't count twice.
                    Text("Total paid on this statement so far")
                        .font(.footnote)
                        .foregroundStyle(Color.inkSecondary)
                        .multilineTextAlignment(.center)
                    actions
                }
                .padding(.horizontal, Space.margin)
            }
            AmountKeypad(text: $amountText, decimals: AmountEntry.maxDecimals(code: code))
                .padding(Space.margin)
        }
        .padding(.top, Space.s16)
        .presentationBackground(Color.canvas)
        .onAppear {
            if status.paid > 0 { amountText = AmountParser.editString(status.paid) }
        }
        // A full disk is the realistic cause, as in the expense form.
        .alert(Text("Couldn't Save Payment"), isPresented: $failed) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your changes weren't saved. Make sure your iPhone has free storage, then try again.")
        }
    }

    private var actions: some View {
        VStack(spacing: Space.s4) {
            Button("Paid in full") {
                finish(card.recordPayment(for: statement, total: total, amount: total, inFull: true, in: ctx))
            }
            .buttonStyle(.secondary)
            if hasPayment {
                Button { confirmUnpaid = true } label: {
                    Text("Mark as unpaid")
                        .font(.headline)
                        .foregroundStyle(.coralText)
                        .frame(maxWidth: .infinity, minHeight: Space.touchTarget)
                        .contentShape(.rect) // the whole row, not just the words
                }
                .buttonStyle(.pressable)
                // An action sheet, as the expense form confirms a delete.
                .confirmationDialog(Text("Mark this statement as unpaid?"),
                                    isPresented: $confirmUnpaid, titleVisibility: .visible) {
                    Button(role: .destructive) { finish(card.clearPayment(for: statement, in: ctx)) } label: {
                        Text("Mark as Unpaid")
                    }
                    Button("Cancel", role: .cancel) {}
                } message: {
                    Text("The \(Money.format(status.paid, code: code)) recorded for it will be removed.")
                }
            }
        }
        .padding(.top, Space.s8)
    }

    private func finish(_ saved: Bool) {
        if saved { dismiss() } else { failed = true }
    }
}
