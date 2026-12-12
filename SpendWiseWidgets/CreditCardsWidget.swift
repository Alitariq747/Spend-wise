//
//  CreditCardsWidget.swift
//  SpendWiseWidgetsExtension
//
//  Created by Codex on 04/06/2025.
//
//  Up to three cards as the app's tiles show them (10.4, `CCView`): the
//  card's chip, D25's amount and range, the limit bar and `StatementPill`,
//  from the same `CardStatementSummary` the app reads.
//

import Foundation
import WidgetKit
import SwiftUI
import SwiftData

struct CardSummary: Identifiable {
    let id = UUID()
    let name: String
    let color: CardColor
    let limit: Decimal
    let statement: CardStatementSummary

    /// What the tile shows (D25): the statement's total, else the open cycle's spending.
    var amount: Decimal { statement.showsStatement ? statement.status.total : statement.openSpent }

    /// Overdue and shown statements by their due date, else the open cycle's.
    var sortDate: Date {
        if case .overdue = statement.status.state { return statement.statement.due }
        return statement.showsStatement ? statement.statement.due : statement.open.due
    }
}

struct CreditCardsEntry: TimelineEntry {
    let date: Date
    /// ISO code (`PKR`), formatted with `Money.format`.
    let currencyCode: String
    let cards: [CardSummary]
}

private struct CreditCardsWidgetView: View {
    let entry: CreditCardsEntry

