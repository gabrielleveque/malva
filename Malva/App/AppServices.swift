import Foundation

/// Creates the long-lived objects of the app and connects them.
///
/// This is the one place where the layers meet:
/// - closing a terminal in the workspace ends its shell, and
/// - a shell that exits on its own closes its terminal in the workspace.
@MainActor
final class AppServices {
    let store: WorkspaceStore
    let sessions: TerminalSessions
    let runner: ProjectRunner

    init() {
        let runtime: GhosttyRuntime
        do {
            runtime = try GhosttyRuntime()
        } catch {
            fatalError("libghostty failed to start: \(error)")
        }

        let store = WorkspaceStore(repository: FileWorkspaceRepository())
        let sessions = TerminalSessions(runtime: runtime)
        store.onTerminalsRemoved = { [sessions] in sessions.closeTerminals($0) }
        sessions.onShellExited = { [store] in store.closeTerminal($0) }

        self.store = store
        self.sessions = sessions
        self.runner = ProjectRunner(store: store, sessions: sessions)
    }
}
