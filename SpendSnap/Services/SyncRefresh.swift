//
//  SyncRefresh.swift
//  SpendSnap
//

import CoreData

/// Refreshes everything once a sync has brought changes from another device
/// (12.0d). Screens that fetch by hand, the widgets and the alerts otherwise
/// refresh only after a save made here.
///
/// It listens for iCloud's import events, which SwiftData passes on, and not
/// for every change to the store: that also fires for this app's own saves.
/// It never saves, so it can't set off another sync.
enum SyncRefresh {
    @MainActor private static var pending: Task<Void, Never>?

    /// Called once, before the store opens, so no event is missed.
    static func start() {
        NotificationCenter.default.addObserver(forName: NSPersistentCloudKitContainer.eventChangedNotification,
                                               object: nil, queue: .main) { note in
            let key = NSPersistentCloudKitContainer.eventNotificationUserInfoKey
            guard let event = note.userInfo?[key] as? NSPersistentCloudKitContainer.Event,
                  event.type == .import, event.endDate != nil else { return } // a failed one may have brought part
            MainActor.assumeIsolated { landed() }
        }
    }

    /// Half a second after the last import, so a long first sync refreshes
    /// once and the main context has merged the changes.
    @MainActor static func landed() {
        pending?.cancel()
        pending = Task {
            guard (try? await Task.sleep(for: .seconds(0.5))) != nil else { return }
            WidgetRefresh.reloadAll()
        }
    }
}
