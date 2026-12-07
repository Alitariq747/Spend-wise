//
//  RootTabView.swift
//  SpendSnap
//
//  Created by Ahmad Ali Tariq on 30/09/2025.
//

import SwiftUI
import SwiftData
import StoreKit

extension Notification.Name {
    /// Posted when the add-expense sheet closes, so screens that fetch by hand
    /// refetch (a sheet doesn't re-run `onAppear` underneath it).
    static let spendWiseDidCloseAddExpense = Notification.Name("spendWiseDidCloseAddExpense")
}

extension EnvironmentValues {
    /// Switches tabs, for a link to another tab's screen (Home's "See all", 5.11).
    @Entry var selectTab: (MainTab) -> Void = { _ in }
}

enum MainTab: Hashable {
    case home, history, cards, insights
}

/// The four tabs (D39) on the system tab bar: Liquid Glass on iOS 26, and
/// VoiceOver, the keyboard, right to left and the large content viewer for free.
/// Settings opens from Home. It also owns adding an expense, for the + on Home
/// and History, the widget link and the Control Center button.
struct RootTabView: View {
    @Bindable var settings: Settings
    @EnvironmentObject private var storeKit: StoreKitManager
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @Environment(\.requestReview) private var requestReview
    @Query(sort: \CategoryEntity.name) private var categories: [CategoryEntity]
    /// Bumped by launch, foreground, every save and the alert settings; every
    /// notification is rescheduled after it.
    @State private var alertsTick = 0
    /// This device's card-alert settings (5.5, D33), set in Settings.
    @AppStorage(CardAlertPlan.Lead.enabledKey) private var cardAlertsOn = true
    @AppStorage(CardAlertPlan.Lead.storageKey) private var cardAlertLead = CardAlertPlan.Lead.default
    @State private var selection: MainTab = .home

    @State private var addMonth = Date()
    @State private var showAddExpense = false
    @State private var showCategoryPrompt = false
    @State private var addCategoryAfterPrompt = false
    @State private var showAddCategory = false
    /// Expenses logged on this device when the form opened (6.11).
    @State private var loggedAtOpen = 0

    var body: some View {
        TabView(selection: $selection) {
            tab(.home, title: String(localized: "tab.home", defaultValue: "Home", comment: "Tab bar label, a quarter of the width: keep it short. The screen keeps its full title."),
                systemImage: "house") {
                HomeView()
            }
            tab(.history, title: String(localized: "tab.history", defaultValue: "History", comment: "Tab bar label, a quarter of the width: keep it short. The screen keeps its full title."),
                systemImage: "clock.arrow.circlepath") {
                HistoryView()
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
        .environment(\.addExpense, startAddExpense)
        .environment(\.selectTab) { selection = $0 }
        // Notifications (5.4, 5.5, 5.10) and Siri's card names (8.6): refreshed a second after the last change, so a burst of saves runs it once.
        .task(id: alertsTick) {
            guard (try? await Task.sleep(for: .seconds(1))) != nil else { return }
            let reschedule = { (pro: Bool) in
                NotificationScheduler.reschedule(in: modelContext, cardAlerts: pro && cardAlertsOn,
                                                 billAlerts: pro, lead: cardAlertLead)
            }
            await storeKit.requirePro({ reschedule(true) }, otherwise: { reschedule(false) })
            SpendWiseShortcuts.updateAppShortcutParameters() // card names for "When is my … due" (8.6)
        }
        .onAppear {
            ReviewPrompt.recordFirstUse() // the review prompt's first week (6.11)
            if AddExpenseRequest.take() { startAddExpense(in: Date()) } // the control, on a cold launch (8.7)
        }
        .onChange(of: scenePhase) { _, phase in if phase == .active { alertsTick += 1 } }
        .onChange(of: cardAlertsOn) { alertsTick += 1 }
        .onChange(of: cardAlertLead) { alertsTick += 1 }
        .onReceive(NotificationCenter.default.publisher(for: .spendWiseDataDidChange).receive(on: RunLoop.main)) { _ in
            alertsTick += 1
        }
        // The Control Center button (8.7), with the app already running.
        .onReceive(NotificationCenter.default.publisher(for: AddExpenseRequest.notification).receive(on: RunLoop.main)) { _ in
            if AddExpenseRequest.take() { startAddExpense(in: Date()) }
        }
        // The widget's +: the form opens over whichever tab is showing.
        .onOpenURL { url in
            guard url.scheme == "SpendWise",
                  url.host == "addExpense" else { return }
            startAddExpense(in: Date())
        }
        .sheet(isPresented: $showAddExpense, onDismiss: {
            NotificationCenter.default.post(name: .spendWiseDidCloseAddExpense, object: nil)
            if ReviewPrompt.logged > loggedAtOpen { askForReviewIfDue() }
        }) {
            ExpenseForm(month: addMonth)
        }
        .sheet(isPresented: $showCategoryPrompt, onDismiss: {
            if addCategoryAfterPrompt {
                addCategoryAfterPrompt = false
                showAddCategory = true
            }
        }) {
            AddCategoryPromptSheet(
                onAddCategory: {
                    addCategoryAfterPrompt = true
                    showCategoryPrompt = false
                },
                onDismiss: { showCategoryPrompt = false }
            )
        }
        .sheet(isPresented: $showAddCategory) {
            AddCategorySheet(activeMonth: addMonth)
        }
    }

    /// A category first, then the form for that month. Logging is free (D44).
    private func startAddExpense(in month: Date) {
        addMonth = month
        loggedAtOpen = ReviewPrompt.logged
        if categories.isEmpty { showCategoryPrompt = true } else { showAddExpense = true }
    }

    /// After a new expense, once its sheet has gone (6.11): the 5th, or any
    /// after the first week while this month is on pace (Home's "on track").
    private func askForReviewIfDue() {
        let key = MonthUtil.monthKey(.now)
        let expenses = (try? modelContext.fetch(FetchDescriptor<Expense>(predicate: #Predicate { $0.monthKey == key }))) ?? []
        let pace = BudgetPace(budget: Budget.amount(for: key, in: modelContext), spent: expenses.reduce(0) { $0 + $1.amount },
                              month: .now, now: .now, calendar: MonthUtil.gregorian)
        guard ReviewPrompt.takeTurn(onPace: pace.status == .onTrack, calendar: MonthUtil.gregorian) else { return }
        Task {
            try? await Task.sleep(for: .seconds(1)) // a beat after the sheet, not over it
            requestReview()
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
