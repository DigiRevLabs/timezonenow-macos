import AppKit
import SwiftUI

enum TZTheme {
    static let background = Color(red: 0.035, green: 0.035, blue: 0.043)  // #09090B
    static let surface = Color(red: 0.067, green: 0.067, blue: 0.078)     // #111114
    static let border = Color.white.opacity(0.08)
    static let textPrimary = Color(red: 0.980, green: 0.980, blue: 0.980) // #FAFAFA
    static let textMuted = Color(red: 0.631, green: 0.631, blue: 0.667)   // #A1A1AA
    static let accent = Color(red: 0.133, green: 0.827, blue: 0.933)      // #22D3EE
    static let workGreen = Color(red: 0.204, green: 0.827, blue: 0.600)   // #34D399
    static let sunAmber = Color(red: 0.898, green: 0.643, blue: 0.263)    // #E5A443
    static let nightIndigo = Color(red: 0.608, green: 0.541, blue: 0.984) // #9B8AFB
}

struct WindowConfigurator: NSViewRepresentable {
    let isFloating: Bool

    func makeNSView(context: Context) -> NSView {
        let view = NSView()
        DispatchQueue.main.async { apply(to: view.window) }
        return view
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        DispatchQueue.main.async { apply(to: nsView.window) }
    }

    private func apply(to window: NSWindow?) {
        guard let window else { return }
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.isMovableByWindowBackground = true
        window.backgroundColor = NSColor(red: 0.035, green: 0.035, blue: 0.043, alpha: 1.0)
        window.level = isFloating ? .floating : .normal
        window.collectionBehavior.insert(.moveToActiveSpace)
    }
}

