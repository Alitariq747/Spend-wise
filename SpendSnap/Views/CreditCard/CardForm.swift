//
//  CardForm.swift
//  SpendSnap
//
//  Adding a card and editing or deleting one (10.2), on the kit: a name, its
//  statement and due days on onboarding's grid, an optional spending limit
//  and a colour. Onboarding's card step shares the draft and the days.
//

import SwiftUI
import SwiftData

/// A card as it is typed (6.10, 10.2). Nothing is saved until the form or onboarding saves.
struct CardDraft {
    var name = ""
    var statementDay: Int?
    var dueDay: Int?
    /// New expenses start on it (6.7's default payment). Onboarding only.
    var isDefault = true
    /// The limit field's text; empty means no limit.
    var limit = ""
    var color = CardColor.royalBlue

    var trimmedName: String { name.trimmingCharacters(in: .whitespacesAndNewlines) }
    var isComplete: Bool { !trimmedName.isEmpty && statementDay != nil && dueDay != nil }

    /// 0 when left empty (no limit), nil when it isn't a valid amount.
    var enteredLimit: Decimal? {
        let text = limit.trimmingCharacters(in: .whitespaces)
        guard !text.isEmpty else { return 0 }
        guard let amount = AmountParser.parse(text), amount >= 0 else { return nil }
        return amount
    }
}

/// A card's statement and due days on one grid: two chips choose which day
/// it sets, the statement day first, then straight on to the due day.
struct CardDaysPicker: View {
    @Binding var draft: CardDraft
    @State private var editingDue = false
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        let chips = AnyLayout.rowOrColumn(typeSize.isAccessibilitySize, spacing: Space.s8) // one line each
        VStack(alignment: .leading, spacing: Space.s16) {
            chips {
                dayChip(draft.statementDay.map { Text("Statement day \($0)") } ?? Text("Statement day"), due: false)
                dayChip(draft.dueDay.map { Text("Due day \($0)") } ?? Text("Due day"), due: true)
            }
            DayGrid(selection: Binding(get: { editingDue ? draft.dueDay : draft.statementDay }, set: pick))
            if let statement = draft.statementDay, let due = draft.dueDay, due <= statement {
                // How the cycle rolls over (`cardCycleAndDue`).
                Text("Due the month after the statement.").font(.footnote).foregroundStyle(Color.inkSecondary)
            }
        }
    }

    private func dayChip(_ title: Text, due: Bool) -> some View {
        Button { editingDue = due } label: { title }
            .buttonStyle(.chip(selected: editingDue == due))
    }

    private func pick(_ day: Int?) {
        if editingDue {
            draft.dueDay = day
        } else {
            draft.statementDay = day
            if draft.dueDay == nil { editingDue = true }
        }
    }
}

struct CardForm: View {
    @Environment(\.modelContext) private var ctx
    @Environment(\.dismiss) private var dismiss
    @Query(sort: Settings.oldestFirst) private var settingsRow: [Settings]

    private let card: CreditCard?
    private let onDelete: () -> Void
    @State private var draft = CardDraft()
    @State private var confirmDelete = false
    @State private var saveFailed = false
    @FocusState private var typing: Field?

    private enum Field { case name, limit }

    /// A new card, or `card` to edit; `onDelete` runs after it's deleted.
    init(editing card: CreditCard? = nil, onDelete: @escaping () -> Void = {}) {
        self.card = card
        self.onDelete = onDelete
        guard let card else { return }
        _draft = State(initialValue: CardDraft(name: card.name, statementDay: card.statementDay, dueDay: card.dueDay,
                                               limit: card.cycleLimit > 0 ? AmountParser.editString(card.cycleLimit) : "",
                                               color: card.color))
    }

