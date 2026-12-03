//
//  RecurringEntries.swift
//  SpendSnap
//
//  Logs bills and regular income when they fall due (5.8). On launch and on
//  every foreground, each active rule gets an expense or income for every
//  occurrence after `generatedThrough` up to today, then `generatedThrough`
//  moves to today, so an entry the user deleted is never logged again.
//  It runs without Pro: Pro gates adding and editing rules, not ones already
//  running, so a lapsed subscription never makes spending disappear.
//

import Foundation
import SwiftData

enum RecurringEntries {
    /// Logs what's due and saves once. Returns how many entries it made.
    @discardableResult
    static func generate(in ctx: ModelContext, today: Date = .now) -> Int {
        let active = FetchDescriptor<RecurringRule>(predicate: #Predicate { $0.isActive })
        guard let rules = try? ctx.fetch(active) else { return 0 }
        let cal = MonthUtil.gregorian
        var made = 0
        var restore: [() -> Void] = []
        for rule in rules {
            guard let id = rule.stableID else { continue } // no id, no keys: it would duplicate
            let dates = RecurrenceSchedule.occurrences(after: rule.generatedThrough, through: today,
                                                       from: rule.startDate, every: rule.frequency, calendar: cal)
            guard !dates.isEmpty else { continue }
            for date in dates {
                let key = recurrenceKey(id, date, calendar: cal)
                // A second device can hold the entries before the rule's new
                // `generatedThrough` syncs; 5.9 removes real duplicates.
                guard !exists(key, income: rule.kind == .income, in: ctx) else { continue }
                insertEntry(for: rule, on: cal.date(bySettingHour: 12, minute: 0, second: 0, of: date) ?? date,
                            key: key, in: ctx)
                made += 1
            }
            let previous = rule.generatedThrough
            rule.generatedThrough = cal.startOfDay(for: today)
            restore.append { rule.generatedThrough = previous }
        }
        guard ctx.hasChanges else { return 0 }
        do {
            try ctx.save()
            WidgetRefresh.reloadAll()
            return made
        } catch {
            restore.forEach { $0() } // rollback doesn't redraw the Bills list's next dates
            ctx.rollback()           // tried again on the next foreground
            return 0
        }
    }

    /// The rule's id and the day, as Gregorian `yyyy-MM-dd`.
    static func recurrenceKey(_ id: UUID, _ date: Date, calendar cal: Calendar) -> String {
        let c = cal.dateComponents([.year, .month, .day], from: date)
        return id.uuidString + String(format: "-%04ld-%02ld-%02ld", c.year ?? 0, c.month ?? 0, c.day ?? 0)
    }

    private static func exists(_ key: String, income: Bool, in ctx: ModelContext) -> Bool {
        let count = income
            ? try? ctx.fetchCount(FetchDescriptor<Income>(predicate: #Predicate { $0.recurrenceKey == key }))
            : try? ctx.fetchCount(FetchDescriptor<Expense>(predicate: #Predicate { $0.recurrenceKey == key }))
        return (count ?? 0) > 0
    }

    /// An expense takes the rule's name as merchant; income takes it as its
    /// note, so History shows "Salary". A card rule whose card was deleted logs cash.
    private static func insertEntry(for rule: RecurringRule, on date: Date, key: String, in ctx: ModelContext) {
        if rule.kind == .income {
            let income = Income(amount: rule.amount, date: date,
                                source: IncomeSource(rawValue: rule.incomeSourceRaw) ?? .other, note: rule.name)
            income.recurrenceKey = key
            ctx.insert(income)
        } else {
            let card = rule.paymentMethod == .card ? rule.card : nil
            let expense = Expense(amount: rule.amount, date: date, merchant: rule.name,
                                  method: card == nil ? .cash : .card)
            expense.recurrenceKey = key
            ctx.insert(expense)
            expense.category = rule.category
            expense.card = card
        }
    }
}
