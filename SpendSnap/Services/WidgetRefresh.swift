//
//  WidgetRefresh.swift
//  SpendSnap
//

import WidgetKit


extension Notification.Name {
    /// Posted after every save, and after a sync (12.0d), through
    /// `WidgetRefresh.reloadAll()`: screens refetch, alerts are rescheduled (5.4).
    static let spendWiseDataDidChange = Notification.Name("spendWiseDataDidChange")
}

/// Called after every save: widgets never observe the store, and neither do
/// the card alerts.
enum WidgetRefresh {
    static func reloadAll() {
        WidgetCenter.shared.reloadAllTimelines()
        NotificationCenter.default.post(name: .spendWiseDataDidChange, object: nil)
    }
}
