//
//  MonthTitleMenu.swift
//  SpendSnap
//

import SwiftUI

/// A screen's month as its large title, with a chevron (the SHome board). It
/// opens a menu of months, newest first, from this month back to `earliest`,
/// with the shown one ticked. The year is added when it isn't this year.
struct MonthTitleMenu: View {
    @Binding var month: Date
    /// The first month to offer, usually the earliest with data.
    let earliest: Date
    @Environment(\.scenePhase) private var scenePhase // redrawn on return: the list and the title's year follow today

    var body: some View {
        Menu {
            Picker(selection: selectedKey) {
                ForEach(months, id: \.self) { m in
                    Text(verbatim: Self.monthYear.string(from: m)).tag(MonthUtil.monthKey(m))
                }
            } label: {}
        } label: {
            HStack(alignment: .firstTextBaseline, spacing: Space.s8) {
                Text(verbatim: Self.title(month))
                    .font(.screenTitle)
                    .foregroundStyle(Color.ink)
                    .lineLimit(1)
                    .minimumScaleFactor(0.6)
                Image(systemName: "chevron.down")
                    .font(.headline.weight(.semibold))
                    .foregroundStyle(Color.inkTertiary)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
        .accessibilityLabel(Text(verbatim: Self.monthYear.string(from: month)))
        .accessibilityHint("Shows another month")
    }

    /// "December", or "November 2025" when it isn't this year.
    static func title(_ month: Date) -> String {
        let cal = MonthUtil.gregorian
        return cal.component(.year, from: month) == cal.component(.year, from: Date())
            ? monthOnly.string(from: month) : monthYear.string(from: month)
    }

    private var months: [Date] {
        let first = MonthUtil.monthKey(earliest)
        var list = [Date()]
        // Capped at ten years, in case a stray date sits far in the past.
        while list.count < 120, let last = list.last, MonthUtil.monthKey(last) > first {
            list.append(MonthUtil.addMonths(last, -1))
        }
        return list
    }

    private var selectedKey: Binding<String> {
        Binding(
            get: { MonthUtil.monthKey(month) },
            set: { key in if let m = months.first(where: { MonthUtil.monthKey($0) == key }) { month = m } }
        )
    }

    private static func formatter(_ template: String) -> DateFormatter {
        let f = DateFormatter()
        f.calendar = MonthUtil.gregorian
        f.setLocalizedDateFormatFromTemplate(template)
        return f
    }
    private static let monthOnly = formatter("MMMM")
    private static let monthYear = formatter("MMMMy")
}
