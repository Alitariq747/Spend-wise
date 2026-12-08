//
//  CurrencyPickerSheet.swift
//  SpendSnap
//
//  Created by Ahmad Ali Tariq on 29/10/2025.
//
//  Settings → Currency and onboarding's currency step (10.3): the region's
//  currency first, as onboarding offers it, then the rest. Names are the
//  system's, in the user's language. Choosing one closes the sheet.
//

import SwiftUI

struct CurrencyPickerSheet: View {
    @Environment(\.dismiss) private var dismiss

    let allCurrencies: [CurrencyOption]
    let selectedCode: String
    let onSelect: (String) -> Void

    private var ordered: [CurrencyOption] {
        guard let region = CurrencyOption.regionCode() else { return allCurrencies }
        return allCurrencies.filter { $0.code == region } + allCurrencies.filter { $0.code != region }
    }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader("Currency", onClose: { dismiss() })
                .padding(.horizontal, Space.margin)
            ScrollViewReader { proxy in
                ScrollView {
                    VStack(spacing: 0) {
                        ForEach(Array(ordered.enumerated()), id: \.element.code) { index, option in
                            if index > 0 { SettingsDivider() }
                            CurrencyRow(option: option, selected: option.code == selectedCode) {
                                onSelect(option.code)
                                dismiss()
                            }
                            .id(option.code)
                        }
                    }
                    .settingsCard()
                    .padding(Space.margin)
                }
                .onAppear { proxy.scrollTo(selectedCode, anchor: .center) }
            }
        }
        .padding(.top, Space.s16)
        .presentationDetents([.medium, .large])
        .presentationBackground(Color.canvas)
    }
}

/// The currency's name, then its symbol and code as onboarding shows them,
/// ticked when it's the one in use.
private struct CurrencyRow: View {
    let option: CurrencyOption
    let selected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Space.s12) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(verbatim: Locale.current.localizedString(forCurrencyCode: option.code) ?? option.name)
                        .font(.body)
                        .foregroundStyle(Color.ink)
                    Text(verbatim: ListText.shown([option.symbol, option.code]))
                        .font(.footnote)
                        .foregroundStyle(Color.inkSecondary)
                }
                Spacer(minLength: Space.s8)
                if selected {
                    Image(systemName: "checkmark")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Color.juniper)
                }
            }
            .padding(.vertical, Space.s12)
            .frame(minHeight: Space.touchTarget)
            .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

#if DEBUG
#Preview {
    CurrencyPickerSheet(allCurrencies: CurrencyOption.allCurrencies, selectedCode: "PKR", onSelect: { _ in })
}
#endif
