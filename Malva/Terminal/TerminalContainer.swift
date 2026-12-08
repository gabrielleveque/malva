import AppKit
import SwiftUI

/// Shows the selected terminal of a project in SwiftUI, gives it the keyboard
/// focus, and slides to the terminal on its left or right on a trackpad swipe.
///
/// The container view belongs to SwiftUI. The terminal views belong to
/// `TerminalSessions`: a change of terminal only swaps the subviews, so no shell
/// is ended when SwiftUI rebuilds the container.
struct TerminalContainer: NSViewRepresentable {
    let project: Project
    let terminalID: Terminal.ID
    let sessions: TerminalSessions
    /// Called when a swipe has moved to the terminal on the left or right.
    let onSwipe: (SwipeDirection) -> Void

    func makeNSView(context _: Context) -> SwipeTerminalView {
        SwipeTerminalView(sessions: sessions)
    }

    func updateNSView(_ view: SwipeTerminalView, context _: Context) {
        view.onSwipe = onSwipe
        view.show(terminalID, among: project.terminals.map(\.id), workingDirectory: project.path)
    }
}
