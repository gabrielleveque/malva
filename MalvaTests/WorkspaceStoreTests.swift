import Foundation
@testable import Malva
import Testing

@MainActor
struct WorkspaceStoreTests {
    @Test
    func everyChangeIsSaved() {
        let repository = InMemoryWorkspaceRepository()
        let store = WorkspaceStore(repository: repository)

        store.openFolder(URL(filePath: "/Users/me/elios"))

        #expect(repository.saved == store.workspace)
    }

    @Test
    func removingAProjectReportsItsTerminals() throws {
        let store = WorkspaceStore(repository: InMemoryWorkspaceRepository())
        store.openFolder(URL(filePath: "/Users/me/elios"))
        store.addTerminalToSelectedProject()
        let project = try #require(store.workspace.selectedProject)

        var removed: Set<Terminal.ID> = []
        store.onTerminalsRemoved = { removed = $0 }
        store.removeProject(project.id)

        #expect(removed == Set(project.terminals.map(\.id)))
    }
}

private final class InMemoryWorkspaceRepository: WorkspaceRepository {
    var saved = Workspace()

    func load() -> Workspace {
        saved
    }

    func save(_ workspace: Workspace) {
        saved = workspace
    }
}
