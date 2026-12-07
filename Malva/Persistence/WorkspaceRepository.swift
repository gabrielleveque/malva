/// Loads and saves the workspace.
///
/// `FileWorkspaceRepository` is the one the app uses. Tests use one that keeps
/// the workspace in memory.
protocol WorkspaceRepository {
    /// Returns the saved workspace, or an empty one when there is none.
    func load() -> Workspace
    /// Saves `workspace`, replacing the one saved before.
    func save(_ workspace: Workspace)
}
