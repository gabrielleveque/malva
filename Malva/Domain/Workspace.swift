import Foundation

/// Everything the window shows: the projects, their terminals, and what is selected.
///
/// `Workspace` is a plain value with no side effects. Every rule about how the
/// projects and the selection change lives here, so it can be tested alone.
struct Workspace: Codable, Equatable {
    /// The project shown in the header, and its selected terminal, if any.
    struct Selection: Codable, Equatable {
        var projectID: Project.ID
        var terminalID: Terminal.ID?
    }

    var projects: [Project] = []
    var selection: Selection?

    /// The project shown in the header, if any.
    var selectedProject: Project? {
        projects.first { $0.id == selection?.projectID }
    }

    /// The terminal shown below the header, if any.
    var selectedTerminal: Terminal? {
        selectedProject?.terminals.first { $0.id == selection?.terminalID }
    }

    /// The IDs of every terminal of every project.
    var terminalIDs: Set<Terminal.ID> {
        Set(projects.flatMap { $0.terminals.map(\.id) })
    }

    /// Adds a project for `folder` with one terminal, and selects that terminal.
    ///
    /// A folder that is already open is selected again instead of added twice.
    mutating func openFolder(_ folder: URL) {
        if let existing = projects.first(where: { $0.path == folder.path }) {
            selection = Selection(projectID: existing.id, terminalID: existing.terminals.first?.id)
            return
        }
        let project = Project(folder: folder)
        projects.append(project)
        addTerminal(to: project.id)
    }

    /// Changes the status of a project's startup scripts.
    mutating func setProjectStatus(_ projectID: Project.ID, to status: Project.Status) {
        guard let index = projects.firstIndex(where: { $0.id == projectID }) else { return }
        projects[index].status = status
    }

    /// Removes a project and all of its terminals.
    mutating func removeProject(_ projectID: Project.ID) {
        projects.removeAll { $0.id == projectID }
        if selection?.projectID == projectID {
            selection = projects.first.map { Selection(projectID: $0.id, terminalID: $0.terminals.first?.id) }
        }
    }

    /// Adds a terminal to a project, expands the project and selects the new terminal.
    mutating func addTerminal(to projectID: Project.ID) {
        guard let index = projects.firstIndex(where: { $0.id == projectID }) else { return }
        let terminal = Terminal()
        projects[index].terminals.append(terminal)
        projects[index].isExpanded = true
        selection = Selection(projectID: projectID, terminalID: terminal.id)
    }

    /// Renames a project. A blank name keeps the current one.
    ///
    /// Only the name shown in Malva changes: the folder on disk keeps its name.
    mutating func renameProject(_ projectID: Project.ID, to name: String) {
        let name = name.trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty, let index = projects.firstIndex(where: { $0.id == projectID }) else { return }
        projects[index].name = name
    }

    /// Renames a terminal.
    mutating func renameTerminal(_ terminalID: Terminal.ID, to name: String) {
        guard let projectIndex = projects.firstIndex(where: { $0.terminals.contains { $0.id == terminalID } }),
              let index = projects[projectIndex].terminals.firstIndex(where: { $0.id == terminalID })
        else { return }

        projects[projectIndex].terminals[index].name = name
    }

    /// Replaces the terminals of a project, in their new order.
    ///
    /// A terminal with a blank name gets the default name. When the selected
    /// terminal of this project is gone, its first terminal is selected.
    mutating func setTerminals(_ terminals: [Terminal], of projectID: Project.ID) {
        guard let index = projects.firstIndex(where: { $0.id == projectID }) else { return }
        projects[index].terminals = terminals.map { terminal in
            var terminal = terminal
            if terminal.name.trimmingCharacters(in: .whitespaces).isEmpty {
                terminal.name = Terminal.defaultName
            }
            return terminal
        }

        if selection?.projectID == projectID, !terminals.contains(where: { $0.id == selection?.terminalID }) {
            selection?.terminalID = terminals.first?.id
        }
    }

    /// Removes a terminal.
    ///
    /// When it was the selected terminal, the selection moves to the terminal on
    /// its left, or to the new first terminal when it was the first one.
    mutating func closeTerminal(_ terminalID: Terminal.ID) {
        guard let projectIndex = projects.firstIndex(where: { $0.terminals.contains { $0.id == terminalID } }),
              let index = projects[projectIndex].terminals.firstIndex(where: { $0.id == terminalID })
        else { return }

        projects[projectIndex].terminals.remove(at: index)

        guard selection?.terminalID == terminalID else { return }
        let remaining = projects[projectIndex].terminals
        let nextIndex = min(max(index - 1, 0), remaining.count - 1)
        selection?.terminalID = remaining.indices.contains(nextIndex) ? remaining[nextIndex].id : nil
    }

    /// Selects a terminal and the project that holds it.
    mutating func selectTerminal(_ terminalID: Terminal.ID) {
        guard let project = projects.first(where: { $0.terminals.contains { $0.id == terminalID } }) else { return }
        selection = Selection(projectID: project.id, terminalID: terminalID)
    }

    /// Opens or closes a project in the sidebar.
    mutating func toggleExpansion(of projectID: Project.ID) {
        guard let index = projects.firstIndex(where: { $0.id == projectID }) else { return }
        projects[index].isExpanded.toggle()
    }

    mutating func swipeTerminal(in project: Project, to direction: SwipeDirection) {
        guard let index = project.terminals.firstIndex(where: { $0.id == selection?.terminalID }) else { return }

        switch direction {
        case .left:
            if index + 1 >= project.terminals.count { return }
            selection?.terminalID = project.terminals[index + 1].id
        case .right:
            if index - 1 < 0 { return }
            selection?.terminalID = project.terminals[index - 1].id
        }
    }
}
