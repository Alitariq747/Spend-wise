//
//  SharedStore.swift
//  SpendSnap
//
//  The app process's one ModelContainer (8.3). The boot screen and Siri's
//  intents both take it from here: an intent can run with no screen, so the
//  boot screen's task may never have run, and two CloudKit-syncing containers
//  on one store in one process would fight over the mirror.
//

import Foundation
import SwiftData

@MainActor
enum SharedStore {
    enum Outcome {
        case ready(ModelContainer, cloudKitEnabled: Bool)
        case failed(primary: Error, fallbackError: Error?)
    }

    private static var loaded: (container: ModelContainer, cloudKitEnabled: Bool)?

    /// Built once: with CloudKit, else local only. A failure isn't kept, so a retry builds again.
    static func load() -> Outcome {
        if let loaded { return .ready(loaded.container, cloudKitEnabled: loaded.cloudKitEnabled) }
        switch build(cloudKit: .automatic) {
        case .success(let container):
            loaded = (container, true)
        case .failure(let error):
            logBootError(error, label: "primary")
            switch build(cloudKit: .none) {
            case .success(let container):
                loaded = (container, false)
            case .failure(let fallbackError):
                logBootError(fallbackError, label: "fallback")
                return .failed(primary: error, fallbackError: fallbackError)
            }
        }
        return .ready(loaded!.container, cloudKitEnabled: loaded!.cloudKitEnabled)
    }

    /// For intents: the container, or `nil` when the store can't open.
    static var container: ModelContainer? {
        if case .ready(let container, _) = load() { return container }
        return nil
    }

    private static func build(cloudKit: ModelConfiguration.CloudKitDatabase) -> Result<ModelContainer, Error> {
        let schema = Schema(AppBootController.models)
        let configuration = ModelConfiguration(
            schema: schema,
            isStoredInMemoryOnly: false,
            groupContainer: .identifier("group.ahmad.SpendWise"),
            cloudKitDatabase: cloudKit
        )
        do {
            return .success(try ModelContainer(for: schema, configurations: [configuration]))
        } catch {
            return .failure(error)
        }
    }

    private static func logBootError(_ error: Error, label: String) {
        UserDefaults.standard.set("ModelContainer \(label) failure: \(error)", forKey: "AppBoot.lastError")
        #if DEBUG
        print("⚠️ ModelContainer \(label) failure: \(error)")
        #endif
    }
}
