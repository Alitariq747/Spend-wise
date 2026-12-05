//
//  CategoryDuplicates.swift
//  SpendSnap
//
//  Which categories merge into which (6.5). Foundation only.
//

import Foundation

/// Two devices that seed the defaults before syncing leave two of each, and a
/// second device that seeds before sync brings the user's 2.3 categories
/// leaves a seeded "Groceries" beside the user's own. Every device must keep
/// the same row, or two devices cleaning up at once could delete both.
enum CategoryDuplicates {

    struct Row {
        var systemKey: String
        var name: String
        /// `stableID.uuidString`; nil until `IdentityBackfill` fills it.
        var id: String?
    }

    struct Plan: Equatable {
        /// Row index → the row it merges into. A target never merges itself.
        var mergeInto: [Int: Int] = [:]
        /// A user's own row that takes the `systemKey` of the defaults merged into it.
        var adopt: [Int: String] = [:]
    }

    /// Rows with one `systemKey` keep the lowest id: seeded rows get theirs when
    /// created and it never changes, and the lowest of all is never deleted, even
    /// by a device that has only some of the rows. A group with a row still
    /// missing its id waits. Then, if exactly one of the user's own rows (no
    /// `systemKey`) has the kept row's name, the user's row is kept instead;
    /// with two or more it's unclear which, so nothing merges by name.
    static func plan(_ rows: [Row]) -> Plan {
        var plan = Plan()
        let keyed = Dictionary(grouping: rows.indices.filter { !rows[$0].systemKey.isEmpty },
                               by: { rows[$0].systemKey })
        let custom = Dictionary(grouping: rows.indices.filter { rows[$0].systemKey.isEmpty },
                                by: { normalized(rows[$0].name) })

        for key in keyed.keys.sorted() { // sorted, so a name two keys share resolves the same everywhere
            let group = keyed[key] ?? []
            var target: Int
            if group.count == 1 {
                target = group[0]
            } else {
                let withIDs = group.compactMap { i in rows[i].id.map { (index: i, id: $0) } }
                guard withIDs.count == group.count,
                      let lowest = withIDs.min(by: { $0.id < $1.id }) else { continue }
                target = lowest.index
            }
            if let matches = custom[normalized(rows[target].name)], matches.count == 1,
               plan.adopt[matches[0]] == nil {
                target = matches[0]
                plan.adopt[target] = key
            }
            for i in group where i != target { plan.mergeInto[i] = target }
        }
        return plan
    }

    static func normalized(_ name: String) -> String {
        name.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
    }
}
