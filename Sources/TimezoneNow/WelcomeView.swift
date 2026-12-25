import SwiftUI

struct WelcomeView: View {
    let onContinue: () -> Void

    var body: some View {
        ZStack {
            RadialGradient(
                colors: [TZTheme.accent.opacity(0.18), Color.clear],
                center: .top,
                startRadius: 10,
                endRadius: 240
            )
            .ignoresSafeArea()

            VStack(spacing: 18) {
                ZStack {
                    Circle()
                        .fill(TZTheme.accent.opacity(0.14))
                        .frame(width: 64, height: 64)
                    Image(systemName: "globe.americas.fill")
                        .font(.system(size: 30))
                        .foregroundStyle(TZTheme.accent)
                        .shadow(color: TZTheme.accent.opacity(0.6), radius: 8)
                }
                .padding(.top, 6)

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
                    .frame(height: 38)
                    .background(TZTheme.accent)
                    .foregroundStyle(Color.black)
                    .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
                    .shadow(color: TZTheme.accent.opacity(0.28), radius: 10, y: 3)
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

