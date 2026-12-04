import Foundation

/// A shell session, shown as a tab in the header and as a row in the sidebar.
struct Terminal: Identifiable, Codable, Equatable {
    let id: UUID
    var name: String

    init(id: UUID = UUID(), name: String) {
        self.id = id
        self.name = name
    }

    /// The name of a new terminal: `zsh`, then `zsh 2`, `zsh 3`, and so on.
    ///
    /// - Parameter takenNames: The names of the other terminals of the same project.
    /// - Returns: The first name in the sequence that is not taken.
    static func nextName(avoiding takenNames: [String]) -> String {
        let baseName = "zsh"
        var candidate = baseName
        var index = 1
        while takenNames.contains(candidate) {
            index += 1
            candidate = "\(baseName) \(index)"
        }
        return candidate
    }
}
