import AppKit

/// Shows the selected terminal, and slides to the terminal on its left or right
/// when the user swipes two fingers sideways on the trackpad.
///
/// While the fingers move, the terminal follows them and its neighbor slides in
/// beside it. When the fingers lift past `commitRatio` of the width, the
/// neighbor slides in fully and becomes the selected terminal. Otherwise the
/// terminal slides back.
///
/// The terminal views read the scroll events themselves and never pass them on,
/// so a local event monitor reads the swipe before they get it. A vertical
/// scroll still reaches the terminal. A horizontal swipe does not.
final class SwipeTerminalView: NSView {
    private enum Axis {
        case horizontal
        case vertical
    }

    /// The share of the width a swipe must cover to move to the next terminal.
    private static let commitRatio: CGFloat = 0.2
    /// How much the terminal follows the fingers when there is no terminal on that side.
    private static let rubberBandRatio: CGFloat = 0.25
    /// How far the fingers move before the swipe is known to be horizontal or vertical.
    private static let axisLockDistance: CGFloat = 6
    private static let slideDuration: TimeInterval = 0.2

    /// Called when a swipe has moved to the terminal on the left or right.
    var onSwipe: ((SwipeDirection) -> Void)?

    private let sessions: TerminalSessions
    private var terminalIDs: [Terminal.ID] = []
    private var currentID: Terminal.ID?
    private var workingDirectory = ""

    /// The terminal views on screen, by position: 0 is the selected terminal,
    /// -1 the one on its left and 1 the one on its right.
    private var pages: [Int: TerminalSurfaceView] = [:]
    /// How far the terminals are moved to the right, in points.
    private var offset: CGFloat = 0

    private var monitor: Any?
    private var isTracking = false
    private var isSliding = false
    /// Whether the trackpad's momentum after a swipe is kept from the terminal.
    private var isIgnoringMomentum = false
    private var axis: Axis?
    /// How far the fingers moved since the swipe began, to the right and down.
    private var distance = CGPoint.zero

    init(sessions: TerminalSessions) {
        self.sessions = sessions
        super.init(frame: .zero)
        clipsToBounds = true
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        nil
    }

    /// Shows a terminal of a project, whose terminals are `terminalIDs` in order.
    func show(_ terminalID: Terminal.ID, among terminalIDs: [Terminal.ID], workingDirectory: String) {
        self.terminalIDs = terminalIDs
        self.workingDirectory = workingDirectory
        // A slide ends by selecting its terminal itself.
        guard !isSliding else { return }

        if terminalID != currentID {
            currentID = terminalID
            offset = 0
            isTracking = false
        }
        updatePages()
    }

    override func setFrameSize(_ newSize: NSSize) {
        super.setFrameSize(newSize)
        layoutPages()
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        if let monitor {
            NSEvent.removeMonitor(monitor)
            self.monitor = nil
        }
        guard window != nil else { return }
        monitor = NSEvent.addLocalMonitorForEvents(matching: .scrollWheel) { [weak self] event in
            guard let self else { return event }
            return handle(event)
        }
    }

    // MARK: - Pages

    /// Puts the selected terminal on screen, with the neighbor the terminal is moved toward.
    private func updatePages() {
        var wanted: [Int: Terminal.ID] = [:]
        if let currentID {
            wanted[0] = currentID
            if let neighbor = neighbor(toward: offset) {
                wanted[offset > 0 ? -1 : 1] = neighbor
            }
        }

        let previousCurrent = pages[0]
        let views = wanted.mapValues { sessions.view(for: $0, workingDirectory: workingDirectory) }
        for view in pages.values where view.superview === self && !views.values.contains(where: { $0 === view }) {
            view.removeFromSuperview()
        }
        for (position, view) in views {
            view.frame = frame(at: position)
            if view.superview !== self {
                addSubview(view)
            }
        }
        pages = views

        if let current = pages[0], current !== previousCurrent {
            DispatchQueue.main.async {
                current.window?.makeFirstResponder(current)
            }
        }
    }

