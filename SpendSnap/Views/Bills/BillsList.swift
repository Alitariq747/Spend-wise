//
//  BillsList.swift
//  SpendSnap
//
//  The Bills section's rows on Bills & Cards (5.7): every bill and regular
//  income by its next date, paused ones last, each with pause and delete.
//

import SwiftUI
import SwiftData

extension RecurringRule {
    /// The next date it falls due, today included, after any already logged
    /// (`generatedThrough`); `nil` while paused.
    func nextDate(today: Date = .now) -> Date? {
        guard isActive else { return nil }
        let cal = MonthUtil.gregorian
        var from = cal.startOfDay(for: today)
        if let done = generatedThrough, let after = cal.date(byAdding: .day, value: 1, to: cal.startOfDay(for: done)) {
            from = max(from, after)
        }
        return RecurrenceSchedule.next(onOrAfter: from, from: startDate, every: frequency, calendar: cal)
    }

    /// Pauses or resumes, and saves. Resuming sets `generatedThrough` to today,
    /// so the paused stretch is never logged (5.8). False when the save failed.
    func setActive(_ active: Bool, in ctx: ModelContext) -> Bool {
        let (wasActive, through) = (isActive, generatedThrough)
        isActive = active
        if active { generatedThrough = max(through ?? .distantPast, MonthUtil.gregorian.startOfDay(for: .now)) }
        do {
            try ctx.save()
            WidgetRefresh.reloadAll()
            return true
        } catch {
            (isActive, generatedThrough) = (wasActive, through) // rollback doesn't redraw
            ctx.rollback()
            return false
        }
    }
}

extension RecurringFrequency {
    var name: String {
        switch self {
        case .weekly: String(localized: "Weekly")
        case .biweekly: String(localized: "Every 2 weeks")
        case .monthly: String(localized: "Monthly")
        case .yearly: String(localized: "Yearly")
        }
    }
}

/// Asks before deleting a rule, then deletes it. Entries already logged stay.
struct BillDeleteDialog: ViewModifier {
    @Binding var rule: RecurringRule?
    var onDeleted: () -> Void = {}
    @Environment(\.modelContext) private var ctx
    @State private var failed = false

    func body(content: Content) -> some View {
        content
            .confirmationDialog(rule?.kind == .income ? Text("Delete this regular income?") : Text("Delete this bill?"),
                                isPresented: Binding(get: { rule != nil }, set: { if !$0 { rule = nil } }),
                                titleVisibility: .visible, presenting: rule) { rule in
                Button(role: .destructive) { delete(rule) } label: {
                    rule.kind == .income ? Text("Delete Income") : Text("Delete Bill")
                }
                Button("Cancel", role: .cancel) {}
            } message: { _ in
                Text("Entries already logged stay in History.")
            }
            .alert("Couldn't Delete", isPresented: $failed) {
                Button("OK", role: .cancel) {}
            } message: {
                Text("Your changes weren't saved. Make sure your iPhone has free storage, then try again.")
            }
    }

    private func delete(_ target: RecurringRule) {
        ctx.delete(target)
        do {
            try ctx.save()
            WidgetRefresh.reloadAll()
            onDeleted()
        } catch {
            ctx.rollback()
            failed = true
        }
    }
}

struct BillsList: View {
    let rules: [RecurringRule]
    let onOpen: (RecurringRule) -> Void
    @Environment(\.modelContext) private var ctx
    @Query(sort: Settings.oldestFirst) private var settingsRow: [Settings]
    @State private var deleting: RecurringRule?
    @State private var pauseFailed = false

    /// Active rules by next date, then paused ones; name breaks ties.
    private var sorted: [(rule: RecurringRule, next: Date?)] {
        let today = Date.now
        return rules.map { ($0, $0.nextDate(today: today)) }.sorted { a, b in
            switch (a.next, b.next) {
            case let (x?, y?) where x != y: x < y
            case (.some, nil): true
            case (nil, .some): false
            default: a.rule.name.localizedStandardCompare(b.rule.name) == .orderedAscending
            }
        }
    }

