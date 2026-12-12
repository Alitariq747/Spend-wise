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
/// `card-alert-`, bill reminders (5.10) `bill-alert-`.
///
/// One pass, `reschedule(in:cardAlerts:billAlerts:lead:)`, replaces every kind together,
/// so it can keep the total within iOS's 64 (5.5): card dues first, then
/// card closes, bills, and logging reminders last.
enum NotificationScheduler {

    // MARK: Logging reminders

    /// The logging reminders' identifiers. Unchanged since 2.3, so an updated
    /// install still finds the reminders it scheduled. A level uses at most 4.
    private static let reminderIDs = (0..<10).map { "expense-reminder-\($0)" }

    /// Looked up when scheduled (11.1), so a reminder is in the language the app had then.
    private struct ReminderMessage {
        let title: LocalizedStringResource
        let body: LocalizedStringResource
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
            content.title = String(localized: message.title)
            content.body = String(localized: message.body)
            content.sound = .default
            let trigger = UNCalendarNotificationTrigger(dateMatching: pair.1, repeats: true)
            return UNNotificationRequest(identifier: pair.0, content: content, trigger: trigger)
        }
    }

    // MARK: Every kind (5.5)

    private static let cardAlertPrefix = "card-alert-"
    private static let billAlertPrefix = "bill-alert-"

    /// Has `RootTabView` run `reschedule(in:cardAlerts:billAlerts:lead:)`, a second later.
    static func requestReschedule() {
        DispatchQueue.main.async { NotificationCenter.default.post(name: .spendWiseDataDidChange, object: nil) }
    }

    /// Replaces the card alerts, bill reminders and logging reminders, keeping at
    /// most `NotificationBudget.limit` in priority order. `cardAlerts` is false
    /// without Pro or when this device turned them off; `billAlerts` is false
    /// without Pro. Never asks for permission: it only schedules when already allowed.
    @MainActor
    static func reschedule(in context: ModelContext, cardAlerts: Bool, billAlerts: Bool, lead: CardAlertPlan.Lead) {
        let settings = (try? context.fetch(FetchDescriptor<Settings>(sortBy: Settings.oldestFirst)))?.first
        let code = settings?.currencyCode ?? Settings.defaultCurrencyCode
        let cards = cardAlerts ? (try? context.fetch(FetchDescriptor<CreditCard>())) ?? [] : []
        let rules = billAlerts ? (try? context.fetch(FetchDescriptor<RecurringRule>())) ?? [] : []
        let alerts = cardAlertRequests(cards, lead: lead, code: code)
        let soonest = { (kind: CardAlertPlan.Kind) in
            alerts.filter { $0.kind == kind }.sorted { $0.fire < $1.fire }.map(\.request)
        }
        let requests = NotificationBudget.keep([
            soonest(.due),
            soonest(.close),
            billAlertRequests(rules, code: code).sorted { $0.fire < $1.fire }.map(\.request),
            reminderRequests(times: settings?.reminderLevel.times ?? [])
        ]).flatMap { $0 }

        let center = UNUserNotificationCenter.current()
        center.getPendingNotificationRequests { pending in
            center.removePendingNotificationRequests(
                withIdentifiers: pending.map(\.identifier).filter { $0.hasPrefix(cardAlertPrefix) || $0.hasPrefix(billAlertPrefix) }
                    + reminderIDs)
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
                (card.expenses ?? []).filter { $0.payment == .card && $0.date >= c.start && $0.date < c.end }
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
                requests.append((alert.kind, alert.fireDate, oneOff(
                    "\(cardAlertPrefix)\(id.uuidString)-\(alert.kind.rawValue)-\(alert.daysBefore)",
                    content, at: alert.fireDate)))
            }
        }
        return requests
    }

    private static func cardAlertBody(_ alert: CardAlertPlan.Alert, code: String) -> String {
        guard alert.kind == .due else {
            return String(localized: "Statement closes tomorrow: \(Money.format(alert.amount, code: code, hideable: false)) this cycle.")
        }
        return dueBody(alert.amount, daysBefore: alert.daysBefore, on: alert.date, code: code)
    }

    /// "Rs970 due tomorrow." or "Rs970 due in 3 days, on 7 Dec.", for cards and bills.
    private static func dueBody(_ amount: Decimal, daysBefore: Int, on date: Date, code: String) -> String {
        let amount = Money.format(amount, code: code, hideable: false) // notifications keep amounts (D42)
        if daysBefore == 1 { return String(localized: "\(amount) due tomorrow.") }
        let day = date.formatted(.dateTime.day().month(.abbreviated))
        return String(localized: "\(amount) due in \(daysBefore) days, on \(day).")
    }

    /// A request that fires once at `date`. The trigger is a calendar date in the
    /// user's calendar, so 9:00 stays 9:00 after a time-zone change.
    private static func oneOff(_ id: String, _ content: UNNotificationContent, at date: Date) -> UNNotificationRequest {
        let when = Calendar.current.dateComponents([.year, .month, .day, .hour, .minute], from: date)
        return UNNotificationRequest(identifier: id, content: content,
                                     trigger: UNCalendarNotificationTrigger(dateMatching: when, repeats: false))
    }

    // MARK: Bill reminders (5.10)

    /// One reminder per active expense rule that has one, titled with its name.
    /// Income rules keep no reminder (5.6); a rule without an id is skipped.
    @MainActor
    private static func billAlertRequests(_ rules: [RecurringRule], code: String)
        -> [(fire: Date, request: UNNotificationRequest)] {
        let now = Date()
        return rules.compactMap { rule in
            guard rule.isActive, rule.kind == .expense, let id = rule.stableID,
                  let alert = BillAlertPlan.alert(start: rule.startDate, every: rule.frequency,
                                                  daysBefore: rule.reminderDays, now: now) else { return nil }
            let content = UNMutableNotificationContent()
            content.title = rule.name
            content.body = dueBody(rule.amount, daysBefore: alert.daysBefore, on: alert.date, code: code)
            content.sound = .default
            content.threadIdentifier = billAlertPrefix + id.uuidString
            return (alert.fireDate, oneOff(billAlertPrefix + id.uuidString, content, at: alert.fireDate))
        }
    }

    // MARK: Permission

    /// Right after a purchase or restore (6.10a): asks for permission when Pro
    /// has something to alert about here, a card with Card Alerts on or a bill
    /// with a reminder. Cards added in onboarding and bills synced from another
    /// device were never asked for; once decided, the system doesn't ask again.
    @MainActor
    static func askAfterProStarts(in context: ModelContext) {
        let key = CardAlertPlan.Lead.enabledKey // read as @AppStorage reads it, on by default
        let cardAlertsOn = UserDefaults.standard.object(forKey: key) == nil || UserDefaults.standard.bool(forKey: key)
        let hasCard = cardAlertsOn && ((try? context.fetchCount(FetchDescriptor<CreditCard>())) ?? 0) > 0
        let hasReminder = ((try? context.fetch(FetchDescriptor<RecurringRule>())) ?? []).contains {
            $0.isActive && $0.kind == .expense && BillAlertPlan.choices.contains($0.reminderDays ?? 0)
        }
        guard hasCard || hasReminder else { return }
        requestAuthorizationIfNeeded(onDenied: nil, then: requestReschedule)
    }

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
