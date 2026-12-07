//
//  CardDueIntent.swift
//  SpendSnap
//
//  "When is my card due?" for Siri and Shortcuts (8.6): the card's tile in a
//  sentence. It follows the tile's pill (D25, `StatementPill.forTile`): the
//  last statement until the end of its due date, or while overdue, else the
//  open cycle. Once nothing is left to pay it adds the open cycle, so the
//  answer agrees with Home's "Coming up" too. Due dates are free (D44).
//

import AppIntents
import SwiftData

struct CardDueIntent: AppIntent {
    static let title: LocalizedStringResource = "Card Due Date"
    static let description = IntentDescription("Says when a card’s statement is due, how much, and whether it’s paid.")
    static let openAppWhenRun = false
    // It says amounts aloud, as the spending questions do (8.5).
    static let authenticationPolicy: IntentAuthenticationPolicy = .requiresAuthentication

    @Parameter(title: "Card")
    var card: CardAppEntity?

    static var parameterSummary: some ParameterSummary {
        Summary("When is \(\.$card) due?")
    }

    @MainActor
    func perform() async throws -> some IntentResult & ProvidesDialog {
        guard let ctx = SharedStore.container?.mainContext,
              let settings = try ctx.fetch(FetchDescriptor<Settings>(sortBy: Settings.oldestFirst)).first,
              settings.onboardingComplete else { throw LogExpenseError.notSetUp }
        let cards = try ctx.fetch(FetchDescriptor<CreditCard>())
        guard !cards.isEmpty else {
            return .result(dialog: "You haven’t added a card to \(AppInfo.name) yet.")
        }
        let chosen = try await pick(from: cards)
        return .result(dialog: IntentDialog(stringLiteral: Self.answer(for: chosen, code: settings.currencyCode, in: ctx)))
    }

    /// The Card parameter, else the only card, else Siri asks (default card first).
    @MainActor
    private func pick(from cards: [CreditCard]) async throws -> CreditCard {
        if let id = card?.id, let found = cards.first(where: { $0.stableID == id }) { return found }
        if cards.count == 1 { return cards[0] }
        let options = try await CardAppQuery().suggestedEntities()
        let answer = try await $card.requestDisambiguation(among: options, dialog: "Which card?")
        guard let found = cards.first(where: { $0.stableID == answer.id }) else { throw LogExpenseError.notSetUp }
        return found
    }

    /// What the card's tile shows, as one or two sentences.
    @MainActor
    static func answer(for card: CreditCard, code: String, in ctx: ModelContext, now: Date = .now) -> String {
        let cal = MonthUtil.gregorian
        let open = cardCycleAndDue(statementDay: card.statementDay, dueDay: card.dueDay, reference: now, calendar: cal)
        let last = cardLastStatement(statementDay: card.statementDay, dueDay: card.dueDay, reference: now, calendar: cal)
        let showsStatement = cardStatementToShow(statementDay: card.statementDay, dueDay: card.dueDay,
                                                 reference: now, calendar: cal).isClosed
        let status = card.statementStatus(for: last, total: ctx.spent(on: card, in: last), now: now, calendar: cal)
        let money = { (amount: Decimal) in Money.format(amount, code: code, hideable: false) }
        let day = { (date: Date) in date.formatted(.dateTime.day().month(.wide)) }
        let name = card.name
        let openCycle = String(localized: "This cycle so far: \(money(ctx.spent(on: card, in: open))). It closes on \(day(open.end)) and is due on \(day(open.due)).")

        switch status.state {
        case .overdue:
            return String(localized: "Your \(name) statement was due on \(day(last.due)). \(money(status.remaining)) is still to pay.")
                + " " + openCycle
        case .dueIn(let days) where showsStatement:
            let when = Self.when(days)
            if status.isPartlyPaid {
                return String(localized: "\(money(status.remaining)) of your \(money(status.total)) \(name) statement is left to pay, due on \(day(last.due)), \(when).")
            }
            return String(localized: "Your \(name) statement of \(money(status.total)) is due on \(day(last.due)), \(when).")
        case .paid where showsStatement:
            return String(localized: "Your \(money(status.total)) \(name) statement due on \(day(last.due)) is paid.")
                + " " + openCycle
        default:
            return String(localized: "Nothing is due on \(name) now.") + " " + openCycle
        }
    }

    private static func when(_ days: Int) -> String {
        switch days {
        case 0: String(localized: "today")
        case 1: String(localized: "tomorrow")
        default: String(localized: "in \(days) days")
        }
    }
}
