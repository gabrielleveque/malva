import Foundation

/// A folder on disk and the terminals opened in it.
struct Project: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var path: String
    var terminals: [Terminal]
    var isExpanded: Bool

    init(id: UUID = UUID(), name: String, path: String, terminals: [Terminal] = [], isExpanded: Bool = true) {
        self.id = id
        self.name = name
        self.path = path
        self.terminals = terminals
        self.isExpanded = isExpanded
    }

    /// Creates a project for a folder, named after its last path component.
    init(folder: URL) {
        self.init(name: folder.lastPathComponent, path: folder.path)
    }
}
