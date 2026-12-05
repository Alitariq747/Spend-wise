//
//  GoalDetailSheet.swift
//  SpendSnap
//
//  A savings goal (7.4): how far along it is, what's still needed and what to
//  save each month (`GoalPlan`), adding and withdrawing, and every amount put
//  in or taken out. Free: Pro only limits creating goals (D24).
//

import SwiftUI
import SwiftData

struct GoalDetailSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.modelContext) private var ctx
    @Query(sort: Settings.oldestFirst) private var settingsRow: [Settings]
    @Environment(\.dynamicTypeSize) private var typeSize

    let goal: SavingsGoal

    @State private var moving: GoalMoneySheet.Direction?
    @State private var editing = false
    @State private var removing: GoalContribution?
    @State private var failed = false

    private var code: String { settingsRow.first?.currencyCode ?? Settings.defaultCurrencyCode }

    var body: some View {
        // Deleted here or on another device: draw nothing while the sheet closes.
        if goal.isDeleted || goal.modelContext == nil {
            Color.canvas.ignoresSafeArea()
        } else {
            content
        }
    }

    private var content: some View {
        let saved = goal.savedAmount
        let plan = GoalPlan.plan(target: goal.targetAmount, saved: saved, date: goal.targetDate,
                                 calendar: MonthUtil.gregorian)
        return VStack(spacing: Space.s16) {
            SheetHeader(verbatim: goal.name, onClose: { dismiss() }) {
                IconButton("Edit goal", systemImage: "pencil") { editing = true }
            }
            .padding(.horizontal, Space.margin)
            ScrollView {
                VStack(alignment: .leading, spacing: Space.s20) {
                    summary(saved: saved, plan: plan)
                    actions(saved: saved)
                    history
                }
                .padding(.horizontal, Space.margin)
                .padding(.bottom, Space.s20)
            }
        }
        .padding(.top, Space.s16)
        .presentationBackground(Color.canvas)
        .sheet(item: $moving) { GoalMoneySheet(goal: goal, direction: $0, code: code) }
        .sheet(isPresented: $editing) { GoalForm(editing: goal, onDelete: { dismiss() }) }
        .confirmationDialog(Text("Delete this entry?"), isPresented: Binding(get: { removing != nil }, set: { if !$0 { removing = nil } }),
                            titleVisibility: .visible, presenting: removing) { entry in
            Button("Delete", role: .destructive) { remove(entry) }
            Button("Cancel", role: .cancel) {}
        } message: { entry in
            let amount = Money.format(abs(entry.amount), code: code), day = entry.date.formatted(date: .abbreviated, time: .omitted)
            entry.amount < 0 ? Text("\(amount) withdrawn on \(day).") : Text("\(amount) added on \(day).")
        }
        .alert("Couldn't Delete", isPresented: $failed) {
            Button("OK", role: .cancel) {}
        } message: {
            Text("Your changes weren't saved. Make sure your iPhone has free storage, then try again.")
        }
    }

    private func summary(saved: Decimal, plan: GoalPlan) -> some View {
        let fraction = goal.targetAmount > 0 ? NSDecimalNumber(decimal: saved / goal.targetAmount).doubleValue : 0
        return VStack(alignment: .leading, spacing: Space.s12) {
            CategorySymbol(systemImage: goal.displaySymbol, tone: goal.displayTone.pair, size: 56)
            VStack(alignment: .leading, spacing: 2) {
                MoneyText(saved, code: code, style: .title)
                    .foregroundStyle(Color.ink)
                Text("saved of \(Money.format(goal.targetAmount, code: code))")
                    .font(.subheadline)
                    .foregroundStyle(Color.inkSecondary)
            }
            .accessibilityElement(children: .combine)
            ProgressBar(fraction: fraction, insideSurface: true, tint: goal.displayTone.pair.ink)
                .accessibilityLabel("Progress")
            planText(plan)
                .font(.subheadline)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceStyle()
    }

    private func planText(_ plan: GoalPlan) -> some View {
        let left = Money.format(plan.remaining, code: code)
        let by = goal.targetDate?.formatted(.dateTime.month(.abbreviated).year()) ?? ""
        return Group {
            switch plan.state {
            case .reached: Text("Goal reached").foregroundStyle(Color.juniper).fontWeight(.semibold)
            case .noDate: Text("\(left) to go")
            case .past: Text("\(left) to go. The date you set has passed.")
            case .monthly(_, 1): Text("\(left) to go. Save it by \(by).")
            case .monthly(let perMonth, _):
                Text("\(left) to go. Save \(Money.format(perMonth, code: code)) a month to reach it by \(by).")
            }
        }
        .foregroundStyle(Color.ink)
    }

    private func actions(saved: Decimal) -> some View {
        ViewThatFits(in: .horizontal) {
            HStack(spacing: Space.s8) { addButton; withdrawButton(saved: saved) }
            VStack(spacing: Space.s8) { addButton; withdrawButton(saved: saved) }
        }
    }

    private var addButton: some View {
        Button("Add money") { moving = .add }.buttonStyle(.primary)
    }

    private func withdrawButton(saved: Decimal) -> some View {
        Button("Withdraw") { moving = .withdraw }
            .buttonStyle(.secondary)
            .disabled(saved <= 0)
    }

    /// Newest first. A wrong entry is deleted, never edited, so each stays one record.
    @ViewBuilder private var history: some View {
        let entries = (goal.contributions ?? []).sorted { $0.date > $1.date }
        if !entries.isEmpty {
            VStack(alignment: .leading, spacing: Space.s8) {
                SectionHeader(title: "Money in and out")
                VStack(spacing: 0) {
                    ForEach(entries) { entry in
                        if entry.persistentModelID != entries.first?.persistentModelID { SettingsDivider() }
                        row(entry)
                    }
                }
                .surfaceStyle(padding: 0)
            }
        }
    }

    /// The amount goes under its label at accessibility sizes.
    private func row(_ entry: GoalContribution) -> some View {
        let layout = AnyLayout.rowOrColumn(typeSize.isAccessibilitySize, spacing: Space.s4)
        return layout {
            VStack(alignment: .leading, spacing: 2) {
                entry.amount < 0 ? Text("Withdrawn") : Text("Added")
                Text(entry.date.formatted(date: .abbreviated, time: .omitted))
                    .font(.footnote)
                    .foregroundStyle(Color.inkSecondary)
            }
            if !typeSize.isAccessibilitySize { Spacer(minLength: 0) }
            Text(verbatim: entry.amount < 0 ? Money.format(entry.amount, code: code) : Money.signed(entry.amount, code: code))
                .font(.amount(.body))
                .foregroundStyle(entry.amount < 0 ? Color.ink : .juniper)
        }
        .foregroundStyle(Color.ink)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, Space.s16)
        .padding(.vertical, Space.s12)
        .contentShape(.rect)
        .accessibilityElement(children: .combine)
        .contextMenu {
            Button("Delete", systemImage: "trash", role: .destructive) { removing = entry }
        }
        .accessibilityAction(named: "Delete") { removing = entry }
    }

    private func remove(_ entry: GoalContribution) {
        ctx.delete(entry)
        do {
            try ctx.save()
            WidgetRefresh.reloadAll()
        } catch {
            ctx.rollback()
            failed = true
        }
    }
}
