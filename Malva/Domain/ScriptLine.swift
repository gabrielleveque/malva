import SwiftUI

/// One line of a start or stop script, as Malva reads it.
enum ScriptLine: Equatable {
    case shell(String)
    case sendControl(Character)
    case unknown(String)

    nonisolated(unsafe) private static let malvaCommand = /\s*(\w+)\((.*)\)\s*/
    nonisolated(unsafe) private static let quotedLetter = /"([A-Za-z])"/

    /// The lines to run, without blank lines and `#` comments.
    static func lines(of script: String) -> [ScriptLine] {
        script.split(separator: "\n").compactMap { line in
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty || trimmed.hasPrefix("#") { return nil }

            guard let command = trimmed.wholeMatch(of: malvaCommand) else { return .shell(trimmed) }
            switch command.1 {
            case "send_control":
                guard let letter = command.2.wholeMatch(of: quotedLetter) else { return .unknown(trimmed) }
                return .sendControl(Character(letter.1.lowercased()))
            default:
                return .unknown(trimmed)
            }
        }
    }
}
