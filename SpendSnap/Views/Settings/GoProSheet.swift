//
//  GoProSheet.swift
//  SpendSnap
//
//  Created by Ahmad Ali Tariq on 30/10/2025.
//

import SwiftUI
import StoreKit

/// The three plans (6.2). Lifetime is a one-time purchase, not a subscription.
enum ProPlan: String, CaseIterable, Identifiable {
    case monthly
    case yearly
    case lifetime

    var id: String { rawValue }

    var title: LocalizedStringResource {
        switch self {
        case .monthly: "Monthly"
        case .yearly: "Yearly"
        case .lifetime: "Lifetime"
        }
    }

    /// For "$2.99/month" in the charge terms; Lifetime has no period.
    var period: String {
        switch self {
        case .monthly: "month"
        case .yearly: "year"
        case .lifetime: ""
        }
    }

    var productID: String {
        switch self {
        case .monthly: SpendWiseProductIDs.monthly
        case .yearly: SpendWiseProductIDs.yearly
        case .lifetime: SpendWiseProductIDs.lifetime
        }
    }
}

enum PremiumFeature: String, CaseIterable, Identifiable {
    case expenses
    case budgets
    case categories
    case iCloudBackup
    case widgets
    case reminders
    case display
    case card
    case support

    var id: String { rawValue }

    var emoji: String {
        switch self {
        case .expenses: return "checkmark.seal.fill"
        case .budgets: return "checkmark.seal.fill"
        case .categories: return "checkmark.seal.fill"
        case .iCloudBackup: return "checkmark.seal.fill"
        case .widgets: return "checkmark.seal.fill"
        case .reminders: return "checkmark.seal.fill"
        case .display: return "checkmark.seal.fill"
        case .card: return "checkmark.seal.fill"
        case .support: return "heart.fill"
        }
    }

    var text: String {
        switch self {
        case .expenses: return "Add and track expenses"
        case .budgets: return "Monthly and category budgets"
        case .categories: return "Custom categories"
        case .iCloudBackup: return "iCloud sync across devices"
        case .widgets: return "Home Screen widgets"
        case .reminders: return "Expense reminders"
        case .display: return "Light and dark appearance"
        case .card: return "Credit card tracking"
        case .support: return "Support an indie developer"
        }
    }
}

struct GoProSheet: View {
    private enum TrialEligibilityState {
        case checking
        case unavailable
        case eligible
        case ineligible
        case noOffer
        /// Lifetime is selected: no trial, nothing renews.
        case oneTime
    }

    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @Environment(\.colorScheme) private var colorScheme
    @Environment(\.dynamicTypeSize) private var typeSize
    @EnvironmentObject private var storeKit: StoreKitManager
    @State private var selectedTier: ProPlan = .yearly
    @State private var paywallMessage: String?
    @State private var trialEligibilityState: TrialEligibilityState = .checking
    
    private func product(for tier: ProPlan) -> Product? {
        storeKit.products.first(where: { $0.id == tier.productID })
    }

    /// A subscription is purchasable only when StoreKit returned a product *and*
    /// its subscription terms, since a price may never be shown without them.
    /// Lifetime has no terms beyond its price: it needs only its product.
    private func isAvailable(_ tier: ProPlan) -> Bool {
        guard let product = product(for: tier) else { return false }
        return tier == .lifetime ? product.type == .nonConsumable : product.subscription != nil
    }

    /// The only source of a currency string in this view. Never falls back to a
    /// literal — an unavailable tier has no price to show.
    private func displayPrice(for tier: ProPlan) -> String? {
        guard isAvailable(tier) else { return nil }
        return product(for: tier)?.displayPrice
    }

    private func pricePerPeriod(for tier: ProPlan) -> String? {
        guard let price = displayPrice(for: tier) else { return nil }
        return tier == .lifetime ? price : "\(price)/\(tier.period)"
    }

    /// Yearly's "$1.67/mo · save 44%", from the live prices in the store's currency.
    private var yearlyBadge: Text? {
        guard isAvailable(.monthly), isAvailable(.yearly), let yearly = product(for: .yearly),
              let badge = PlanSavings.yearly(monthly: product(for: .monthly)?.price, yearly: yearly.price)
        else { return nil }
        let perMonth = badge.perMonth.formatted(yearly.priceFormatStyle)
        let saved = (Double(badge.percent) / 100).formatted(.percent)
        return Text("\(perMonth)/mo · save \(saved)")
    }

    private func priceLine(for plan: ProPlan) -> Text {
        guard let price = displayPrice(for: plan) else { return Text(verbatim: "—") }
        switch plan {
        case .monthly: return Text("\(price) a month")
        case .yearly: return Text("\(price) a year")
        case .lifetime: return Text("\(price) · One-time purchase")
        }
    }