    var body: some View {
        let code = settingsRow.first?.currencyCode ?? Settings.defaultCurrencyCode
        let rows = sorted
        VStack(spacing: 0) {
            ForEach(Array(rows.enumerated()), id: \.element.rule.persistentModelID) { index, row in
                if index > 0 { SettingsDivider() }
                BillRow(rule: row.rule, next: row.next, code: code) { onOpen(row.rule) }
                    .contextMenu {
                        Button("Edit", systemImage: "pencil") { onOpen(row.rule) }
                        Button(row.rule.isActive ? "Pause" : "Resume",
                               systemImage: row.rule.isActive ? "pause" : "play") {
                            pauseFailed = !row.rule.setActive(!row.rule.isActive, in: ctx)
                        }
                        Button("Delete", systemImage: "trash", role: .destructive) { deleting = row.rule }
                    }
            }
        }
        .settingsCard()
        .modifier(BillDeleteDialog(rule: $deleting))
        .alert("Couldn't Save Bill", isPresented: $pauseFailed) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your changes weren't saved. Make sure your iPhone has free storage, then try again.")
        }
    }
}

/// A rule's symbol, name, how often and when next, and its amount (income
/// signed, in Juniper). Stacks at accessibility sizes, as History's rows do.
struct BillRow: View {
    let rule: RecurringRule
    let next: Date?
    let code: String
    let onOpen: () -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let isIncome = rule.kind == .income
        let amount = isIncome ? Money.signed(rule.amount, code: code) : Money.format(rule.amount, code: code)
        Button(action: onOpen) {
            HStack(alignment: typeSize.isAccessibilitySize ? .top : .center, spacing: Space.s12) {
                symbol
                let layout = AnyLayout.rowOrColumn(typeSize.isAccessibilitySize, spacing: Space.s4)
                layout {
                    VStack(alignment: .leading, spacing: 2) {
                        Text(verbatim: rule.name)
                            .font(.body)
                            .foregroundStyle(Color.ink)
                        Text(verbatim: detail)
                            .font(.subheadline)
                            .foregroundStyle(Color.inkSecondary)
                    }
                    .lineLimit(typeSize.isAccessibilitySize ? 3 : 1)
                    if !typeSize.isAccessibilitySize { Spacer(minLength: Space.s8) }
                    Text(verbatim: amount)
                        .font(.body.weight(.medium))
                        .foregroundStyle(next == nil ? Color.inkSecondary : isIncome ? Color.juniper : Color.ink)
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading) // stacked rows would centre in the card
            .padding(.vertical, Space.s12)
            .contentShape(Rectangle())
        }
        .buttonStyle(.pressable)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: ListText.spoken([rule.name, amount, detail])))
        .accessibilityHint(isIncome ? Text("Opens the regular income") : Text("Opens the bill"))
        .accessibilityAddTraits(.isButton)
    }

    @ViewBuilder private var symbol: some View {
        if rule.kind == .income {
            CategorySymbol(systemImage: (IncomeSource(rawValue: rule.incomeSourceRaw) ?? .other).symbol, tone: .sage)
        } else if let category = rule.category {
            CategorySymbol(category)
        } else {
            CategorySymbol(systemImage: CategoryLook.fallbackSymbol, tone: .stone)
        }
    }

    /// "Monthly · Next 5 Dec", "Weekly · Today", "Yearly · Paused".
    private var detail: String {
        let when: String
        if let next {
            let cal = Calendar.current
            when = cal.isDateInToday(next) ? String(localized: "Today")
                : cal.isDateInTomorrow(next) ? String(localized: "Tomorrow")
                : String(localized: "Next \(next.formatted(Date.FormatStyle(calendar: MonthUtil.gregorian).day().month()))",
                         comment: "A bill's next date, such as Next 5 Dec")
        } else {
            when = String(localized: "Paused")
        }
        return ListText.shown([rule.frequency.name, when])
    }
}
