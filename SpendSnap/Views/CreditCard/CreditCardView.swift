//
//  CreditCardView.swift
//  SpendSnap
//
//  Created by Ahmad Ali Tariq on 02/11/2025.
//

import SwiftUI
import SwiftData

struct CardSnapShot: Identifiable {
    let id = UUID()
    let card: CreditCard
    /// The statement the tile shows (D25); the detail sheet opens on it.
    let cycle: CardCycle
}

struct CreditCardView: View {
    @Environment(\.modelContext) private var modelContext
    @EnvironmentObject private var storeKit: StoreKitManager
    
    @Query(sort: \CreditCard.name) private var cards: [CreditCard]
    @Query(sort: \RecurringRule.createdAt) private var rules: [RecurringRule]
    @Query(sort: Settings.oldestFirst) private var settingsRow: [Settings]
    
    @State private var showAddCardSheet = false
    @State private var showAddBill = false
    @State private var editingRule: RecurringRule?
    @State private var showGoProSheet = false
    @State private var showSubscriptions = false
    @State private var selectedCard: CreditCard? = nil
    @State private var selected: CardSnapShot? = nil
    
    private func makeSnapshot(for card: CreditCard) -> CardSnapShot {
        CardSnapShot(card: card, cycle: cardStatementToShow(statementDay: card.statementDay, dueDay: card.dueDay).cycle)
    }

    /// Recurring rules are Pro (5.6).
    @MainActor
    private func handleAddBillTap() async {
        await storeKit.requirePro({ showAddBill = true }, otherwise: { showGoProSheet = true })
    }

    @MainActor
    private func handleOpenRule(_ rule: RecurringRule) async {
        await storeKit.requirePro({ editingRule = rule }, otherwise: { showGoProSheet = true })
    }

    /// Subscriptions are Pro (5.12, D15).
    @MainActor
    private func handleSubscriptionsTap() async {
        await storeKit.requirePro({ showSubscriptions = true }, otherwise: { showGoProSheet = true })
    }

    private var screenTitle: some View {
        Text("Bills & Cards")
            .font(.screenTitle)
            .foregroundStyle(Color.ink)
            .accessibilityAddTraits(.isHeader)
    }

    // In words: the + alone could mean a bill too. Free for everyone (D35).
    private var addCardButton: some View {
        Button { showAddCardSheet = true } label: { Label("Add card", systemImage: "plus") }
            .buttonStyle(.chip)
            .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
            .accessibilityShowsLargeContentViewer()
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.s24) {
                // Side by side when the title fits on one line beside the button, else the button under
                // it, so a long title ("Rechnungen & Karten") never breaks mid-word (11.5c).
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: Space.s8) {
                        screenTitle
                        Spacer(minLength: 0)
                        addCardButton
                    }
                    VStack(alignment: .leading, spacing: Space.s8) {
                        screenTitle
                        addCardButton
                    }
                }

                if cards.isEmpty {
                    EmptyState("Add a card to see its statement and due date.", systemImage: "creditcard",
                               actionTitle: "Add card") { showAddCardSheet = true }
                } else {
                    CreditCardList(creditCards: cards) { card in
                        selected = makeSnapshot(for: card)
                    }
                }

                VStack(alignment: .leading, spacing: Space.s8) {
                    SectionHeader(title: "Bills", actionTitle: rules.isEmpty ? nil : "Add bill",
                                  action: { Task { await handleAddBillTap() } })
                    if rules.isEmpty {
                        EmptyState("Add your rent, subscriptions or salary once, and they're logged when due.",
                                   systemImage: "calendar.badge.clock", actionTitle: "Add bill") {
                            Task { await handleAddBillTap() }
                        }
                    } else {
                        subscriptionsRow
                        BillsList(rules: rules) { rule in Task { await handleOpenRule(rule) } }
                    }
                }
            }
            .padding()
        }
        .background(Color.canvas)
        .navigationDestination(isPresented: $showSubscriptions) { SubscriptionsView() }
        .sheet(isPresented: $showAddCardSheet) {
            CardForm()
        }
        .sheet(isPresented: $showAddBill) {
            RecurringRuleForm()
        }
        .sheet(item: $editingRule) { rule in
            RecurringRuleForm(rule: rule)
        }
        .presentationDetents([.large])
        .sheet(isPresented: $showGoProSheet) {
            GoProSheet()
        }
        .presentationDetents([.large])
        .sheet(item: $selected) { snap in
            CardDetailSheet(snapshot: snap, onClose: { selected = nil })
        }
        .presentationDetents([.large])
        // `CardSnapShot` retains a CreditCard, so drop it
        // before a body can read one of them back after a delete.
        .onReceive(NotificationCenter.default.publisher(for: .spendWiseDidDeleteAllData)) { _ in
            selected = nil
            selectedCard = nil
            editingRule = nil
        }
    }

    /// How many subscriptions and what they cost a month; only when there are any.
    @ViewBuilder private var subscriptionsRow: some View {
        let count = rules.filter(\.isSubscriptionBill).count
        if count > 0 {
            let code = settingsRow.first?.currencyCode ?? Settings.defaultCurrencyCode
            let monthly = Money.format(SubscriptionTotals.monthly(rules.subscriptionCosts), code: code)
            SettingsRow(title: Text("Subscriptions"),
                        value: Text("\(count) · \(monthly) a month",
                                    comment: "How many subscriptions and their monthly total, such as 3 · Rs4,170 a month")) {
                Task { await handleSubscriptionsTap() }
            }
            .settingsCard()
        }
    }
}

#Preview {
    CreditCardView()
        .environmentObject(StoreKitManager())
}
