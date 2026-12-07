import AppKit
import Carbon.HIToolbox
import GhosttyKit

/// Translates AppKit input events into the input types of libghostty.
enum GhosttyInput {
    /// The libghostty key event for an AppKit key event, with no text.
    static func keyEvent(from event: NSEvent, action: ghostty_input_action_e) -> ghostty_input_key_s {
        var key = ghostty_input_key_s()
        key.action = action
        key.keycode = UInt32(event.keyCode)
        key.mods = mods(from: event.modifierFlags)
        key.consumed_mods = GHOSTTY_MODS_NONE
        key.unshifted_codepoint = unshiftedCodepoint(of: event)
        key.text = nil
        key.composing = false
        return key
    }

    static func mods(from flags: NSEvent.ModifierFlags) -> ghostty_input_mods_e {
        var mods = GHOSTTY_MODS_NONE.rawValue
        if flags.contains(.shift) { mods |= GHOSTTY_MODS_SHIFT.rawValue }
        if flags.contains(.control) { mods |= GHOSTTY_MODS_CTRL.rawValue }
        if flags.contains(.option) { mods |= GHOSTTY_MODS_ALT.rawValue }
        if flags.contains(.command) { mods |= GHOSTTY_MODS_SUPER.rawValue }
        if flags.contains(.capsLock) { mods |= GHOSTTY_MODS_CAPS.rawValue }
        return ghostty_input_mods_e(rawValue: mods)
    }

    /// The modifiers that produced the text of a key event, which the program must not see again.
    static func consumedMods(from flags: NSEvent.ModifierFlags) -> ghostty_input_mods_e {
        var mods = GHOSTTY_MODS_NONE.rawValue
        if flags.contains(.shift) { mods |= GHOSTTY_MODS_SHIFT.rawValue }
        if flags.contains(.option) { mods |= GHOSTTY_MODS_ALT.rawValue }
        return ghostty_input_mods_e(rawValue: mods)
    }

    /// Whether a `flagsChanged` event is the press of its modifier key, not its release.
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

    /// The text that a key event types, without control characters and function-key codes.
    static func typedText(of event: NSEvent) -> String? {
        guard let text = event.characters, let scalar = text.unicodeScalars.first else { return nil }
        let isControl = scalar.value < 0x20
        let isFunctionKey = (0xF700 ... 0xF8FF).contains(scalar.value)
        return isControl || isFunctionKey ? nil : text
    }

    static func mouseButton(for event: NSEvent) -> ghostty_input_mouse_button_e {
        switch event.buttonNumber {
        case 0: GHOSTTY_MOUSE_LEFT
        case 1: GHOSTTY_MOUSE_RIGHT
        default: GHOSTTY_MOUSE_MIDDLE
        }
    }

    /// The scroll modifiers of libghostty: bit 0 is a precise (trackpad) scroll,
    /// bits 1 to 3 are the momentum phase.
    static func scrollMods(for event: NSEvent) -> ghostty_input_scroll_mods_t {
        var mods: ghostty_input_scroll_mods_t = event.hasPreciseScrollingDeltas ? 1 : 0
        let momentum: ghostty_input_scroll_mods_t = switch event.momentumPhase {
        case .began: 1
        case .stationary: 2
        case .changed: 3
        case .ended: 4
        case .cancelled: 5
        case .mayBegin: 6
        default: 0
        }
        mods |= momentum << 1
        return mods
    }

    /// The macOS key code of a letter key, such as `kVK_ANSI_C` for "c".
    /// If the specified key code is not found `kVK_ANSI_C` is returned as default
    static func keyCode(for letter: Character) -> Int {
        switch letter {
        case "c": kVK_ANSI_C
        case "d": kVK_ANSI_D
        case "z": kVK_ANSI_Z
        default: kVK_ANSI_C
        }
    }

    private static func unshiftedCodepoint(of event: NSEvent) -> UInt32 {
        guard event.type == .keyDown || event.type == .keyUp,
              let scalar = event.characters(byApplyingModifiers: [])?.unicodeScalars.first
        else { return 0 }
        return scalar.value
    }
}
