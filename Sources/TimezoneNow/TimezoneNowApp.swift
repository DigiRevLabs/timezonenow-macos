import AppKit
import SwiftUI
import TimezoneCore

@main
struct TimezoneNowApp: App {
    @Environment(\.openWindow) private var openWindow
    @AppStorage("timezonenow.hasSeenWelcome") private var hasSeenWelcome = false
    @StateObject private var store = TimezoneStore()
    @State private var isFloating = false

    var body: some Scene {
        Window("TimezoneNow", id: "main") {
            Group {
                if hasSeenWelcome {
                    TimezoneContentView(
                        store: store,
                        isWindowMode: true,
                        isFloating: $isFloating
                    )
                } else {
                    WelcomeView {
                        withAnimation(.easeOut(duration: 0.25)) {
                            hasSeenWelcome = true
                        }
                    }
                }
            }
            .background(WindowConfigurator(isFloating: isFloating))
            .onAppear {
                NSApp.activate(ignoringOtherApps: true)
            }
        }
        .windowStyle(.hiddenTitleBar)
        .windowResizability(.contentSize)
        .defaultPosition(.center)

        MenuBarExtra {
            TimezoneContentView(
                store: store,
                isWindowMode: false,
                onOpenMainWindow: {
                    NSApp.activate(ignoringOtherApps: true)
                    openWindow(id: "main")
                }
            )
        } label: {
            Image(systemName: "globe")
                .symbolRenderingMode(.hierarchical)
        }
        .menuBarExtraStyle(.window)
    }
}

