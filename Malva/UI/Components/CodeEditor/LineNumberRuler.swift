import AppKit

/// The line numbers on the left of a ``CodeEditor``. It numbers at least ten
/// lines, so an empty script still looks like an editor.
final class LineNumberRuler: NSRulerView {
    private static let minimumLineCount = 10

    init(textView: NSTextView) {
        super.init(scrollView: textView.enclosingScrollView, orientation: .verticalRuler)
        clientView = textView
        ruleThickness = 44
        clipsToBounds = true
    }

    @available(*, unavailable)
    required init(coder _: NSCoder) {
        fatalError("init(coder:) is not supported")
    }

    override func draw(_ dirtyRect: NSRect) {
        NSColor(Palette.contentBackground).setFill()
        bounds.intersection(dirtyRect).fill()

        NSColor(Palette.sidebarBorder).setFill()
        NSRect(x: bounds.maxX - 1, y: dirtyRect.minY, width: 1, height: dirtyRect.height).fill()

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
