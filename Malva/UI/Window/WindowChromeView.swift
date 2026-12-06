import AppKit

/// The view behind ``WindowChrome``. It applies the window settings once it is
/// in a window, and keeps the window's ``TrafficLights`` in place.
final class WindowChromeView: NSView {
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
