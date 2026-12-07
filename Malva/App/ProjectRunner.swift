import Observation

/// Runs the start and stop scripts of a project in its terminals.
///
/// It is `@Observable` only so SwiftUI can pass it in the environment. The
/// status of each project is in the workspace (`Project.status`).
@MainActor
@Observable
final class ProjectRunner {
    @ObservationIgnored private let store: WorkspaceStore
    @ObservationIgnored private let sessions: TerminalSessions

    init(store: WorkspaceStore, sessions: TerminalSessions) {
        self.store = store
        self.sessions = sessions
    }

    /// Runs the start script of each terminal of a project, in tab order.
    ///
    /// A terminal that waits for completion holds the next one until its
    /// script has finished.
    func start(_ projectID: Project.ID) async {
        guard let project = store.workspace.projects.first(where: { $0.id == projectID }) else { return }
        store.setProjectStatus(projectID, to: .starting)

        for terminal in project.terminals {
            let run = Task { await runScript(terminal.startScript, in: terminal, of: project) }

            if terminal.waitsForCompletion { await run.value }
        }

        store.setProjectStatus(projectID, to: .started)
    }

    /// Runs the stop script of each terminal of a project, in reverse tab order.
    func stop(_ projectID: Project.ID) async {
        guard let project = store.workspace.projects.first(where: { $0.id == projectID }) else { return }
        store.setProjectStatus(projectID, to: .stopping)

        for terminal in project.terminals.reversed() {
            Task { await runScript(terminal.stopScript, in: terminal, of: project) }
        }

        store.setProjectStatus(projectID, to: .stopped)
    }

    /// Runs the lines of a script one after the other. The script stops at the
    /// first command that fails, and at a Malva command it does not know.
    private func runScript(_ script: String, in terminal: Terminal, of project: Project) async {
        for line in ScriptLine.lines(of: script) {
            switch line {
            case let .shell(command):
                let exitCode = await sessions.run(command, in: terminal.id, workingDirectory: project.path)
                guard exitCode == 0 else { return }
            case let .sendControl(letter):
                await sessions.sendControl(letter, to: terminal.id, workingDirectory: project.path)
            case .unknown:
                return
            }
        }
    }
}
