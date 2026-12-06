/// Loads and saves the workspace.
///
/// `FileWorkspaceRepository` is the one the app uses. Tests use one that keeps
/// the workspace in memory.
protocol WorkspaceRepository {
    func load() -> Workspace
    func save(_ workspace: Workspace)
}
