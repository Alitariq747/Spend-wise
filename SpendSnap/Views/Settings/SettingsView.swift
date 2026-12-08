//
//  SettingsView.swift
//  SpendSnap
//
//  Created by Ahmad Ali Tariq on 30/09/2025.
//

import SwiftUI
import SwiftData
import StoreKit
import UIKit
import UserNotifications

extension Notification.Name {
    /// Posted synchronously after `DataWipe.deleteAll(in:)` commits,
    /// so views holding manually-fetched model arrays in `@State` can drop them
    /// before SwiftUI re-evaluates a body against an invalidated object.
    static let spendWiseDidDeleteAllData = Notification.Name("spendWiseDidDeleteAllData")
}

struct SettingsView: View {
    @Environment(\.openURL) private var openUrl
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @Query(sort: Settings.oldestFirst) private var settingsRow: [Settings]
    @Query(sort: \CreditCard.name) private var cards: [CreditCard]
    
    private var settings: Settings? {
        settingsRow.first
    }
  
    
    @State private var showCurrencySheet: Bool = false
    @State private var showRemindersSheet: Bool = false
    @State private var showGoProSheet: Bool = false
    @State private var showDeleteConfirmation: Bool = false
    @State private var showWidgetInfoSheet: Bool = false
    @State private var showQuickLogGuide = false
    @State private var showExportSheet = false
    @State private var showRestoreAlert: Bool = false
    @State private var restoreAlertMessage: String = ""
    @State private var showDeleteResultAlert: Bool = false
    @State private var deleteResultTitle: String = ""
    @State private var deleteResultMessage: String = ""
    @State private var showSaveFailedAlert = false

    @StateObject private var iCloudVM = ICloudStatusViewModel()
    @EnvironmentObject private var storeKit: StoreKitManager
    @State private var showICloudToast = false
    @State private var showNotificationToast = false
    /// This device's card-alert settings (5.5, D33); `RootTabView` reschedules on a change.
    @AppStorage(CardAlertPlan.Lead.enabledKey) private var cardAlertsOn = true
    @AppStorage(CardAlertPlan.Lead.storageKey) private var cardAlertLead = CardAlertPlan.Lead.default
    @State private var notificationsDenied = false
    /// The Face ID lock (7.1–7.2), per device.
    @AppStorage(AppLock.enabledKey) private var appLockOn = false
    @State private var lockMethod = AppLock.Method.current
    @State private var confirmingLock = false

    private static let manageSubscriptionsURL = URL(string: "https://apps.apple.com/account/subscriptions")!

    private var hasPro: Bool {
        storeKit.hasPro
    }

    /// Lifetime with no subscription to manage: the row is a label, not a button.
    private var isLifetimeOnly: Bool {
        storeKit.hasLifetime && !storeKit.hasSubscription
    }

    private var subscriptionStatus: Text {
        guard storeKit.isEntitlementsLoaded else { return Text("Checking…") }
        if storeKit.hasLifetime { return Text("Lifetime") }
        return hasPro ? Text("Active") : Text("Not active")
    }

    /// "Manage" whenever a subscription is active — even alongside Lifetime, so
    /// the user can cancel a subscription they no longer need.
    private var subscriptionTrailing: SettingsTrailing {
        guard storeKit.isEntitlementsLoaded, !isLifetimeOnly else { return .none }
        return .action(hasPro ? "Manage" : "Upgrade")
    }

    private func labelForStatus(_ status: ICloudStatus) -> Text {
        switch status {
        case .unknown, .couldNotDetermine: Text("Checking…")
        case .available: Text("On")
        case .noAccount: Text("Sign in")
        case .restricted: Text("Restricted")
        case .temporarilyUnavailable: Text("Unavailable for now")
        }
    }

    private func appearanceName(_ appearance: AppAppearance) -> Text {
        switch appearance {
        case .system: Text("System")
        case .light: Text("Light")
        case .dark: Text("Dark")
        }
    }

    private func reminderName(_ level: ReminderLevel) -> Text {
        switch level {
        case .quiet: Text("Quiet")
        case .subtle: Text("Subtle & gentle")
        case .aggressive: Text("Aggressive")
        }
    }

