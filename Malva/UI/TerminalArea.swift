import SwiftUI

/// The selected terminal, or a hint when there is none to show.
struct TerminalArea: View {
    @Environment(WorkspaceStore.self) private var store
    @Environment(TerminalSessions.self) private var sessions

    var body: some View {
        let workspace = store.workspace
        Group {
            if let project = workspace.selectedProject, let terminal = workspace.selectedTerminal {
                TerminalContainer(project: project, terminalID: terminal.id, sessions: sessions) { direction in
                    store.swipeTerminal(in: project, to: direction)
                }
            } else if let project = workspace.selectedProject {
                emptyState("No tab is open in \(project.name).", actionTitle: "New Tab") {
                    store.addTerminal(to: project.id)
                }
            } else {
                emptyState("Add a project to start.", actionTitle: "Add Project…") {
                    if let folder = FolderPicker.chooseFolder() {
                        store.openFolder(folder)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Palette.contentBackground)
    }

    private func emptyState(
        _ message: String,
        actionTitle: String,
        action: @escaping () -> Void
    ) -> some View {
        VStack(spacing: 12) {
            Text(message)
                .foregroundStyle(Palette.secondaryText)
            Button(actionTitle, action: action)
        }
    }
}
