//
//  CategoryReconciler.swift
//  SpendSnap
//

import SwiftUI
import SwiftData

extension Notification.Name {
    /// Posted before merged categories are deleted, with a
    /// `[PersistentIdentifier: CategoryEntity]` (merged row → kept row) as its object.
    static let spendWiseDidMergeCategories = Notification.Name("spendWiseDidMergeCategories")
}

/// Merges duplicate categories (6.5) as `CategoryDuplicates.plan` says.
///
/// Everything on a merged row moves to the kept row before the merged row is
/// deleted: its budgets would cascade, and its expenses would be left without one. Runs at launch
/// and on every foreground, after `IdentityBackfill`, and whenever
/// `CategoryDuplicateWatch` sees categories arrive.
enum CategoryReconciler {

    @MainActor
    static func reconcile(in ctx: ModelContext) {
        guard let all = try? ctx.fetch(FetchDescriptor<CategoryEntity>()), all.count > 1 else { return }
        let plan = CategoryDuplicates.plan(all.map {
            .init(systemKey: $0.systemKey, name: $0.name, id: $0.stableID?.uuidString)
        })
        guard !plan.mergeInto.isEmpty else { return }

        for (index, key) in plan.adopt { adopt(all[index], key: key) }
        var merged: [PersistentIdentifier: CategoryEntity] = [:]
        for (from, to) in plan.mergeInto {
            move(all[from], into: all[to])
            merged[all[from].persistentModelID] = all[to]
        }
        // Views holding a merged row switch to the kept one before it's deleted.
        NotificationCenter.default.post(name: .spendWiseDidMergeCategories, object: merged)
        for from in plan.mergeInto.keys { ctx.delete(all[from]) }

        do {
            try ctx.save()
            WidgetRefresh.reloadAll() // Home, History and Insights refetch
        } catch {
            ctx.rollback() // tried again on the next foreground or sync
            #if DEBUG
            print("CategoryReconciler save failed: \(error)")
            #endif
        }
    }

    /// The user's row takes a key, keeping the look it shows now: with a key,
    /// an unset symbol would fall to the seeded default's instead of its emoji's.
    private static func adopt(_ row: CategoryEntity, key: String) {
        if row.symbolName == nil { row.symbolName = row.displaySymbol }
        if row.toneRaw == nil { row.toneRaw = row.displayTone.rawValue }
        row.systemKey = key
    }

    /// The kept row keeps its name and look, and takes the every-month budget only if it has none.
    private static func move(_ from: CategoryEntity, into to: CategoryEntity) {
        for expense in from.expenses ?? [] { expense.category = to }
        for budget in from.monthlyBudgets ?? [] { budget.category = to }
        for rule in from.recurringRules ?? [] { rule.category = to }
        if to.monthlyBudget == 0 { to.monthlyBudget = from.monthlyBudget }
        if from.isSystemOther { to.isSystemOther = true }
    }
}

/// Runs the merge when categories arrive mid-session, as a sync delivers them
/// (a second device right after onboarding). Draws nothing.
struct CategoryDuplicateWatch: View {
    @Environment(\.modelContext) private var ctx
    @Query private var categories: [CategoryEntity]

    var body: some View {
        Color.clear
            .frame(width: 0, height: 0)
            .accessibilityHidden(true)
            .onChange(of: categories.count) { old, new in
                if new > old { CategoryReconciler.reconcile(in: ctx) }
            }
    }
}

extension View {
    /// Swaps a held category for the row it was merged into, so a form or
    /// sheet never saves against, or draws, a deleted category.
    func followsCategoryMerge(_ category: Binding<CategoryEntity?>) -> some View {
        onReceive(NotificationCenter.default.publisher(for: .spendWiseDidMergeCategories)) { note in
            guard let id = category.wrappedValue?.persistentModelID,
                  let kept = (note.object as? [PersistentIdentifier: CategoryEntity])?[id] else { return }
            category.wrappedValue = kept
        }
    }
}
