//
//  SubscriptionsView.swift
//  SpendSnap
//
//  Subscriptions (5.12, D15, Pro): every bill flagged as one, with what they
//  cost a month and a year. Pushed from Bills & Cards; paused ones are listed
//  but not counted.
//

import SwiftUI
import SwiftData

extension RecurringRule {
    /// A bill flagged as a subscription. Income rules never are.
    var isSubscriptionBill: Bool { isSubscription && kind == .expense }
}

extension Array where Element == RecurringRule {
    /// What the active subscriptions among these cost, for `SubscriptionTotals`.
    var subscriptionCosts: [(amount: Decimal, frequency: RecurringFrequency)] {
        filter { $0.isSubscriptionBill && $0.isActive }.map { ($0.amount, $0.frequency) }
    }
}

struct SubscriptionsView: View {
    @Query(sort: \RecurringRule.createdAt) private var rules: [RecurringRule]
    @Query(sort: Settings.oldestFirst) private var settingsRow: [Settings]
    @EnvironmentObject private var storeKit: StoreKitManager

    @State private var adding = false
    @State private var editing: RecurringRule?
    @State private var showGoPro = false

    private var code: String { settingsRow.first?.currencyCode ?? Settings.defaultCurrencyCode }

    var body: some View {
        let subscriptions = rules.filter(\.isSubscriptionBill)
        ScrollView {
            VStack(alignment: .leading, spacing: Space.s24) {
                if subscriptions.isEmpty {
                    EmptyState("Mark a bill as a subscription to see what they cost together.",
                               systemImage: "repeat", actionTitle: "Add subscription") { add() }
                } else {
                    totals(subscriptions.subscriptionCosts)
                    VStack(alignment: .leading, spacing: Space.s8) {
                        BillsList(rules: subscriptions) { open($0) }
                        if subscriptions.contains(where: { !$0.isActive }) {
                            Text("Paused subscriptions aren't counted.")
                                .font(.footnote)
                                .foregroundStyle(Color.inkSecondary)
                        }
                    }
                }
            }
            .padding(.horizontal) // the system margin, in line with the large title
            .padding(.bottom, Space.s24)
        }
        .background(Color.canvas)
        .navigationTitle("Subscriptions")
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button("Add subscription", systemImage: "plus") { add() }
            }
        }
        .sheet(isPresented: $adding) { RecurringRuleForm(subscription: true) }
        .sheet(item: $editing) { RecurringRuleForm(rule: $0) }
        .sheet(isPresented: $showGoPro) { GoProSheet() }
        .onReceive(NotificationCenter.default.publisher(for: .spendWiseDidDeleteAllData)) { _ in
            editing = nil
        }
    }

    /// The monthly total large, the yearly one under it.
    private func totals(_ costs: [(amount: Decimal, frequency: RecurringFrequency)]) -> some View {
        let monthly = SubscriptionTotals.monthly(costs), yearly = SubscriptionTotals.yearly(costs)
        return VStack(alignment: .leading, spacing: Space.s4) {
            Text("Every month")
                .font(.smallLabel)
                .foregroundStyle(Color.inkSecondary)
            MoneyText(monthly, code: code, style: .hero)
                .foregroundStyle(Color.ink)
            Text("\(Money.format(yearly, code: code)) a year", comment: "Subscriptions' yearly total, such as Rs6,000 a year")
                .font(.subheadline)
                .foregroundStyle(Color.inkSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceStyle()
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Subscriptions cost \(Money.format(monthly, code: code)) a month, \(Money.format(yearly, code: code)) a year"))
    }

    private func add() {
        Task { await storeKit.requirePro({ adding = true }, otherwise: { showGoPro = true }) }
    }

    private func open(_ rule: RecurringRule) {
        Task { await storeKit.requirePro({ editing = rule }, otherwise: { showGoPro = true }) }
    }
}
