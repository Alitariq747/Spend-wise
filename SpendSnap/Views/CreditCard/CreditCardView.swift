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
    @Environment(\.dynamicTypeSize) private var typeSize
    
    @Query(sort: \CreditCard.name) private var cards: [CreditCard]
    @Query(sort: \RecurringRule.createdAt) private var rules: [RecurringRule]
    
    @State private var showAddCardSheet = false
    @State private var showAddBill = false
    @State private var editingRule: RecurringRule?
    @State private var showGoProSheet = false
    @State private var selectedCard: CreditCard? = nil
    @State private var selected: CardSnapShot? = nil
    
    private func makeSnapshot(for card: CreditCard) -> CardSnapShot {
        CardSnapShot(card: card, cycle: cardStatementToShow(statementDay: card.statementDay, dueDay: card.dueDay).cycle)
    }

    @MainActor
    private func handleAddCardTap() async {
        await storeKit.requirePro({ showAddCardSheet = true }, otherwise: { showGoProSheet = true })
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

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.s24) {
                let header = AnyLayout.rowOrColumn(typeSize.isAccessibilitySize, spacing: Space.s8, alignment: .center)
                header {
                    Text("Bills & Cards")
                        .font(.screenTitle)
                        .foregroundStyle(Color.ink)
                        .accessibilityAddTraits(.isHeader)
                    if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
                    // In words: the + alone could mean a bill too.
                    Button { Task { await handleAddCardTap() } } label: { Label("Add card", systemImage: "plus") }
                        .buttonStyle(.chip)
                        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                        .accessibilityShowsLargeContentViewer()
                }

                if cards.isEmpty {
                    EmptyState("Add a card to see its statement and due date.", systemImage: "creditcard",
                               actionTitle: "Add card") { Task { await handleAddCardTap() } }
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
                        BillsList(rules: rules) { rule in Task { await handleOpenRule(rule) } }
                    }
                }
            }
            .padding()
        }
        .background(Color.canvas)
        .sheet(isPresented: $showAddCardSheet) {
            AddCardSheet()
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
}

#Preview {
    CreditCardView()
        .environmentObject(StoreKitManager())
}
