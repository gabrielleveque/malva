import AppKit
import GhosttyKit

/// The view of one terminal. It hosts a libghostty surface, which runs the
/// shell and draws into the layer of this view.
///
/// `TerminalSessions` keeps one view for each terminal, so the shell keeps
/// running while another terminal is on screen. The surface is created the
/// first time the view is in a window with a size, and freed by `destroy()`.
///
/// Keyboard input is in `TerminalSurfaceView+Keyboard.swift`, input methods in
/// `TerminalSurfaceView+TextInput.swift` and mouse input in
/// `TerminalSurfaceView+Mouse.swift`.
@MainActor
final class TerminalSurfaceView: NSView {
    /// The libghostty surface, from the first time the view is in a window
    /// with a size until `destroy()`.
    private(set) var surface: ghostty_surface_t?

    /// Called when the shell exits.
    var onClose: () -> Void = {}

    /// The text that `insertText` collects while `keyDown` runs. `nil` outside `keyDown`.
    var textTypedDuringKeyDown: [String]?

    /// The text that an input method is composing, such as an accent before its letter.
    var markedText = NSMutableAttributedString()

    /// Called with the exit code of each command that finishes in the shell.
    var onCommandFinished: (Int16) -> Void = { _ in }

    /// Whether the shell has shown its first prompt, and so reads what is typed.
    private var hasShownPrompt = false
    private var promptWaiters: [CheckedContinuation<Void, Never>] = []

    private let runtime: GhosttyRuntime
    private let workingDirectory: String

    /// How long `waitForPrompt()` waits for a shell that never reports its prompt.
    private static let promptTimeout = Duration.seconds(5)

    /// Every view that has a surface, so a libghostty callback can find its view.
    private static let liveViews = NSHashTable<TerminalSurfaceView>.weakObjects()

    init(runtime: GhosttyRuntime, workingDirectory: String) {
        self.runtime = runtime
        self.workingDirectory = workingDirectory
        super.init(frame: .zero)
    }

    @available(*, unavailable)
    required init?(coder _: NSCoder) {
        nil
    }

    /// Returns the view whose surface has `address` as its userdata, if that view still exists.
    static func live(at address: SurfaceAddress) -> TerminalSurfaceView? {
        liveViews.allObjects.first { $0.address == address }
    }

    /// The address of this view, which is its surface's userdata.
    var address: SurfaceAddress {
        SurfaceAddress(Unmanaged.passUnretained(self).toOpaque())
    }

    /// Ends the shell and frees the surface. The view cannot be used again.
    func destroy() {
        guard let surface else { return }
        Self.liveViews.remove(self)
        ghostty_surface_free(surface)
        self.surface = nil
    }

    /// Reports that libghostty closed the surface, because its shell exited.
    func surfaceDidClose() {
        onClose()
    }

    /// Runs a libghostty keybinding action, such as `copy_to_clipboard`.
    func performBindingAction(_ action: String) {
        guard let surface else { return }
        _ = action.withCString { ghostty_surface_binding_action(surface, $0, UInt(action.utf8.count)) }
    }

    /// Sends text to the shell, as if it was pasted: a shell such as zsh then
    /// waits for Return before running it.
    func type(_ text: String) {
        guard let surface else { return }
        ghostty_surface_text(surface, text, UInt(text.utf8.count))
    }

    /// Presses and releases a key, such as `kVK_Return`, with modifiers.
    ///
    /// `character` is the key's character without modifiers, such as "c" for
    /// Ctrl+C: libghostty needs it to encode a key with Control.
    func press(_ keyCode: Int, modifiers: ghostty_input_mods_e = GHOSTTY_MODS_NONE, character: Character? = nil) {
        guard let surface else { return }
        var key = ghostty_input_key_s()
        key.keycode = UInt32(keyCode)
        key.mods = modifiers
        key.consumed_mods = GHOSTTY_MODS_NONE
        key.unshifted_codepoint = character?.unicodeScalars.first?.value ?? 0
        key.text = nil
        key.composing = false

        key.action = GHOSTTY_ACTION_PRESS
        _ = ghostty_surface_key(surface, key)
        key.action = GHOSTTY_ACTION_RELEASE
        _ = ghostty_surface_key(surface, key)
    }

