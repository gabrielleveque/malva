import Foundation
import os

/// Loads and saves the workspace.
protocol WorkspaceRepository {
    func load() -> Workspace
    func save(_ workspace: Workspace)
}

/// Keeps the workspace as a JSON file, by default
/// `~/Library/Application Support/Malva/workspace.json`.
///
/// Only the layout is saved. The shells themselves end when Malva quits, and
/// each terminal starts a new shell at the next launch.
struct FileWorkspaceRepository: WorkspaceRepository {
    private let fileURL: URL
    private let logger = Logger(subsystem: "com.gabrielleveque.malva", category: "WorkspaceRepository")

    init(fileURL: URL = Self.defaultFileURL) {
        self.fileURL = fileURL
    }

    static var defaultFileURL: URL {
        URL.applicationSupportDirectory
            .appending(path: "Malva", directoryHint: .isDirectory)
            .appending(path: "workspace.json")
    }

    func load() -> Workspace {
        guard let data = try? Data(contentsOf: fileURL) else { return Workspace() }
        do {
            return try JSONDecoder().decode(Workspace.self, from: data)
        } catch {
            logger.error("Cannot read \(fileURL.path, privacy: .public): \(error, privacy: .public)")
            return Workspace()
        }
    }

    func save(_ workspace: Workspace) {
        do {
            try FileManager.default.createDirectory(
                at: fileURL.deletingLastPathComponent(),
                withIntermediateDirectories: true
            )
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            try encoder.encode(workspace).write(to: fileURL, options: .atomic)
        } catch {
            logger.error("Cannot write \(fileURL.path, privacy: .public): \(error, privacy: .public)")
        }
    }
}
