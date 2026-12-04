import AppKit
import Observation

/// Keeps the view, and so the running shell, of every open terminal.
///
/// SwiftUI may rebuild its views at any time, but a libghostty surface lives as
/// long as its `NSView`. The views therefore live here, outside SwiftUI, and
/// `TerminalContainer` only shows the one that is selected.
///
/// It is `@Observable` only so SwiftUI can pass it in the environment. It has
/// no state for views to observe.
@MainActor
@Observable
final class TerminalSessions {
    /// Called when the shell of a terminal exits on its own.
    @ObservationIgnored var onShellExited: (Terminal.ID) -> Void = { _ in }

    @ObservationIgnored private let runtime: GhosttyRuntime
    @ObservationIgnored private var views: [Terminal.ID: TerminalSurfaceView] = [:]

    init(runtime: GhosttyRuntime) {
        self.runtime = runtime
    }

    /// The view of a terminal. The first call creates it, and its shell starts in `workingDirectory`.
    func view(for terminalID: Terminal.ID, workingDirectory: String) -> TerminalSurfaceView {
        if let view = views[terminalID] { return view }
        let view = TerminalSurfaceView(runtime: runtime, workingDirectory: workingDirectory)
        view.onClose = { [weak self] in self?.onShellExited(terminalID) }
        views[terminalID] = view
        return view
    }

    /// Ends the shells of the given terminals and frees their views.
    func close(_ terminalIDs: Set<Terminal.ID>) {
        for id in terminalIDs {
            views.removeValue(forKey: id)?.destroy()
        }
    }
}
