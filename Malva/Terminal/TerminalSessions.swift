import AppKit
import Carbon.HIToolbox
import GhosttyKit
import Observation

/// Keeps the view, and so the running shell, of every open terminal.
///
/// SwiftUI may rebuild its views at any time, but a libghostty surface lives as
/// long as its `NSView`. The views therefore live here, outside SwiftUI, and
/// `TerminalContainer` only shows the one that is selected.
///
/// It is `@Observable` only so SwiftUI can pass it in the environment. It has
/// no state for views to observe.
@MainActor
@Observable
final class TerminalSessions {
    /// Called when the shell of a terminal exits on its own.
    @ObservationIgnored var onShellExited: (Terminal.ID) -> Void = { _ in }
    /// The tasks waiting for the next command of each terminal to finish.
    @ObservationIgnored private var commandWaiters: [Terminal.ID: [CommandWaiter]] = [:]

    @ObservationIgnored private let runtime: GhosttyRuntime
    @ObservationIgnored private var views: [Terminal.ID: TerminalSurfaceView] = [:]

    /// A window that is never shown, where the shells of terminals that are not
    /// on screen start.
    @ObservationIgnored private lazy var parkingWindow: NSWindow = {
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 800, height: 600),
            styleMask: [.borderless],
            backing: .buffered,
            defer: false
        )
        window.isReleasedWhenClosed = false
        return window
    }()

    /// How long `sendControl` waits for the command it interrupts, as a program
    /// may ignore the key or take time to stop, like `docker compose up`.
    private static let interruptTimeout = Duration.seconds(30)

    /// A task waiting for the next command of a terminal to finish.
    private struct CommandWaiter {
        let id: UUID
        let continuation: CheckedContinuation<Int16?, Never>
    }

    init(runtime: GhosttyRuntime) {
        self.runtime = runtime
    }

    /// Types a command into a terminal and runs it with Return.
    ///
    /// Waits until the command has finished, and returns its exit code, or
    /// `nil` when the terminal's shell could not start or was closed meanwhile.
    func run(_ command: String, in terminalID: Terminal.ID, workingDirectory: String) async -> Int16? {
        guard let view = await readyView(for: terminalID, workingDirectory: workingDirectory) else { return nil }

        return await nextCommandExitCode(in: terminalID) {
            view.type(command)
            view.press(kVK_Return)
        }
    }

    /// Presses a key with Control in a terminal, such as Ctrl+C.
    ///
    /// When a command is running, waits until it has finished, for
    /// `interruptTimeout` at most. At a prompt, nothing finishes, so it
    /// returns at once. Does nothing when `letter` is not a lowercase ASCII letter.
    func sendControl(_ letter: Character, to terminalID: Terminal.ID, workingDirectory: String) async {
        guard let keyCode = GhosttyInput.keyCode(for: letter),
              let view = await readyView(for: terminalID, workingDirectory: workingDirectory)
        else { return }

        let press = { view.press(keyCode, modifiers: GHOSTTY_MODS_CTRL, character: letter) }
        guard await isRunningCommand(in: terminalID, view: view) else {
            press()
            return
        }
        _ = await nextCommandExitCode(in: terminalID, timeout: Self.interruptTimeout, after: press)
    }

    /// Returns the view of a terminal. The first call creates it, and its shell starts in `workingDirectory`.
    func view(for terminalID: Terminal.ID, workingDirectory: String) -> TerminalSurfaceView {
        if let view = views[terminalID] { return view }
        let view = TerminalSurfaceView(runtime: runtime, workingDirectory: workingDirectory)
        view.onClose = { [weak self] in self?.onShellExited(terminalID) }
        view.onCommandFinished = { [weak self] exitCode in
            self?.resumeWaiters(of: terminalID, returning: exitCode)
        }
        views[terminalID] = view
        return view
    }

    /// Ends the shells of the given terminals and frees their views.
    func closeTerminals(_ terminalIDs: Set<Terminal.ID>) {
        for id in terminalIDs {
            guard let view = views.removeValue(forKey: id) else { continue }
            view.destroy()
            view.removeFromSuperview()
            resumeWaiters(of: id, returning: nil)
        }
    }

    /// Returns whether a command is running in a terminal: one that Malva is waiting
    /// for, or, as libghostty sees it, one the user started.
    ///
    /// libghostty still sees a command that has just finished for a few
    /// milliseconds, so it is asked again a moment later.
    private func isRunningCommand(in terminalID: Terminal.ID, view: TerminalSurfaceView) async -> Bool {
        if commandWaiters[terminalID]?.isEmpty == false { return true }
        guard view.isRunningCommand else { return false }
        try? await Task.sleep(for: .milliseconds(100))
        return view.isRunningCommand
    }

    /// Does `action`, then waits until the next command of the terminal
    /// finishes, and returns its exit code.
    ///
    /// Every task waiting on the terminal gets the same exit code. `nil` when
    /// `timeout` passed first, or the terminal was closed.
    private func nextCommandExitCode(
        in terminalID: Terminal.ID,
        timeout: Duration? = nil,
        after action: () -> Void
    ) async -> Int16? {
        let waiter = UUID()
        return await withCheckedContinuation { continuation in
            commandWaiters[terminalID, default: []].append(CommandWaiter(id: waiter, continuation: continuation))
            action()

            guard let timeout else { return }
            Task { @MainActor [weak self] in
                try? await Task.sleep(for: timeout)
                self?.resumeWaiter(waiter, of: terminalID, returning: nil)
            }
        }
    }

    private func resumeWaiters(of terminalID: Terminal.ID, returning exitCode: Int16?) {
        for waiter in commandWaiters.removeValue(forKey: terminalID) ?? [] {
            waiter.continuation.resume(returning: exitCode)
        }
    }

    private func resumeWaiter(_ waiterID: UUID, of terminalID: Terminal.ID, returning exitCode: Int16?) {
        guard let index = commandWaiters[terminalID]?.firstIndex(where: { $0.id == waiterID }) else { return }
        commandWaiters[terminalID]?.remove(at: index).continuation.resume(returning: exitCode)
    }

    /// Returns the view of a terminal, with its shell started and showing its prompt,
    /// so it can be typed into. `nil` when the shell could not start.
    ///
    /// A shell only starts once its view is in a window, and `TerminalContainer`
    /// only shows the selected terminal. The view of a terminal that was never
    /// shown is therefore put in the parking window first. Showing it later
    /// moves it to the main window, and its shell keeps running.
    private func readyView(for terminalID: Terminal.ID, workingDirectory: String) async -> TerminalSurfaceView? {
        let view = view(for: terminalID, workingDirectory: workingDirectory)
        if view.surface == nil, view.window == nil {
            view.frame = parkingWindow.contentLayoutRect
            parkingWindow.contentView?.addSubview(view)
        }
        guard view.surface != nil else { return nil }

        await view.waitForPrompt()
        return view
    }
}