    var body: some View {
        Group {
            if entry.cards.isEmpty {
                VStack(alignment: .leading, spacing: Space.s8) { title; empty }
            } else {
                // As many cards as fit: three on most phones, fewer on a
                // smaller widget or at a larger text size, never clipped. No
                // title: three rows need its room, and each row names its card.
                ViewThatFits(in: .vertical) {
                    list(3)
                    list(2)
                    list(1)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topLeading)
        .dynamicTypeSize(...DynamicTypeSize.xxxLarge) // a widget never grows
        .containerBackground(Color.surface, for: .widget)
    }

    private var title: some View {
        Text("Credit cards")
            .font(.headline)
            .foregroundStyle(Color.ink)
    }

    private func list(_ count: Int) -> some View {
        VStack(alignment: .leading, spacing: Space.s16) {
            ForEach(entry.cards.prefix(count)) { row($0) }
        }
    }

    private func row(_ card: CardSummary) -> some View {
        let code = entry.currencyCode
        let s = card.statement
        let over = card.limit > 0 ? card.amount - card.limit : 0
        return VStack(alignment: .leading, spacing: Space.s4) {
            HStack(spacing: Space.s12) {
                CardChip(color: card.color, width: 30)
                VStack(alignment: .leading, spacing: 0) {
                    Text(verbatim: card.name)
                        .font(.subheadline.weight(.semibold))
                        .foregroundStyle(Color.ink)
                    (s.showsStatement ? s.statement.label(isOpen: false) : s.open.label(isOpen: true))
                        .font(.caption)
                        .foregroundStyle(Color.inkSecondary)
                }
                .lineLimit(1)
                Spacer(minLength: Space.s8)
                Text(verbatim: Money.format(card.amount, code: code))
                    .font(.amount(.title3))
                    .foregroundStyle(Color.ink)
                    .fixedSize()
                    .widgetAccentable()
            }
            if card.limit > 0 {
                ProgressBar(fraction: NSDecimalNumber(decimal: card.amount / card.limit).doubleValue,
                            size: .row, insideSurface: true)
                    .accessibilityLabel(Text("Share of the limit"))
            }
            // The pill keeps its words whole; the limit line gives way first.
            HStack(spacing: Space.s8) {
                Group {
                    if over > 0 {
                        Text("\(Money.format(over, code: code)) over the limit").foregroundStyle(Color.coralText)
                    } else if card.limit > 0 {
                        Text("of \(Money.format(card.limit, code: code))").foregroundStyle(Color.inkSecondary)
                    }
                }
                .font(.caption)
                .lineLimit(1)
                Spacer(minLength: 0)
                StatementPill(kind: StatementPill.forTile(s), code: code)
                    .fixedSize()
            }
        }
        .accessibilityElement(children: .combine)
    }

    private var empty: some View {
        VStack(spacing: Space.s12) {
            Image(systemName: "creditcard")
                .font(.title)
                .foregroundStyle(Color.inkTertiary)
            Text("Add a card in \(AppInfo.name) to see what's due here.")
                .font(.subheadline)
                .foregroundStyle(Color.inkSecondary)
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}

struct CreditCardsProvider: TimelineProvider {
    func placeholder(in context: Context) -> CreditCardsEntry { Self.sample() }

    /// Two cards with sample values, for the gallery before data loads.
    static func sample(now: Date = Date()) -> CreditCardsEntry {
        func sample(_ name: String, _ color: CardColor, _ spent: Decimal, _ limit: Decimal, day: Int) -> CardSummary {
            let cal = MonthUtil.gregorian
            let open = cardCycleAndDue(statementDay: day, dueDay: day, reference: now, calendar: cal)
            let last = cardLastStatement(statementDay: day, dueDay: day, reference: now, calendar: cal)
            let status = StatementStatus(total: spent, payments: [], due: last.due, now: now, calendar: cal)
            return CardSummary(name: name, color: color, limit: limit,
                               statement: CardStatementSummary(open: open, openSpent: spent / 2, statement: last,
                                                               status: status, showsStatement: true))
        }
        return CreditCardsEntry(date: now, currencyCode: Settings.defaultCurrencyCode, cards: [
            sample("Alfalah", .royalBlue, 23000, 40000, day: 25),
            sample("HBL", .roseGold, 12000, 30000, day: 5),
        ])
    }

    func getSnapshot(in context: Context, completion: @escaping (CreditCardsEntry) -> Void) {
        completion(loadEntry() ?? placeholder(in: context))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<CreditCardsEntry>) -> Void) {
        let entry = loadEntry() ?? placeholder(in: context)
        completion(Timeline(entries: [entry], policy: .after(entry.date.addingTimeInterval(30 * 60))))
    }

    private func loadEntry() -> CreditCardsEntry? {
        guard let container = WidgetModelContainer.shared else { return nil }
        let context = ModelContext(container)
        let now = Date()
        let cal = MonthUtil.gregorian
        let settings = (try? context.fetch(FetchDescriptor<Settings>(sortBy: Settings.oldestFirst)))?.first
        let currencyCode = settings?.currencyCode ?? Settings.defaultCurrencyCode
        let cards = (try? context.fetch(FetchDescriptor<CreditCard>(sortBy: [SortDescriptor(\.name)]))) ?? []

        // `CardStatementReader`'s summary, fetched once instead of kept live.
        func spent(_ card: CreditCard, _ cycle: CardCycle) -> Decimal {
            let (cardID, start, end) = (card.persistentModelID, cycle.start, cycle.end)
            let fetch = FetchDescriptor<Expense>(predicate: #Predicate {
                $0.card?.persistentModelID == cardID && $0.date >= start && $0.date < end
            })
            return ((try? context.fetch(fetch)) ?? []).filter { $0.payment == .card }.reduce(0) { $0 + $1.amount }
        }
        let summaries = cards.map { card in
            let open = cardCycleAndDue(statementDay: card.statementDay, dueDay: card.dueDay, reference: now, calendar: cal)
            let last = cardLastStatement(statementDay: card.statementDay, dueDay: card.dueDay, reference: now, calendar: cal)
            let shows = cardStatementToShow(statementDay: card.statementDay, dueDay: card.dueDay, reference: now, calendar: cal).isClosed
            let summary = CardStatementSummary(
                open: open, openSpent: spent(card, open), statement: last,
                status: card.statementStatus(for: last, total: spent(card, last), now: now, calendar: cal),
                showsStatement: shows)
            return CardSummary(name: card.name, color: card.color, limit: card.cycleLimit, statement: summary)
        }
        let sorted = summaries.sorted { $0.sortDate == $1.sortDate ? $0.amount > $1.amount : $0.sortDate < $1.sortDate }
        return CreditCardsEntry(date: now, currencyCode: currencyCode, cards: Array(sorted.prefix(3)))
    }
}

struct CreditCardsWidget: Widget {
    var body: some WidgetConfiguration {
        StaticConfiguration(kind: "CreditCardsWidget", provider: CreditCardsProvider()) { entry in
            CreditCardsWidgetView(entry: entry)
        }
        .configurationDisplayName("Credit Cards")
        .description("See your top cards with spend, limits, cycles, and due dates.")
        .supportedFamilies([.systemLarge])
    }
}

#Preview(as: .systemLarge) {
    CreditCardsWidget()
} timeline: {
    CreditCardsProvider.sample()
    CreditCardsEntry(date: .now, currencyCode: "PKR", cards: [])
}
