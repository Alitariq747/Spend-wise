//
//  UpcomingSection.swift
//  SpendSnap
//
//  Home's "Coming up" (5.11): bills and card dues in the next two weeks as
//  date cards, soonest first. What shows comes from `UpcomingDues`.
//

import SwiftUI
import SwiftData

/// One date card, with what a tap opens: the card's statement or the bill.
struct UpcomingEntry: Identifiable {
    let id: PersistentIdentifier
    var due: UpcomingDues.Due
    var rule: RecurringRule? = nil
    var card: CreditCard? = nil
    /// The statement the card's detail sheet opens on.
    var cycle: CardCycle? = nil
}

extension ModelContext {
    /// Nil when there's no card and no active bill, so Home hides the section.
    /// A card's spending is fetched for its two cycles only (5.11), never every expense.
    func upcomingEntries(now: Date = .now) -> [UpcomingEntry]? {
        let cal = MonthUtil.gregorian
        let rules = ((try? fetch(FetchDescriptor<RecurringRule>(predicate: #Predicate { $0.isActive }))) ?? [])
            .filter { $0.kind == .expense } // money in isn't a payment to make
        let cards = (try? fetch(FetchDescriptor<CreditCard>())) ?? []
        guard !rules.isEmpty || !cards.isEmpty else { return nil }

        var entries: [UpcomingEntry] = rules.compactMap { rule in
            rule.nextDate(today: now).map {
                UpcomingEntry(id: rule.persistentModelID,
                              due: .init(kind: .bill, name: rule.name, amount: rule.amount, date: $0), rule: rule)
            }
        }
        for card in cards {
            let open = cardCycleAndDue(statementDay: card.statementDay, dueDay: card.dueDay, reference: now, calendar: cal)
            let last = cardLastStatement(statementDay: card.statementDay, dueDay: card.dueDay, reference: now, calendar: cal)
            let status = card.statementStatus(for: last, total: spent(on: card, in: last), now: now, calendar: cal)
            guard let next = UpcomingDues.cardDue(last: status, lastDue: last.due, openDue: open.due,
                                                  openSpent: spent(on: card, in: open)) else { continue }
            entries.append(UpcomingEntry(id: card.persistentModelID,
                                         due: .init(kind: .card, name: card.name, amount: next.amount, date: next.date),
                                         card: card, cycle: next.isLast ? last : open))
        }
        return UpcomingDues.upcoming(entries, due: \.due, today: now, calendar: cal).map { pair in
            var entry = pair.item
            entry.due = pair.due // with its days
            return entry
        }
    }

    /// A card's spending in `[cycle.start, cycle.end)`, as `CardCycleExpenses` filters it.
    /// Siri's card question (8.6) reads it too.
    func spent(on card: CreditCard, in cycle: CardCycle) -> Decimal {
        let (cardID, start, end) = (card.persistentModelID, cycle.start, cycle.end)
        let rows = (try? fetch(FetchDescriptor<Expense>(predicate: #Predicate {
            $0.card?.persistentModelID == cardID && $0.date >= start && $0.date < end
        }))) ?? []
        return rows.filter { $0.payment == .card }.reduce(Decimal.zero) { $0 + $1.amount }
    }
}

/// The section: a row of date cards that scrolls sideways, edge to edge; at
/// accessibility sizes the cards stack at full width, as the category grid does.
struct UpcomingSection: View {
    let entries: [UpcomingEntry]
    let code: String
    let onSeeAll: () -> Void
    let onOpen: (UpcomingEntry) -> Void
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        VStack(alignment: .leading, spacing: Space.s12) {
            SectionHeader(title: "Coming up", size: .large, actionTitle: "See all", action: onSeeAll)
            if entries.isEmpty {
                Text("Nothing due in the next 2 weeks.")
                    .font(.subheadline)
                    .foregroundStyle(Color.inkSecondary)
            } else if typeSize.isAccessibilitySize {
                VStack(spacing: Space.s12) { cards(fullWidth: true) }
            } else {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(alignment: .top, spacing: Space.s12) { cards(fullWidth: false) }
                        .padding(.horizontal, Space.s16)
                }
                .padding(.horizontal, -Space.s16) // past Home's margin, to the screen's edges
                .scrollClipDisabled() // keeps the cards' shadows
            }
        }
    }

    private func cards(fullWidth: Bool) -> some View {
        ForEach(entries) { entry in
            Button { onOpen(entry) } label: { UpcomingCard(entry: entry, code: code, fullWidth: fullWidth) }
                .buttonStyle(.pressable)
        }
    }
}

/// Month and day, the bill's symbol or the card's colour, name, amount and
/// how soon; the month and "in 2 days" turn amber at 3 days or fewer. The
/// onboarding intro (6.8) draws one from sample values and its own badge.
struct UpcomingCard<Badge: View>: View {
    let due: UpcomingDues.Due
    let code: String
    var fullWidth = false
    @ViewBuilder let badge: Badge
    @Environment(\.locale) private var locale

    var body: some View {
        let accent = due.isSoon ? Color.amberText : Color.inkSecondary
        VStack(alignment: .leading, spacing: Space.s12) {
            HStack(alignment: .top, spacing: Space.s8) {
                VStack(alignment: .leading, spacing: 2) {
                    Text(due.date, format: .dateTime.month(.abbreviated))
                        .textCase(.uppercase)
                        .font(.caption2.weight(.bold))
                        // Spaced out, Arabic letters come apart ("د يسمبر"; 11.3).
                        .tracking(locale.language.characterDirection == .rightToLeft ? 0 : 0.8)
                        .foregroundStyle(accent)
                    Text(due.date, format: .dateTime.day())
                        .font(.amount(.title))
                        .foregroundStyle(Color.ink)
                }
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(Text(due.date, format: .dateTime.day().month(.wide)))
                Spacer(minLength: 0)
                badge
            }
            VStack(alignment: .leading, spacing: 2) {
                Text(verbatim: due.name)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(Color.ink)
                    .lineLimit(fullWidth ? nil : 1)
                MoneyText(due.amount, code: code)
                    .font(.subheadline)
                    .foregroundStyle(Color.ink)
                when
                    .font(.smallLabel)
                    .foregroundStyle(accent)
            }
        }
        .frame(width: fullWidth ? nil : 120, alignment: .leading)
        .frame(maxWidth: fullWidth ? .infinity : nil, alignment: .leading)
        .surfaceStyle(padding: 14)
        .accessibilityElement(children: .combine)
    }

    private var when: Text {
        switch due.days {
        case 0: Text("Today")
        case 1: Text("Tomorrow")
        case let days: Text("in \(days) days")
        }
    }
}

extension UpcomingCard where Badge == UpcomingBadge {
    init(entry: UpcomingEntry, code: String, fullWidth: Bool = false) {
        self.init(due: entry.due, code: code, fullWidth: fullWidth) { UpcomingBadge(entry: entry) }
    }
}

/// The card's colour, the bill's category symbol, or a repeat symbol.
struct UpcomingBadge: View {
    let entry: UpcomingEntry

    var body: some View {
        if let card = entry.card {
            CardChip(card: card)
        } else if let category = entry.rule?.category {
            CategorySymbol(category, size: 34)
        } else {
            CategorySymbol(systemImage: "repeat", tone: .stone, size: 34)
        }
    }
}
