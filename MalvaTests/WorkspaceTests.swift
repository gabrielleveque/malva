import Foundation
@testable import Malva
import Testing

struct WorkspaceTests {
    private let folder = URL(filePath: "/Users/me/chiffra")

    @Test
    func terminalNamesCountUpFromZsh() {
        #expect(Terminal.nextName(avoiding: []) == "zsh")
        #expect(Terminal.nextName(avoiding: ["zsh"]) == "zsh 2")
        #expect(Terminal.nextName(avoiding: ["zsh", "zsh 2"]) == "zsh 3")
        #expect(Terminal.nextName(avoiding: ["zsh 2"]) == "zsh")
    }

    @Test
    func openingAFolderAddsAProjectWithOneSelectedTerminal() throws {
        var workspace = Workspace()
        workspace.openFolder(folder)

        let project = try #require(workspace.projects.first)
        #expect(project.name == "chiffra")
        #expect(project.path == "/Users/me/chiffra")
        #expect(project.terminals.map(\.name) == ["zsh"])
        #expect(workspace.selectedTerminal == project.terminals.first)
    }

    @Test
    func openingTheSameFolderTwiceSelectsTheExistingProject() {
        var workspace = Workspace()
        workspace.openFolder(folder)
        workspace.openFolder(folder)
        #expect(workspace.projects.count == 1)
    }

    @Test
    func closingTheSelectedTerminalSelectsTheOneOnItsLeft() throws {
        var workspace = workspaceWithTerminals(count: 3)
        let names = try #require(workspace.selectedProject).terminals
        workspace.selectTerminal(names[1].id)

        workspace.closeTerminal(names[1].id)

        #expect(workspace.selectedTerminal?.id == names[0].id)
    }

    @Test
    func closingTheFirstTerminalSelectsTheNewFirstOne() throws {
        var workspace = workspaceWithTerminals(count: 2)
        let terminals = try #require(workspace.selectedProject).terminals
        workspace.selectTerminal(terminals[0].id)

        workspace.closeTerminal(terminals[0].id)

        #expect(workspace.selectedTerminal?.id == terminals[1].id)
    }

    @Test
    func closingTheLastTerminalKeepsTheProjectSelected() throws {
        var workspace = workspaceWithTerminals(count: 1)
        let terminal = try #require(workspace.selectedTerminal)

        workspace.closeTerminal(terminal.id)

        #expect(workspace.selectedProject != nil)
        #expect(workspace.selectedTerminal == nil)
    }

    @Test
    func closingAnotherTerminalKeepsTheSelection() throws {
        var workspace = workspaceWithTerminals(count: 3)
        let terminals = try #require(workspace.selectedProject).terminals

        workspace.closeTerminal(terminals[0].id)

        #expect(workspace.selectedTerminal?.id == terminals[2].id)
    }

    @Test
    func renamingAProjectKeepsItsPath() throws {
        var workspace = Workspace()
        workspace.openFolder(folder)
        let projectID = try #require(workspace.projects.first?.id)

        workspace.renameProject(projectID, name: "  Chiffra API ")

        #expect(workspace.projects.first?.name == "Chiffra API")
        #expect(workspace.projects.first?.path == "/Users/me/chiffra")
    }

    @Test
    func renamingAProjectToABlankNameKeepsItsName() throws {
        var workspace = Workspace()
        workspace.openFolder(folder)
        let projectID = try #require(workspace.projects.first?.id)

        workspace.renameProject(projectID, name: "   ")

        #expect(workspace.projects.first?.name == "chiffra")
    }

    private func workspaceWithTerminals(count: Int) -> Workspace {
        var workspace = Workspace()
        workspace.openFolder(folder)
        let projectID = workspace.projects[0].id
        for _ in 1 ..< count {
            workspace.addTerminal(to: projectID)
        }
        return workspace
    }
}
