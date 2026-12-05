//
//  GoalsSection.swift
//  SpendSnap
//
//  Savings goals on Home (7.3, D19, D29), under the categories, on the
//  current month only: a goal isn't about a month, so a past one would show
//  today's progress. With no goal, one tile to start one.
//

import SwiftUI

struct GoalsSection: View {
    let goals: [SavingsGoal]
    let code: String
    let onNew: () -> Void
    let onOpen: (SavingsGoal) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Space.s12) {
            SectionHeader(title: "Goals", size: .large,
                          actionTitle: goals.isEmpty ? nil : "New goal", action: onNew)
            if goals.isEmpty {
                startTile
            } else {
                ForEach(goals) { goal in GoalRow(goal: goal, code: code) { onOpen(goal) } }
            }
        }
    }

    private var startTile: some View {
        Button(action: onNew) {
            HStack(spacing: Space.s12) {
                CategorySymbol(systemImage: "target", tone: SavingsGoal.defaultTone.pair)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Save toward something")
                        .font(.callout.weight(.semibold))
                        .foregroundStyle(Color.ink)
                    Text("New goal")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(Color.juniper)
                }
                .multilineTextAlignment(.leading)
                Spacer(minLength: 0)
            }
            .surfaceStyle()
            .contentShape(.surfaceRect)
        }
        .buttonStyle(.pressable)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("New goal")
        .accessibilityHint("Save toward something")
        .accessibilityAddTraits(.isButton)
    }
}

/// A goal's symbol, name, saved of target, its date, and a bar in its tone;
/// it opens the goal's detail (7.4).
private struct GoalRow: View {
    let goal: SavingsGoal
    let code: String
    let action: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    private var fraction: Double {
        guard goal.targetAmount > 0 else { return 0 }
        return NSDecimalNumber(decimal: goal.savedAmount / goal.targetAmount).doubleValue
    }

    var body: some View {
        let tone = goal.displayTone.pair
        // The symbol above the words at accessibility sizes, so they keep the width.
        let head = AnyLayout.rowOrColumn(typeSize.isAccessibilitySize, spacing: Space.s12, alignment: .center)
        Button(action: action) {
            VStack(alignment: .leading, spacing: Space.s12) {
                head {
                    CategorySymbol(systemImage: goal.displaySymbol, tone: tone)
                    words
                    Spacer(minLength: 0)
                }
                ProgressBar(fraction: fraction, size: .row, insideSurface: true, tint: tone.ink)
            }
            .surfaceStyle()
            .contentShape(.surfaceRect)
        }
        .buttonStyle(.pressable)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(spoken)
        .accessibilityValue(Text(fraction, format: .percent.precision(.fractionLength(0))))
        .accessibilityAddTraits(.isButton)
    }

    private var words: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(verbatim: goal.name)
                .font(.callout.weight(.semibold))
                .foregroundStyle(Color.ink)
            progress
                .font(.amount(.subheadline))
                .foregroundStyle(Color.ink)
            if let due {
                due
                    .font(.footnote)
                    .foregroundStyle(Color.inkSecondary)
            }
        }
        .multilineTextAlignment(.leading)
    }

    private var spoken: Text {
        let head = Text(verbatim: goal.name + ", ") + progress
        guard let due else { return head }
        return head + Text(verbatim: ", ") + due
    }

    private var progress: Text {
        Text("\(Money.format(goal.savedAmount, code: code)) of \(Money.format(goal.targetAmount, code: code))")
    }

    private var due: Text? {
        goal.targetDate.map { Text("By \($0.formatted(.dateTime.month(.abbreviated).year()))") }
    }
}
