import AppKit
import GhosttyKit

/// Mouse input: clicks, drags, pointer moves and scrolling.
///
/// libghostty takes positions in points from the top-left corner of the view.
extension TerminalSurfaceView {
    override func updateTrackingAreas() {
        trackingAreas.forEach(removeTrackingArea)
        addTrackingArea(NSTrackingArea(
            rect: bounds,
            options: [.mouseMoved, .mouseEnteredAndExited, .inVisibleRect, .activeAlways],
            owner: self
        ))
        super.updateTrackingAreas()
    }

    override func mouseDown(with event: NSEvent) {
        window?.makeFirstResponder(self)
        sendButton(GHOSTTY_MOUSE_PRESS, of: event)
    }

    override func mouseUp(with event: NSEvent) {
        sendButton(GHOSTTY_MOUSE_RELEASE, of: event)
    }

    override func rightMouseDown(with event: NSEvent) {
        sendButton(GHOSTTY_MOUSE_PRESS, of: event)
    }

    override func rightMouseUp(with event: NSEvent) {
        sendButton(GHOSTTY_MOUSE_RELEASE, of: event)
    }

    override func otherMouseDown(with event: NSEvent) {
        sendButton(GHOSTTY_MOUSE_PRESS, of: event)
    }

    override func otherMouseUp(with event: NSEvent) {
        sendButton(GHOSTTY_MOUSE_RELEASE, of: event)
    }

    override func mouseMoved(with event: NSEvent) {
        sendPosition(of: event)
    }

    override func mouseDragged(with event: NSEvent) {
        sendPosition(of: event)
    }

    override func rightMouseDragged(with event: NSEvent) {
        sendPosition(of: event)
    }

    override func otherMouseDragged(with event: NSEvent) {
        sendPosition(of: event)
    }

    override func scrollWheel(with event: NSEvent) {
        guard let surface else { return }
        ghostty_surface_mouse_scroll(
            surface,
            event.scrollingDeltaX,
            event.scrollingDeltaY,
            GhosttyInput.scrollModifiers(for: event)
        )
    }

    private func sendButton(_ state: ghostty_input_mouse_state_e, of event: NSEvent) {
        guard let surface else { return }
        sendPosition(of: event)
        let modifiers = GhosttyInput.modifiers(from: event.modifierFlags)
        _ = ghostty_surface_mouse_button(surface, state, GhosttyInput.mouseButton(for: event), modifiers)
    }

    private func sendPosition(of event: NSEvent) {
        guard let surface else { return }
        let point = convert(event.locationInWindow, from: nil)
        let modifiers = GhosttyInput.modifiers(from: event.modifierFlags)
        ghostty_surface_mouse_pos(surface, point.x, bounds.height - point.y, modifiers)
    }
}
