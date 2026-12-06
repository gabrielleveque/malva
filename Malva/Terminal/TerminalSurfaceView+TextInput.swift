import AppKit
import GhosttyKit

/// Input methods: the text that macOS composes from key presses.
///
/// While `keyDown` runs, the committed text is collected in
/// `textTypedDuringKeyDown`, so it is sent with the key that typed it. Text
/// that arrives at any other time, such as from the emoji picker, is sent alone.
extension TerminalSurfaceView: @preconcurrency NSTextInputClient {
    func insertText(_ string: Any, replacementRange _: NSRange) {
        let text = Self.plainString(string)
        unmarkText()
        if textTypedDuringKeyDown != nil {
            textTypedDuringKeyDown?.append(text)
        } else if let surface {
            ghostty_surface_text(surface, text, UInt(text.utf8.count))
        }
    }

    func setMarkedText(_ string: Any, selectedRange _: NSRange, replacementRange _: NSRange) {
        let text = Self.plainString(string)
        markedText = NSMutableAttributedString(string: text)
        guard let surface else { return }
        ghostty_surface_preedit(surface, text, UInt(text.utf8.count))
    }

    func unmarkText() {
        guard markedText.length > 0 else { return }
        markedText = NSMutableAttributedString()
        if let surface {
            ghostty_surface_preedit(surface, nil, 0)
        }
    }

    func hasMarkedText() -> Bool {
        markedText.length > 0
    }

    func markedRange() -> NSRange {
        hasMarkedText() ? NSRange(location: 0, length: markedText.length) : NSRange(location: NSNotFound, length: 0)
    }

    func selectedRange() -> NSRange {
        NSRange(location: NSNotFound, length: 0)
    }

    func validAttributesForMarkedText() -> [NSAttributedString.Key] {
        []
    }

    func attributedSubstring(forProposedRange _: NSRange, actualRange _: NSRangePointer?) -> NSAttributedString? {
        nil
    }

    func characterIndex(for _: NSPoint) -> Int {
        0
    }

    /// The screen rectangle of the cursor, where an input method shows its candidate window.
    func firstRect(forCharacterRange _: NSRange, actualRange _: NSRangePointer?) -> NSRect {
        guard let surface, let window else { return .zero }
        var x = 0.0, y = 0.0, width = 0.0, height = 0.0
        ghostty_surface_ime_point(surface, &x, &y, &width, &height)
        let pointInView = NSPoint(x: x, y: bounds.height - y)
        let pointOnScreen = window.convertPoint(toScreen: convert(pointInView, to: nil))
        return NSRect(x: pointOnScreen.x, y: pointOnScreen.y, width: width, height: height)
    }

    private static func plainString(_ string: Any) -> String {
        (string as? NSAttributedString)?.string ?? (string as? String) ?? ""
    }
}
