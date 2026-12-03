//
//  RecurringEntryReconciler.swift
//  SpendSnap
//

import SwiftUI
import SwiftData

/// Leaves one entry per `recurrenceKey` (5.9).
///
/// Two devices offline on a bill's due day each log it, and sync then brings
/// both copies to both. This keeps the copy `RecurringDuplicates.keeper`
/// picks and deletes the rest. Every device picks the same one, so two
/// devices cleaning up at once never delete both. Runs at launch and on every
/// foreground before the bills are logged, and whenever `RecurringDuplicateWatch`
/// sees generated entries arrive.
enum RecurringEntryReconciler {

    @MainActor
    static func reconcile(in ctx: ModelContext) {
        let expenses = (try? ctx.fetch(FetchDescriptor<Expense>(predicate: #Predicate { $0.recurrenceKey != "" }))) ?? []
        let income = (try? ctx.fetch(FetchDescriptor<Income>(predicate: #Predicate { $0.recurrenceKey != "" }))) ?? []
        let deleted = removeExtras(expenses, key: \.recurrenceKey, in: ctx) {
            .init(createdAt: $0.createdAt, editedAt: $0.editedAt, id: $0.id.uuidString)
        } + removeExtras(income, key: \.recurrenceKey, in: ctx) {
            .init(createdAt: $0.createdAt, editedAt: $0.editedAt, id: "")
        }
        guard deleted > 0 else { return }
        do {
            try ctx.save()
            WidgetRefresh.reloadAll() // Home, History and Insights refetch before drawing a deleted row
        } catch {
            ctx.rollback() // tried again on the next foreground or sync
            #if DEBUG
            print("RecurringEntryReconciler save failed: \(error)")
            #endif
        }
    }

    private static func removeExtras<Row: PersistentModel>(_ rows: [Row], key: KeyPath<Row, String>, in ctx: ModelContext,
                                                           copy: (Row) -> RecurringDuplicates.Copy) -> Int {
        var deleted = 0
        for group in Dictionary(grouping: rows, by: { $0[keyPath: key] }).values where group.count > 1 {
            guard let keep = RecurringDuplicates.keeper(group.map(copy)) else { continue }
            for (index, row) in group.enumerated() where index != keep {
                ctx.delete(row)
                deleted += 1
            }
        }
        return deleted
    }
}

/// Runs the cleanup when generated entries arrive mid-session, as a sync
/// delivers them. Draws nothing, and is its own view so only it redraws as
/// entries change. Watches generated entries only, never every expense.
struct RecurringDuplicateWatch: View {
    @Environment(\.modelContext) private var ctx
    @Query(filter: #Predicate<Expense> { $0.recurrenceKey != "" }) private var expenses: [Expense]
    @Query(filter: #Predicate<Income> { $0.recurrenceKey != "" }) private var income: [Income]

    var body: some View {
        Color.clear
            .frame(width: 0, height: 0)
            .accessibilityHidden(true)
            .onChange(of: expenses.count + income.count) { old, new in
                if new > old { RecurringEntryReconciler.reconcile(in: ctx) }
            }
    }
}
