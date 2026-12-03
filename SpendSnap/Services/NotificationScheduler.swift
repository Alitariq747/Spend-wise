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
///
/// One pass, `reschedule(in:cardAlerts:lead:)`, replaces every kind together,
/// so it can keep the total within iOS's 64 (5.5): card dues first, then
/// card closes, bills, and logging reminders last.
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

    /// After the user picks a reminder level: asks for permission when it has
    /// reminders, then reschedules. `onDenied` runs (off the main thread) when
    /// notifications are turned off.
    static func reminderLevelChanged(_ level: ReminderLevel, onDenied: (() -> Void)?) {
        if level.times.isEmpty { return requestReschedule() }
        requestAuthorizationIfNeeded(onDenied: onDenied, then: requestReschedule)
    }

    /// One daily reminder per time, each with a different message.
    private static func reminderRequests(times: [DateComponents]) -> [UNNotificationRequest] {
        let messages = reminderMessages.shuffled()
        return zip(reminderIDs, times).enumerated().map { index, pair in
            let message = messages[index % messages.count]
            let content = UNMutableNotificationContent()
            content.title = message.title
            content.body = message.body
            content.sound = .default
            let trigger = UNCalendarNotificationTrigger(dateMatching: pair.1, repeats: true)
            return UNNotificationRequest(identifier: pair.0, content: content, trigger: trigger)
        }
    }

    // MARK: Every kind (5.5)

    private static let cardAlertPrefix = "card-alert-"

    /// Has `RootTabView` run `reschedule(in:cardAlerts:lead:)`, a second later.
    static func requestReschedule() {
        DispatchQueue.main.async { NotificationCenter.default.post(name: .spendWiseDataDidChange, object: nil) }
    }

    /// Replaces the card alerts and the logging reminders, keeping at most
    /// `NotificationBudget.limit` in priority order. `cardAlerts` is false without
    /// Pro or when this device turned them off; then only reminders are left.
    /// Never asks for permission: it only schedules when already allowed.
    @MainActor
    static func reschedule(in context: ModelContext, cardAlerts: Bool, lead: CardAlertPlan.Lead) {
        let settings = (try? context.fetch(FetchDescriptor<Settings>(sortBy: Settings.oldestFirst)))?.first
        let cards = cardAlerts ? (try? context.fetch(FetchDescriptor<CreditCard>())) ?? [] : []
        let alerts = cardAlertRequests(cards, lead: lead, code: settings?.currencyCode ?? Settings.defaultCurrencyCode)
        let soonest = { (kind: CardAlertPlan.Kind) in
            alerts.filter { $0.kind == kind }.sorted { $0.fire < $1.fire }.map(\.request)
        }
        let requests = NotificationBudget.keep([
            soonest(.due),
            soonest(.close),
            reminderRequests(times: settings?.reminderLevel.times ?? [])
        ]).flatMap { $0 }

        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { pending in
            center.removePendingNotificationRequests(
                withIdentifiers: pending.map(\.identifier).filter { $0.hasPrefix(cardAlertPrefix) } + reminderIDs)
            center.getNotificationSettings { settings in
                guard [.authorized, .provisional, .ephemeral].contains(settings.authorizationStatus) else { return }
                requests.forEach { center.add($0) }
            }
        }
    }

    // MARK: Card alerts (5.4)

    /// Each card's `CardAlertPlan`, titled with the card's name.
    @MainActor
    private static func cardAlertRequests(_ cards: [CreditCard], lead: CardAlertPlan.Lead, code: String)
        -> [(kind: CardAlertPlan.Kind, fire: Date, request: UNNotificationRequest)] {
        let cal = MonthUtil.gregorian
        let now = Date()
        var requests: [(kind: CardAlertPlan.Kind, fire: Date, request: UNNotificationRequest)] = []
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
                                              lead: lead, now: now, calendar: cal) {
                let content = UNMutableNotificationContent()
                content.title = card.name
                content.body = cardAlertBody(alert, code: code)
                content.sound = .default
                content.threadIdentifier = cardAlertPrefix + id.uuidString
                let when = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: alert.fireDate)
                requests.append((alert.kind, alert.fireDate, UNNotificationRequest(
                    identifier: "\(cardAlertPrefix)\(id.uuidString)-\(alert.kind.rawValue)-\(alert.daysBefore)",
                    content: content, trigger: UNCalendarNotificationTrigger(dateMatching: when, repeats: false))))
            }
        }
        return requests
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
