//
//  StatementPages.swift
//  SpendSnap
//
//  Which entries go on which page of the PDF statement (7.5b, D46).
//  Foundation only. Sizes are in units of one entry row, every row one line,
//  so a page break never cuts a row.
//

import Foundation

enum StatementPages {
    struct Month: Hashable {
        let year: Int
        let month: Int
    }

    enum Line: Equatable {
        /// A month's heading; `continued` when its entries began on an earlier page.
        case heading(Month, continued: Bool)
        /// The entry at this index in the dates given.
        case entry(Int)
    }

    /// A heading is as tall as this many rows.
    static let headingUnits = 2

    /// `dates` oldest first. Page 1 has `firstPage` units (it also holds the
    /// totals and categories, so it may be 0), every other page `otherPages`.
    /// A heading never ends a page alone: it moves to the next page with its
    /// first entry. A month split by a break repeats its heading there.
    static func plan(_ dates: [Date], calendar: Calendar, firstPage: Int, otherPages: Int) -> [[Line]] {
        let otherPages = max(otherPages, headingUnits + 1)
        var pages: [[Line]] = [[]]
        var used = 0
        var capacity = max(firstPage, 0)
        var current: Month?
        for (index, date) in dates.enumerated() {
            let parts = calendar.dateComponents([.year, .month], from: date)
            let month = Month(year: parts.year ?? 0, month: parts.month ?? 0)
            let isNew = month != current
            if used + (isNew ? headingUnits + 1 : 1) > capacity {
                pages.append([])
                used = 0
                capacity = otherPages
                if !isNew {
                    pages[pages.count - 1].append(.heading(month, continued: true))
                    used += headingUnits
                }
            }
            if isNew {
                pages[pages.count - 1].append(.heading(month, continued: false))
                used += headingUnits
            }
            pages[pages.count - 1].append(.entry(index))
            used += 1
            current = month
        }
        return pages
    }

    /// The units a page's lines take.
    static func units(_ lines: [Line]) -> Int {
        lines.reduce(0) { total, line in
            if case .heading = line { return total + headingUnits }
            return total + 1
        }
    }
}
