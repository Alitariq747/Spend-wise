//
//  ReviewPrompt.swift
//  SpendSnap
//

import Foundation

/// When to ask for a review (6.11): right after the 5th expense logged on this
/// device, or after one logged once a week has passed since first use while
/// the month is on pace. At most once per app version; iOS also allows only
/// 3 prompts a year. The counts live in this device's defaults, never synced.
/// Foundation only.
enum ReviewPrompt {
    static let expenseCount = 5
    static let firstWeekDays = 7

    static func shouldAsk(logged: Int, firstUse: Date, now: Date, onPace: Bool,
                          askedVersion: String?, version: String, calendar: Calendar) -> Bool {
        guard askedVersion != version else { return false }
        if logged == expenseCount { return true }
        let days = calendar.dateComponents([.day], from: calendar.startOfDay(for: firstUse),
                                           to: calendar.startOfDay(for: now)).day ?? 0
        return days >= firstWeekDays && onPace
    }

    // MARK: This device's counts

    private enum Key {
        static let logged = "review.loggedExpenses"
        static let firstUse = "review.firstUse"
        static let askedVersion = "review.askedVersion"
    }

    private static var defaults: UserDefaults { .standard }

    /// Expenses saved from the form on this device.
    static var logged: Int { defaults.integer(forKey: Key.logged) }

    static func countExpense() { defaults.set(logged + 1, forKey: Key.logged) }

    /// Set at the first launch with this code, so existing users count from the update.
    static func recordFirstUse(now: Date = .now) {
        if defaults.object(forKey: Key.firstUse) == nil { defaults.set(now, forKey: Key.firstUse) }
    }

    /// Whether to ask now; when it says yes, this version won't ask again.
    static func takeTurn(onPace: Bool, now: Date = .now, calendar: Calendar) -> Bool {
        let version = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
        guard shouldAsk(logged: logged, firstUse: defaults.object(forKey: Key.firstUse) as? Date ?? now,
                        now: now, onPace: onPace, askedVersion: defaults.string(forKey: Key.askedVersion),
                        version: version, calendar: calendar) else { return false }
        defaults.set(version, forKey: Key.askedVersion)
        return true
    }
}