    private var currencyCode: String { settingsRow.first?.currencyCode ?? Settings.defaultCurrencyCode }
    private var canSave: Bool { draft.isComplete && draft.enteredLimit != nil }

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader(card == nil ? "New card" : "Edit card", onClose: { dismiss() }) {
                IconButton(card == nil ? "Add card" : "Save changes", systemImage: "checkmark", prominent: true, action: save)
                    .disabled(!canSave)
            }
            .padding(.horizontal, Space.margin)
            ScrollView {
                VStack(spacing: Space.s20) {
                    CardChip(color: draft.color, width: 88)
                        .padding(.top, Space.s8)
                    TextField("Card name", text: $draft.name)
                        .multilineTextAlignment(.center)
                        .focused($typing, equals: .name)
                        .fieldStyle()
                    CardDaysPicker(draft: $draft)
                    limitSection
                    colourSection
                    if card != nil { deleteButton }
                }
                .padding(.horizontal, Space.margin)
                .padding(.bottom, Space.s24)
            }
            .scrollDismissesKeyboard(.interactively)
        }
        .padding(.top, Space.s16)
        .presentationBackground(Color.canvas)
        .interactiveDismissDisabled(typing != nil)
        .toolbar {
            ToolbarItemGroup(placement: .keyboard) { // the decimal pad has no return key
                Spacer()
                Button("Done") { typing = nil }
            }
        }
        // An action sheet, as the expense form confirms a delete.
        .confirmationDialog(Text("Delete this card?"), isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("Delete Card", role: .destructive, action: delete)
            Button("Cancel", role: .cancel) {}
        } message: {
            Text("Its expenses stay, marked as cash. Its payments and payoff plan go with it.")
        }
        .alert("Couldn't Save Card", isPresented: $saveFailed) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your changes weren't saved. Make sure your iPhone has free storage, then try again.")
        }
    }

    private var limitSection: some View {
        VStack(alignment: .leading, spacing: Space.s8) {
            Text("Spending limit (optional)")
                .font(.smallLabel)
                .foregroundStyle(Color.inkSecondary)
                .accessibilityHidden(true) // the field reads it
            HStack(alignment: .firstTextBaseline, spacing: Space.s4) {
                Text(verbatim: CurrencyUtil.symbol(for: currencyCode))
                    .foregroundStyle(Color.inkTertiary)
                    .accessibilityHidden(true)
                TextField(text: $draft.limit, prompt: Text(verbatim: AmountEntry.glyphs().digits[0])) {
                    Text("Spending limit (optional)")
                }
                .keyboardType(.decimalPad)
                .focused($typing, equals: .limit)
                .numberFieldAlignment()
            }
            .font(.amount(.body))
            .fieldStyle()
            Text("How much you want to spend on it in each statement.")
                .font(.footnote)
                .foregroundStyle(Color.inkSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var colourSection: some View {
        VStack(alignment: .leading, spacing: Space.s8) {
            Text("Colour")
                .font(.smallLabel)
                .foregroundStyle(Color.inkSecondary)
                .accessibilityAddTraits(.isHeader)
            LazyVGrid(columns: Array(repeating: GridItem(.flexible(), spacing: Space.s8), count: 4), spacing: Space.s8) {
                ForEach(CardColor.allCases) { option in
                    let picked = option == draft.color
                    Button { draft.color = option } label: {
                        CardChip(color: option, width: 52)
                            .padding(Space.s4)
                            .overlay(RoundedRectangle(cornerRadius: 11, style: .continuous)
                                .strokeBorder(picked ? Color.ink : .clear, lineWidth: 2))
                            .frame(maxWidth: .infinity, minHeight: Space.touchTarget)
                            .contentShape(.rect)
                    }
                    .buttonStyle(.pressable)
                    .accessibilityLabel(option.name)
                    .accessibilityAddTraits(picked ? .isSelected : [])
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .sensoryFeedback(.selection, trigger: draft.color)
    }

    private var deleteButton: some View {
        Button { confirmDelete = true } label: {
            Text("Delete card")
                .font(.headline)
                .foregroundStyle(.coralText)
                .frame(maxWidth: .infinity, minHeight: Space.touchTarget)
                .contentShape(.rect)
        }
        .buttonStyle(.pressable)
        .padding(.vertical, Space.s8)
    }

    private func save() {
        guard canSave, let statement = draft.statementDay, let due = draft.dueDay, let limit = draft.enteredLimit else { return }
        let target = card ?? CreditCard(name: draft.trimmedName)
        if card == nil { ctx.insert(target) }
        let undo = card.map(Self.restorer)
        (target.name, target.cycleLimit, target.statementDay, target.dueDay) = (draft.trimmedName, limit, statement, due)
        target.color = draft.color
        do {
            try ctx.save()
            WidgetRefresh.reloadAll()
            // Card alerts (5.4) need permission: asked here, where the reason is plain.
            if card == nil {
                NotificationScheduler.requestAuthorizationIfNeeded(onDenied: nil, then: NotificationScheduler.requestReschedule)
            }
            dismiss()
        } catch {
            undo?() // rollback alone doesn't redraw views that showed the unsaved values
            ctx.rollback()
            saveFailed = true
        }
    }

    private static func restorer(_ c: CreditCard) -> () -> Void {
        let (name, limit, statement, due, color) = (c.name, c.cycleLimit, c.statementDay, c.dueDay, c.colorRaw)
        return { (c.name, c.cycleLimit, c.statementDay, c.dueDay, c.colorRaw) = (name, limit, statement, due, color) }
    }

    /// Its expenses move to cash first: the delete only clears their link, which
    /// would leave them paid by a card that isn't there.
    private func delete() {
        guard let card else { return }
        for expense in card.expenses ?? [] {
            expense.card = nil
            if expense.payment == .card { expense.method = .cash }
        }
        ctx.delete(card)
        do {
            try ctx.save()
            WidgetRefresh.reloadAll()
            onDelete()
            dismiss()
        } catch {
            ctx.rollback()
            saveFailed = true
        }
    }
}

extension CardColor {
    /// Spoken name of the colour.
    var name: String {
        switch self {
        case .silver: String(localized: "Silver", comment: "Card colour")
        case .gold: String(localized: "Gold", comment: "Card colour")
        case .graphite: String(localized: "Graphite", comment: "Card colour")
        case .royalBlue: String(localized: "Royal blue", comment: "Card colour")
        case .deepPurple: String(localized: "Deep purple", comment: "Card colour")
        case .midnightBlue: String(localized: "Midnight blue", comment: "Card colour")
        case .roseGold: String(localized: "Rose gold", comment: "Card colour")
        case .platinum: String(localized: "Platinum", comment: "Card colour")
        }
    }
}

#Preview {
    CardForm(editing: CreditCard(name: "Faysal", cycleLimit: 28000, statementDay: 12, dueDay: 25, color: .roseGold))
}
