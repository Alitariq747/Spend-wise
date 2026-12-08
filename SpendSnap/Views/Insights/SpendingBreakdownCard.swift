import SwiftUI
import Charts

/// The month's spending by category (4.4a): a donut in each category's tone
/// with the total in the middle, then a legend with each amount and its share
/// of spending, largest first. Expenses with no category are a slice of their
/// own, so the legend adds up to the month's spending.
struct SpendingBreakdownCard: View {
    let expenses: [Expense]
    let code: String

    @Environment(\.dynamicTypeSize) private var typeSize

    enum Slice: Hashable { case category(CategoryEntity), uncategorized }

    typealias Share = SpendingBreakdown.Share<Slice>

    /// Equal amounts read by name; Uncategorized last.
    private var shares: [Share] {
        var totals: [Slice: Decimal] = [:]
        for e in expenses { totals[e.category.map(Slice.category) ?? .uncategorized, default: 0] += e.amount }
        let byName = totals.keys.sorted { a, b in
            if a == .uncategorized || b == .uncategorized { return b == .uncategorized && a != b }
            return name(a).localizedStandardCompare(name(b)) == .orderedAscending
        }
        return SpendingBreakdown.shares(byName.map { (key: $0, amount: totals[$0] ?? 0) })
    }

    var body: some View {
        let shares = shares
        let total = shares.reduce(0 as Decimal) { $0 + $1.amount }
        VStack(spacing: Space.s20) {
            Chart(shares, id: \.key) { share in
                SectorMark(angle: .value("Amount", NSDecimalNumber(decimal: share.amount).doubleValue),
                           innerRadius: .ratio(0.64), angularInset: 1.5)
                    .cornerRadius(3)
                    .foregroundStyle(tone(share.key).ink)
            }
            .chartLegend(.hidden)
            .chartBackground { proxy in
                GeometryReader { geo in
                    if let plot = proxy.plotFrame {
                        let frame = geo[plot]
                        VStack(spacing: 2) {
                            MoneyText(total, code: code).font(.amount(.title3)).foregroundStyle(Color.ink)
                                .lineLimit(1).minimumScaleFactor(0.5)
                            Text("spent").font(.footnote).foregroundStyle(Color.inkSecondary)
                        }
                        // The donut can't grow; the legend and VoiceOver carry the total at full size.
                        .dynamicTypeSize(...DynamicTypeSize.xxxLarge)
                        .frame(width: min(frame.width, frame.height) * 0.5)
                        .position(x: frame.midX, y: frame.midY)
                    }
                }
            }
            .frame(height: 200)
            // The legend says the same, slice by slice.
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(Text("\(Money.format(total, code: code)) spent"))

            VStack(spacing: Space.s12) {
                ForEach(shares, id: \.key) { row($0) }
            }
        }
        .surfaceStyle()
    }

    private func row(_ share: Share) -> some View {
        let stacked = typeSize.isAccessibilitySize
        let percent = Self.percentText(share.percent)
        let layout = AnyLayout.rowOrColumn(stacked, spacing: Space.s4)
        let figures = AnyLayout.rowOrColumn(stacked, spacing: stacked ? 2 : Space.s8)
        return HStack(alignment: stacked ? .top : .center, spacing: Space.s12) {
            symbol(share.key)
            layout {
                Text(verbatim: name(share.key)).font(.body).foregroundStyle(Color.ink).lineLimit(stacked ? 3 : 1)
                if !stacked { Spacer(minLength: Space.s8) }
                // The percent goes under the amount at accessibility sizes, so neither is cut.
                figures {
                    MoneyText(share.amount, code: code).font(.amount(.body)).foregroundStyle(Color.ink)
                        .lineLimit(1).minimumScaleFactor(0.6)
                    Text(verbatim: percent)
                        .font(.subheadline).foregroundStyle(Color.inkSecondary).monospacedDigit()
                        .frame(minWidth: 40, alignment: .trailing)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: ListText.spoken([name(share.key), Money.format(share.amount, code: code), percent])))
    }

    /// A whole percent; "<1%" for one that rounds to nothing, so no share reads as 0%.
    static func percentText(_ percent: Int) -> String {
        let format = FloatingPointFormatStyle<Double>.Percent().precision(.fractionLength(0))
        guard percent == 0 else { return (Double(percent) / 100).formatted(format) }
        return String(localized: "<\(0.01.formatted(format))",
                      comment: "Insights: a share under 1% (of the month's spending, or of income kept).")
    }

    @ViewBuilder private func symbol(_ slice: Slice) -> some View {
        switch slice {
        case .category(let category): CategorySymbol(category, size: 32)
        case .uncategorized: CategorySymbol(systemImage: CategoryLook.fallbackSymbol, tone: .stone, size: 32)
        }
    }

    private func tone(_ slice: Slice) -> TonePair {
        if case .category(let category) = slice { category.displayTone.pair } else { .stone }
    }

    private func name(_ slice: Slice) -> String {
        if case .category(let category) = slice { category.name } else { String(localized: "Uncategorized") }
    }
}
