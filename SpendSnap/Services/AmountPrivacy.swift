import Foundation
import Observation

/// Hide amounts (7.2a, D42), per device. Every amount on screen goes through
/// `Money.format`, which asks `hidden` through `Money.isHidden`. A view that
/// reads an `@Observable` value while drawing is redrawn when it changes, so
/// every screen follows the eye button on Home without watching it itself.
@Observable
final class AmountPrivacy {
    static let shared = AmountPrivacy()
    static let storageKey = "amountsHidden"

    var hidden = UserDefaults.standard.bool(forKey: AmountPrivacy.storageKey) {
        didSet { UserDefaults.standard.set(hidden, forKey: Self.storageKey) }
    }

    /// Connects `Money.format` at launch. The widgets never call it, so they
    /// always show amounts.
    static func connect() {
        Money.isHidden = { shared.hidden }
    }
}
