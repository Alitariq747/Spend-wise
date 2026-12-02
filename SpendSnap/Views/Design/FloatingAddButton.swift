import SwiftUI

extension EnvironmentValues {
    /// Starts adding an expense in the given month: the Pro gate, the
    /// add-a-category prompt, then the form in a sheet. `RootTabView` provides it.
    @Entry var addExpense: (Date) -> Void = { _ in }
}

/// The one + (D29, D39): a 56-point ink circle, bottom-trailing above the tab
/// bar on Home and History. It opens the form on Expense; income is a switch
/// in the form (D43), so the everyday case stays one tap.
struct FloatingAddButton: View {
    /// The month the screen shows; the new expense's date stays inside it.
    let month: Date

    @Environment(\.addExpense) private var addExpense
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        Button { addExpense(month) } label: {
            Label("Add expense or income", systemImage: "plus")
                .labelStyle(.iconOnly)
                .font(.system(size: 24, weight: .semibold))
                .foregroundStyle(Color.canvas)
                .frame(width: 56, height: 56)
                .background(Color.ink, in: Circle())
                .shadow(color: scheme == .dark ? .black.opacity(0.5) : Color.ink.opacity(0.22),
                        radius: 12, y: 8)
                .contentShape(Circle())
        }
        .buttonStyle(.pressable)
        .accessibilityShowsLargeContentViewer()
        .padding(.trailing, Space.margin)
        .padding(.bottom, Space.s16)
    }
}

extension View {
    /// Room under the last row so the + never covers it.
    func clearsFloatingAddButton() -> some View {
        contentMargins(.bottom, 56 + Space.s16 + Space.s8, for: .scrollContent)
    }
}
