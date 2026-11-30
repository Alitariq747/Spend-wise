import SwiftUI

/// A pill: the date and card in the expense form, filters. A `sunken` capsule
/// drawn 40 tall (the canvas) inside a 44-point hit area (the HIG minimum).
/// Selected is ink with canvas text, like `.primary`, and VoiceOver says
/// "Selected". One line; at large text sizes it grows taller.
struct ChipButtonStyle: ButtonStyle {
    var selected = false
    @Environment(\.isEnabled) private var isEnabled

    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.subheadline)
            .lineLimit(1)
            .foregroundStyle(selected ? Color.canvas : .ink)
            .padding(.horizontal, 14)
            .padding(.vertical, Space.s8)
            .frame(minHeight: 40)
            .background(selected ? Color.ink : .sunken, in: Capsule())
            .padding(.vertical, 2)
            .contentShape(Rectangle())
            .opacity(isEnabled ? 1 : 0.4)
            .modifier(PressEffect(isPressed: configuration.isPressed))
            .accessibilityAddTraits(selected ? .isSelected : [])
    }
}

extension ButtonStyle where Self == ChipButtonStyle {
    static var chip: ChipButtonStyle { .init() }
    static func chip(selected: Bool) -> ChipButtonStyle { .init(selected: selected) }
}
