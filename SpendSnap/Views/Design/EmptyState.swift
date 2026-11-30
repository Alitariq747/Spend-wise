import SwiftUI

/// One symbol, one sentence, one button (Appendix D). Built on the system's
/// `ContentUnavailableView`, the HIG pattern for a screen with nothing to show.
/// The symbol is decorative, so VoiceOver reads the sentence, then the button.
struct EmptyState: View {
    let sentence: LocalizedStringKey
    let systemImage: String
    let actionTitle: LocalizedStringKey
    let action: () -> Void

    init(_ sentence: LocalizedStringKey, systemImage: String,
         actionTitle: LocalizedStringKey, action: @escaping () -> Void) {
        self.sentence = sentence
        self.systemImage = systemImage
        self.actionTitle = actionTitle
        self.action = action
    }

    var body: some View {
        ContentUnavailableView {
            Image(systemName: systemImage)
                .font(.largeTitle)
                .foregroundStyle(Color.inkTertiary)
                .accessibilityHidden(true)
        } description: {
            Text(sentence)
                .font(.body)
                .foregroundStyle(Color.inkSecondary)
        } actions: {
            // As wide as its title; full width (and wrapping) when that doesn't fit,
            // e.g. a German title at the largest text size.
            ViewThatFits(in: .horizontal) {
                button.fixedSize(horizontal: true, vertical: false)
                button
            }
        }
    }

    private var button: some View {
        Button(action: action) { Text(actionTitle) }
            .buttonStyle(.primary)
    }
}