    /// One plan as a row: name, price, Yearly's badge, and a selected mark.
    private func planRow(_ plan: ProPlan) -> some View {
        let selected = selectedTier == plan
        return Button {
            guard !storeKit.isPurchasing else { return }
            selectedTier = plan
        } label: {
            HStack(spacing: Space.s12) {
                VStack(alignment: .leading, spacing: Space.s4) {
                    Text(plan.title)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(Color.ink)
                    priceLine(for: plan)
                        .font(.subheadline)
                        .foregroundStyle(Color.inkSecondary)
                    if plan == .yearly, let badge = yearlyBadge {
                        badge
                            .font(.smallLabel)
                            .foregroundStyle(Color.juniper)
                            .padding(.horizontal, Space.s8)
                            .padding(.vertical, 2)
                            // A capsule turns into a blob once the text wraps (as StatementPill).
                            .background(Color.juniper.opacity(0.12),
                                        in: typeSize.isAccessibilitySize ? AnyShape(.controlRect) : AnyShape(Capsule()))
                    }
                }
                Spacer(minLength: 0)
                Image(systemName: selected ? "checkmark.circle.fill" : "circle")
                    .font(.title3)
                    .foregroundStyle(selected ? Color.ink : Color.inkTertiary)
                    .accessibilityHidden(true)
            }
            .padding(Space.s16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color.surface, in: .controlRect)
            .overlay(RoundedRectangle.controlRect.stroke(selected ? Color.ink : Color.hairline,
                                                         lineWidth: selected ? 2 : 1))
            .contentShape(.controlRect)
        }
        .buttonStyle(.pressable)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(selected ? .isSelected : [])
    }

    private var isUnavailable: Bool {
        trialEligibilityState == .unavailable
    }

    /// The trial length is read from the offer StoreKit actually returned, never
    /// hardcoded — a literal here would state terms App Store won't honor the
    /// moment the offer is changed in App Store Connect.
    private func trialLength(for tier: ProPlan) -> (count: Int, unit: String)? {
        guard let offer = product(for: tier)?.subscription?.introductoryOffer,
              offer.paymentMode == .freeTrial else { return nil }

        let period = offer.period
        let count = period.value * offer.periodCount

        let unit: String
        switch period.unit {
        case .day: unit = "day"
        case .week: unit = "week"
        case .month: unit = "month"
        case .year: unit = "year"
        @unknown default: return nil
        }

        return (count, unit)
    }

    /// Compound-adjective form for headings: "14-day", "2-week".
    private func trialDuration(for tier: ProPlan) -> String? {
        guard let length = trialLength(for: tier) else { return nil }
        return "\(length.count)-\(length.unit)"
    }

    /// Noun-phrase form for sentences: "14 days", "2 weeks".
    private func trialDurationPhrase(for tier: ProPlan) -> String? {
        guard let length = trialLength(for: tier) else { return nil }
        let noun = length.count == 1 ? length.unit : "\(length.unit)s"
        return "\(length.count) \(noun)"
    }

    private var chargeDisclosureTitle: String {
        switch trialEligibilityState {
        case .checking, .unavailable:
            return "Final details shown by App Store"
        case .eligible:
            guard let duration = trialDuration(for: selectedTier) else {
                return "Free trial included"
            }
            return "\(duration) free trial"
        case .ineligible, .noOffer:
            return "Subscribe anytime"
        case .oneTime:
            return String(localized: "One-time purchase")
        }
    }

    private var paywallTitle: String {
        switch trialEligibilityState {
        case .eligible:
            guard let duration = trialDuration(for: selectedTier) else {
                return "Start your free trial"
            }
            return "Start your \(duration) free trial"
        case .checking, .unavailable:
            return "Subscribe to \(AppInfo.proName)"
        case .ineligible, .noOffer:
            return "Subscribe to \(AppInfo.proName)"
        case .oneTime:
            return String(localized: "Get \(AppInfo.proName)")
        }
    }

    private var chargeDisclosureDetail: String {
        // No real price means no terms can be stated. The unavailable notice
        // replaces this banner entirely, so this is a belt-and-braces guard.
        guard let price = pricePerPeriod(for: selectedTier) else {
            return "Review the price and terms before confirming with the App Store."
        }

        switch trialEligibilityState {
        case .checking, .unavailable:
            return "Review the price and terms before confirming with the App Store."
        case .eligible:
            guard let phrase = trialDurationPhrase(for: selectedTier) else {
                return "Nothing due today. After your free trial, you'll be charged \(price), auto-renewing unless canceled."
            }
            return "Nothing due today. After \(phrase), you'll be charged \(price), auto-renewing unless canceled."
        case .ineligible, .noOffer:
            return "\(price), auto-renewing. Cancel anytime in App Store settings."
        case .oneTime:
            return String(localized: "\(price), paid once. Nothing renews.")
        }
    }

