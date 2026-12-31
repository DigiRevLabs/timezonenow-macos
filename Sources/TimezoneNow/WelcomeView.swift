import SwiftUI

struct WelcomeView: View {
    let onContinue: () -> Void

    var body: some View {
        ZStack {
            VStack(spacing: 18) {
                ZStack {
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .fill(TZTheme.surface)
                        .overlay(
                            RoundedRectangle(cornerRadius: 14, style: .continuous)
                                .stroke(TZTheme.border, lineWidth: 1)
                        )
                        .frame(width: 56, height: 56)
                    Image(systemName: "globe.americas.fill")
                        .font(.system(size: 26))
                        .foregroundStyle(TZTheme.accent)
                }
                .padding(.top, 8)

                VStack(spacing: 6) {
                    Text("Welcome to TimezoneNow")
                        .font(.system(size: 19, weight: .bold))
                    Text("by DigiRevLabs")
                        .font(.system(size: 11, weight: .semibold, design: .monospaced))
                        .tracking(1.4)
                        .foregroundStyle(TZTheme.accent)
                }

                VStack(alignment: .leading, spacing: 11) {
                    row(
                        icon: "menubar.arrow.up.rectangle",
                        title: "Lives in your top menu bar",
                        subtitle: "Look for the globe icon in your top-right toolbar. Even if you close this window, TimezoneNow stays ready there."
                    )
                    row(
                        icon: "slider.horizontal.below.rectangle",
                        title: "Scrub time for meetings",
                        subtitle: "Drag the time slider to preview any hour across every pinned city, with green working-hours indicators."
                    )
                    row(
                        icon: "doc.on.doc",
                        title: "1-click copy for Slack & email",
                        subtitle: "Click any city to copy its time, or copy all pinned cities at once. 100% offline, zero tracking."
                    )
                }
                .padding(14)
                .background(TZTheme.surface)
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(TZTheme.border, lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))

                Button(action: onContinue) {
                    HStack(spacing: 6) {
                        Text("Got it — Open Clocks")
                            .font(.system(size: 13, weight: .semibold))
                        Image(systemName: "arrow.right")
                            .font(.system(size: 12, weight: .bold))
                    }
                    .frame(maxWidth: .infinity)
                    .frame(height: 36)
                    .background(TZTheme.textPrimary)
                    .foregroundStyle(TZTheme.background)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                }
                .buttonStyle(.plain)
                .keyboardShortcut(.return, modifiers: [])
            }
            .padding(.horizontal, 20)
            .padding(.top, 12)
            .padding(.bottom, 20)
        }
        .frame(width: 356)
        .background(TZTheme.background)
        .foregroundStyle(TZTheme.textPrimary)
    }

    private func row(icon: String, title: String, subtitle: String) -> some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: icon)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(TZTheme.accent)
                .frame(width: 24, height: 24)
                .background(TZTheme.accent.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))

            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.system(size: 12, weight: .semibold))
                Text(subtitle)
                    .font(.system(size: 11))
                    .foregroundStyle(TZTheme.textMuted)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
    }
}

