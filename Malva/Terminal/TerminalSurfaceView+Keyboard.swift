import AppKit
import GhosttyKit

/// Keyboard input.
///
/// A key press goes through `interpretKeyEvents` first, so macOS input methods
/// (dead keys, accents, Japanese and Chinese input) can compose text. The text
/// they commit arrives in `insertText` (`TerminalSurfaceView+TextInput.swift`)
/// and is then sent to libghostty with the key that typed it.
extension TerminalSurfaceView {
    override func keyDown(with event: NSEvent) {
        guard let surface else { return super.keyDown(with: event) }
        let action = event.isARepeat ? GHOSTTY_ACTION_REPEAT : GHOSTTY_ACTION_PRESS
        let flags = event.modifierFlags.intersection(.deviceIndependentFlagsMask)

        if flags.contains(.command) || (flags.contains(.control) && !flags.contains(.option) && !hasMarkedText()) {
            let text = flags.contains(.command) ? nil : event.charactersIgnoringModifiers
            send(GhosttyInput.keyEvent(from: event, action: action), text: text, to: surface)
            return
        }

        let wasComposing = hasMarkedText()
        let translated = translatedForOptionKey(event, surface: surface)
        textTypedDuringKeyDown = []
        interpretKeyEvents([translated])
        let typed = textTypedDuringKeyDown ?? []
        textTypedDuringKeyDown = nil

        var key = GhosttyInput.keyEvent(from: event, action: action)
        key.consumed_mods = GhosttyInput.consumedModifiers(from: translated.modifierFlags)

        if !typed.isEmpty {
            typed.forEach { send(key, text: $0, to: surface) }
        } else if hasMarkedText() || wasComposing {
            key.composing = true
            send(key, text: nil, to: surface)
        } else {
            let text = GhosttyInput.typedText(of: translated)
            if text == nil { key.consumed_mods = GHOSTTY_MODS_NONE }
            send(key, text: text, to: surface)
        }
    }

    override func keyUp(with event: NSEvent) {
        guard let surface else { return }
        send(GhosttyInput.keyEvent(from: event, action: GHOSTTY_ACTION_RELEASE), text: nil, to: surface)
    }

    override func flagsChanged(with event: NSEvent) {
        guard let surface else { return }
        let action = GhosttyInput.isModifierPress(event) ? GHOSTTY_ACTION_PRESS : GHOSTTY_ACTION_RELEASE
        send(GhosttyInput.keyEvent(from: event, action: action), text: nil, to: surface)
    }

    /// Gives Malva's menu shortcuts priority, then libghostty's keybindings.
    override func performKeyEquivalent(with event: NSEvent) -> Bool {
        guard event.type == .keyDown, window?.firstResponder === self, let surface else { return false }
        if NSApp.mainMenu?.performKeyEquivalent(with: event) == true { return true }

        let key = GhosttyInput.keyEvent(from: event, action: GHOSTTY_ACTION_PRESS)
        let text = event.charactersIgnoringModifiers ?? ""
        return text.withCString { pointer in
            var binding = key
            binding.text = pointer
            guard ghostty_surface_key_is_binding(surface, binding, nil) else { return false }
            _ = ghostty_surface_key(surface, binding)
            return true
        }
    }

    override func doCommand(by _: Selector) {}

    private func send(_ key: ghostty_input_key_s, text: String?, to surface: ghostty_surface_t) {
        guard let text else {
            _ = ghostty_surface_key(surface, key)
            return
        }
        text.withCString { pointer in
            var keyWithText = key
            keyWithText.text = pointer
            _ = ghostty_surface_key(surface, keyWithText)
        }
    }

    /// Returns the event as macOS should interpret it, given libghostty's `macos-option-as-alt` setting.
    ///
    /// With that setting, the Option key is Alt for the program and must not
    /// type special characters, so it is removed before the text is interpreted.
    private func translatedForOptionKey(_ event: NSEvent, surface: ghostty_surface_t) -> NSEvent {
        let modifiers = GhosttyInput.modifiers(from: event.modifierFlags)
        let translatedModifiers = ghostty_surface_key_translation_mods(surface, modifiers)
        guard modifiers.rawValue & GHOSTTY_MODS_ALT.rawValue != 0,
              translatedModifiers.rawValue & GHOSTTY_MODS_ALT.rawValue == 0
        else { return event }

        let flags = event.modifierFlags.subtracting(.option)
        return NSEvent.keyEvent(
            with: event.type,
            location: event.locationInWindow,
            modifierFlags: flags,
            timestamp: event.timestamp,
            windowNumber: event.windowNumber,
            context: nil,
            characters: event.characters(byApplyingModifiers: flags) ?? "",
            charactersIgnoringModifiers: event.charactersIgnoringModifiers ?? "",
            isARepeat: event.isARepeat,
            keyCode: event.keyCode
        ) ?? event
    }
}
