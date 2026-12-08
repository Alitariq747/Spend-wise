//
//  RemindersSelectionView.swift
//  SpendSnap
//
//  Created by Ahmad Ali Tariq on 29/10/2025.
//
//  Settings → Reminders (10.3): the three logging reminder levels, each with
//  its real times. Choosing one closes the sheet; Settings saves it and asks
//  for notification permission.
//

import SwiftUI

struct RemindersSelectionView: View {
    @Environment(\.dismiss) private var dismiss

    let selectedReminderLevel: ReminderLevel
    let onReminderLevelSelected: (ReminderLevel) -> Void
    /// The sheet is as tall as its content; past the screen, iOS stops it at full height.
    @State private var headerHeight: CGFloat = 76
    @State private var contentHeight: CGFloat = 320

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader("Reminders", onClose: { dismiss() })
                .padding(.horizontal, Space.margin)
                .padding(.top, Space.s16)
                .onGeometryChange(for: CGFloat.self, of: { $0.size.height }) { headerHeight = $0 }
            ScrollView {
                VStack(alignment: .leading, spacing: Space.s16) {
                    Text("A nudge to log what you spent, so nothing slips by.")
                        .font(.body)
                        .foregroundStyle(Color.inkSecondary)
                    VStack(spacing: 0) {
                        ForEach(Array(ReminderLevel.allCases.enumerated()), id: \.element) { index, level in
                            if index > 0 { SettingsDivider() }
                            ReminderRow(level: level, selected: level == selectedReminderLevel) {
                                onReminderLevelSelected(level)
                                dismiss()
                            }
                        }
                    }
                    .settingsCard()
                }
                .padding(Space.margin)
                .onGeometryChange(for: CGFloat.self, of: { $0.size.height }) { contentHeight = $0 }
            }
        }
        .presentationDetents([.height(headerHeight + contentHeight)])
        .presentationBackground(Color.canvas)
    }
}

private struct ReminderRow: View {
    let level: ReminderLevel
    let selected: Bool
    let action: () -> Void
    @ScaledMetric(relativeTo: .body) private var tile: CGFloat = 40
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        // The symbol goes above the name at accessibility sizes.
        let layout = AnyLayout.rowOrColumn(typeSize.isAccessibilitySize, spacing: Space.s12, alignment: .center)
        Button(action: action) {
            HStack(spacing: Space.s12) {
                layout {
                    Image(systemName: level.symbolName)
                        .font(.body)
                        .foregroundStyle(Color.ink)
                        .frame(width: tile, height: tile)
                        .background(Color.sunken, in: .controlRect)
                        .accessibilityHidden(true)
                    VStack(alignment: .leading, spacing: 2) {
                        Text(level.name)
                            .font(.body)
                            .foregroundStyle(Color.ink)
                        Text(level.schedule)
                            .font(.footnote)
                            .foregroundStyle(Color.inkSecondary)
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                if selected {
                    Image(systemName: "checkmark")
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Color.juniper)
                }
            }
            .padding(.vertical, Space.s12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

extension ReminderLevel {
    /// The level's name, as Settings' Reminders row shows it.
    var name: LocalizedStringKey {
        switch self {
        case .quiet: "Quiet"
        case .subtle: "Subtle & gentle"
        case .aggressive: "Aggressive"
        }
    }

    var symbolName: String {
        switch self {
        case .quiet: "bell.slash"
        case .subtle: "bell"
        case .aggressive: "bell.badge"
        }
    }

    /// "At 4:30 PM and 8:00 PM", from `times`, in the user's clock and language.
    var schedule: String {
        let calendar = Calendar.current
        let today = calendar.startOfDay(for: .now)
        let times = self.times.compactMap { calendar.date(byAdding: $0, to: today) }
        guard !times.isEmpty else { return String(localized: "No reminders") }
        let list = times.map { $0.formatted(date: .omitted, time: .shortened) }.formatted(.list(type: .and))
        return String(localized: "At \(list)")
    }
}

#if DEBUG
#Preview {
    RemindersSelectionView(selectedReminderLevel: .subtle, onReminderLevelSelected: { _ in })
}
#endif
