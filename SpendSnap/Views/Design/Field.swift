import SwiftUI

/// A text field's box (Appendix D: fields are `sunken`): the control radius,
/// ink text, at least 52 points tall and taller at large text sizes. The
/// category sheets use it (10.1); the card and budget sheets can too.
private struct FieldStyle: ViewModifier {
    func body(content: Content) -> some View {
        content
            .foregroundStyle(Color.ink)
            .padding(.horizontal, Space.s16)
            .padding(.vertical, Space.s12)
            .frame(minHeight: 52)
            .background(Color.sunken, in: .controlRect)
    }
}

/// A field that holds only digits keeps them at the leading edge, beside the
/// symbol: in Arabic a digits-only field put them at the far left, whatever
/// its alignment (11.3), so it is laid out left to right and aligned right.
private struct NumberFieldAlignment: ViewModifier {
    @Environment(\.layoutDirection) private var direction

    func body(content: Content) -> some View {
        content
            .multilineTextAlignment(direction == .rightToLeft ? .trailing : .leading)
            .environment(\.layoutDirection, .leftToRight)
    }
}

extension View {
    func fieldStyle() -> some View { modifier(FieldStyle()) }
    func numberFieldAlignment() -> some View { modifier(NumberFieldAlignment()) }
}
