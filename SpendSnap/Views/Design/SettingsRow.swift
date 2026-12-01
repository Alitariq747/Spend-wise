//
//  SettingsRow.swift
//  SpendSnap
//
//  Rows for Settings (3.12): grouped in a surface card, as the kit draws a
//  grouped list (D38). A `Form` was tried and left out: its corners, row
//  height and press can't follow the kit, and it has no shadow or hairline.
//

import SwiftUI

/// What a Settings row shows at its trailing end.
enum SettingsTrailing {
    /// Opens something in the app.
    case chevron
    /// Leaves the app (a web page, Mail).
    case external
    /// A pop-up menu of choices.
    case menu
    /// A short Juniper verb ("Upgrade").
    case action(LocalizedStringKey)
    /// A label, not a button, or busy.
    case none
}

/// A row's look, used as a `Button`'s or a `Menu`'s label: the title, a value
/// in ink secondary, and a trailing mark. At least 44 points tall; the value
/// goes under the title at accessibility sizes. `destructive` turns the title coral.
struct SettingsRowLabel: View {
    let title: Text
    var value: Text? = nil
    var trailing: SettingsTrailing = .chevron
    var destructive = false
    var isBusy = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        HStack(spacing: Space.s8) {
            let layout = AnyLayout.rowOrColumn(typeSize.isAccessibilitySize, spacing: Space.s4)
            layout {
                title
                    .font(.body)
                    .foregroundStyle(destructive ? Color.coralText : Color.ink)
                if !typeSize.isAccessibilitySize { Spacer(minLength: Space.s8) }
                if let value {
                    value
                        .font(.body)
                        .foregroundStyle(Color.inkSecondary)
                        .multilineTextAlignment(typeSize.isAccessibilitySize ? .leading : .trailing)
                }
                // Beside the title an action word crushes it at accessibility
                // sizes ("Spend-Wise", "Up-grade"), so it goes under the value.
                if typeSize.isAccessibilitySize, case .action = trailing { mark }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            if isBusy {
                ProgressView()
            } else if !typeSize.isAccessibilitySize || !isAction {
                mark
            }
        }
        .padding(.vertical, Space.s12)
        .frame(minHeight: Space.touchTarget)
        .contentShape(Rectangle())
    }

    private var isAction: Bool {
        if case .action = trailing { return true }
        return false
    }

    @ViewBuilder private var mark: some View {
        switch trailing {
        // Both point toward the trailing edge, so they mirror right to left.
        case .chevron: symbol("chevron.right").flipsForRightToLeftLayoutDirection(true)
        case .external: symbol("arrow.up.right").flipsForRightToLeftLayoutDirection(true)
        case .menu: symbol("chevron.up.chevron.down")
        case .action(let verb):
            Text(verb)
                .font(.body.weight(.medium))
                .foregroundStyle(Color.juniper)
        case .none: EmptyView()
        }
    }

    private func symbol(_ name: String) -> some View {
        Image(systemName: name)
            .font(.footnote.weight(.semibold))
            .foregroundStyle(Color.inkTertiary)
            .accessibilityHidden(true)
    }
}

/// A Settings row that does something when tapped: the whole row is the button.
struct SettingsRow: View {
    let title: Text
    var value: Text? = nil
    var trailing: SettingsTrailing = .chevron
    var destructive = false
    var isBusy = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            SettingsRowLabel(title: title, value: value, trailing: trailing,
                             destructive: destructive, isBusy: isBusy)
        }
        .buttonStyle(.pressable)
    }
}

/// The hairline between two rows in a Settings card.
struct SettingsDivider: View {
    var body: some View {
        Rectangle().fill(Color.hairlineInset).frame(height: 1)
    }
}

extension View {
    /// A Settings card: the rows on a surface, 16 points in from its edges.
    func settingsCard() -> some View {
        padding(.horizontal, Space.s16)
            .padding(.vertical, Space.s4)
            .surfaceStyle(padding: 0)
    }
}
