import AppKit
import SwiftUI

/// A plain text editor for shell scripts: monospaced, with line numbers, and
/// without wrapping, so that each number stays in front of its line.
///
/// SwiftUI's `TextEditor` can neither show line numbers nor stop wrapping, so
/// this wraps an AppKit `NSTextView`. The numbers are a ``LineNumberRuler``.
struct CodeEditor: NSViewRepresentable {
    /// The font of the text and of the line numbers.
    static let font = NSFont.monospacedSystemFont(ofSize: 13, weight: .regular)
    /// Every line has this height, so a line number is at a known place.
    static let lineHeight: CGFloat = 20

    @Binding var text: String

    func makeCoordinator() -> Coordinator {
        Coordinator(text: $text)
    }

    func makeNSView(context: Context) -> NSScrollView {
        let scrollView = NSTextView.scrollableTextView()
        scrollView.drawsBackground = false
        scrollView.hasHorizontalScroller = true
        scrollView.autohidesScrollers = true

        guard let textView = scrollView.documentView as? NSTextView else {
            assertionFailure("NSTextView.scrollableTextView() has no text view")
            return scrollView
        }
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
            textView.textStorage?.setAttributes(
                textView.typingAttributes,
                range: NSRange(location: 0, length: text.utf16.count)
            )
            textView.enclosingScrollView?.verticalRulerView?.needsDisplay = true
        }

        func textDidChange(_ notification: Notification) {
            guard let textView = notification.object as? NSTextView else { return }
            text.wrappedValue = textView.string
            textView.enclosingScrollView?.verticalRulerView?.needsDisplay = true
        }
    }
}
