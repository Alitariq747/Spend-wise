//
//  HomeMoneyFlow.swift
//  SpendSnap
//

import SwiftUI

/// The month's money in, money out and net (4.3), under Today and This week
/// in the same style. Home shows it only for a month with income, so someone
/// who never logs income sees no change. Income is Juniper, as in History;
/// net keeps its sign in ink, since spending more than came in isn't an
/// overspend (coral is kept for that, D38).
struct HomeMoneyFlow: View {
    let income: Decimal
    let spent: Decimal
    let code: String
    /// False when Today and This week sit directly above and already draw the line.
    var topRule = true

    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let stacked = typeSize.isAccessibilitySize
        let net = income - spent
        HomeFigureStrip(stacked: stacked, topRule: topRule) {
            HomeFigure(HomeFigure.incomeTotal, Money.signed(income, code: code), tint: .juniper)
            HomeFigureDivider(stacked: stacked)
            HomeFigure("Spent", Money.format(spent, code: code))
                .padding(.leading, stacked ? 0 : Space.s16)
            HomeFigureDivider(stacked: stacked)
            HomeFigure("Net", net > 0 ? Money.signed(net, code: code) : Money.format(net, code: code))
                .padding(.leading, stacked ? 0 : Space.s16)
        }
    }
}

/// Figures side by side between hairlines, no boxes; stacked at accessibility sizes.
struct HomeFigureStrip<Content: View>: View {
    let stacked: Bool
    var topRule = true
    @ViewBuilder let content: Content

    var body: some View {
        let layout = AnyLayout.rowOrColumn(stacked, spacing: 0, alignment: .top)
        layout { content }
            .fixedSize(horizontal: false, vertical: true)
            .overlay(alignment: .top) { if topRule { Rectangle().fill(Color.hairline).frame(height: 1) } }
            .overlay(alignment: .bottom) { Rectangle().fill(Color.hairline).frame(height: 1) }
    }
}

/// The hairline between two figures: upright side by side, flat when stacked.
struct HomeFigureDivider: View {
    let stacked: Bool

    var body: some View {
        Rectangle().fill(Color.hairline)
            .frame(width: stacked ? nil : 1, height: stacked ? 1 : nil)
    }
}

/// A label over an amount; VoiceOver reads it as one element ("Income, +Rs150,000").
struct HomeFigure: View {
    /// A month's total income: its own key, as the expense form's switch and History's
    /// rows say "Income" of one entry, and German needs the plural here (11.5c).
    static let incomeTotal = LocalizedStringResource("figure.income", defaultValue: "Income",
        comment: "Label over a month's total income, beside Spent and Net (Home, Insights, the PDF statement). Plural where the language needs it.")

    let label: LocalizedStringResource
    let amount: String
    var tint: Color = .ink

    init(_ label: LocalizedStringResource, _ amount: String, tint: Color = .ink) {
        self.label = label
        self.amount = amount
        self.tint = tint
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(label).font(.footnote).foregroundStyle(Color.inkSecondary)
            Text(verbatim: amount).font(.amount(.headline)).foregroundStyle(tint)
                .lineLimit(1).minimumScaleFactor(0.7)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.vertical, 14)
        .accessibilityElement(children: .combine)
    }
}
