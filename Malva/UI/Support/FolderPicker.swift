import AppKit

/// Asks the user for a folder to open as a project.
enum FolderPicker {
    /// Shows an open panel for folders.
    ///
    /// - Returns: The chosen folder, or `nil` when the user cancels.
    @MainActor
    static func chooseFolder() -> URL? {
        let panel = NSOpenPanel()
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.allowsMultipleSelection = false
        panel.prompt = "Open"
        return panel.runModal() == .OK ? panel.url : nil
    }
}
