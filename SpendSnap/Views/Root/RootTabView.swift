//
//  RootTabView.swift
//  SpendSnap
//
//  Created by Ahmad Ali Tariq on 30/09/2025.
//

import SwiftUI
import SwiftData

enum MainTab: Hashable {
    case home, history, cards, insights
}

/// The four tabs (D39) on the system tab bar: Liquid Glass on iOS 26, and
/// VoiceOver, the keyboard, right to left and the large content viewer for free.
/// Settings opens from Home.
struct RootTabView: View {
    @Bindable var settings: Settings
    @State private var selection: MainTab = .home

    @State private var deepLinkMonthForHistory: Date? = nil

    var body: some View {
        TabView(selection: $selection) {
            tab(.home, title: String(localized: "tab.home", defaultValue: "Home", comment: "Tab bar label, a quarter of the width: keep it short. The screen keeps its full title."),
                systemImage: "house") {
                HomeView()
            }
            tab(.history, title: String(localized: "tab.history", defaultValue: "History", comment: "Tab bar label, a quarter of the width: keep it short. The screen keeps its full title."),
                systemImage: "clock.arrow.circlepath") {
                HistoryView(deepLinkMonth: $deepLinkMonthForHistory)
            }
            tab(.cards, title: String(localized: "tab.billsAndCards", defaultValue: "Bills & Cards", comment: "Tab bar label, a quarter of the width: keep it short. The screen keeps its full title."),
                systemImage: "creditcard") {
                CreditCardView()
            }
            tab(.insights, title: String(localized: "tab.insights", defaultValue: "Insights", comment: "Tab bar label, a quarter of the width: keep it short. The screen keeps its full title."),
                systemImage: "chart.bar") {
                InsightsView()
            }
        }
        // Juniper marks the selected tab; each tab's content resets it below.
        .tint(.juniper)
        .preferredColorScheme({
            switch settings.appearance {
            case .system: return nil
            case .light: return .light
            case .dark: return .dark
            }
        }())
        .onOpenURL { url in
            guard url.scheme == "SpendWise",
                  url.host == "addExpense" else { return }
            deepLinkMonthForHistory = Date()
            selection = .history
        }
    }

    private func tab<Content: View>(_ tab: MainTab, title: String, systemImage: String,
                                    @ViewBuilder content: () -> Content) -> some View {
        NavigationStack { content() }
            .tint(nil)
            .tabItem { Label(title, systemImage: systemImage) }
            .tag(tab)
    }
}
