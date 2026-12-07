import Foundation

/// One line of a start or stop script, as Malva reads it.
enum ScriptLine: Equatable {
    /// A command that the shell runs.
    case shell(String)
    /// A press of a letter key with Control, written `send_control("c")`.
    case sendControl(Character)
    /// A Malva command that Malva does not know. The script stops there.
    case unknown(String)

    private nonisolated(unsafe) static let malvaCommand = /\s*(\w+)\((.*)\)\s*/
    private nonisolated(unsafe) static let quotedLetter = /"([A-Za-z])"/

    /// Returns the lines of `script` to run, without blank lines and `#` comments.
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
