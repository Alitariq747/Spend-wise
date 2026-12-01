import SwiftUI

// Buttons for D38. Everything pressable shrinks to 97% while held
// (Appendix D, motion); Reduce Motion swaps the shrink for a slight fade.

struct PressEffect: ViewModifier {
    let isPressed: Bool
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .scaleEffect(isPressed && !reduceMotion ? 0.97 : 1)
            .opacity(isPressed && reduceMotion ? 0.7 : 1)
            .animation(reduceMotion ? .easeOut(duration: 0.15) : .spring(duration: 0.35, bounce: 0.15),
                       value: isPressed)
    }
}

/// Rows, cards and tiles: no chrome, just the press.
struct PressableButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label.modifier(PressEffect(isPressed: configuration.isPressed))
    }
}

/// A full-width filled button. `.primary` is the main action on a screen
/// (ink fill); `.secondary` is a quieter one beside or below it (sunken fill).
struct FilledButtonStyle: ButtonStyle {
    let fill: Color
    let text: Color
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.headline)
            .foregroundStyle(text)
            .padding(.horizontal, Space.s16)
            .frame(maxWidth: .infinity, minHeight: 54)
            .background(fill, in: .controlRect)
            .opacity(isEnabled ? 1 : 0.4)
            .modifier(PressEffect(isPressed: configuration.isPressed))
    }
}

extension ButtonStyle where Self == FilledButtonStyle {
    static var primary: FilledButtonStyle { .init(fill: .ink, text: .canvas) }
    static var secondary: FilledButtonStyle { .init(fill: .sunken, text: .ink) }
}

extension ButtonStyle where Self == PressableButtonStyle {
    static var pressable: PressableButtonStyle { .init() }
}

/// A round icon-only button. The title is required: VoiceOver speaks it, and
/// the large content viewer shows it, so no icon button goes unlabelled.
/// `prominent` is a sheet's confirm action (the checkmark opposite Close):
/// Juniper with the icon in canvas, dimmed while disabled.
struct IconButton: View {
    let title: LocalizedStringKey
    let systemImage: String
    var prominent = false
    let action: () -> Void
    @Environment(\.isEnabled) private var isEnabled

    init(_ title: LocalizedStringKey, systemImage: String, prominent: Bool = false,
         action: @escaping () -> Void) {
        self.title = title
        self.systemImage = systemImage
        self.prominent = prominent
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Label(title, systemImage: systemImage)
                .labelStyle(.iconOnly)
                .font(.system(size: 16, weight: .bold))
                .foregroundStyle(prominent ? Color.canvas : .ink)
                .frame(width: Space.touchTarget, height: Space.touchTarget)
                .background(prominent ? Color.juniper : .sunken, in: Circle())
                .opacity(isEnabled ? 1 : 0.4)
                .contentShape(Circle())
        }
        .buttonStyle(.pressable)
        .accessibilityShowsLargeContentViewer()
        // SwiftUI marks a `checkmark` symbol as selected; an icon button is an action, never a state.
        .accessibilityRemoveTraits(.isSelected)
    }
}