    private func layoutPages() {
        for (position, view) in pages {
            view.frame = frame(at: position)
        }
    }

    private func frame(at position: Int) -> NSRect {
        bounds.offsetBy(dx: offset + CGFloat(position) * bounds.width, dy: 0)
    }

    /// The terminal a move of `x` points goes toward: the one on the left when `x` is positive.
    private func neighbor(toward x: CGFloat) -> Terminal.ID? {
        guard x != 0, let currentID, let index = terminalIDs.firstIndex(of: currentID) else { return nil }
        let neighborIndex = x > 0 ? index - 1 : index + 1
        return terminalIDs.indices.contains(neighborIndex) ? terminalIDs[neighborIndex] : nil
    }

    // MARK: - Swipe

    /// Reads a scroll event before the terminal gets it. Returns `nil` to keep it from the terminal.
    private func handle(_ event: NSEvent) -> NSEvent? {
        // Only the trackpad: a mouse wheel scrolls the terminal as before.
        guard event.window === window, event.hasPreciseScrollingDeltas else { return event }

        // The trackpad keeps scrolling for a moment after the fingers lift.
        if !event.momentumPhase.isEmpty {
            return isIgnoringMomentum ? nil : event
        }

        switch event.phase {
        case .began:
            isTracking = !isSliding && currentID != nil && bounds.contains(convert(event.locationInWindow, from: nil))
            isIgnoringMomentum = false
            axis = nil
            distance = .zero
            return event
        case .changed where isTracking:
            return move(with: event) ? nil : event
        case .ended where isTracking, .cancelled where isTracking:
            isTracking = false
            guard axis == .horizontal else { return event }
            isIgnoringMomentum = true
            endSwipe(isCancelled: event.phase == .cancelled)
            return nil
        default:
            return event
        }
    }

    /// Moves the terminals with the fingers. Returns whether the event is part of a horizontal swipe.
    private func move(with event: NSEvent) -> Bool {
        // The deltas follow the content, so they are reversed when natural scrolling is off.
        let sign: CGFloat = event.isDirectionInvertedFromDevice ? 1 : -1
        distance.x += sign * event.scrollingDeltaX
        distance.y += sign * event.scrollingDeltaY

        if axis == nil, abs(distance.x) + abs(distance.y) > Self.axisLockDistance {
            axis = abs(distance.x) > abs(distance.y) ? .horizontal : .vertical
        }
        guard axis == .horizontal else { return false }

        let followed = neighbor(toward: distance.x) == nil ? distance.x * Self.rubberBandRatio : distance.x
        offset = min(max(followed, -bounds.width), bounds.width)
        updatePages()
        return true
    }

    /// Slides to the neighbor when the swipe went far enough, or back otherwise.
    private func endSwipe(isCancelled: Bool) {
        let width = bounds.width
        guard !isCancelled, abs(offset) > width * Self.commitRatio, let target = neighbor(toward: offset) else {
            slide(to: 0) { [weak self] in
                self?.updatePages()
            }
            return
        }

        let direction: SwipeDirection = offset > 0 ? .right : .left
        slide(to: offset > 0 ? width : -width) { [weak self] in
            guard let self else { return }
            currentID = target
            offset = 0
            updatePages()
            onSwipe?(direction)
        }
    }

    private func slide(to target: CGFloat, completion: @escaping @MainActor () -> Void) {
        isSliding = true
        offset = target
        NSAnimationContext.runAnimationGroup { context in
            context.duration = Self.slideDuration
            context.timingFunction = CAMediaTimingFunction(name: .easeOut)
            for (position, view) in pages {
                view.animator().frame = frame(at: position)
            }
        } completionHandler: { [weak self] in
            MainActor.assumeIsolated {
                self?.isSliding = false
                completion()
            }
        }
    }
}
