//
//  OnboardingFinish.swift
//  SpendSnap
//

import SwiftUI

/// An optional first card, free (D35): a name, then its statement and due
/// days on one grid, two chips choosing which day it sets.
struct CardStep: View {
    @Binding var draft: CardDraft
    let onBack: () -> Void
    let onSkip: () -> Void
    let onContinue: () -> Void

    var body: some View {
        SetupPage(title: "Add a credit card",
                  sentence: "See when its statement closes and when it’s due. You can add more on Bills & Cards.",
                  onSkip: onSkip, onBack: onBack) {
            VStack(alignment: .leading, spacing: Space.s16) {
                TextField("Card name", text: $draft.name)
                    .foregroundStyle(Color.ink)
                    .padding(.horizontal, Space.s16)
                    .frame(minHeight: 52)
                    .background(Color.surface, in: .controlRect)
                CardDaysPicker(draft: $draft) // shared with the card form (10.2)
                Toggle("Use for new expenses", isOn: $draft.isDefault)
                    .tint(.juniper)
                    .foregroundStyle(Color.ink)
            }
        } footer: {
            Button("Continue", action: onContinue).buttonStyle(.primary).disabled(!draft.isComplete)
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
