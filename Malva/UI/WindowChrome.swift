import AppKit
import SwiftUI

/// Sets up the window so the content fills it under a transparent title bar.
///
/// SwiftUI has no modifier for these window settings, so this view reaches
/// the `NSWindow` once it is in a window.
///
/// The window has no `NSToolbar` on purpose: with one, the title bar covers
/// the top of the SwiftUI content, which hides the header. `TrafficLights`
/// moves the window buttons instead.
struct WindowChrome: NSViewRepresentable {
    func makeNSView(context _: Context) -> NSView {
        WindowChromeView()
    }

    func updateNSView(_: NSView, context _: Context) {}
}

private final class WindowChromeView: NSView {
    private var trafficLights: TrafficLights?

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        guard let window else { return }
        window.titleVisibility = .hidden
        window.titlebarAppearsTransparent = true
        window.styleMask.insert(.fullSizeContentView)
        window.isMovableByWindowBackground = true
        window.backgroundColor = NSColor(Palette.contentBackground)
        trafficLights = TrafficLights(window: window)
    }
}
