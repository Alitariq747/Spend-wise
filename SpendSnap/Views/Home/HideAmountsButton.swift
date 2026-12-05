import SwiftUI

/// The eye beside Settings on Home (7.2a, D42): hides every amount in the app
/// on this device. VoiceOver reads it as a toggle, "Hide amounts", on or off.
struct HideAmountsButton: View {
    private var privacy = AmountPrivacy.shared

    var body: some View {
        IconButton("Hide amounts", systemImage: privacy.hidden ? "eye.slash" : "eye") {
            withAnimation(.easeInOut(duration: 0.2)) { privacy.hidden.toggle() }
        }
        .accessibilityAddTraits(.isToggle)
        .accessibilityValue(privacy.hidden ? Text("On") : Text("Off"))
    }
}
