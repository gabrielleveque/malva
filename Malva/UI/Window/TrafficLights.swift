import AppKit

/// Moves the window's traffic lights so they line up with the header's controls.
///
/// AppKit has no API for the position of the window buttons. This moves the
/// title bar area down to `Metrics.headerHeight` and centers the buttons in it.
/// AppKit lays the title bar out again after some window changes, so the
/// position is applied again after each of them.
@MainActor
final class TrafficLights {
    private weak var window: NSWindow?
    private var observers: [any NSObjectProtocol] = []

    /// The horizontal position of the close button.
    private let leading: CGFloat = 18
    /// The space between two buttons.
    private let spacing: CGFloat = 6

    /// Creates the traffic lights of a window and moves them in place.
    init(window: NSWindow) {
        self.window = window
        let names: [Notification.Name] = [
            NSWindow.didResizeNotification,
            NSWindow.didEndLiveResizeNotification,
            NSWindow.didExitFullScreenNotification,
            NSWindow.didBecomeKeyNotification,
            NSWindow.didResignKeyNotification,
        ]
        observers = names.map { name in
            NotificationCenter.default.addObserver(forName: name, object: window, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated { self?.apply() }
            }
        }
        apply()
    }

    /// Moves the title bar area and the window buttons in place.
    func apply() {
        guard let window, !window.styleMask.contains(.fullScreen),
              let closeButton = window.standardWindowButton(.closeButton),
              let titlebar = closeButton.superview,
              let container = titlebar.superview
        else { return }

        let height = Metrics.headerHeight
        container.frame = NSRect(x: 0, y: window.frame.height - height, width: window.frame.width, height: height)
        titlebar.frame = container.bounds

        var x = leading
        for kind in [NSWindow.ButtonType.closeButton, .miniaturizeButton, .zoomButton] {
            guard let button = window.standardWindowButton(kind) else { continue }
            button.setFrameOrigin(NSPoint(x: x, y: (height - button.frame.height) / 2))
            x += button.frame.width + spacing
        }
    }
}
