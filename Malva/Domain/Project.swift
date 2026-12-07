import Foundation

/// A folder on disk and the terminals opened in it.
struct Project: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String
    var path: String
    var terminals: [Terminal]
    var isExpanded: Bool
    /// Where the startup scripts are. It is not saved: a project is stopped at launch.
    var status: Status = .stopped

    private enum CodingKeys: String, CodingKey {
        case id, name, path, terminals, isExpanded
    }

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

extension Project {
    /// Where the startup scripts of a project are.
    enum Status: Equatable {
        case stopping
        case stopped
        case starting
        case started
        case failed(exitCode: Int16)
    }
}
