//
//  DayGrid.swift
//  SpendSnap
//

import SwiftUI

/// A day of the month, 1–31, in rows of seven (a card's statement or due
/// day, 6.10). The picked day is ink with canvas digits, like a selected chip.
/// A fixed size from the largest standard text size up, like the keypad; a
/// long press shows the day in the large content viewer.
struct DayGrid: View {
    @Binding var selection: Int?

    var body: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Space.s4), count: 7),
                  spacing: Space.s4) {
            ForEach(1...31, id: \.self) { day in
                let picked = day == selection
                Button { selection = day } label: {
                    Text(day, format: .number)
                        .font(.body.weight(picked ? .semibold : .regular).monospacedDigit())
                        .foregroundStyle(picked ? Color.canvas : .ink)
                        .frame(maxWidth: .infinity, minHeight: Space.touchTarget)
                        .background(picked ? Color.ink : .clear, in: .controlRect)
                        .contentShape(.controlRect)
                }
                .buttonStyle(.pressable)
                .accessibilityAddTraits(picked ? .isSelected : [])
                .accessibilityShowsLargeContentViewer()
            }
        }
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
        .sensoryFeedback(.selection, trigger: selection)
    }
}
