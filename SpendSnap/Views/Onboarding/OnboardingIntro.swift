//
//  OnboardingIntro.swift
//  SpendSnap
//

import SwiftUI

/// The intro's pages (6.8): a scene from the app's own components with sample
/// numbers, then a title and a sentence.
enum IntroPage: Int, CaseIterable {
    case standing, categories, dues

    var title: LocalizedStringKey {
        switch self {
        case .standing: "Know where you stand"
        case .categories: "Every category at a glance"
        case .dues: "Never miss a due date"
        }
    }

    var sentence: LocalizedStringKey {
        switch self {
        case .standing: "See what’s left this month, and whether you’re spending faster than an even pace."
        case .categories: "See where the money goes, and which categories are close to their limit."
        case .dues: "Card payments and bills show up on Home before they’re due."
        }
    }
}

/// A page's scene, hidden from VoiceOver: the words carry the meaning. Bars
/// and rings grow from zero when it first shows.
struct IntroScene: View {
    let page: IntroPage
    let code: String
    @State private var shown = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        Group {
            switch page {
            case .standing: standing
            case .categories: categories
            case .dues: dues
            }
        }
        .accessibilityHidden(true)
        .onAppear { shown = true }
    }

    private var standing: some View {
        VStack(alignment: .leading, spacing: Space.s16) {
            VStack(alignment: .leading, spacing: Space.s4) {
                Text("You're on track.").font(.statusSentence).foregroundStyle(Color.ink)
                Text("\(12) days left · about \(Money.format(68, code: code)) a day")
                    .font(.subheadline).foregroundStyle(Color.inkSecondary)
            }
            VStack(alignment: .leading, spacing: Space.s4) {
                MoneyText(820, code: code, style: .hero).foregroundStyle(Color.ink)
                Text("left of \(Money.format(2000, code: code))")
                    .font(.subheadline).foregroundStyle(Color.inkSecondary)
            }
            ProgressBar(fraction: shown ? 0.59 : 0, pace: 0.6, insideSurface: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceStyle(padding: Space.s20)
    }

    private var categories: some View {
        let rows: [(Category, Double, Decimal)] = [(.groceries, 0.46, 270), (.food, 0.9, 20), (.transport, 0.4, 90)]
        let nameAndLeft = AnyLayout.rowOrColumn(typeSize.isAccessibilitySize, spacing: Space.s4)
        return VStack(alignment: .leading, spacing: Space.s12) {
            ForEach(rows, id: \.0) { category, fraction, left in
                HStack(spacing: Space.s12) {
                    ProgressRing(fraction: shown ? fraction : 0, tone: category.tone.pair,
                                 systemImage: category.symbolName)
                    nameAndLeft {
                        Text(verbatim: DefaultCategories.name(of: category))
                            .font(.body.weight(.medium)).foregroundStyle(Color.ink)
                        if !typeSize.isAccessibilitySize { Spacer(minLength: Space.s8) }
                        Text("\(Money.format(left, code: code)) left")
                            .font(.subheadline).foregroundStyle(Color.inkSecondary)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceStyle(padding: Space.s16)
    }

    /// Two date cards as Home's "Coming up" draws them: a card due soon, then a bill.
    private var dues: some View {
        let layout = AnyLayout.rowOrColumn(typeSize.isAccessibilitySize, spacing: Space.s12, alignment: .top)
        let card = String(localized: "Everyday card", comment: "Onboarding sample: a credit card's name.")
        let bill = String(localized: "Internet", comment: "Onboarding sample: a monthly bill's name.")
        return layout {
            UpcomingCard(due: due(card, 640, in: 2), code: code, fullWidth: true) { CardChip(color: .midnightBlue) }
            UpcomingCard(due: due(bill, 45, in: 6), code: code, fullWidth: true) {
                CategorySymbol(systemImage: Category.utilities.symbolName, tone: Category.utilities.tone.pair, size: 34)
            }
        }
    }

    private func due(_ name: String, _ amount: Decimal, in days: Int) -> UpcomingDues.Due {
        let date = MonthUtil.gregorian.date(byAdding: .day, value: days, to: .now) ?? .now
        var due = UpcomingDues.Due(kind: .bill, name: name, amount: amount, date: date)
        due.days = days
        return due
    }
}
