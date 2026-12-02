//
//  StatementPill.swift
//  SpendSnap
//

import SwiftUI

/// A card statement's status in words, with its colour only repeating them
/// (D38): coral overdue, amber due within 3 days, Juniper paid, else neutral.
/// The card tile and the card detail sheet both show it.
struct StatementPill: View {
    enum Kind {
        /// The last closed statement's status.
        case statement(StatementStatus, due: Date)
        /// The open cycle, and the day its statement closes.
        case closes(Date)
    }

    let kind: Kind
    let code: String
    @Environment(\.dynamicTypeSize) private var typeSize

    /// What a tile shows (D25): the statement's status while the tile shows
    /// the statement or it is overdue, else when the open cycle closes.
    static func forTile(_ s: CardStatementSummary) -> Kind {
        if case .overdue = s.status.state { return .statement(s.status, due: s.statement.due) }
        return s.showsStatement ? .statement(s.status, due: s.statement.due) : .closes(s.open.end)
    }

    var text: Text {
        let day = Date.FormatStyle.dateTime.day().month(.abbreviated)
        switch kind {
        case .closes(let date): return Text("Closes \(date, format: day)")
        case .statement(let status, let due):
            switch status.state {
            case .overdue: return Text("Overdue · \(Money.format(status.remaining, code: code))")
            case .dueIn(0): return Text("Due today")
            case .dueIn(1): return Text("Due tomorrow")
            case .dueIn(let days) where days <= 3: return Text("Due in \(days) days")
            case .dueIn: return Text("Due \(due, format: day)")
            case .paid: return Text("Paid")
            case .nothingDue: return Text("Nothing due")
            }
        }
    }

    private var colours: (ink: Color, fill: Color) {
        guard case .statement(let status, _) = kind else { return (.inkSecondary, .sunken) }
        switch status.state {
        case .overdue: return (.coralText, Color.coralFill.opacity(0.14))
        case .dueIn(let days) where days <= 3: return (.amberText, Color.amberFill.opacity(0.18))
        case .paid: return (.juniper, Color.juniper.opacity(0.12))
        default: return (.inkSecondary, .sunken)
        }
    }

    var body: some View {
        text
            .font(.footnote.weight(.semibold))
            .foregroundStyle(colours.ink)
            .padding(.horizontal, Space.s12)
            .padding(.vertical, 6)
            // A capsule turns into a blob once the text wraps.
            .background(colours.fill, in: typeSize.isAccessibilitySize ? AnyShape(.controlRect) : AnyShape(Capsule()))
    }
}

extension CardCycle {
    /// "Statement 25 Oct – 25 Nov", or "This cycle so far" for the open cycle.
    func label(isOpen: Bool) -> Text {
        guard !isOpen else { return Text("This cycle so far") }
        let day = Date.FormatStyle.dateTime.day().month(.abbreviated)
        return Text("Statement \(start, format: day) – \(end, format: day)")
    }
}
