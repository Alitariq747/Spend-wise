//
//  WidgetInfoSheet.swift
//  SpendSnap
//
//  Created by Ahmad Ali Tariq on 29/11/2025.
//
//  Settings → Widgets (10.3): every widget by its gallery name, and the steps
//  to add one, built like the Back Tap guide (8.10). The Control Center
//  button (8.7) shows only where iOS offers it.
//

import SwiftUI

struct WidgetInfoSheet: View {
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader("Widgets", onClose: { dismiss() })
                .padding(.horizontal, Space.margin)
            ScrollView {
                VStack(alignment: .leading, spacing: Space.s16) {
                    Text("See your month without opening \(AppInfo.name). Tap a widget to add an expense.")
                        .font(.body)
                        .foregroundStyle(Color.inkSecondary)
                    GuideCard(symbol: "apps.iphone", title: "Home Screen",
                              note: "Month Overview, Weekly Spending and Credit Cards.") {
                        GuideSteps(steps: [
                            "Touch and hold an empty spot on the Home Screen.",
                            "Tap **Edit**, then **Add Widget**. On iOS 17, tap **+**.",
                            "Search for **\(AppInfo.name)**, choose a widget and tap **Add Widget**.",
                        ])
                    }
                    GuideCard(symbol: "lock.iphone", title: "Lock Screen", note: "Left This Month.") {
                        GuideSteps(steps: [
                            "Touch and hold the Lock Screen, then tap **Customize**.",
                            "Tap **Lock Screen**, then **Add Widgets**.",
                            "Tap **\(AppInfo.name)**, then **Left This Month**.",
                        ])
                    }
                    if #available(iOS 18.0, *) {
                        GuideCard(symbol: "switch.2", title: "Control Center",
                                  note: "Add Expense opens a new expense from anywhere.") {
                            GuideSteps(steps: [
                                "Swipe down from the top-right corner of the screen.",
                                "Tap **+** in the top-left corner, then **Add a Control**.",
                                "Search for **\(AppInfo.name)** and tap **Add Expense**.",
                            ])
                        }
                    }
                }
                .padding(Space.margin)
            }
        }
        .padding(.top, Space.s16)
        .presentationBackground(Color.canvas)
    }
}

#if DEBUG
#Preview {
    WidgetInfoSheet()
}
#endif
