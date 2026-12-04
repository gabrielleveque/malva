import AppKit
import SwiftUI

/// Shows the view of one terminal in SwiftUI and gives it the keyboard focus.
///
/// The container view belongs to SwiftUI. The terminal views belong to
/// `TerminalSessions`: a change of terminal only swaps the subview, so no shell
/// is ended when SwiftUI rebuilds the container.
struct TerminalContainer: NSViewRepresentable {
    let terminalID: Terminal.ID
    let workingDirectory: String
    let sessions: TerminalSessions

    func makeNSView(context _: Context) -> NSView {
        NSView()
    }

    func updateNSView(_ container: NSView, context _: Context) {
        let terminalView = sessions.view(for: terminalID, workingDirectory: workingDirectory)
        guard terminalView.superview !== container else { return }

        container.subviews.forEach { $0.removeFromSuperview() }
        terminalView.frame = container.bounds
        terminalView.autoresizingMask = [.width, .height]
        container.addSubview(terminalView)

        DispatchQueue.main.async {
            terminalView.window?.makeFirstResponder(terminalView)
        }
    }
}
