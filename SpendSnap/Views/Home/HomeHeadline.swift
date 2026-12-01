//
//  HomeHeadline.swift
//  SpendSnap
//

import SwiftUI

/// The top of Home (3.8, the SHome board): a status sentence, what's left to
/// spend as the hero amount, the budget bar with an even-pace mark, and Today
/// and This week. The sentence is never coloured; only the bar and an
/// overspend take amber or coral (D38).
struct HomeHeadline: View {
    let budget: Decimal
    let spent: Decimal
    let month: Date
    let todaySpent: Decimal
    let weekSpent: Decimal
    let code: String
    let onEditBudget: () -> Void

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let pace = BudgetPace(budget: budget, spent: spent, month: month, now: Date(), calendar: MonthUtil.gregorian)
        VStack(alignment: .leading, spacing: Space.s24) {
            VStack(alignment: .leading, spacing: Space.s4) {
                sentence(pace)
                    .font(.statusSentence)
                    .foregroundStyle(Color.ink)
                    .accessibilityAddTraits(.isHeader)
                if let line = daysLine(pace) {
                    line.font(.subheadline).foregroundStyle(Color.inkSecondary)
                }
            }
            VStack(alignment: .leading, spacing: Space.s4) {
                MoneyText(pace.status == .over ? -pace.left : pace.status == .noBudget ? spent : pace.left,
                          code: code, style: .hero)
                    .foregroundStyle(pace.status == .over ? Color.coralText : .ink)
                    .accessibilityElement(children: .combine)
                    .accessibilityLabel(Text(verbatim: Money.format(abs(pace.status == .noBudget ? spent : pace.left), code: code)) + Text(verbatim: " ") + caption(pace))
                let captionLayout = AnyLayout.rowOrColumn(typeSize.isAccessibilitySize, spacing: Space.s8)
                captionLayout {
                    caption(pace)
                        .font(.subheadline)
                        .foregroundStyle(Color.inkSecondary)
                        .accessibilityHidden(true)
                    if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
                    Button(action: onEditBudget) {
                        Text(budget > 0 ? "Edit budget" : "Set a budget")
                            .font(.subheadline.weight(.medium))
                            .foregroundStyle(Color.juniper)
                            .frame(minHeight: Space.touchTarget) // the hit area, not just the text
                            .contentShape(Rectangle())
                    }
                    .buttonStyle(.pressable)
                }
            }
            if pace.status != .noBudget { bar(pace) }
            if !pace.isPast { todayAndWeek }
        }
    }

    private func sentence(_ pace: BudgetPace) -> Text {
        switch (pace.status, pace.isPast) {
        case (.onTrack, false): Text("You're on track.")
        case (.fast, false): Text("You're spending a little fast.")
        case (.over, false): Text("You've gone over this month.")
        case (.noBudget, false): Text("No budget set.")
        case (.onTrack, true), (.fast, true): Text("You stayed within budget.")
        case (.over, true): Text("You went over budget.")
        case (.noBudget, true): Text("No budget was set.")
        }
    }

    /// This month with a budget only. "Last day" avoids "1 days".
    private func daysLine(_ pace: BudgetPace) -> Text? {
        guard !pace.isPast, pace.status != .noBudget else { return nil }
        if pace.daysLeft <= 1 { return Text("Last day of the month") }
        guard let perDay = pace.perDay else { return Text("\(pace.daysLeft) days left") }
        return Text("\(pace.daysLeft) days left · about \(Money.format(perDay, code: code)) a day")
    }

    private func caption(_ pace: BudgetPace) -> Text {
        let total = Money.format(budget, code: code)
        switch pace.status {
        case .over: return Text("over your \(total) budget")
        case .noBudget:
            return pace.isPast ? Text("spent in \(MonthTitleMenu.title(month))") : Text("spent this month")
        default: return Text("left of \(total)")
        }
    }

    private func bar(_ pace: BudgetPace) -> some View {
        let percent = FloatingPointFormatStyle<Double>.Percent().precision(.fractionLength(0))
        return VStack(alignment: .leading, spacing: Space.s4) {
            ProgressBar(fraction: pace.fraction, pace: pace.isPast ? nil : pace.pace)
                .accessibilityLabel(pace.isPast ? Text("Budget used")
                                    : Text("Budget used. Even pace today: \(pace.pace, format: percent)"))
            HStack(alignment: .firstTextBaseline) {
                Text("\(Money.format(spent, code: code)) spent")
                Spacer(minLength: Space.s8)
                if !pace.isPast { Text("Even pace today").accessibilityHidden(true) }
            }
            .font(.footnote)
            .foregroundStyle(Color.inkSecondary)
        }
    }

    /// Two columns between hairlines, no boxes; stacked at accessibility sizes.
    private var todayAndWeek: some View {
        let stacked = typeSize.isAccessibilitySize
        let layout = AnyLayout.rowOrColumn(stacked, spacing: 0, alignment: .top)
        return layout {
            figure("Today", todaySpent)
            Rectangle().fill(Color.hairline)
                .frame(width: stacked ? nil : 1, height: stacked ? 1 : nil)
            figure("This week", weekSpent)
                .padding(.leading, stacked ? 0 : Space.s16)
        }
        .fixedSize(horizontal: false, vertical: true)
        .overlay(alignment: .top) { Rectangle().fill(Color.hairline).frame(height: 1) }
        .overlay(alignment: .bottom) { Rectangle().fill(Color.hairline).frame(height: 1) }
    }

    private func figure(_ label: LocalizedStringKey, _ amount: Decimal) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).font(.footnote).foregroundStyle(Color.inkSecondary)
            MoneyText(amount, code: code).font(.amount(.headline)).foregroundStyle(Color.ink)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 14)
        .accessibilityElement(children: .combine)
    }
}

extension AnyLayout {
    /// Side by side, or stacked at accessibility text sizes so nothing is crushed.
    static func rowOrColumn(_ stacked: Bool, spacing: CGFloat,
                            alignment: VerticalAlignment = .firstTextBaseline) -> AnyLayout {
        stacked ? AnyLayout(VStackLayout(alignment: .leading, spacing: spacing))
            : AnyLayout(HStackLayout(alignment: alignment, spacing: spacing))
    }
}
