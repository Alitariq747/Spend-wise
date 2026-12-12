//
//  FollowsCurrentMonth.swift
//  SpendSnap
//

import SwiftUI

extension View {
    /// Keeps a screen that shows the current month on the current month (12.0c).
    ///
    /// iOS can keep the app in memory for days, so a month set once goes stale
    /// on the 1st, and + then adds to last month. On a new day, a screen that
    /// was on the current month moves to the new one; a past month the user
    /// chose stays. `holding` while a sheet or pushed screen works on the shown
    /// month (the budget sheet saves to it): the move waits until it closes.
    func followsCurrentMonth(_ month: Binding<Date>, holding: Bool = false) -> some View {
        modifier(FollowsCurrentMonth(month: month, holding: holding))
    }
}

private struct FollowsCurrentMonth: ViewModifier {
    @Binding var month: Date
    let holding: Bool
    /// The day the screen last caught up with.
    @State private var seen = Date()
    @Environment(\.scenePhase) private var scenePhase

    func body(content: Content) -> some View {
        content
            .onAppear(perform: catchUp) // a tab first opened days after launch
            .onChange(of: scenePhase) { _, phase in if phase == .active { catchUp() } }
            .onChange(of: holding) { if !holding { catchUp() } }
            // Midnight with the app open.
            .onReceive(NotificationCenter.default.publisher(for: .NSCalendarDayChanged).receive(on: RunLoop.main)) { _ in catchUp() }
    }

    private func catchUp() {
        let now = Date()
        guard !holding, !MonthUtil.gregorian.isDate(seen, inSameDayAs: now) else { return }
        if MonthUtil.monthKey(month) == MonthUtil.monthKey(seen) { month = now }
        seen = now
    }
}