    /// Reports that a command finished in the shell. libghostty knows it from
    /// its shell integration, which marks where each command starts and ends.
    func commandDidFinish(exitCode: Int16) {
        onCommandFinished(exitCode)
    }

    /// Whether a command is running in the shell, rather than the shell
    /// waiting at its prompt. libghostty knows it from its shell integration.
    ///
    /// Right after a command finishes, it is still true for a few milliseconds,
    /// until the shell draws its next prompt.
    var isRunningCommand: Bool {
        guard let surface else { return false }
        return ghostty_surface_needs_confirm_quit(surface)
    }

    /// Waits until the shell has shown its first prompt.
    ///
    /// Text typed before then could be lost while the shell starts. A shell
    /// without libghostty's shell integration never reports its prompt, so the
    /// wait ends after a few seconds anyway.
    func waitForPrompt() async {
        guard !hasShownPrompt else { return }
        await withCheckedContinuation { promptWaiters.append($0) }
    }

    /// Reports that the shell is showing a prompt. The shell integration
    /// reports the current directory just before each prompt.
    func shellDidShowPrompt() {
        guard !hasShownPrompt else { return }
        hasShownPrompt = true
        promptWaiters.forEach { $0.resume() }
        promptWaiters = []
    }

    @objc func copy(_: Any?) {
        performBindingAction("copy_to_clipboard")
    }

    @objc func paste(_: Any?) {
        performBindingAction("paste_from_clipboard")
    }

    override func selectAll(_: Any?) {
        performBindingAction("select_all")
    }

    override var acceptsFirstResponder: Bool {
        true
    }

    override var mouseDownCanMoveWindow: Bool {
        false
    }

    override func resetCursorRects() {
        addCursorRect(bounds, cursor: .iBeam)
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        createSurfaceIfNeeded()
        updateSurfaceSize()
        if let surface {
            ghostty_surface_set_occlusion(surface, window != nil)
        }
    }

    override func setFrameSize(_ newSize: NSSize) {
        super.setFrameSize(newSize)
        createSurfaceIfNeeded()
        updateSurfaceSize()
    }

    override func viewDidChangeBackingProperties() {
        super.viewDidChangeBackingProperties()
        updateSurfaceSize()
    }

    override func becomeFirstResponder() -> Bool {
        let accepted = super.becomeFirstResponder()
        if accepted, let surface {
            ghostty_surface_set_focus(surface, true)
        }
        return accepted
    }

    override func resignFirstResponder() -> Bool {
        let accepted = super.resignFirstResponder()
        if accepted, let surface {
            ghostty_surface_set_focus(surface, false)
        }
        return accepted
    }

    private func createSurfaceIfNeeded() {
        guard surface == nil, let window, bounds.width > 0, bounds.height > 0 else { return }

        let pixelSize = convertToBacking(bounds).size
        var config = ghostty_surface_config_new()
        config.platform_tag = GHOSTTY_PLATFORM_MACOS
        config.platform = ghostty_platform_u(macos: ghostty_platform_macos_s(nsview: address.pointer))
        config.userdata = address.pointer
        config.scale_factor = window.backingScaleFactor
        config.context = GHOSTTY_SURFACE_CONTEXT_TAB
        config.initial_width_px = UInt32(pixelSize.width)
        config.initial_height_px = UInt32(pixelSize.height)

        surface = workingDirectory.withCString { directory in
            config.working_directory = directory
            return ghostty_surface_new(runtime.app, &config)
        }
        guard let surface else { return }

        Self.liveViews.add(self)
        ghostty_surface_set_focus(surface, window.firstResponder === self)

        Task {
            try? await Task.sleep(for: Self.promptTimeout)
            shellDidShowPrompt()
        }
    }

    private func updateSurfaceSize() {
        guard let surface, let window else { return }
        let scale = window.backingScaleFactor
        ghostty_surface_set_content_scale(surface, scale, scale)

        let pixelSize = convertToBacking(bounds).size
        guard pixelSize.width > 0, pixelSize.height > 0 else { return }
        ghostty_surface_set_size(surface, UInt32(pixelSize.width), UInt32(pixelSize.height))
    }
}
