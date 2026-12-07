import Foundation
import Observation

/// The observable owner of the workspace, shared by every view.
///
/// Each action changes the `Workspace` value, saves it, and reports the
/// terminals that the change removed, so their shells can be ended.
@MainActor
@Observable
final class WorkspaceStore {
    private(set) var workspace: Workspace

    /// Called with the terminals that an action removed.
    @ObservationIgnored var onTerminalsRemoved: (Set<Terminal.ID>) -> Void = { _ in }

    @ObservationIgnored private let repository: any WorkspaceRepository

    init(repository: any WorkspaceRepository) {
        self.repository = repository
        workspace = repository.load()
    }

    func openFolder(_ folder: URL) {
        update { $0.openFolder(folder) }
    }

    func setProjectStatus(_ projectID: Project.ID, to status: Project.Status) {
        update { $0.setProjectStatus(projectID, to: status) }
    }

    func removeProject(_ projectID: Project.ID) {
        update { $0.removeProject(projectID) }
    }

    func addTerminal(to projectID: Project.ID) {
        update { $0.addTerminal(to: projectID) }
    }

    func addTerminalToSelectedProject() {
        guard let projectID = workspace.selection?.projectID else { return }
        addTerminal(to: projectID)
    }

    func renameProject(_ projectID: Project.ID, to name: String) {
        update { $0.renameProject(projectID, to: name) }
    }

    func renameTerminal(_ terminalID: Terminal.ID, to name: String) {
        update { $0.renameTerminal(terminalID, to: name) }
    }

    func setTerminals(_ terminals: [Terminal], of projectID: Project.ID) {
        update { $0.setTerminals(terminals, of: projectID) }
    }

    func closeTerminal(_ terminalID: Terminal.ID) {
        update { $0.closeTerminal(terminalID) }
    }

    func closeSelectedTerminal() {
        guard let terminalID = workspace.selection?.terminalID else { return }
        closeTerminal(terminalID)
    }

    func selectTerminal(_ terminalID: Terminal.ID) {
        update { $0.selectTerminal(terminalID) }
    }

    func toggleExpansion(of projectID: Project.ID) {
        update { $0.toggleExpansion(of: projectID) }
    }

    func swipeTerminal(in project: Project, to direction: SwipeDirection) {
        update { $0.swipeTerminal(in: project, to: direction) }
    }

    /// Applies `change` to the workspace, saves it, and reports the terminals it removed.
    private func update(_ change: (inout Workspace) -> Void) {
        let terminalsBefore = workspace.terminalIDs
        change(&workspace)
        repository.save(workspace)

        let removed = terminalsBefore.subtracting(workspace.terminalIDs)
        if !removed.isEmpty {
            onTerminalsRemoved(removed)
        }
    }
}
