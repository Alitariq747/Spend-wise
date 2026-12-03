//
//  UpcomingDues.swift
//  SpendSnap
//
//  What Home's "Coming up" row shows (5.11): bills and card dues from today
//  to two weeks ahead, soonest first. Foundation only.
//

import Foundation

enum UpcomingDues {
    /// Dues up to this many days ahead are shown; today is 0.
    static let horizonDays = 14
    /// At or under this many days ahead a due is shown in amber.
    static let soonDays = 3

    struct Due: Equatable {
        enum Kind: Equatable { case bill, card }
        let kind: Kind
        let name: String
        let amount: Decimal
        let date: Date
        /// Days from today, filled in by `upcoming`.
        var days = 0

        var isSoon: Bool { days <= UpcomingDues.soonDays }
    }

    /// The items whose due falls from today to `horizonDays` ahead, soonest
    /// first, then by name, each with its days filled in; nothing to pay is
    /// left out. Full ties keep the input's order.
    static func upcoming<Item>(_ items: [Item], due: (Item) -> Due, today: Date, calendar cal: Calendar)
        -> [(item: Item, due: Due)] {
        let start = cal.startOfDay(for: today)
        return items.compactMap { item -> (item: Item, due: Due)? in
            var d = due(item)
            guard d.amount > 0,
                  let days = cal.dateComponents([.day], from: start, to: cal.startOfDay(for: d.date)).day,
                  (0...horizonDays).contains(days) else { return nil }
            d.days = days
            return (item, d)
        }
        .enumerated()
        .sorted { a, b in
            let (x, y) = (a.element.due, b.element.due)
            if x.days != y.days { return x.days < y.days }
            let byName = x.name.localizedStandardCompare(y.name)
            return byName == .orderedSame ? a.offset < b.offset : byName == .orderedAscending
        }
        .map(\.element)
    }

    /// A card's next statement still to pay, as the card alerts take it (5.4):
    /// the last closed one while it's due and unpaid, for what's left; else the
    /// open cycle's, for its spending so far. `last` is built with the same now.
    static func cardDue(last: StatementStatus, lastDue: Date, openDue: Date, openSpent: Decimal)
        -> (amount: Decimal, date: Date, isLast: Bool)? {
        if case .dueIn = last.state { return (last.remaining, lastDue, true) }
        return openSpent > 0 ? (openSpent, openDue, false) : nil
    }
}
