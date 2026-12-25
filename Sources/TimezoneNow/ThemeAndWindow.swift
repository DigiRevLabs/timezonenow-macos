import AppKit
import SwiftUI

enum TZTheme {
    static let background = Color(red: 0.043, green: 0.055, blue: 0.078)
    static let surface = Color(red: 0.078, green: 0.098, blue: 0.137)
    static let border = Color.white.opacity(0.09)
    static let textPrimary = Color(red: 0.949, green: 0.961, blue: 0.980)
    static let textMuted = Color(red: 0.569, green: 0.620, blue: 0.706)
    static let accent = Color(red: 0.0, green: 0.898, blue: 1.0)
    static let workGreen = Color(red: 0.063, green: 0.725, blue: 0.506)
    static let sunAmber = Color(red: 0.961, green: 0.620, blue: 0.043)
    static let nightIndigo = Color(red: 0.506, green: 0.549, blue: 0.973)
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
        window.backgroundColor = NSColor(red: 0.043, green: 0.055, blue: 0.078, alpha: 1.0)
        window.level = isFloating ? .floating : .normal
        window.collectionBehavior.insert(.moveToActiveSpace)
    }
}

