//
//  OnboardingFinish.swift
//  SpendSnap
//

import SwiftUI

/// The first card as it is typed (6.10). Nothing is saved until onboarding completes.
struct CardDraft {
    var name = ""
    var statementDay: Int?
    var dueDay: Int?
    /// New expenses start on it (6.7's default payment).
    var isDefault = true

    var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }
    var isComplete: Bool { !trimmedName.isEmpty && statementDay != nil && dueDay != nil }
}

/// An optional first card, free (D35): a name, then its statement and due
/// days on one grid, two chips choosing which day it sets.
struct CardStep: View {
    @Binding var draft: CardDraft
    let onBack: () -> Void
    let onSkip: () -> Void
    let onContinue: () -> Void
    @State private var editingDue = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let chips = AnyLayout.rowOrColumn(typeSize.isAccessibilitySize, spacing: Space.s8) // one line each
        SetupPage(title: "Add a credit card",
                  sentence: "See when its statement closes and when it’s due. You can add more on Bills & Cards.",
                  onSkip: onSkip, onBack: onBack) {
            VStack(alignment: .leading, spacing: Space.s16) {
                TextField("Card name", text: $draft.name)
                    .foregroundStyle(Color.ink)
                    .padding(.horizontal, Space.s16)
                    .frame(minHeight: 52)
                    .background(Color.surface, in: .controlRect)
                chips {
                    dayChip(draft.statementDay.map { Text("Statement day \($0)") } ?? Text("Statement day"), due: false)
                    dayChip(draft.dueDay.map { Text("Due day \($0)") } ?? Text("Due day"), due: true)
                }
                DayGrid(selection: Binding(get: { editingDue ? draft.dueDay : draft.statementDay }, set: pick))
                if let statement = draft.statementDay, let due = draft.dueDay, due <= statement {
                    // How the cycle rolls over (`cardCycleAndDue`).
                    Text("Due the month after the statement.").font(.footnote).foregroundStyle(Color.inkSecondary)
                }
                Toggle("Use for new expenses", isOn: $draft.isDefault)
                    .tint(.juniper)
                    .foregroundStyle(Color.ink)
            }
        } footer: {
            Button("Continue", action: onContinue).buttonStyle(.primary).disabled(!draft.isComplete)
        }
    }

    private func dayChip(_ title: Text, due: Bool) -> some View {
        Button { editingDue = due } label: { title }
            .buttonStyle(.chip(selected: editingDue == due))
    }

    /// The statement day first, then straight on to the due day.
    private func pick(_ day: Int?) {
        if editingDue {
            draft.dueDay = day
        } else {
            draft.statementDay = day
            if draft.dueDay == nil { editingDue = true }
        }
    }
}

/// What onboarding set up, before the one save and the paywall.
struct PlanReadyStep: View {
    let code: String
    let budget: Decimal?
    let card: CardDraft?
    let onBack: () -> Void
    let onStart: () -> Void

    var body: some View {
        SetupPage(title: "Your plan is ready",
                  sentence: "Here’s what you set up. You can change any of it later.", onBack: onBack) {
            VStack(alignment: .leading, spacing: Space.s8) {
                VStack(spacing: 0) {
                    row(Text("Currency"), Text(verbatim: Locale.current.localizedString(forCurrencyCode: code) ?? code))
                    SettingsDivider()
                    row(Text("Monthly budget"), budget.map { Text(verbatim: Money.format($0, code: code)) } ?? Text("Not set"))
                    if let card {
                        SettingsDivider()
                        row(Text("Credit card"), Text(verbatim: card.trimmedName))
                    }
                    SettingsDivider()
                    row(Text("New expenses"), card.flatMap { $0.isDefault ? Text(verbatim: $0.trimmedName) : nil } ?? Text("Cash"))
                }
                .settingsCard()
                if let card, let statement = card.statementDay, let due = card.dueDay {
                    Text("Statement on day \(statement), due on day \(due).")
                        .font(.footnote).foregroundStyle(Color.inkSecondary)
                        .padding(.horizontal, Space.s16)
                }
            }
        } footer: {
            Button("Start tracking", action: onStart).buttonStyle(.primary)
        }
    }

    private func row(_ title: Text, _ value: Text) -> some View {
        SettingsRowLabel(title: title, value: value, trailing: .none)
            .accessibilityElement(children: .combine)
    }
}
