import Foundation

/// A shell session, shown as a tab in the header and as a row in the sidebar.
struct Terminal: Identifiable, Codable, Equatable {
    /// The name of a new terminal, and of a terminal whose name is blank.
    static let defaultName = "zsh"

    let id: UUID
    var name: String
    /// What the terminal types when its project starts.
    var startScript = ""
    /// What the terminal types when its project stops.
    var stopScript = ""
    /// Whether the next terminal waits for this start script to finish.
    var waitsForCompletion = false

    init(id: UUID = UUID(), name: String = Self.defaultName) {
        self.id = id
        self.name = name
    }
}

extension Terminal {
    /// Decodes a terminal. The scripts are optional, so a workspace saved
    /// before they existed still loads.
    init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        startScript = try container.decodeIfPresent(String.self, forKey: .startScript) ?? ""
        stopScript = try container.decodeIfPresent(String.self, forKey: .stopScript) ?? ""
        waitsForCompletion = try container.decodeIfPresent(Bool.self, forKey: .waitsForCompletion) ?? false
    }
}
