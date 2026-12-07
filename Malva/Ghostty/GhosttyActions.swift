import Foundation
import GhosttyKit

/// The actions that libghostty asks Malva to perform, such as reporting that a command finished.
///
/// libghostty may call from its own threads, so each action copies what it
/// needs and continues on the main thread.
enum GhosttyActions {
    /// Performs an action for its target, and returns whether Malva handled it.
    /// libghostty does its default for the others.
    static func handle(_ action: ghostty_action_s, for target: ghostty_target_s) -> Bool {
        switch action.tag {
        case GHOSTTY_ACTION_COMMAND_FINISHED:
            guard target.tag == GHOSTTY_TARGET_SURFACE, let surface = target.target.surface else { return false }
            let address = SurfaceAddress(ghostty_surface_userdata(surface))
            let exitCode = action.action.command_finished.exit_code

            DispatchQueue.main.async {
                MainActor.assumeIsolated {
                    TerminalSurfaceView.live(at: address)?.commandDidFinish(exitCode: exitCode)
                }
            }
            return true
        case GHOSTTY_ACTION_PWD:
            guard target.tag == GHOSTTY_TARGET_SURFACE, let surface = target.target.surface else { return false }
            let address = SurfaceAddress(ghostty_surface_userdata(surface))

            DispatchQueue.main.async {
                MainActor.assumeIsolated {
                    TerminalSurfaceView.live(at: address)?.shellDidShowPrompt()
                }
            }
            return true
        default:
            return false
        }
    }
}
