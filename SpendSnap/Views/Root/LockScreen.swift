import SwiftUI

/// What the Face ID lock (7.1) shows: no figures, no data, only the app's
/// name and, after a cancelled check, a button to ask again.
struct LockScreen: View {
    @EnvironmentObject private var lock: AppLock

    var body: some View {
        VStack(spacing: Space.s16) {
            Spacer()
            Image(systemName: "lock.fill")
                .font(.largeTitle)
                .foregroundStyle(Color.inkTertiary)
                .accessibilityHidden(true)
            Text("\(AppInfo.name) is locked")
                .font(.sectionHeader)
                .foregroundStyle(Color.ink)
                .multilineTextAlignment(.center)
            Spacer()
            if lock.showsRetry {
                Button("Unlock") { lock.unlock() }
                    .buttonStyle(.primary)
            }
        }
        .padding(.horizontal, Space.margin)
        .padding(.bottom, Space.s24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.canvas.ignoresSafeArea())
    }
}
