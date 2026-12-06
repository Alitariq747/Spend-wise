import SwiftUI

/// A category sheet's budget without Pro (6.2b, D45): the budget the category
/// already has, if any, and a button to the paywall. Setting or changing a
/// category budget is Pro; one set before keeps showing and counting.
struct CategoryBudgetProRow: View {
    /// "Rs5,000 every month", or nil when the category has no budget.
    let current: Text?
    let onUpgrade: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: Space.s8) {
            Text("Budget")
                .font(.smallLabel)
                .foregroundStyle(Color.inkSecondary)
                .accessibilityAddTraits(.isHeader)
            if let current {
                current
                    .font(.subheadline)
                    .foregroundStyle(Color.inkSecondary)
                Button("Change budget with Pro", action: onUpgrade)
                    .buttonStyle(.secondary)
            } else {
                Button("Set a budget with Pro", action: onUpgrade)
                    .buttonStyle(.secondary)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
