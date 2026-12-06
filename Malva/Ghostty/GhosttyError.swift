/// The reasons libghostty can fail to start.
enum GhosttyError: Error {
    case initializationFailed
    case configurationFailed
    case appCreationFailed
}
