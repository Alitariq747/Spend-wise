//
//  CCView.swift
//  SpendSnap
//
//  Created by Ahmad Ali Tariq on 03/11/2025.
//

import SwiftUI
import SwiftData

/// A card on Bills & Cards (5.2a): a surface tile with the card's colour as a
/// small chip, the amount D25 shows, the limit bar and the statement's status.
/// One button, and one VoiceOver element.
struct CCView: View {
    @Query(sort: Settings.oldestFirst) private var settingsRow: [Settings]
    @Environment(\.dynamicTypeSize) private var typeSize

    let card: CreditCard
    let onSelect: () -> Void

    private var code: String {
        settingsRow.first?.currencyCode ?? Settings.defaultCurrencyCode
    }

    var body: some View {
        CardStatementReader(card: card) { s in
            Button(action: onSelect) {
                tile(s)
                    .accessibilityElement(children: .ignore)
                    .accessibilityLabel(spoken(s))
            }
            .buttonStyle(.pressable)
        }
    }

    // MARK: - Pieces

    private func amount(_ s: CardStatementSummary) -> Decimal {
        s.showsStatement ? s.status.total : s.openSpent
    }

    /// Spent over the limit; nil with no limit.
    private func fraction(_ s: CardStatementSummary) -> Double? {
        guard card.cycleLimit > 0 else { return nil }
        return NSDecimalNumber(decimal: amount(s) / card.cycleLimit).doubleValue
    }

    private func rangeLabel(_ s: CardStatementSummary) -> Text {
        s.showsStatement ? s.statement.label(isOpen: false) : s.open.label(isOpen: true)
    }

    private func pill(_ s: CardStatementSummary) -> StatementPill {
        StatementPill(kind: StatementPill.forTile(s), code: code)
    }

    private var chip: some View { CardChip(card: card) }

    // MARK: - Tile

    private func tile(_ s: CardStatementSummary) -> some View {
        let stacked = typeSize.isAccessibilitySize
        let status = pill(s)
        let over = card.cycleLimit > 0 ? amount(s) - card.cycleLimit : 0
        let headerRow = AnyLayout.rowOrColumn(stacked, spacing: Space.s8, alignment: .center)
        let limitRow = AnyLayout.rowOrColumn(stacked, spacing: Space.s4)
        return VStack(alignment: .leading, spacing: Space.s16) {
            headerRow {
                HStack(alignment: stacked ? .top : .center, spacing: Space.s12) {
                    chip
                    VStack(alignment: .leading, spacing: 2) {
                        Text(card.name)
                            .font(.headline)
                            .foregroundStyle(Color.ink)
                        if !card.last4.isEmpty {
                            Text(verbatim: "•• \(card.last4)")
                                .font(.subheadline)
                                .foregroundStyle(Color.inkSecondary)
                        }
                    }
                }
                if !stacked { Spacer(minLength: 0) }
                status
            }

            VStack(alignment: .leading, spacing: Space.s4) {
                MoneyText(amount(s), code: code, style: .title)
                rangeLabel(s)
                    .font(.subheadline)
                    .foregroundStyle(Color.inkSecondary)
            }

            if let fraction = fraction(s) {
                VStack(alignment: .leading, spacing: Space.s8) {
                    ProgressBar(fraction: fraction, size: .row, insideSurface: true)
                    limitRow {
                        Text("of \(Money.format(card.cycleLimit, code: code))")
                            .foregroundStyle(Color.inkSecondary)
                        if !stacked { Spacer(minLength: 0) }
                        if over > 0 {
                            Text("\(Money.format(over, code: code)) over the limit")
                                .foregroundStyle(Color.coralText)
                        }
                    }
                    .font(.footnote)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceStyle()
    }

    /// Name, amount and which statement, share of the limit, status.
    private func spoken(_ s: CardStatementSummary) -> Text {
        let comma = Text(verbatim: ", ")
        var text = Text(card.name) + comma + Text(verbatim: Money.format(amount(s), code: code)) + comma + rangeLabel(s)
        if let fraction = fraction(s) {
            let percent = FloatingPointFormatStyle<Double>.Percent().precision(.fractionLength(0))
            text = text + comma + Text("\(fraction, format: percent) of the limit")
        }
        return text + comma + pill(s).text
    }
}

/// A card's colour as a small chip (5.2a), never a full-colour card. Home's
/// "Coming up" uses it too (5.11).
/// The onboarding intro draws one from a colour alone (6.8).
/// Larger in the card form (10.2), at a card's proportions.
struct CardChip: View {
    let color: CardColor
    var width: CGFloat = 36

    init(card: CreditCard) { color = card.color }
    init(color: CardColor, width: CGFloat = 36) { (self.color, self.width) = (color, width) }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: width / 7, style: .continuous)
        shape.fill(color.gradient)
            .overlay(shape.strokeBorder(Color.ink.opacity(0.14), lineWidth: 1))
            .frame(width: width, height: width * 2 / 3)
            .accessibilityHidden(true)
    }
}
