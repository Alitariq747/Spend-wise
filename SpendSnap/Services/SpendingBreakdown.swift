import Foundation

/// Shares of a month's spending for Insights' legend (4.4a). Foundation only.
enum SpendingBreakdown {
    struct Share<Key: Hashable>: Equatable {
        let key: Key
        let amount: Decimal
        /// A whole percent of the total, its exact share rounded down or up.
        let percent: Int
    }

    /// Largest first; equal amounts keep the order given. Amounts of zero or
    /// less are left out. Each percent is rounded down, then the points still
    /// missing from 100 go to the largest remainders, so the legend doesn't
    /// read 99% or 101%. Equal amounts always show the same percent: when a
    /// group of them can't all take a point, it and every smaller remainder
    /// round to the nearest whole instead (three equal thirds read 33% each).
    static func shares<Key: Hashable>(_ totals: [(key: Key, amount: Decimal)]) -> [Share<Key>] {
        let sorted = totals.enumerated()
            .filter { $0.element.amount > 0 }
            .sorted { $0.element.amount != $1.element.amount ? $0.element.amount > $1.element.amount : $0.offset < $1.offset }
            .map(\.element)
        let sum = sorted.reduce(Decimal(0)) { $0 + $1.amount }
        guard sum > 0 else { return [] }
        var percents: [Int] = []
        var remainders: [Decimal] = []
        for total in sorted {
            var exact = total.amount * 100 / sum
            var whole = Decimal()
            NSDecimalRound(&whole, &exact, 0, .down)
            percents.append(NSDecimalNumber(decimal: whole).intValue)
            remainders.append(exact - whole)
        }
        var missing = 100 - percents.reduce(0, +)
        var nearest = false
        for (remainder, group) in Dictionary(grouping: remainders.indices, by: { remainders[$0] }).sorted(by: { $0.key > $1.key }) {
            if !nearest && missing <= 0 { break }
            if !nearest && group.count <= missing {
                group.forEach { percents[$0] += 1 }
                missing -= group.count
            } else {
                nearest = true
                if remainder >= 0.5 { group.forEach { percents[$0] += 1 } }
            }
        }
        return zip(sorted, percents).map { Share(key: $0.key, amount: $0.amount, percent: $1) }
    }
}
