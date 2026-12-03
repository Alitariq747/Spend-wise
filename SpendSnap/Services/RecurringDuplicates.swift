//
//  RecurringDuplicates.swift
//  SpendSnap
//
//  Which copy of a recurring entry to keep when two devices both logged it
//  before syncing (5.9). Foundation only. Every device compares the same
//  synced values, so two devices cleaning up at once keep the same copy.
//

import Foundation

enum RecurringDuplicates {
    struct Copy {
        let createdAt: Date?
        let editedAt: Date?
        /// The expense's `id`; `""` for income, which has none.
        let id: String
    }

    /// The index of the copy to keep: an edited copy over an untouched one,
    /// the newest edit first (latest wins, as with budgets and payments);
    /// otherwise the oldest; then the id. A missing date loses.
    static func keeper(_ copies: [Copy]) -> Int? {
        copies.indices.min { keeps(copies[$0], over: copies[$1]) }
    }

    static func keeps(_ a: Copy, over b: Copy) -> Bool {
        switch (a.editedAt, b.editedAt) {
        case let (x?, y?) where x != y: return x > y
        case (.some, nil): return true
        case (nil, .some): return false
        default: break
        }
        switch (a.createdAt, b.createdAt) {
        case let (x?, y?) where x != y: return x < y
        case (.some, nil): return true
        case (nil, .some): return false
        default: return a.id < b.id
        }
    }
}
