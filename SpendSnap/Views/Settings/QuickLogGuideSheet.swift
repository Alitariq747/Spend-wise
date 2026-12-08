//
//  QuickLogGuideSheet.swift
//  SpendSnap
//
//  Logging without opening the app (8.10): Siri, the Action Button and Back
//  Tap, each with the steps to set it up. The app can't set them itself:
//  iOS keeps both buttons in its own Settings, with no public link there.
//  Checked on the iOS 26.5 simulator, 2026-12-07: the Action Button's picker
//  lists SpendWise's App Shortcuts (8.5) directly, so it needs no setup in
//  Shortcuts; Back Tap lists only the user's own shortcuts, so it needs one
//  made first. Every path runs Log Expense (8.4), never the full form.
//

import SwiftUI

struct QuickLogGuideSheet: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL

    /// Opens Shortcuts on a new, empty shortcut (Shortcuts' URL scheme).
    private static let newShortcutURL = URL(string: "shortcuts://create-shortcut")!

    var body: some View {
        VStack(spacing: 0) {
            SheetHeader("Back Tap & Action Button", onClose: { dismiss() })
                .padding(.horizontal, Space.margin)
            ScrollView {
                VStack(alignment: .leading, spacing: Space.s16) {
                    Text("Log an expense without opening \(AppInfo.name). Siri asks what you spent: say or type it, like “1500 for lunch on HBL”.")
                        .font(.body)
                        .foregroundStyle(Color.inkSecondary)
                    GuideCard(symbol: "waveform", title: "Ask Siri", note: "Works right away.") {
                        Text("Say “Log an expense in \(AppInfo.name)”.")
                            .font(.body)
                            .foregroundStyle(Color.ink)
                    }
                    GuideCard(symbol: "button.programmable", title: "Action Button",
                              note: "iPhone 15 Pro and later.") {
                        GuideSteps(steps: [
                            "Open **Settings**, then **Action Button**.",
                            "Swipe to **Shortcut** and tap **Choose a Shortcut**.",
                            "Under **\(AppInfo.name)**, tap **Log Expense**.",
                        ])
                    }
                    GuideCard(symbol: "square.2.layers.3d", title: "Add the shortcut",
                              note: "Back Tap needs it. Do this once.") {
                        GuideSteps(steps: [
                            "Tap **New Shortcut** below.",
                            "Search for **\(AppInfo.name)** and tap **Log Expense**.",
                            "Tap **Done**, or **‹** on iOS 26, to save it.",
                        ])
                        Button { openURL(Self.newShortcutURL) } label: {
                            Label("New Shortcut", systemImage: "arrow.up.right")
                                .labelStyle(TrailingIconLabelStyle())
                        }
                        .buttonStyle(.secondary)
                        .accessibilityHint("Opens the Shortcuts app.")
                    }
                    GuideCard(symbol: "hand.tap", title: "Back Tap",
                              note: "Any iPhone, once the shortcut is added.") {
                        GuideSteps(steps: [
                            "Open **Settings**, then **Accessibility**, then **Touch**.",
                            "Tap **Back Tap**, then **Double Tap**.",
                            "Under **Shortcuts**, tap **Log Expense**.",
                        ])
                    }
                }
                .padding(Space.margin)
            }
        }
        .padding(.top, Space.s16)
        .presentationBackground(Color.canvas)
    }
}

/// A symbol, a title and a note, then steps on a surface. Shared with the
/// widgets sheet (10.3).
struct GuideCard<Content: View>: View {
    let symbol: String
    let title: LocalizedStringKey
    let note: LocalizedStringKey
    @ViewBuilder let content: Content
    @ScaledMetric(relativeTo: .title3) private var tile: CGFloat = 44
    @Environment(\.dynamicTypeSize) private var typeSize

    var body: some View {
        // The symbol goes above the title at accessibility sizes.
        let header = AnyLayout.rowOrColumn(typeSize.isAccessibilitySize, spacing: Space.s12, alignment: .center)
        VStack(alignment: .leading, spacing: Space.s16) {
            header {
                Image(systemName: symbol)
                    .font(.title3)
                    .foregroundStyle(Color.ink)
                    .frame(width: tile, height: tile)
                    .background(Color.sunken, in: .controlRect)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 2) {
                    Text(title)
                        .font(.headline)
                        .foregroundStyle(Color.ink)
                        .accessibilityAddTraits(.isHeader)
                    Text(note)
                        .font(.footnote)
                        .foregroundStyle(Color.inkSecondary)
                }
            }
            content
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .surfaceStyle()
    }
}

/// Numbered steps; each reads as one sentence to VoiceOver.
struct GuideSteps: View {
    let steps: [LocalizedStringKey]
    /// The number's circle grows with the text, so a large number stays inside it.
    @ScaledMetric(relativeTo: .footnote) private var badge: CGFloat = 24

    var body: some View {
        VStack(alignment: .leading, spacing: Space.s12) {
            ForEach(Array(steps.enumerated()), id: \.offset) { index, step in
                HStack(alignment: .firstTextBaseline, spacing: Space.s12) {
                    Text(index + 1, format: .number)
                        .font(.smallLabel)
                        .foregroundStyle(Color.ink)
                        .frame(minWidth: badge, minHeight: badge)
                        .background(Color.sunken, in: Circle())
                    Text(step)
                        .font(.body)
                        .foregroundStyle(Color.ink)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .accessibilityElement(children: .combine)
            }
        }
    }
}

/// The title, then the icon after it, as a link that leaves the app reads.
private struct TrailingIconLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: Space.s8) {
            configuration.title
            configuration.icon
                .font(.subheadline.weight(.semibold))
                .flipsForRightToLeftLayoutDirection(true)
        }
    }
}
