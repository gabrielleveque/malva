import AppKit
import SwiftUI

/// A plain text editor for shell scripts: monospaced, with line numbers, and
/// without wrapping, so that each number stays in front of its line.
///
/// SwiftUI's `TextEditor` can neither show line numbers nor stop wrapping, so
/// this wraps an AppKit `NSTextView`.
struct CodeEditor: NSViewRepresentable {
    @Binding var text: String

    /// Every line has this height, so a line number is at a known place.
    fileprivate static let font = NSFont.monospacedSystemFont(ofSize: 13, weight: .regular)
    fileprivate static let lineHeight: CGFloat = 20

    func makeCoordinator() -> Coordinator {
        Coordinator(text: $text)
    }

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSTextView.scrollableTextView()
        scrollView.drawsBackground = false
        scrollView.hasHorizontalScroller = true
        scrollView.autohidesScrollers = true

        let textView = scrollView.documentView as! NSTextView
        textView.delegate = context.coordinator
        textView.isRichText = false
        textView.allowsUndo = true
        textView.drawsBackground = false
        textView.insertionPointColor = NSColor(Palette.primaryText)
        textView.textContainerInset = NSSize(width: 4, height: 10)
        textView.isAutomaticQuoteSubstitutionEnabled = false
        textView.isAutomaticDashSubstitutionEnabled = false
        textView.isAutomaticTextReplacementEnabled = false
        textView.isAutomaticSpellingCorrectionEnabled = false
        textView.isContinuousSpellCheckingEnabled = false

        textView.isHorizontallyResizable = true
        textView.maxSize = NSSize(width: CGFloat.greatestFiniteMagnitude, height: CGFloat.greatestFiniteMagnitude)
        textView.textContainer?.widthTracksTextView = false
        textView.textContainer?.containerSize = textView.maxSize

        let paragraph = NSMutableParagraphStyle()
        paragraph.minimumLineHeight = Self.lineHeight
        paragraph.maximumLineHeight = Self.lineHeight
        textView.typingAttributes = [
            .font: Self.font,
            .foregroundColor: NSColor(Palette.primaryText),
            .paragraphStyle: paragraph,
        ]

        scrollView.verticalRulerView = LineNumberRuler(textView: textView)
        scrollView.hasVerticalRuler = true
        scrollView.rulersVisible = true

        context.coordinator.show(text, in: textView)
        return scrollView
    }

    func updateNSView(_ scrollView: NSScrollView, context: Context) {
        context.coordinator.text = $text
        guard let textView = scrollView.documentView as? NSTextView, textView.string != text else { return }
        context.coordinator.show(text, in: textView)
    }

    @MainActor
    final class Coordinator: NSObject, NSTextViewDelegate {
        var text: Binding<String>

        init(text: Binding<String>) {
            self.text = text
        }

        /// Replaces the whole text, as when another script is shown.
        func show(_ text: String, in textView: NSTextView) {
            textView.string = text
            textView.textStorage?.setAttributes(textView.typingAttributes, range: NSRange(location: 0, length: (text as NSString).length))
            textView.enclosingScrollView?.verticalRulerView?.needsDisplay = true
        }

        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            text.wrappedValue = textView.string
            textView.enclosingScrollView?.verticalRulerView?.needsDisplay = true
        }
    }
}

/// The line numbers on the left of a ``CodeEditor``. It numbers at least ten
/// lines, so an empty script still looks like an editor.
private final class LineNumberRuler: NSRulerView {
    private static let minimumLineCount = 10

    init(textView: NSTextView) {
        super.init(scrollView: textView.enclosingScrollView, orientation: .verticalRuler)
        clientView = textView
        ruleThickness = 44
    }

    @available(*, unavailable)
    required init(coder: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func draw(_ dirtyRect: NSRect) {
        drawHashMarksAndLabels(in: dirtyRect)
    }

    override func drawHashMarksAndLabels(in rect: NSRect) {
        guard let textView = clientView as? NSTextView else { return }

        let lineCount = max(textView.string.count { $0 == "\n" } + 1, Self.minimumLineCount)
        let top = convert(NSPoint(x: 0, y: textView.textContainerInset.height), from: textView).y
        let attributes: [NSAttributedString.Key: Any] = [
            .font: CodeEditor.font,
            .foregroundColor: NSColor(Palette.secondaryText),
        ]

        for line in 0 ..< lineCount {
            let y = top + CGFloat(line) * CodeEditor.lineHeight
            guard y + CodeEditor.lineHeight >= rect.minY else { continue }
            guard y <= rect.maxY else { break }

            let number = NSAttributedString(string: "\(line + 1)", attributes: attributes)
            let size = number.size()
            number.draw(at: NSPoint(x: ruleThickness - size.width - 8, y: y + CodeEditor.lineHeight - size.height))
        }
    }
}