    private var chargeDisclosureAccent: Color {
        switch trialEligibilityState {
        case .checking, .unavailable:
            return .gray
        case .eligible, .oneTime:
            return .green
        case .ineligible, .noOffer:
            return .orange
        }
    }
    
    private var chargeDisclosureBanner: some View {
        let accent = chargeDisclosureAccent

        return HStack(spacing: 10) {
            Image(systemName: "sparkles")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(accent.opacity(0.9))
            
            VStack(alignment: .leading, spacing: 2) {
                Text(chargeDisclosureTitle)
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.primary)
                Text(chargeDisclosureDetail)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            
            Spacer()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(accent.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(accent.opacity(0.22), lineWidth: 1)
        )
    }

    private var productsUnavailableNotice: some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 14, weight: .semibold))
                .foregroundStyle(Color.orange.opacity(0.9))

            VStack(alignment: .leading, spacing: 2) {
                Text("Plans couldn't be loaded")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(.primary)
                Text("Check your internet connection and try again. Prices and subscription terms appear once plans load.")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer()
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 10)
        .background(Color.orange.opacity(0.08), in: RoundedRectangle(cornerRadius: 12))
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.orange.opacity(0.22), lineWidth: 1)
        )
    }

    @ViewBuilder
    private var purchaseDisclosureSection: some View {
        if isUnavailable {
            productsUnavailableNotice
        } else {
            chargeDisclosureBanner
        }
    }

    private func refreshTrialEligibilityState() async {
        await MainActor.run {
            trialEligibilityState = .checking
        }

        if selectedTier == .lifetime {
            let available = isAvailable(.lifetime)
            await MainActor.run {
                trialEligibilityState = available ? .oneTime : .unavailable
            }
            return
        }

        guard let subscription = product(for: selectedTier)?.subscription else {
            await MainActor.run {
                trialEligibilityState = .unavailable
            }
            return
        }

        // Only a *free* intro offer may be described as a trial. A pay-up-front
        // or pay-as-you-go intro offer still costs money on day one, so it falls
        // through to the plain-price copy rather than claiming a free trial.
        guard subscription.introductoryOffer?.paymentMode == .freeTrial else {
            await MainActor.run {
                trialEligibilityState = .noOffer
            }
            return
        }
        
        let isEligible = await Product.SubscriptionInfo.isEligibleForIntroOffer(
            for: subscription.subscriptionGroupID
        )
        
        await MainActor.run {
            trialEligibilityState = isEligible ? .eligible : .ineligible
        }
    }
    
    private func handleRetryTap() {
        Task {
            paywallMessage = nil
            await storeKit.loadProducts()
            // Re-run explicitly: a repeated failure leaves `products` empty, so
            // the onChange(of:) observer would not fire on its own.
            await refreshTrialEligibilityState()
        }
    }

    private func handleSubscribeTap() {
        guard let selectedProduct = product(for: selectedTier) else {
            paywallMessage = "Plan is unavailable right now. Please try again."
            return
        }
        
        Task {
            let outcome = await storeKit.purchase(selectedProduct)
            switch outcome {
            case .success(_):
                paywallMessage = nil
                dismiss()
            case .pending:
                paywallMessage = "Purchase is pending approval."
            case .userCancelled:
                paywallMessage = nil
            case .failed(let message):
                paywallMessage = message
            }
        }
    }
    
    private var primaryButtonTitle: String {
        if storeKit.isPurchasing { return "Processing..." }
        if isUnavailable { return storeKit.isLoadingProducts ? "Loading..." : "Try Again" }
        return "Continue"
    }

    private var isPrimaryButtonDisabled: Bool {
        if storeKit.isPurchasing { return true }
        // A restore in flight may be about to grant the very thing this button
        // sells, so buying is held until we know the answer.
        if storeKit.isRestoring { return true }
        // And once it has: the sheet is closing, but it is still on screen for
        // the beat it takes to read the confirmation. Nothing left to sell.
        if storeKit.hasPro { return true }
        if isUnavailable { return storeKit.isLoadingProducts }
        return product(for: selectedTier) == nil
    }

    private var showsPrimaryButtonSpinner: Bool {
        storeKit.isPurchasing || (isUnavailable && storeKit.isLoadingProducts)
    }

    /// The unavailable notice already explains a failed product load, so the
    /// generic store error is suppressed there rather than stated twice.
    private var statusMessage: String? {
        if let paywallMessage { return paywallMessage }
        if isUnavailable { return nil }
        return storeKit.lastErrorMessage
    }

    private func handleRestoreTap() {
        Task {
            switch await storeKit.restorePurchases() {
            case .restored:
                // Unlike a purchase, a restore has no App Store confirmation of
                // its own — closing instantly would leave the user unsure
                // anything happened, so the confirmation gets a beat to be read.
                paywallMessage = "Subscription restored successfully."
                try? await Task.sleep(for: .seconds(1.2))
                dismiss()

            case .nothingToRestore:
                paywallMessage = "No active subscription found to restore."

            case .cancelled:
                paywallMessage = nil

            case .failed(let message):
                paywallMessage = message
            }
        }
    }
    
    var body: some View {
        ScrollView {
        VStack(spacing: 18) {
            // HStack for close button
            HStack {
                Spacer()
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "x.circle")
                        .font(.system(size: 24, weight: .semibold))
                        .foregroundStyle(.primary)
                }
                .accessibilityLabel("Close")
                .buttonStyle(.plain)
                .disabled(storeKit.isPurchasing)
                .opacity(storeKit.isPurchasing ? 0.35 : 1)
            }
            Image(systemName: "crown.fill")
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(.primary)
                .padding(.vertical, 12)
                .padding(.horizontal, 12)
                .background(Color.black.opacity(0.05), in: Circle())
                .overlay(Circle().stroke(Color.black.opacity(0.05), lineWidth: 1))
            
            Text(paywallTitle)
                .font(.system(size: 18, weight: .semibold))
            Text("Adding and tracking expenses requires an active \(AppInfo.proName) subscription. Here's everything included.")
                .font(.system(size: 12, weight: .regular))
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .center)
            
            
            VStack(spacing: 8) {
                ForEach(PremiumFeature.allCases) { feature in
                    HStack(alignment: .center) {
                        Image(systemName: feature.emoji)
                            .font(.system(size: 20, weight: .semibold))
                            .foregroundStyle(feature != .support ? Color.green.opacity(0.6) : Color.pink.opacity(0.6))
                            .frame(width: 26, alignment: .leading)
                        Text(feature.text)
                            .font(.system(size: 14, weight: .regular))
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .frame(maxWidth: 260, alignment: .leading)
            .frame(maxWidth: .infinity, alignment: .center)

            VStack(spacing: Space.s8) {
                ForEach(ProPlan.allCases) { plan in
                    planRow(plan)
                }
            }
            purchaseDisclosureSection


            Button {
                if isUnavailable {
                    handleRetryTap()
                } else {
                    handleSubscribeTap()
                }
            } label: {
                HStack(spacing: 8) {
                    if showsPrimaryButtonSpinner {
                        ProgressView()
                            .tint(.white)
                    }
                    Text(primaryButtonTitle)
                        .font(.system(size: 18, weight: .semibold))
                }
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 14)
                    .background(colorScheme == .light ? Color.black : Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 14))
                
                
            }
            .disabled(isPrimaryButtonDisabled)
            Button {
                handleRestoreTap()
            } label: {
                HStack(spacing: 8) {
                    if storeKit.isRestoring {
                        ProgressView()
                            .controlSize(.small)
                    }
                    Text(storeKit.isRestoring ? "Restoring..." : "Restore Purchases")
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundStyle(.primary)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 10)
                .background(Color(.systemGray6), in: RoundedRectangle(cornerRadius: 12))
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.gray.opacity(0.15), lineWidth: 1)
                )
            }
            .buttonStyle(.plain)
            .disabled(storeKit.isPurchasing || storeKit.isRestoring)
            
            if storeKit.isLoadingProducts && !isUnavailable {
                ProgressView("Loading plans...")
                    .font(.system(size: 12, weight: .regular))
            }

            if let message = statusMessage {
                Text(message)
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            
            HStack(spacing: 6) {
                Button("Terms of Service") {
                    openURL(AppInfo.termsURL)
                }
                .font(.system(size: 12, weight: .regular))
                .foregroundStyle(.secondary)
                .buttonStyle(.plain)
                
                Text("•")
                    .font(.system(size: 12, weight: .regular))
                    .foregroundStyle(.secondary)
                
                Button("Privacy Policy") {
                    openURL(AppInfo.privacyURL)
                }
                .font(.system(size: 12, weight: .regular))
                .foregroundStyle(.secondary)
                .buttonStyle(.plain)
            }
            .frame(maxWidth: .infinity, alignment: .center)
            
            
        }
        .padding()
        .interactiveDismissDisabled(storeKit.isPurchasing)
        .task {
            if storeKit.products.isEmpty {
                await storeKit.loadProducts()
            }
            if !storeKit.isEntitlementsLoaded {
                await storeKit.refreshEntitlements()
            }
            await refreshTrialEligibilityState()
        }
        .onChange(of: selectedTier) {
            Task {
                await refreshTrialEligibilityState()
            }
        }
        .onChange(of: storeKit.products.map(\.id)) {
            Task {
                await refreshTrialEligibilityState()
            }
        }
        }
    }
}

#Preview {
    GoProSheet()
        .environmentObject(StoreKitManager())
}