    private func leadName(_ lead: CardAlertPlan.Lead) -> Text {
        switch lead {
        case .oneDay: Text("1 day before")
        case .threeDays: Text("3 days and 1 day before")
        case .oneWeek: Text("1 week and 1 day before")
        }
    }

    // Sections in their final order (3.12).
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.s8) {
                section("Plan") { planRows }
                section("Preferences") { preferenceRows }
                section("Security", footer: lockMethod == .none
                        ? "Set a passcode in iPhone Settings to lock the app."
                        : "Widgets and Siri still show amounts.") { securityRows }
                section("Bills & alerts") { alertRows }
                section("Widgets & Shortcuts") {
                    SettingsRow(title: Text("Widgets")) { showWidgetInfoSheet = true }
                    SettingsDivider()
                    SettingsRow(title: Text("Back Tap & Action Button")) { showQuickLogGuide = true } // 8.10
                }
                section("Data") { dataRows }
                section("General") { generalRows }
            }
            .padding(.horizontal, Space.margin)
            .padding(.bottom, Space.s32)
        }
        .background(Color.canvas)
        // Back from iPhone Settings, where notifications or a passcode may have been turned on.
        .onChange(of: scenePhase) { _, phase in
            guard phase == .active else { return }
            Task { await refreshNotificationStatus() }
            refreshLockMethod()
        }
        .task {
            await refreshNotificationStatus()
            await iCloudVM.refresh()
            if !storeKit.isEntitlementsLoaded {
                await storeKit.refreshEntitlements()
            }
            if storeKit.products.isEmpty {
                await storeKit.loadProducts()
            }
        }
        .overlay(alignment: .bottom) {
            if showICloudToast || showNotificationToast {
                Text(showNotificationToast ? "Notifications are off. Enable them in iPhone Settings to receive reminders." : "Sign in to iCloud in Settings to sync your \(AppInfo.name) data across devices.")
                    .font(.footnote)
                    .foregroundStyle(Color.canvas)
                    .padding(.horizontal, Space.s16)
                    .padding(.vertical, Space.s12)
                    .background(Capsule().fill(Color.ink))
                    .padding(.horizontal, Space.margin)
                    .padding(.bottom, Space.s20)
                    .transition(.move(edge: .bottom).combined(with: .opacity))
                    .onAppear {
                        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
                            withAnimation {
                                showICloudToast = false
                                showNotificationToast = false
                            }
                        }
                    }
            }
        }
        .sheet(isPresented: $showCurrencySheet) {
            CurrencyPickerSheet(allCurrencies: CurrencyOption.allCurrencies, selectedCode: settings?.currencyCode ?? Settings.defaultCurrencyCode) { newCode in
                // Every widget renders this symbol; without the reload they keep
                // the old one until their next scheduled timeline refresh.
                if saveSetting(\.currencyCode, newCode) { WidgetRefresh.reloadAll() }
            }
            .presentationDetents([.medium])
        }
        .sheet(isPresented: $showRemindersSheet) {
            RemindersSelectionView(selectedReminderLevel: settings?.reminderLevel ?? .quiet) { newLevel in
                guard saveSetting(\.reminderLevel, newLevel) else { return }
                NotificationScheduler.reminderLevelChanged(newLevel) {
                    DispatchQueue.main.async {
                        withAnimation {
                            showNotificationToast = true
                        }
                    }
                }
            }
            .presentationDetents([.medium])
        }
        .sheet(isPresented: $showGoProSheet) {
            GoProSheet()
        }
        .sheet(isPresented: $showWidgetInfoSheet) {
            WidgetInfoSheet()
        }
        .sheet(isPresented: $showQuickLogGuide) {
            QuickLogGuideSheet()
        }
        .sheet(isPresented: $showExportSheet) {
            ExportSheet()
        }
        .confirmationDialog("Delete All Data?", isPresented: $showDeleteConfirmation, titleVisibility: .visible) {
            Button("Delete", role: .destructive) { deleteAllSyncedData() }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("This permanently removes your expenses, income, categories, budgets, cards, bills and savings goals from this device — and from your other devices once iCloud finishes syncing. Your currency, appearance, and reminder preferences are kept. This can't be undone.")
        }
        .alert("Restore Purchases", isPresented: $showRestoreAlert) {
            // After a restore, permission is asked once this alert has gone (6.10a).
            Button("OK", role: .cancel) { if storeKit.hasPro { NotificationScheduler.askAfterProStarts(in: modelContext) } }
        } message: {
            Text(restoreAlertMessage)
        }
        .alert(deleteResultTitle, isPresented: $showDeleteResultAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(deleteResultMessage)
        }
        .alert("Couldn't Save Setting", isPresented: $showSaveFailedAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Your change wasn't saved. Make sure your iPhone has free storage, then try again.")
        }
    }

    /// A section header over one card of rows, and an optional note under it.
    private func section(_ title: LocalizedStringKey, footer: LocalizedStringKey? = nil,
                         @ViewBuilder rows: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: Space.s8) {
            SectionHeader(title: title)
                .padding(.horizontal, Space.s16)
            VStack(spacing: 0) { rows() }
                .settingsCard()
            if let footer {
                Text(footer)
                    .font(.footnote)
                    .foregroundStyle(Color.inkSecondary)
                    .padding(.horizontal, Space.s16)
            }
        }
        .padding(.top, Space.s16)
    }

    @ViewBuilder private var planRows: some View {
        let title = Text(verbatim: AppInfo.proName)
        if storeKit.isEntitlementsLoaded && !isLifetimeOnly {
            SettingsRow(title: title, value: subscriptionStatus, trailing: subscriptionTrailing) {
                handleSubscriptionTap()
            }
        } else {
            SettingsRowLabel(title: title, value: subscriptionStatus, trailing: .none)
                .accessibilityElement(children: .combine)
        }
        if storeKit.isEntitlementsLoaded && !hasPro {
            SettingsDivider()
            SettingsRow(title: Text("Restore Purchases"), trailing: .none, isBusy: storeKit.isRestoring) {
                Task { await restorePurchasesFromSettings() }
            }
            .disabled(storeKit.isRestoring)
        }
    }

    @ViewBuilder private var preferenceRows: some View {
        let code = settings?.currencyCode ?? Settings.defaultCurrencyCode
        SettingsRow(title: Text("Currency"), value: Text(verbatim: code)) { showCurrencySheet = true }
        SettingsDivider()
        defaultPaymentRow
        SettingsDivider()
        // The whole row opens the menu, which ticks the current choice.
        Menu {
            Picker(selection: Binding(get: { settings?.appearance ?? .system },
                                      set: { saveSetting(\.appearance, $0) })) {
                ForEach(AppAppearance.allCases, id: \.self) { appearanceName($0).tag($0) }
            } label: {}
        } label: {
            SettingsRowLabel(title: Text("Appearance"),
                             value: appearanceName(settings?.appearance ?? .system), trailing: .menu)
        }
        .buttonStyle(.pressable)
        SettingsDivider()
        SettingsRow(title: Text("Reminders"), value: reminderName(settings?.reminderLevel ?? .quiet)) {
            showRemindersSheet = true
        }
    }

    /// Security (7.2): the lock, named for what this device checks with. Turning
    /// it on asks once, so it's known to work; turning it off doesn't, as whoever
    /// is here has already unlocked the app. No passcode, no switch.
    @ViewBuilder private var securityRows: some View {
        if let title = lockTitle {
            Toggle(isOn: Binding(get: { appLockOn || confirmingLock }, set: { on in
                guard on else { appLockOn = false; return }
                confirmingLock = true
                Task {
                    appLockOn = await AppLock.authenticate(reason: String(localized: "Confirm it's you to turn on the lock.", comment: "Shown with Touch ID and the passcode when turning on the app lock in Settings."))
                    confirmingLock = false
                }
            })) {
                Text(title).font(.body).foregroundStyle(Color.ink)
            }
            .tint(.juniper)
            .padding(.vertical, Space.s12)
            .frame(minHeight: Space.touchTarget)
        } else {
            SettingsRowLabel(title: Text("Require Passcode"), value: Text("Needs a passcode"), trailing: .none)
        }
    }

    private var lockTitle: LocalizedStringKey? {
        switch lockMethod {
        case .faceID: return "Require Face ID"
        case .touchID: return "Require Touch ID"
        case .passcode: return "Require Passcode"
        case .none: return nil
        }
    }

    private func refreshLockMethod() {
        lockMethod = .current
        if lockMethod == .none { appLockOn = false } // nothing to check against
    }

    /// Bills & alerts (5.5). Card alerts are Pro (D35): without it, one row that opens the paywall.
    @ViewBuilder private var alertRows: some View {
        if hasPro {
            Toggle(isOn: $cardAlertsOn) {
                Text("Card Alerts").font(.body).foregroundStyle(Color.ink)
            }
            .tint(.juniper)
            .padding(.vertical, Space.s12)
            .frame(minHeight: Space.touchTarget)
            .onChange(of: cardAlertsOn) { _, on in if on { askForNotifications() } }
            if cardAlertsOn {
                SettingsDivider()
                Menu {
                    Picker(selection: $cardAlertLead) {
                        ForEach(CardAlertPlan.Lead.allCases, id: \.self) { leadName($0).tag($0) }
                    } label: {}
                } label: {
                    SettingsRowLabel(title: Text("Remind Me"), value: leadName(cardAlertLead), trailing: .menu)
                }
                .buttonStyle(.pressable)
                if notificationsDenied {
                    SettingsDivider()
                    SettingsRow(title: Text("Notifications are off, so card alerts can't arrive. Turn them on in iPhone Settings."),
                                trailing: .external) {
                        if let url = URL(string: UIApplication.openNotificationSettingsURLString) { openUrl(url) }
                    }
                }
            }
        } else {
            SettingsRow(title: Text("Card Alerts"), value: Text("Pro")) {
                Task { await storeKit.requirePro({}, otherwise: { showGoProSheet = true }) }
            }
        }
    }

    /// Asks the first time alerts are turned on; then reschedules, or shows why it can't.
    private func askForNotifications() {
        NotificationScheduler.requestAuthorizationIfNeeded(onDenied: {
            Task { @MainActor in await refreshNotificationStatus() }
        }, then: NotificationScheduler.requestReschedule)
    }

    private func refreshNotificationStatus() async {
        let status = await UNUserNotificationCenter.current().notificationSettings().authorizationStatus
        notificationsDenied = status == .denied
    }

    @ViewBuilder private var dataRows: some View {
        // Only a missing or unavailable account has something to explain.
        if iCloudVM.status == .available {
            SettingsRowLabel(title: Text("iCloud Sync"), value: labelForStatus(iCloudVM.status), trailing: .none)
                .accessibilityElement(children: .combine)
        } else {
            SettingsRow(title: Text("iCloud Sync"), value: labelForStatus(iCloudVM.status), trailing: .none) {
                withAnimation { showICloudToast = true }
            }
        }
        SettingsDivider()
        // Pro (D46); the sheet only opens once Pro is confirmed.
        SettingsRow(title: Text("Export Data"), value: hasPro ? nil : Text("Pro")) {
            Task { await storeKit.requirePro({ showExportSheet = true }, otherwise: { showGoProSheet = true }) }
        }
        SettingsDivider()
        SettingsRow(title: Text("Delete All Data"), trailing: .none, destructive: true) {
            showDeleteConfirmation = true
        }
    }

    @ViewBuilder private var generalRows: some View {
        SettingsRow(title: Text("Privacy Policy"), trailing: .external) { openUrl(AppInfo.privacyURL) }
        SettingsDivider()
        SettingsRow(title: Text("Terms of Use"), trailing: .external) { openUrl(AppInfo.termsURL) }
        SettingsDivider()
        SettingsRow(title: Text("Contact Us"), trailing: .external) { openUrl(AppInfo.supportURL) }
        SettingsDivider()
        SettingsRow(title: Text("Rate \(AppInfo.name)"), trailing: .external) { openUrl(AppInfo.writeReviewURL) }
    }

    /// What a new expense starts on (6.7): Cash or one card, ticked in the menu.
    private var defaultPaymentRow: some View {
        let card = settings?.defaultPayment(from: cards).card
        return Menu {
            Picker(selection: Binding(get: { card?.persistentModelID },
                                      set: { id in setDefaultPayment(cards.first { $0.persistentModelID == id }) })) {
                Label("Cash", systemImage: "banknote").tag(PersistentIdentifier?.none)
                ForEach(cards) { Label($0.name, systemImage: "creditcard").tag(Optional($0.persistentModelID)) }
            } label: {}
        } label: {
            SettingsRowLabel(title: Text("Default Payment"),
                             value: card.map { Text(verbatim: $0.name) } ?? Text("Cash"), trailing: .menu)
        }
        .buttonStyle(.pressable)
    }

    /// Method and card change as a pair, as `SettingsReconciler` merges them.
    private func setDefaultPayment(_ card: CreditCard?) {
        guard let settings else { return }
        let old = (settings.defaultPaymentMethodRaw, settings.defaultCardID)
        if let card, card.stableID == nil { card.stableID = UUID() } // a 2.3 card IdentityBackfill hasn't reached
        settings.defaultPaymentMethodRaw = (card == nil ? PaymentMethod.cash : .card).rawValue
        settings.defaultCardID = card?.stableID
        do {
            try modelContext.save()
            WidgetRefresh.reloadAll()
        } catch {
            (settings.defaultPaymentMethodRaw, settings.defaultCardID) = old
            modelContext.rollback()
            showSaveFailedAlert = true
        }
    }

    /// Saves one change to the settings row. On failure the old value goes back
    /// through its setter (so views that redrew with the new one redraw back,
    /// as in `ExpenseForm`), the context rolls back, and an alert explains.
    @discardableResult
    private func saveSetting<Value>(_ keyPath: ReferenceWritableKeyPath<Settings, Value>, _ value: Value) -> Bool {
        guard let settings else { return false }
        let old = settings[keyPath: keyPath]
        settings[keyPath: keyPath] = value
        do {
            try modelContext.save()
            return true
        } catch {
            settings[keyPath: keyPath] = old
            modelContext.rollback()
            showSaveFailedAlert = true
            return false
        }
    }

    private func handleSubscriptionTap() {
        guard storeKit.isEntitlementsLoaded, !isLifetimeOnly else { return }
        if hasPro {
            Task {
                await openManageSubscriptions()
            }
        } else {
            showGoProSheet = true
        }
    }
    
    @MainActor
    private func openManageSubscriptions() async {
        if let windowScene = activeWindowScene() {
            do {
                if #available(iOS 17.0, *) {
                    try await AppStore.showManageSubscriptions(
                        in: windowScene,
                        subscriptionGroupID: storeKit.resolvedSubscriptionGroupID
                    )
                } else {
                    try await AppStore.showManageSubscriptions(in: windowScene)
                }
                return
            } catch {
                openUrl(Self.manageSubscriptionsURL)
                return
            }
        }
        openUrl(Self.manageSubscriptionsURL)
    }
    
    private func activeWindowScene() -> UIWindowScene? {
        let connectedScenes = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
        return connectedScenes.first(where: { $0.activationState == .foregroundActive }) ?? connectedScenes.first
    }
    
    @MainActor
    private func restorePurchasesFromSettings() async {
        switch await storeKit.restorePurchases() {
        case .restored:
            restoreAlertMessage = "Your subscription was restored successfully."

        case .nothingToRestore:
            restoreAlertMessage = "No active purchases were found to restore."

        // The user closed the sign-in sheet themselves; an alert confirming that
        // would be a second dialog they also have to dismiss.
        case .cancelled:
            return

        case .failed(let message):
            restoreAlertMessage = message
        }

        showRestoreAlert = true
    }

  
    private func deleteAllSyncedData() {
        do {
            try DataWipe.deleteAll(in: modelContext)

            // Synchronous, still inside this call stack — the tab views drop
            // their cached model arrays before SwiftUI can re-evaluate any body
            // against an invalidated object.
            NotificationCenter.default.post(name: .spendWiseDidDeleteAllData, object: nil)

            // The default categories come back, so + still opens the form (6.4).
            DefaultCategories.reseed(in: modelContext)
            WidgetRefresh.reloadAll()

            deleteResultTitle = "All Data Deleted"
            deleteResultMessage = String(localized: "Your expenses, income, categories, budgets, cards, bills and savings goals have been removed. If iCloud sync is on, your other devices will update the next time they sync.")
        } catch {
            // DataWipe has already rolled the context back.
            deleteResultTitle = "Couldn't Delete Your Data"
            deleteResultMessage = "Something went wrong and your data wasn't deleted. Please try again, or contact us from the General section if the problem continues."
            #if DEBUG
            print("❌ Failed to delete all data: \(error)")
            #endif
        }

        showDeleteResultAlert = true
    }

}

#Preview {
    SettingsView()
        .environmentObject(StoreKitManager())
}
