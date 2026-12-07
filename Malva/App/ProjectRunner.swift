import SwiftUI

/// Runs the start and stop scripts of a project in its terminals.
@MainActor
@Observable
final class ProjectRunner {
    @ObservationIgnored private let store: WorkspaceStore
    @ObservationIgnored private let sessions: TerminalSessions

    init(store: WorkspaceStore, sessions: TerminalSessions) {
        self.store = store
        self.sessions = sessions
    }

    func start(_ projectID: Project.ID) async {
        guard let project = store.workspace.projects.first(where: { $0.id == projectID }) else { return }
        store.setProjectStatus(projectID, to: .starting)

        for terminal in project.terminals {
            let run = Task { await interpretScript(terminal.startScript, in: terminal, of: project) }

            if terminal.waitsForCompletion { await run.value }
        }

        store.setProjectStatus(projectID, to: .started)
    }

    func stop(_ projectID: Project.ID) async {
        guard let project = store.workspace.projects.first(where: { $0.id == projectID }) else { return }
        store.setProjectStatus(projectID, to: .stopping)

        for terminal in project.terminals.reversed() {
            Task { await interpretScript(terminal.stopScript, in: terminal, of: project) }
        }

        store.setProjectStatus(projectID, to: .stopped)
    }

    private func interpretScript(_ script: String, in terminal: Terminal, of project: Project) async {
        var exitCode: Int16 = 0

        for line in ScriptLine.lines(of: script) {
            switch line {
            case let .shell(command):
                exitCode = await sessions.run(command, in: terminal.id, workingDirectory: project.path)
            case let .sendControl(letter):
                await sessions.sendControl(letter, to: terminal.id, workingDirectory: project.path)
            case .unknown:
                return
            }

            if exitCode != 0 { return }
        }
    }
}
