import Foundation

/// A shell session, shown as a tab in the header and as a row in the sidebar.
struct Terminal: Identifiable, Codable, Equatable {
    static let defaultName = "zsh"

    let id: UUID
    var name: String
    var startScript: String = ""
    var stopScript: String = ""
    var waitsForCompletion = false

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)

        id = try container.decode(UUID.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        startScript = try container.decodeIfPresent(String.self, forKey: .startScript) ?? ""
        stopScript = try container.decodeIfPresent(String.self, forKey: .stopScript) ?? ""
        waitsForCompletion = try container.decodeIfPresent(Bool.self, forKey: .waitsForCompletion) ?? false
    }

    init(id: UUID = UUID(), name: String = Self.defaultName) {
        self.id = id
        self.name = name
    }

    mutating func rename(_ name: String) {
        self.name = name
    }
}
