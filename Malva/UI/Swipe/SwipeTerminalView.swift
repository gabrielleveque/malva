import AppKit

final class SwipeTerminalView: NSView {
    private var accumulatedX: CGFloat = 0
    private var accumulatedY: CGFloat = 0
    private var isTracking = false
    private let threshold: CGFloat = 60
    private var monitor: Any?
    var onSwipe: ((SwipeDirection) -> Void)?

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if let monitor {
            NSEvent.removeMonitor(monitor)
            self.monitor = nil
        }
        guard window != nil else { return }
        monitor = NSEvent.addLocalMonitorForEvents(matching: .scrollWheel) { [weak self] event in
            self?.handle(event)
            return event
        }
    }

    private func handle(_ event: NSEvent) {
        guard event.window === window, event.hasPreciseScrollingDeltas else { return } // trackpad only

        switch event.phase {
        case .began:
            let point = convert(event.locationInWindow, from: nil)
            isTracking = bounds.contains(point)
            accumulatedX = 0
            accumulatedY = 0
        case .changed where isTracking:
            accumulatedX += event.scrollingDeltaX
            accumulatedY += event.scrollingDeltaY
        case .ended where isTracking, .cancelled where isTracking:
            if abs(accumulatedX) > abs(accumulatedY) {
                if accumulatedX > threshold {
                    onSwipe?(.right)
                } else if accumulatedX < -threshold {
                    onSwipe?(.left)
                }
            }
            isTracking = false
        default:
            break
        }
    }
}
