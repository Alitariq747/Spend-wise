//
//  AppEntryView.swift
//  SpendSnap
//
//  Created by Codex on 04/06/2025.
//

import SwiftUI
import SwiftData

struct AppEntryView: View {
    @Environment(\.modelContext) private var modelContext
    @Environment(\.scenePhase) private var scenePhase
    @EnvironmentObject private var storeKit: StoreKitManager
    @Query(sort: Settings.oldestFirst) private var settingsRow: [Settings]
    @State private var showPostOnboardingPaywall = false
    
    var body: some View {
        Group {
            if let settings = settingsRow.first {
                if settings.onboardingComplete {
                    RootTabView(settings: settings)
                } else {
                    OnboardingView(settings: settings)
                }
            } else {
                ProgressView()
                    .task {
                        if settingsRow.isEmpty {
                            modelContext.insert(Settings())
                            try? modelContext.save()
                        }
                }
            }
        }
        .background { // duplicates a sync brings mid-session
            RecurringDuplicateWatch() // 5.9
            CategoryDuplicateWatch() // 6.5
        }
        .task {
            SettingsReconciler.reconcile(in: modelContext)
            IdentityBackfill.run(in: modelContext)
            DefaultCategories.seedIfNeeded(in: modelContext) // after onboarding only (6.4)
            CategoryReconciler.reconcile(in: modelContext) // after the ids are filled (6.5)
            BudgetReconciler.reconcile(in: modelContext)
            StatementPaymentReconciler.reconcile(in: modelContext)
            Budget.carryOverLatest(in: modelContext)
            RecurringEntryReconciler.reconcile(in: modelContext)
            RecurringEntries.generate(in: modelContext) // after the cleanups, so it reads settled rows
        }
        // Rows created on a device still running 2.3 sync in without a
        // `stableID` at any time; foregrounding is the cheap catch-up point.
        .onChange(of: scenePhase) { _, newPhase in
            guard newPhase == .active else { return }
            IdentityBackfill.run(in: modelContext)
            CategoryReconciler.reconcile(in: modelContext)
            BudgetReconciler.reconcile(in: modelContext)
            StatementPaymentReconciler.reconcile(in: modelContext)
            RecurringEntryReconciler.reconcile(in: modelContext)
            RecurringEntries.generate(in: modelContext)
        }
        // The duplicate is inserted at launch on a second device, but only
        // becomes visible once CloudKit's first sync merges into this context —
        // long after `.task` has run. `@Query` is live, so the count change is
        // the signal.
        .onChange(of: settingsRow.count) { _, newCount in
            guard newCount > 1 else { return }
            SettingsReconciler.reconcile(in: modelContext)
        }
        .onChange(of: settingsRow.first?.onboardingComplete ?? false) { oldValue, newValue in
            guard oldValue == false, newValue == true else { return }
            DefaultCategories.seedIfNeeded(in: modelContext)
            Task {
                await presentPostOnboardingPaywallIfNeeded()
            }
        }
        .sheet(isPresented: $showPostOnboardingPaywall) {
            GoProSheet()
        }
    }

    @MainActor
    private func presentPostOnboardingPaywallIfNeeded() async {
        if !storeKit.isEntitlementsLoaded {
            await storeKit.refreshEntitlements()
        }
        if !storeKit.hasPro {
            showPostOnboardingPaywall = true
        }
    }
}

#Preview {
    AppEntryView()
        .modelContainer(for: [
            Expense.self,
            CategoryEntity.self,
            CategoryMonthlyBudget.self,
            Budget.self,
            CreditCard.self,
            Settings.self
        ], inMemory: true)
        .environmentObject(StoreKitManager())
}
