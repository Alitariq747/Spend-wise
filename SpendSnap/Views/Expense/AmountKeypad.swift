import SwiftUI

/// The expense form's number pad (D41): the locale's digits and decimal mark.
/// It stays left to right in every language, as iOS's own number pad does.
struct AmountKeypad: View {
    @Binding var text: String
    let decimals: Int

    private static let rows: [[AmountEntry.Key]] = [
        [.digit(1), .digit(2), .digit(3)],
        [.digit(4), .digit(5), .digit(6)],
        [.digit(7), .digit(8), .digit(9)],
        [.decimal, .digit(0), .delete],
    ]

    var body: some View {
        let glyphs = AmountEntry.glyphs()
        Grid(horizontalSpacing: Space.s4, verticalSpacing: Space.s4) {
            ForEach(Self.rows, id: \.self) { row in
                GridRow {
                    ForEach(row, id: \.self) { key in
                        button(key, glyphs: glyphs)
                    }
                }
            }
        }
        .environment(\.layoutDirection, .leftToRight)
        .sensoryFeedback(.selection, trigger: text)
    }

    /// A fixed size at every text size, like the system pad; a long press
    /// shows the key in the large content viewer.
    private func button(_ key: AmountEntry.Key, glyphs: (digits: [String], mark: String)) -> some View {
        Button {
            text = AmountEntry.press(key, on: text, decimals: decimals)
        } label: {
            Group {
                switch key {
                case .digit(let n): Text(verbatim: glyphs.digits[n])
                case .decimal: Text(verbatim: glyphs.mark).accessibilityLabel("Decimal point")
                case .delete: Image(systemName: "delete.left").accessibilityLabel("Delete")
                }
            }
            .font(.system(size: 28, weight: .medium, design: .rounded))
            .foregroundStyle(.ink)
            .frame(maxWidth: .infinity, minHeight: 54)
            .contentShape(.controlRect)
        }
        .buttonStyle(.pressable)
        .accessibilityShowsLargeContentViewer()
    }
}

/// The amount as it is typed: the user's digits, grouped, the symbol at half
/// size and a Juniper caret. VoiceOver reads it as one amount. `percent`
/// shows a rate instead (the payoff plan's, 5.14): no symbol, a percent sign after.
struct AmountDisplay: View {
    let text: String
    let code: String
    var percent = false
    var label: LocalizedStringKey = "Amount"
    @Environment(\.layoutDirection) private var direction

    /// The number always reads left to right with the caret after it, where
    /// digits are added; the symbol sits on the side the locale writes it
    /// as seen on screen, so "44 €" in German and Home's side in Arabic (11.3).
    var body: some View {
        let value = AmountParser.parse(text) ?? 0
        let symbolLeft = (!percent && Money.symbolFirst(code: code)) != (direction == .rightToLeft)
        HStack(alignment: .firstTextBaseline, spacing: Space.s4) {
            if symbolLeft { symbol }
            Text(verbatim: text.isEmpty ? AmountEntry.glyphs().digits[0] : AmountEntry.grouped(text))
                .amountFont(size: 68)
                .foregroundStyle(text.isEmpty ? Color.inkTertiary : .ink)
                .contentTransition(.identity)
                .layoutPriority(1)
            Capsule()
                .fill(Color.juniper)
                .frame(width: 2, height: 52)
            if !symbolLeft { symbol }
        }
        .environment(\.layoutDirection, .leftToRight)
        .lineLimit(1)
        .minimumScaleFactor(0.4)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue(percent ? (value / 100).formatted(.percent) : Money.format(value, code: code, hideable: false)) // being typed: shown (7.2a)
    }

    private var symbol: some View {
        Text(verbatim: percent ? NumberFormatter().percentSymbol : CurrencyUtil.symbol(for: code))
            .amountFont(size: 34)
            .foregroundStyle(.inkTertiary)
    }
}
