//
//  NotificationBudget.swift
//  SpendSnap
//
//  iOS keeps at most 64 pending local notifications per app and silently drops
//  the rest (5.5). This decides which ones to keep. Foundation only.
//

import Foundation

enum NotificationBudget {
    static let limit = 64

    /// Keeps at most `limit` items in all. `groups` are in priority order (card
    /// dues, card closes, bills, logging reminders), each already sorted with its
    /// most important item first, so the lowest-priority items are dropped first.
    static func keep<Item>(_ groups: [[Item]], limit: Int = limit) -> [[Item]] {
        var left = max(limit, 0)
        return groups.map { group in
            let kept = Array(group.prefix(left))
            left -= kept.count
            return kept
        }
    }
}
