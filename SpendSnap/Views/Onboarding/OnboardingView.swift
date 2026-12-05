//
//  OnboardingView.swift
//  SpendSnap
//
//  Created by Codex on 04/06/2025.
//

import SwiftUI
import SwiftData

/// The intro (6.8): three pages that swipe, mirrored in right-to-left
/// languages, with page dots and Next, then Get started on the last. Then
/// setup (6.9, 6.10): currency, budget and an optional first card, then a
/// summary whose button saves them together and completes onboarding.
struct OnboardingView: View {
    @Bindable var settings: Settings
    @Environment(\.modelContext) private var modelContext
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    @State private var page = IntroPage.standing
    /// `nil` while the intro shows.
    @State private var step: SetupStep?
    @State private var currency: String?
    @State private var budgetText = ""
    @State private var card = CardDraft()
    @State private var addsCard = false

    /// The region's currency until the user picks another; the intro's samples use it too.
    private var code: String { currency ?? CurrencyOption.regionCode() ?? settings.currencyCode }

    var body: some View {
        Group {
            switch step {
            case nil: intro
            case .currency:
                CurrencyStep(code: Binding(get: { code }, set: { if $0 != code { currency = $0; budgetText = "" } }),
                             onBack: { go(nil) }, onContinue: { go(.budget) })
            case .budget:
                BudgetStep(text: $budgetText, code: code, onBack: { go(.currency) },
                           onSkip: { budgetText = ""; go(.card) }, onContinue: { go(.card) })
            case .card:
                CardStep(draft: $card, onBack: { go(.budget) }, onSkip: { addsCard = false; go(.ready) },
                         onContinue: { addsCard = true; go(.ready) })
            case .ready:
                PlanReadyStep(code: code, budget: budget, card: addsCard ? card : nil,
                              onBack: { go(.card) }, onStart: complete)
            }
        }
        .transition(.opacity)
    }

    private var intro: some View {
        VStack(spacing: Space.s20) {
            TabView(selection: $page) {
                ForEach(IntroPage.allCases, id: \.self) { page in
                    pageView(page).tag(page)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))

            VStack(spacing: Space.s20) {
                dots
                Button(page == IntroPage.allCases.last ? "Get started" : "Next", action: advance)
                    .buttonStyle(.primary)
            }
            .padding(.horizontal, Space.margin)
            .padding(.bottom, Space.s12)
        }
        .background(Color.canvas.ignoresSafeArea())
    }

    private func pageView(_ page: IntroPage) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: Space.s32) {
                IntroScene(page: page, code: code)
                VStack(alignment: .leading, spacing: Space.s12) {
                    Text(page.title).font(.screenTitle).foregroundStyle(Color.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(page.sentence).font(.body).foregroundStyle(Color.inkSecondary)
                }
                .fixedSize(horizontal: false, vertical: true)
            }
            .padding(.horizontal, Space.margin)
            .padding(.top, Space.s32)
        }
        .scrollBounceBehavior(.basedOnSize)
    }

    /// The current page is a wider ink capsule; follows the swipe direction.
    private var dots: some View {
        HStack(spacing: Space.s8) {
            ForEach(IntroPage.allCases, id: \.self) { dot in
                Capsule()
                    .fill(dot == page ? Color.ink : Color.hairline)
                    .frame(width: dot == page ? 20 : 8, height: 8)
            }
        }
        .animation(reduceMotion ? nil : .spring(duration: 0.35, bounce: 0.1), value: page)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text("Page \(page.rawValue + 1) of \(IntroPage.allCases.count)"))
    }

    private func advance() {
        guard let next = IntroPage(rawValue: page.rawValue + 1) else { return go(.currency) }
        withAnimation(reduceMotion ? nil : .default) { page = next }
    }

    private func go(_ step: SetupStep?) {
        withAnimation(.easeInOut(duration: 0.25)) { self.step = step } // a fade, so Reduce Motion keeps it
    }

    private var budget: Decimal? { AmountParser.parse(budgetText).flatMap { $0 > 0 ? $0 : nil } }

    /// One save for every choice; a skipped budget leaves the stored one. The
    /// card becomes the default payment as a pair (method and id), as Settings saves it.
    private func complete() {
        let old = (settings.currencyCode, settings.defaultMonthlyBudget,
                   settings.defaultPaymentMethodRaw, settings.defaultCardID)
        settings.currencyCode = code
        if let budget { settings.defaultMonthlyBudget = budget }
        if addsCard, let statement = card.statementDay, let due = card.dueDay {
            let row = CreditCard(name: card.trimmedName, statementDay: statement, dueDay: due)
            modelContext.insert(row)
            if card.isDefault {
                settings.defaultPaymentMethodRaw = PaymentMethod.card.rawValue
                settings.defaultCardID = row.stableID
            }
        }
        settings.onboardingComplete = true
        do {
            try modelContext.save()
            WidgetRefresh.reloadAll()
        } catch {
            // Back through the setters, so the views notice; rollback drops the card.
            settings.onboardingComplete = false
            (settings.currencyCode, settings.defaultMonthlyBudget,
             settings.defaultPaymentMethodRaw, settings.defaultCardID) = old
            modelContext.rollback()
        }
    }
}

#Preview {
    let container = try! ModelContainer(for: Settings.self, configurations: ModelConfiguration(isStoredInMemoryOnly: true))
    let settings = Settings()
    return OnboardingView(settings: settings)
        .modelContainer(container)
}
