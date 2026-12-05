import Foundation

/// A shell session, shown as a tab in the header and as a row in the sidebar.
struct Terminal: Identifiable, Codable, Equatable {
    static let defaultName = "zsh"

    let id: UUID
    public var name: String

    init(id: UUID = UUID(), name: String = Self.defaultName) {
        self.id = id
        self.name = name
    }

    mutating func rename(_ name: String) {
        self.name = name
    }
}
