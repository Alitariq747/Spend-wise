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

    var productID: String {
        switch self {
        case .monthly: SpendWiseProductIDs.monthly
        case .yearly: SpendWiseProductIDs.yearly
        case .lifetime: SpendWiseProductIDs.lifetime
        }
    }
}

/// What Pro adds (D45), as the paywall lists it. Only features already built:
/// CSV export joins in 7.5.
enum ProFeature: CaseIterable, Identifiable {
    case trends, categoryBudgets, cardAlerts, payoff, bills, goals, export

    var id: Self { self }

    var symbol: String {
        switch self {
        case .trends: "chart.bar.xaxis"
        case .categoryBudgets: "square.grid.2x2"
        case .cardAlerts: "bell.badge"
        case .payoff: "chart.line.downtrend.xyaxis"
        case .bills: "repeat"
        case .goals: "target"
        case .export: "square.and.arrow.up"
        }
    }

    var title: LocalizedStringResource {
        switch self {
        case .trends: "Spending trends"
        case .categoryBudgets: "Category budgets"
        case .cardAlerts: "Card alerts"
        case .payoff: "Payoff plan"
        case .bills: "Bills and subscriptions"
        case .goals: "Unlimited savings goals"
        case .export: "Export as CSV or PDF"
        }
    }

    var detail: LocalizedStringResource {
        switch self {
        case .trends: "By week and day, your pace, and income against spending."
        case .categoryBudgets: "A budget for each category, every month or just this one."
        case .cardAlerts: "Before a card is due, and before its statement closes."
        case .payoff: "When each card will be paid off, and what it costs in interest."
        case .bills: "Logged when they're due, with reminders and yearly totals."
        case .goals: "Save toward as many things as you like, each with its own target."
        case .export: "Any period's expenses and income, as a spreadsheet or a statement."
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
    @Environment(\.dynamicTypeSize) private var typeSize
    @EnvironmentObject private var storeKit: StoreKitManager
    @Environment(\.modelContext) private var modelContext
    @State private var selectedTier: ProPlan = .yearly
    @State private var paywallMessage: String?
    /// StoreKit's answer to "can this account still have the free trial?", asked
    /// once per paywall. Trial eligibility belongs to the subscription group, and
    /// Monthly and Yearly share one, so one answer covers both and picking a plan
    /// never waits on StoreKit. nil until it arrives.
    @State private var introOfferEligible: Bool?
    /// The first load of plans and eligibility has finished; until then the
    /// paywall is still checking, not unavailable.
    @State private var didFinishFirstCheck = false
    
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
        switch tier {
        case .monthly: return String(localized: "\(price)/month", comment: "A monthly plan's price in the charge terms")
        case .yearly: return String(localized: "\(price)/year", comment: "A yearly plan's price in the charge terms")
        case .lifetime: return price
        }
    }

    /// Yearly's "$1.67/mo · save 44%", from the live prices in the store's currency.
    private var yearlyBadge: Text? {
        guard isAvailable(.monthly), isAvailable(.yearly), let yearly = product(for: .yearly),
              let badge = PlanSavings.yearly(monthly: product(for: .monthly)?.price, yearly: yearly.price)
        else { return nil }
        let perMonth = badge.perMonth.formatted(yearly.priceFormatStyle)
        // In the price's locale, so the badge's digits match its price's (11.3).
        let saved = (Double(badge.percent) / 100).formatted(.percent.locale(yearly.priceFormatStyle.locale))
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
    /// "14 days", "2 weeks", in the user's language (11.1), in the offer's own
    /// unit only, so 14 days never reads as 2 weeks.
    private func trialDurationPhrase(for tier: ProPlan) -> String? {
        guard let offer = product(for: tier)?.subscription?.introductoryOffer,
              offer.paymentMode == .freeTrial else { return nil }
        let count = offer.period.value * offer.periodCount
        var parts = DateComponents()
        let unit: NSCalendar.Unit
        switch offer.period.unit {
        case .day: parts.day = count; unit = .day
        case .week: parts.weekOfMonth = count; unit = .weekOfMonth
        case .month: parts.month = count; unit = .month
        case .year: parts.year = count; unit = .year
        @unknown default: return nil
        }
        let formatter = DateComponentsFormatter()
        formatter.unitsStyle = .full
        formatter.allowedUnits = unit
        return formatter.string(from: parts)
    }

    /// When the free trial turns into the first payment: today plus the offer's
    /// length, as StoreKit returns it.
    private func trialEndDate(for tier: ProPlan) -> Date? {
        guard let offer = product(for: tier)?.subscription?.introductoryOffer,
              offer.paymentMode == .freeTrial else { return nil }
        let count = offer.period.value * offer.periodCount
        let component: Calendar.Component
        switch offer.period.unit {
        case .day: component = .day
        case .week: return Calendar.current.date(byAdding: .day, value: count * 7, to: Date())
        case .month: component = .month
        case .year: component = .year
        @unknown default: return nil
        }
        return Calendar.current.date(byAdding: component, value: count, to: Date())
    }

    /// The trial as two steps, today and the first payment (6.3). It replaces the
    /// banner while a trial is on offer, so the terms are stated once. No reminder
    /// step until the app sends one (MASTER_PLAN §5).
    private func trialTimeline(price: String, firstPayment: Date) -> some View {
        let then = selectedTier == .monthly
            ? Text("First payment of \(price), then every month until you cancel. Cancel before this date and you pay nothing.")
            : Text("First payment of \(price), then every year until you cancel. Cancel before this date and you pay nothing.")
        return VStack(alignment: .leading, spacing: Space.s16) {
            timelineStep(Text("Today"), Text("Full access to Pro. Nothing to pay."), now: true)
            timelineStep(Text(firstPayment, format: .dateTime.day().month(.abbreviated)), then, now: false)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceStyle()
    }

    private func timelineStep(_ when: Text, _ what: Text, now: Bool) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Space.s12) {
            Image(systemName: now ? "circle.fill" : "circle")
                .font(.caption)
                .foregroundStyle(Color.juniper)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                when
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.ink)
                what
                    .font(.subheadline)
                    .foregroundStyle(Color.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var chargeDisclosureTitle: String {
        switch trialEligibilityState {
        case .checking, .unavailable:
            return String(localized: "Final details shown by App Store")
        case .eligible:
            guard let duration = trialDurationPhrase(for: selectedTier) else {
                return String(localized: "Free trial included")
            }
            return String(localized: "Free for \(duration)", comment: "The charge terms' heading during a free trial, such as Free for 14 days")
        case .ineligible, .noOffer:
            return String(localized: "Subscribe anytime")
        case .oneTime:
            return String(localized: "One-time purchase")
        }
    }

    private var paywallTitle: String {
        switch trialEligibilityState {
        case .eligible:
            guard let duration = trialDurationPhrase(for: selectedTier) else {
                return String(localized: "Start your free trial")
            }
            return String(localized: "Try free for \(duration)", comment: "The paywall's title during a free trial, such as Try free for 14 days")
        case .checking, .oneTime:
            return String(localized: "Get \(AppInfo.proName)")
        case .unavailable, .ineligible, .noOffer:
            return String(localized: "Subscribe to \(AppInfo.proName)")
        }
    }

    private var chargeDisclosureDetail: String {
        // No real price means no terms can be stated. The unavailable notice
        // replaces this banner entirely, so this is a belt-and-braces guard.
        let review = String(localized: "Review the price and terms before confirming with the App Store.")
        guard let price = pricePerPeriod(for: selectedTier) else { return review }

        switch trialEligibilityState {
        case .checking, .unavailable:
            return review
        case .eligible:
            guard let phrase = trialDurationPhrase(for: selectedTier) else {
                return String(localized: "Nothing due today. After your free trial, you'll be charged \(price), auto-renewing unless canceled.")
            }
            return String(localized: "Nothing due today. After \(phrase), you'll be charged \(price), auto-renewing unless canceled.",
                          comment: "The first value is the trial's length, such as 14 days; the second the price, such as $2.99/month")
        case .ineligible, .noOffer:
            return String(localized: "\(price), auto-renewing. Cancel anytime in App Store settings.")
        case .oneTime:
            return String(localized: "\(price), paid once. Nothing renews.")
        }
    }

    /// Juniper for what's good news (a trial, a one-time purchase); quiet otherwise (D38).
    private var chargeDisclosureAccent: Color {
        switch trialEligibilityState {
        case .eligible, .oneTime:
            return .juniper
        case .checking, .unavailable, .ineligible, .noOffer:
            return .inkSecondary
        }
    }
    
    private var chargeDisclosureBanner: some View {
        let accent = chargeDisclosureAccent

        return HStack(spacing: 10) {
            Image(systemName: "sparkles")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(accent)
                .accessibilityHidden(true)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(chargeDisclosureTitle)
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Color.ink)
                Text(chargeDisclosureDetail)
                    .font(.footnote)
                    .foregroundStyle(Color.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(Space.s12)
        .background(accent.opacity(0.08), in: .controlRect)
        .overlay(RoundedRectangle.controlRect.stroke(accent.opacity(0.22), lineWidth: 1))
    }

    private var productsUnavailableNotice: some View {
        HStack(spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(Color.amberText)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text("Plans couldn't be loaded")
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(Color.ink)
                Text("Check your internet connection and try again. Prices and subscription terms appear once plans load.")
                    .font(.footnote)
                    .foregroundStyle(Color.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .padding(Space.s12)
        .background(Color.amberText.opacity(0.08), in: .controlRect)
        .overlay(RoundedRectangle.controlRect.stroke(Color.amberText.opacity(0.22), lineWidth: 1))
    }

    @ViewBuilder
    private var purchaseDisclosureSection: some View {
        if isUnavailable {
            productsUnavailableNotice
        } else if trialEligibilityState == .checking {
            // Nothing while the plans load: "Loading plans…" shows below, and no
            // terms are stated before StoreKit has answered.
            EmptyView()
        } else if trialEligibilityState == .eligible, let price = displayPrice(for: selectedTier),
                  let firstPayment = trialEndDate(for: selectedTier) {
            trialTimeline(price: price, firstPayment: firstPayment)
        } else {
            chargeDisclosureBanner
        }
    }

    /// Worked out from the selected plan and the saved answer, so a new plan
    /// changes the title and terms in the same frame.
    private var trialEligibilityState: TrialEligibilityState {
        guard didFinishFirstCheck else { return .checking }
        if selectedTier == .lifetime {
            return isAvailable(.lifetime) ? .oneTime : .unavailable
        }
        guard let subscription = product(for: selectedTier)?.subscription else { return .unavailable }
        // Only a *free* intro offer may be described as a trial. A pay-up-front
        // or pay-as-you-go intro offer still costs money on day one, so it falls
        // through to the plain-price copy rather than claiming a free trial.
        guard subscription.introductoryOffer?.paymentMode == .freeTrial else { return .noOffer }
        guard let eligible = introOfferEligible else { return .checking }
        return eligible ? .eligible : .ineligible
    }

    private func refreshTrialEligibility() async {
        if let group = storeKit.products.compactMap({ $0.subscription?.subscriptionGroupID }).first {
            introOfferEligible = await Product.SubscriptionInfo.isEligibleForIntroOffer(for: group)
        }
        didFinishFirstCheck = true
    }
    
    private func handleRetryTap() {
        Task {
            paywallMessage = nil
            await storeKit.loadProducts()
            // Re-run explicitly: a repeated failure leaves `products` empty, so
            // the onChange(of:) observer would not fire on its own.
            await refreshTrialEligibility()
        }
    }

    private func handleSubscribeTap() {
        guard let selectedProduct = product(for: selectedTier) else {
            paywallMessage = String(localized: "Plan is unavailable right now. Please try again.")
            return
        }
        
        Task {
            let outcome = await storeKit.purchase(selectedProduct)
            switch outcome {
            case .success(_):
                paywallMessage = nil
                dismiss()
                NotificationScheduler.askAfterProStarts(in: modelContext) // 6.10a
            case .pending:
                paywallMessage = String(localized: "Purchase is pending approval.")
            case .userCancelled:
                paywallMessage = nil
            case .failed(let message):
                paywallMessage = message
            }
        }
    }
    
    private var primaryButtonTitle: String {
        if storeKit.isPurchasing { return String(localized: "Processing…") }
        if isUnavailable { return storeKit.isLoadingProducts ? String(localized: "Loading…") : String(localized: "Try Again") }
        return String(localized: "Continue")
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
                paywallMessage = String(localized: "Subscription restored successfully.")
                try? await Task.sleep(for: .seconds(1.2))
                dismiss()
                NotificationScheduler.askAfterProStarts(in: modelContext)

            case .nothingToRestore:
                paywallMessage = String(localized: "No active subscription found to restore.")

            case .cancelled:
                paywallMessage = nil

            case .failed(let message):
                paywallMessage = message
            }
        }
    }
    
    private func featureRow(_ feature: ProFeature) -> some View {
        HStack(alignment: .firstTextBaseline, spacing: Space.s12) {
            Image(systemName: feature.symbol)
                .font(.body.weight(.semibold))
                .foregroundStyle(Color.juniper)
                .frame(minWidth: 28)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(feature.title)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(Color.ink)
                Text(feature.detail)
                    .font(.subheadline)
                    .foregroundStyle(Color.inkSecondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .accessibilityElement(children: .combine)
    }

    private var continueButton: some View {
        Button {
            if isUnavailable {
                handleRetryTap()
            } else {
                handleSubscribeTap()
            }
        } label: {
            HStack(spacing: Space.s8) {
                if showsPrimaryButtonSpinner {
                    ProgressView()
                        .tint(Color.canvas)
                }
                Text(primaryButtonTitle)
            }
        }
        .buttonStyle(.primary)
        .disabled(isPrimaryButtonDisabled)
    }

    /// Continue, with what the last purchase or restore said right above it.
    private var purchaseFooter: some View {
        VStack(spacing: Space.s8) {
            if let message = statusMessage {
                Text(message)
                    .font(.footnote)
                    .foregroundStyle(Color.inkSecondary)
                    .multilineTextAlignment(.center)
            }
            continueButton
        }
    }

    private var restoreButton: some View {
        Button {
            handleRestoreTap()
        } label: {
            HStack(spacing: Space.s8) {
                if storeKit.isRestoring {
                    ProgressView()
                        .controlSize(.small)
                }
                Text(storeKit.isRestoring ? "Restoring..." : "Restore Purchases")
            }
        }
        .buttonStyle(.secondary)
        .disabled(storeKit.isPurchasing || storeKit.isRestoring)
    }

    private var legalLinks: some View {
        HStack(spacing: Space.s8) {
            Button("Terms of Service") {
                openURL(AppInfo.termsURL)
            }
            Text(verbatim: ListText.dot.trimmingCharacters(in: .whitespaces))
                .accessibilityHidden(true)
            Button("Privacy Policy") {
                openURL(AppInfo.privacyURL)
            }
        }
        .font(.footnote)
        .foregroundStyle(Color.inkSecondary)
        .buttonStyle(.plain)
        .frame(maxWidth: .infinity)
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.s24) {
                SheetHeader(onClose: { dismiss() })
                    .disabled(storeKit.isPurchasing)
                VStack(alignment: .leading, spacing: Space.s8) {
                    Text(paywallTitle)
                        .font(.statusSentence)
                        .foregroundStyle(Color.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text("Plan ahead, automate your bills and see how your spending moves.")
                        .font(.body)
                        .foregroundStyle(Color.inkSecondary)
                }
                VStack(alignment: .leading, spacing: Space.s16) {
                    SectionHeader(title: "What Pro adds")
                    ForEach(ProFeature.allCases) { featureRow($0) }
                    Text("Free forever: logging, history, your monthly budget, cards with due dates and mark as paid, where your money went, widgets and iCloud sync.")
                        .font(.footnote)
                        .foregroundStyle(Color.inkSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                VStack(spacing: Space.s8) {
                    ForEach(ProPlan.allCases) { plan in
                        planRow(plan)
                    }
                }
                purchaseDisclosureSection
                if typeSize.isAccessibilitySize {
                    purchaseFooter
                }
                restoreButton
                if storeKit.isLoadingProducts && !isUnavailable {
                    ProgressView("Loading plans...")
                        .font(.footnote)
                        .frame(maxWidth: .infinity)
                }
                legalLinks
            }
            .padding(.horizontal, Space.margin)
            .padding(.vertical, Space.s16)
        }
        .background(Color.canvas)
        // Continue stays in view at standard sizes. At accessibility sizes it
        // scrolls with the rest, so it never covers half the screen.
        .safeAreaInset(edge: .bottom) {
            if !typeSize.isAccessibilitySize {
                purchaseFooter
                    .padding(.horizontal, Space.margin)
                    .padding(.vertical, Space.s12)
                    .background(Color.canvas)
            }
        }
        .interactiveDismissDisabled(storeKit.isPurchasing)
        .task {
            if storeKit.products.isEmpty {
                await storeKit.loadProducts()
            }
            if !storeKit.isEntitlementsLoaded {
                await storeKit.refreshEntitlements()
            }
            await refreshTrialEligibility()
        }
        .onChange(of: storeKit.products.map(\.id)) {
            Task {
                await refreshTrialEligibility()
            }
        }
    }
}

#Preview {
    GoProSheet()
        .environmentObject(StoreKitManager())
}
