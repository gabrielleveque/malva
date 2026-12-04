import SwiftUI

/// The selected terminal, or a hint when there is none to show.
struct TerminalArea: View {
    @Environment(WorkspaceStore.self) private var store
    @Environment(TerminalSessions.self) private var sessions

    var body: some View {
        let workspace = store.workspace
        Group {
            if let project = workspace.selectedProject, let terminal = workspace.selectedTerminal {
                TerminalContainer(terminalID: terminal.id, workingDirectory: project.path, sessions: sessions)
            } else if let project = workspace.selectedProject {
                emptyState("No terminal is open in \(project.name).", action: "New Tab") {
                    store.addTerminal(to: project.id)
                }
            } else {
                emptyState("Open a folder to start.", action: "Open Folder…") {
                    FolderPicker.chooseFolder().map(store.openFolder)
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Palette.contentBackground)
    }

    private func emptyState(_ message: String, action: String, perform: @escaping () -> Void) -> some View {
        VStack(spacing: 12) {
            Text(message)
                .foregroundStyle(Palette.secondaryText)
            Button(action, action: perform)
        }
    }
}
