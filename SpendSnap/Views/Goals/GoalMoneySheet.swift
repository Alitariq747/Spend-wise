//
//  GoalMoneySheet.swift
//  SpendSnap
//

import SwiftUI
import SwiftData

/// Adds money to a goal or takes some out (7.4), on the expense form's keypad.
/// Each is its own `GoalContribution` (negative for a withdrawal), so money
/// added on two devices offline merges instead of one total overwriting the
/// other. Never spending: no total but the goal's reads it.
struct GoalMoneySheet: View {
    enum Direction: Identifiable {
        case add, withdraw
        var id: Self { self }
    }

    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var ctx

    let goal: SavingsGoal
    let direction: Direction
    let code: String

    @State private var amountText = ""
    @State private var failed = false

    private var amount: Decimal? { AmountParser.parse(amountText).flatMap { $0 > 0 ? $0 : nil } }
    /// A goal never goes below zero.
    private var tooMuch: Bool { direction == .withdraw && (amount ?? 0) > goal.savedAmount }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(direction == .add ? "Add money" : "Withdraw", onClose: { dismiss() }) {
                IconButton(direction == .add ? "Add money" : "Withdraw", systemImage: "checkmark",
                           prominent: true, action: save)
                    .disabled(amount == nil || tooMuch)
            }
            .padding(.horizontal, Space.margin)
            ScrollView {
                VStack(spacing: Space.s12) {
                    AmountDisplay(text: amountText, code: code)
                        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                        .padding(.top, Space.s16)
                    Group {
                        if tooMuch {
                            Text("This goal holds \(Money.format(goal.savedAmount, code: code)).")
                                .foregroundStyle(Color.coralText)
                        } else {
                            Text("Saved so far: \(Money.format(goal.savedAmount, code: code))")
                                .foregroundStyle(Color.inkSecondary)
                        }
                    }
                    .font(.footnote)
                    .multilineTextAlignment(.center)
                }
                .padding(.horizontal, Space.margin)
            }
            AmountKeypad(text: $amountText, decimals: AmountEntry.maxDecimals(code: code))
                .padding(Space.margin)
        }
        .padding(.top, Space.s16)
        .presentationBackground(Color.canvas)
        .alert("Couldn't Save", isPresented: $failed) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your changes weren't saved. Make sure your iPhone has free storage, then try again.")
        }
    }

    private func save() {
        guard let amount, !tooMuch else { return }
        ctx.insert(GoalContribution(goal: goal, amount: direction == .add ? amount : -amount))
        do {
            try ctx.save()
            WidgetRefresh.reloadAll()
            dismiss()
        } catch {
            ctx.rollback() // a new row: nothing on screen showed it yet
            failed = true
        }
    }
}
