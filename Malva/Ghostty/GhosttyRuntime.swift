import AppKit
import GhosttyKit
import os

/// Owns the libghostty app: its configuration, its event loop and the
/// callbacks that libghostty makes into Malva.
///
/// There is one runtime for the whole app. Each terminal is a surface of it
/// (`TerminalSurfaceView`).
///
/// libghostty calls the runtime callbacks from its own threads, so each
/// callback only moves the work to the main thread.
@MainActor
final class GhosttyRuntime {
    /// The libghostty app, which every surface belongs to.
    let app: ghostty_app_t
    private let config: ghostty_config_t

    /// The runtime of the app, for the C callbacks, which cannot capture context.
    private static var current: GhosttyRuntime?
    private var notificationTokens: [any NSObjectProtocol] = []

    /// Creates the runtime and starts libghostty.
    ///
    /// The configuration is Malva's defaults (`defaults.ghostty` in the bundle),
    /// then the user's own Ghostty configuration, which wins.
    init() throws(GhosttyError) {
        Self.exportResourcesDirectory()
        guard ghostty_init(UInt(CommandLine.argc), CommandLine.unsafeArgv) == GHOSTTY_SUCCESS else {
            throw .initializationFailed
        }
        Self.restoreNumberFormat()
        guard let config = ghostty_config_new() else { throw .configurationFailed }
        if let defaults = Bundle.main.path(forResource: "defaults", ofType: "ghostty") {
            ghostty_config_load_file(config, defaults)
        }
        ghostty_config_load_default_files(config)
        ghostty_config_load_recursive_files(config)
        ghostty_config_finalize(config)

        var runtimeConfig = Self.makeRuntimeConfig()
        guard let app = ghostty_app_new(&runtimeConfig, config) else {
            ghostty_config_free(config)
            throw .appCreationFailed
        }
        self.app = app
        self.config = config
        observeApplicationFocus()
        Self.current = self
    }

    /// Runs the pending work of libghostty. libghostty asks for it through the wakeup callback.
    func tick() {
        ghostty_app_tick(app)
    }

    private func observeApplicationFocus() {
        let center = NotificationCenter.default
        let focusChanges: [(Notification.Name, Bool)] = [
            (NSApplication.didBecomeActiveNotification, true),
            (NSApplication.didResignActiveNotification, false),
        ]
        notificationTokens = focusChanges.map { name, isFocused in
            center.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                MainActor.assumeIsolated {
                    guard let self else { return }
                    ghostty_app_set_focus(self.app, isFocused)
                }
            }
        }
    }

    /// Points libghostty at the bundled themes and shell integration.
    ///
    /// libghostty reads `GHOSTTY_RESOURCES_DIR` and finds the terminfo database
    /// in the sibling `terminfo` folder. It must be set before `ghostty_init`.
    private static func exportResourcesDirectory() {
        guard let resources = Bundle.main.resourceURL?.appending(path: "ghostty") else { return }
        setenv("GHOSTTY_RESOURCES_DIR", resources.path, 1)
    }

    /// Sets the process's number format back to the C locale.
    ///
    /// `ghostty_init` switches the whole process to the user's locale. In a
    /// locale with a decimal comma, such as French, macOS then reads the sizes
    /// of SF Symbols wrong and draws them nearly invisible. Only the number
    /// format is restored, so the shell keeps the user's language.
    private static func restoreNumberFormat() {
        setlocale(LC_NUMERIC, "C")
    }

    /// Creates the callbacks that libghostty makes into Malva.
    private nonisolated static func makeRuntimeConfig() -> ghostty_runtime_config_s {
        ghostty_runtime_config_s(
            userdata: nil,
            supports_selection_clipboard: false,
            wakeup_cb: { _ in
                DispatchQueue.main.async { MainActor.assumeIsolated { GhosttyRuntime.current?.tick() } }
            },
            action_cb: { _, target, action in
                GhosttyActions.handle(action, for: target)
            },
            read_clipboard_cb: { userdata, _, state, _, _, _ in
                GhosttyClipboard.read(surfaceUserdata: userdata, state: state)
            },
            confirm_read_clipboard_cb: { userdata, _, state, _ in
                GhosttyClipboard.denyRead(surfaceUserdata: userdata, state: state)
            },
            write_clipboard_cb: { _, _, contents, count, needsConfirmation in
                GhosttyClipboard.write(contents: contents, count: count, needsConfirmation: needsConfirmation)
            },
            close_surface_cb: { userdata, _ in
                let address = SurfaceAddress(userdata)
                DispatchQueue.main.async {
                    MainActor.assumeIsolated { TerminalSurfaceView.live(at: address)?.surfaceDidClose() }
                }
            }
        )
    }
}
