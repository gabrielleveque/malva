@testable import Malva

/// A repository that keeps the workspace in memory, so tests can read what
/// was saved.
final class InMemoryWorkspaceRepository: WorkspaceRepository {
    var saved = Workspace()

    func load() -> Workspace {
        saved
    }

    func save(_ workspace: Workspace) {
        saved = workspace
    }
}
