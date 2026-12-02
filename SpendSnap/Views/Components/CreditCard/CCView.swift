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
        guard s.showsStatement else { return Text("This cycle so far") }
        let day = Date.FormatStyle.dateTime.day().month(.abbreviated)
        return Text("Statement \(s.statement.start, format: day) – \(s.statement.end, format: day)")
    }

    private struct Pill {
        let text: Text
        let ink: Color
        let fill: Color
    }

    /// Words first: the colour only repeats what the text says (D38).
    private func pill(_ s: CardStatementSummary) -> Pill {
        let day = Date.FormatStyle.dateTime.day().month(.abbreviated)
        switch s.status.state {
        case .overdue:
            return Pill(text: Text("Overdue · \(Money.format(s.status.remaining, code: code))"),
                        ink: .coralText, fill: Color.coralFill.opacity(0.14))
        case .dueIn(let days) where days <= 3:
            let text = days == 0 ? Text("Due today") : days == 1 ? Text("Due tomorrow") : Text("Due in \(days) days")
            return Pill(text: text, ink: .amberText, fill: Color.amberFill.opacity(0.18))
        case .dueIn:
            return Pill(text: Text("Due \(s.statement.due, format: day)"), ink: .inkSecondary, fill: .sunken)
        case .paid where s.showsStatement:
            return Pill(text: Text("Paid"), ink: .juniper, fill: Color.juniper.opacity(0.12))
        case .nothingDue where s.showsStatement:
            return Pill(text: Text("Nothing due"), ink: .inkSecondary, fill: .sunken)
        default:
            // Past the due date and settled: the tile shows the open cycle.
            return Pill(text: Text("Closes \(s.open.end, format: day)"), ink: .inkSecondary, fill: .sunken)
        }
    }

    private var chip: some View {
        let shape = RoundedRectangle(cornerRadius: 5, style: .continuous)
        return shape.fill(card.color.gradient)
            .overlay(shape.strokeBorder(Color.ink.opacity(0.14), lineWidth: 1))
            .frame(width: 36, height: 24)
    }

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
                status.text
                    .font(.footnote.weight(.semibold))
                    .foregroundStyle(status.ink)
                    .padding(.horizontal, Space.s12)
                    .padding(.vertical, 6)
                    // A capsule turns into a blob once the text wraps.
                    .background(status.fill, in: stacked ? AnyShape(.controlRect) : AnyShape(Capsule()))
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
