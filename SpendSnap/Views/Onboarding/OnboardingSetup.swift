//
//  OnboardingSetup.swift
//  SpendSnap
//

import SwiftUI

/// The setup steps after the intro (6.9, 6.10). Nothing is saved until onboarding completes.
enum SetupStep { case currency, budget, card, ready }

/// A setup page: Back and an optional Skip, a title and a sentence, the
/// step's content, and its controls pinned at the bottom.
struct SetupPage<Content: View, Footer: View>: View {
    let title: LocalizedStringKey
    let sentence: LocalizedStringKey
    var onSkip: (() -> Void)? = nil
    let onBack: () -> Void
    @ViewBuilder let content: Content
    @ViewBuilder let footer: Footer

    var body: some View {
        VStack(spacing: Space.s16) {
            HStack {
                IconButton("Back", systemImage: "chevron.backward", action: onBack)
                Spacer()
                if let onSkip {
                    Button(action: onSkip) {
                        Text("Skip").font(.body.weight(.medium)).foregroundStyle(Color.juniper)
                            .frame(minWidth: Space.touchTarget, minHeight: Space.touchTarget)
                            .contentShape(.rect)
                    }
                    .buttonStyle(.pressable)
                }
            }
            ScrollView {
                VStack(alignment: .leading, spacing: Space.s24) {
                    VStack(alignment: .leading, spacing: Space.s12) {
                        Text(title).font(.screenTitle).foregroundStyle(Color.ink)
                            .accessibilityAddTraits(.isHeader)
                        Text(sentence).font(.body).foregroundStyle(Color.inkSecondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
                    content
                }
            }
            .scrollBounceBehavior(.basedOnSize)
            .scrollDismissesKeyboard(.interactively)
            footer.fixedSize(horizontal: false, vertical: true) // its full height; the scroll view takes the rest
        }
        .padding(.horizontal, Space.margin)
        .padding(.bottom, Space.s12)
        .background(Color.canvas.ignoresSafeArea())
    }
}

/// Opens on the region's currency, so Continue alone is the skip.
struct CurrencyStep: View {
    @Binding var code: String
    let onBack: () -> Void
    let onContinue: () -> Void
    @State private var picking = false

    var body: some View {
        SetupPage(title: "Which currency do you use?",
                  sentence: "Every amount in the app is shown in it. You can change it later in Settings.",
                  onBack: onBack) {
            VStack(spacing: 0) {
                SettingsRowLabel(title: Text(verbatim: Locale.current.localizedString(forCurrencyCode: code) ?? code),
                                 value: Text(verbatim: ListText.shown([CurrencyUtil.symbol(for: code), code])), trailing: .none)
                    .accessibilityElement(children: .combine)
                    .accessibilityAddTraits(.isSelected)
                SettingsDivider()
                SettingsRow(title: Text("Choose another currency")) { picking = true }
            }
            .settingsCard()
        } footer: {
            Button("Continue", action: onContinue).buttonStyle(.primary)
        }
        .sheet(isPresented: $picking) {
            CurrencyPickerSheet(allCurrencies: CurrencyOption.allCurrencies, selectedCode: code) { code = $0 }
        }
    }
}

/// The every-month budget (D26) on the expense form's keypad.
struct BudgetStep: View {
    @Binding var text: String
    let code: String
    let onBack: () -> Void
    let onSkip: () -> Void
    let onContinue: () -> Void

    var body: some View {
        SetupPage(title: "What do you want to spend each month?",
                  sentence: "It’s your budget for every month. You can change it any time from Home.",
                  onSkip: onSkip, onBack: onBack) {
            EmptyView()
        } footer: {
            VStack(spacing: Space.s16) {
                // Pinned with the keypad, so a long title at large sizes can't scroll it away.
                AmountDisplay(text: text, code: code, label: "Monthly budget")
                    .dynamicTypeSize(...DynamicTypeSize.xxxLarge) // as in the expense form
                AmountKeypad(text: $text, decimals: AmountEntry.maxDecimals(code: code))
                Button("Continue", action: onContinue).buttonStyle(.primary)
                    .disabled((AmountParser.parse(text) ?? 0) <= 0)
            }
        }
    }
}
