//
//  NotificationScheduler.swift
//  SpendSnap
//
//  Created by Ahmad Ali Tariq on 30/10/2025.
//

import Foundation
import SwiftData
import UserNotifications

/// The one place that schedules local notifications.
///
/// Each kind of notification owns its own identifiers and only ever removes
/// those, so changing one kind never wipes another (2.6). Card alerts (5.4) use
/// `card-alert-`; bill alerts (5.10) add their own kind and prefix here.
enum NotificationScheduler {

    // MARK: Logging reminders

    /// The logging reminders' identifiers. Unchanged since 2.3, so an updated
    /// install still finds the reminders it scheduled. A level uses at most 4.
    private static let reminderIDs = (0..<10).map { "expense-reminder-\($0)" }

    private struct ReminderMessage {
        let title: String
        let body: String
    }

    private static let reminderMessages: [ReminderMessage] = [
        .init(title: "Quick money check‑in", body: "Log today’s expenses in 20 seconds. Keep your budget honest."),
        .init(title: "Spending snapshot", body: "Capture today’s spend before it fades. Your insights stay sharp."),
        .init(title: "Tiny habit, big clarity", body: "Add what you spent today and stay on top of your goals."),
        .init(title: "Keep the streak alive", body: "Log today’s expenses so your trends stay accurate."),
        .init(title: "Daily money moment", body: "Open \(AppInfo.name) and drop today’s expenses. Future you will thank you.")
    ]

    /// Removes the logging reminders only. Other notifications stay.
    static func clearReminders() {
        UNUserNotificationCenter.current().removePendingNotificationRequests(withIdentifiers: reminderIDs)
    }

    /// Replaces the logging reminders with one daily reminder per time.
    /// `onDenied` runs (off the main thread) when notifications are turned off.
    static func replaceReminders(times: [DateComponents], onDenied: (() -> Void)? = nil) {
        clearReminders()
        guard !times.isEmpty else { return }
        requestAuthorizationIfNeeded(onDenied: onDenied) {
            addReminders(times: times)
        }
    }

    private static func addReminders(times: [DateComponents]) {
        let messages = reminderMessages.shuffled()
        for (index, (id, time)) in zip(reminderIDs, times).enumerated() {
            let message = messages[index % messages.count]
            let content = UNMutableNotificationContent()
            content.title = message.title
            content.body = message.body
            content.sound = .default

            let trigger = UNCalendarNotificationTrigger(dateMatching: time, repeats: true)
            UNUserNotificationCenter.current().add(UNNotificationRequest(identifier: id, content: content, trigger: trigger))
        }
    }

    // MARK: Card alerts (5.4)

    private static let cardAlertPrefix = "card-alert-"

    /// Replaces every card alert with each card's `CardAlertPlan`, or with none
    /// when `enabled` is false (no Pro). Never asks for permission: it only
    /// schedules when notifications are already allowed.
    @MainActor
    static func replaceCardAlerts(in context: ModelContext, enabled: Bool) {
        let cal = MonthUtil.gregorian
        let now = Date()
        let code = (try? context.fetch(FetchDescriptor<Settings>(sortBy: Settings.oldestFirst)))?.first?.currencyCode
            ?? Settings.defaultCurrencyCode
        let cards = enabled ? (try? context.fetch(FetchDescriptor<CreditCard>())) ?? [] : []
        var requests: [UNNotificationRequest] = []
        for card in cards {
            guard let id = card.stableID else { continue } // filled by IdentityBackfill
            let spent = { (c: CardCycle) in
                (card.expenses ?? []).filter { $0.method == .card && $0.date >= c.start && $0.date < c.end }
                    .reduce(Decimal.zero) { $0 + $1.amount }
            }
            let last = cardLastStatement(statementDay: card.statementDay, dueDay: card.dueDay, reference: now, calendar: cal)
            let open = cardCycleAndDue(statementDay: card.statementDay, dueDay: card.dueDay, reference: now, calendar: cal)
            let status = card.statementStatus(for: last, total: spent(last), now: now, calendar: cal)
            for alert in CardAlertPlan.alerts(last: status, lastDue: last.due, open: open, openSpent: spent(open),
                                              now: now, calendar: cal) {
                let content = UNMutableNotificationContent()
                content.title = card.name
                content.body = cardAlertBody(alert, code: code)
                content.sound = .default
                content.threadIdentifier = cardAlertPrefix + id.uuidString
                let when = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: alert.fireDate)
                requests.append(UNNotificationRequest(
                    identifier: "\(cardAlertPrefix)\(id.uuidString)-\(alert.kind.rawValue)-\(alert.daysBefore)",
                    content: content, trigger: UNCalendarNotificationTrigger(dateMatching: when, repeats: false)))
            }
        }
        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { pending in
            center.removePendingNotificationRequests(
                withIdentifiers: pending.map(\.identifier).filter { $0.hasPrefix(cardAlertPrefix) })
            center.getNotificationSettings { settings in
                guard [.authorized, .provisional, .ephemeral].contains(settings.authorizationStatus) else { return }
                requests.forEach { center.add($0) }
            }
        }
    }

    private static func cardAlertBody(_ alert: CardAlertPlan.Alert, code: String) -> String {
        let amount = Money.format(alert.amount, code: code)
        let day = alert.date.formatted(.dateTime.day().month(.abbreviated))
        switch (alert.kind, alert.daysBefore) {
        case (.close, _): return String(localized: "Statement closes tomorrow: \(amount) this cycle.")
        case (.due, 1): return String(localized: "\(amount) due tomorrow.")
        case (.due, let days): return String(localized: "\(amount) due in \(days) days, on \(day).")
        }
    }

    // MARK: Permission

    /// Runs `schedule` once notifications are allowed, asking first if the user
    /// hasn't been asked yet. Calls `onDenied` instead when they are turned off.
    static func requestAuthorizationIfNeeded(onDenied: (() -> Void)?, then schedule: @escaping () -> Void) {
        let center = UNUserNotificationCenter.current()
        center.getNotificationSettings { settings in
            switch settings.authorizationStatus {
            case .authorized, .provisional, .ephemeral:
                schedule()
            case .notDetermined:
                center.requestAuthorization(options: [.alert, .sound, .badge]) { granted, _ in
                    if granted { schedule() } else { onDenied?() }
                }
            case .denied:
                onDenied?()
            @unknown default:
                return
            }
        }
    }
}
