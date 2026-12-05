import SwiftUI
import LocalAuthentication

/// The Face ID lock (7.1, D16): Face ID or Touch ID, falling back to the
/// device passcode. Stored per device, never in the synced `Settings` row, so
/// one phone's lock doesn't lock another.
///
/// It locks at launch and when the app goes to the background, and covers the
/// app there, so the app switcher's picture shows the lock. It never covers
/// on inactive: that would flash behind every system sheet. It asks by itself
/// only after a launch or a return from the background, so cancelling never
/// brings the prompt straight back; then only the Unlock button asks.
@MainActor
final class AppLock: ObservableObject {
    static let enabledKey = "appLock.enabled"

    static var isEnabled: Bool {
        get { UserDefaults.standard.bool(forKey: enabledKey) }
        set { UserDefaults.standard.set(newValue, forKey: enabledKey) }
    }

    @Published private(set) var isLocked: Bool
    /// After a cancelled or failed check: the lock screen shows Unlock.
    @Published private(set) var showsRetry = false
    private var promptOnActive: Bool
    private var checking = false
    private let window = LockWindow()
    private var observers: [NSObjectProtocol] = []

    init() {
        isLocked = Self.isEnabled
        promptOnActive = Self.isEnabled
        // UIKit's own notifications, not `scenePhase`: they arrive inside the
        // background callback, before iOS takes the app switcher's picture.
        let center = NotificationCenter.default
        observers = [
            center.addObserver(forName: UIScene.didEnterBackgroundNotification, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.didEnterBackground() }
            },
            center.addObserver(forName: UIScene.didActivateNotification, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.didActivate() }
            }
        ]
    }

    private func didEnterBackground() {
        guard Self.isEnabled else { return }
        isLocked = true
        showsRetry = false
        promptOnActive = true
        window.show(self)
    }

    private func didActivate() {
        guard isLocked else { return }
        window.show(self) // at launch too: a widget link can open a sheet over the root view
        if promptOnActive { unlock() }
    }

    func unlock() {
        guard isLocked, !checking else { return }
        promptOnActive = false
        // No passcode any more: nothing to check against, so the lock goes.
        guard Method.current != .none else {
            Self.isEnabled = false
            open()
            return
        }
        checking = true
        showsRetry = false
        Task {
            let passed = await Self.authenticate(reason: String(localized: "Unlock to see your spending.", comment: "Shown with Touch ID and the passcode when unlocking the app."))
            checking = false
            if passed { open() } else { showsRetry = true }
        }
    }

    /// One check, for unlocking and for turning the lock on (7.2). The reason
    /// shows with Touch ID and the passcode; Face ID uses the Info.plist text.
    static func authenticate(reason: String) async -> Bool {
        (try? await LAContext().evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason)) ?? false
    }

    /// What the lock checks with on this device (7.2): it names the switch in
    /// Settings, and `.none` means there's no passcode to check against.
    enum Method {
        case faceID, touchID, passcode, none

        static var current: Method {
            let context = LAContext()
            var error: NSError?
            guard context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) else {
                return (error as? LAError)?.code == .passcodeNotSet ? .none : .passcode
            }
            // Biometrics count only when enrolled and allowed for this app.
            guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil) else { return .passcode }
            switch context.biometryType {
            case .faceID: return .faceID
            case .touchID: return .touchID
            default: return .passcode
            }
        }
    }

    private func open() {
        withAnimation(.easeOut(duration: 0.2)) { isLocked = false }
        window.hide()
    }
}

/// A window above every other, sheets, alerts and menus included, showing
/// `LockScreen`. An overlay on the root view would sit under an open sheet.
@MainActor
private final class LockWindow {
    private var window: UIWindow?
    private weak var previousKey: UIWindow?

    func show(_ lock: AppLock) {
        guard window == nil,
              let scene = UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }).first
        else { return }
        let main = scene.windows.first { $0.isKeyWindow } ?? scene.windows.first
        main?.endEditing(true) // the keyboard sits above every app window
        previousKey = main
        let cover = UIWindow(windowScene: scene)
        cover.windowLevel = .alert + 1
        // The app's own appearance setting, not only the system's.
        cover.overrideUserInterfaceStyle = main?.rootViewController?.traitCollection.userInterfaceStyle ?? .unspecified
        cover.rootViewController = UIHostingController(rootView: LockScreen().environmentObject(lock))
        cover.makeKeyAndVisible()
        window = cover
    }

    func hide() {
        guard let cover = window else { return }
        window = nil
        previousKey?.makeKey()
        UIView.animate(withDuration: 0.2, animations: { cover.alpha = 0 }) { _ in cover.isHidden = true }
    }
}
