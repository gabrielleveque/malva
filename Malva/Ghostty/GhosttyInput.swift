import AppKit
import Carbon.HIToolbox
import GhosttyKit

/// Translates AppKit input events into the input types of libghostty.
enum GhosttyInput {
    /// The macOS key code of each letter key.
    private static let letterKeyCodes: [Character: Int] = [
        "a": kVK_ANSI_A, "b": kVK_ANSI_B, "c": kVK_ANSI_C, "d": kVK_ANSI_D, "e": kVK_ANSI_E,
        "f": kVK_ANSI_F, "g": kVK_ANSI_G, "h": kVK_ANSI_H, "i": kVK_ANSI_I, "j": kVK_ANSI_J,
        "k": kVK_ANSI_K, "l": kVK_ANSI_L, "m": kVK_ANSI_M, "n": kVK_ANSI_N, "o": kVK_ANSI_O,
        "p": kVK_ANSI_P, "q": kVK_ANSI_Q, "r": kVK_ANSI_R, "s": kVK_ANSI_S, "t": kVK_ANSI_T,
        "u": kVK_ANSI_U, "v": kVK_ANSI_V, "w": kVK_ANSI_W, "x": kVK_ANSI_X, "y": kVK_ANSI_Y,
        "z": kVK_ANSI_Z,
    ]

    /// Returns the libghostty key event for an AppKit key event, with no text.
    static func keyEvent(from event: NSEvent, action: ghostty_input_action_e) -> ghostty_input_key_s {
        var key = ghostty_input_key_s()
        key.action = action
        key.keycode = UInt32(event.keyCode)
        key.mods = modifiers(from: event.modifierFlags)
        key.consumed_mods = GHOSTTY_MODS_NONE
        key.unshifted_codepoint = unshiftedCodepoint(of: event)
        key.text = nil
        key.composing = false
        return key
    }

    /// Returns the libghostty modifiers for AppKit modifier flags.
    static func modifiers(from flags: NSEvent.ModifierFlags) -> ghostty_input_mods_e {
        var modifiers = GHOSTTY_MODS_NONE.rawValue
        if flags.contains(.shift) { modifiers |= GHOSTTY_MODS_SHIFT.rawValue }
        if flags.contains(.control) { modifiers |= GHOSTTY_MODS_CTRL.rawValue }
        if flags.contains(.option) { modifiers |= GHOSTTY_MODS_ALT.rawValue }
        if flags.contains(.command) { modifiers |= GHOSTTY_MODS_SUPER.rawValue }
        if flags.contains(.capsLock) { modifiers |= GHOSTTY_MODS_CAPS.rawValue }
        return ghostty_input_mods_e(rawValue: modifiers)
    }

    /// Returns the modifiers that produced the text of a key event, which the program must not see again.
    static func consumedModifiers(from flags: NSEvent.ModifierFlags) -> ghostty_input_mods_e {
        var modifiers = GHOSTTY_MODS_NONE.rawValue
        if flags.contains(.shift) { modifiers |= GHOSTTY_MODS_SHIFT.rawValue }
        if flags.contains(.option) { modifiers |= GHOSTTY_MODS_ALT.rawValue }
        return ghostty_input_mods_e(rawValue: modifiers)
    }

    /// Returns whether a `flagsChanged` event is the press of its modifier key, not its release.
    static func isModifierPress(_ event: NSEvent) -> Bool {
        let flags = event.modifierFlags
        switch Int(event.keyCode) {
        case kVK_Shift, kVK_RightShift: return flags.contains(.shift)
        case kVK_Option, kVK_RightOption: return flags.contains(.option)
        case kVK_Control, kVK_RightControl: return flags.contains(.control)
        case kVK_Command, kVK_RightCommand: return flags.contains(.command)
        case kVK_CapsLock: return flags.contains(.capsLock)
        default: return false
        }
    }

    /// Returns the text that a key event types, without control characters and function-key codes.
    static func typedText(of event: NSEvent) -> String? {
        guard let text = event.characters, let scalar = text.unicodeScalars.first else { return nil }
        let isControl = scalar.value < 0x20
        let isFunctionKey = (0xF700 ... 0xF8FF).contains(scalar.value)
        return isControl || isFunctionKey ? nil : text
    }

    /// Returns the libghostty mouse button of a mouse event.
    static func mouseButton(for event: NSEvent) -> ghostty_input_mouse_button_e {
        switch event.buttonNumber {
        case 0: GHOSTTY_MOUSE_LEFT
        case 1: GHOSTTY_MOUSE_RIGHT
        default: GHOSTTY_MOUSE_MIDDLE
        }
    }

    /// Returns the scroll modifiers of libghostty for a scroll event: bit 0 is a
    /// precise (trackpad) scroll, bits 1 to 3 are the momentum phase.
    static func scrollModifiers(for event: NSEvent) -> ghostty_input_scroll_mods_t {
        var modifiers: ghostty_input_scroll_mods_t = event.hasPreciseScrollingDeltas ? 1 : 0
        let momentum: ghostty_input_scroll_mods_t = switch event.momentumPhase {
        case .began: 1
        case .stationary: 2
        case .changed: 3
        case .ended: 4
        case .cancelled: 5
        case .mayBegin: 6
        default: 0
        }
        modifiers |= momentum << 1
        return modifiers
    }

    /// Returns the macOS key code of a letter key, such as `kVK_ANSI_C` for "c",
    /// or `nil` when `letter` is not a lowercase ASCII letter.
    static func keyCode(for letter: Character) -> Int? {
        letterKeyCodes[letter]
    }

    private static func unshiftedCodepoint(of event: NSEvent) -> UInt32 {
        guard event.type == .keyDown || event.type == .keyUp,
              let scalar = event.characters(byApplyingModifiers: [])?.unicodeScalars.first
        else { return 0 }
        return scalar.value
    }
}
