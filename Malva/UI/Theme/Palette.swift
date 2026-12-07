import SwiftUI

/// The colors of the window, from the design spec.
///
/// The terminal's own colors and font are Ghostty settings (`defaults.ghostty`).
enum Palette {
    static let sidebarBackground = Color(hex: 0x202123)
    static let sidebarBorder = Color(hex: 0x2A2C2E)
    static let rowIcon = Color(hex: 0xA5A6A8)
    static let treeConnector = Color(hex: 0x6C6E72)

    static let contentBackground = Color(hex: 0x121416)
    static let primaryText = Color.white
    static let secondaryText = Color(hex: 0x8D8E90)

    static let tabBarFill = Color(hex: 0x222425)
    static let tabBarBorder = Color(hex: 0x2A2C2E)

    /// The background of the selected terminal, as a tab and as a sidebar row.
    static let itemSelected = Color(hex: 0x3A3C3D)
    /// The background of a terminal under the mouse, as a tab and as a sidebar row.
    static let itemHovered = Color(hex: 0x2E3031)
    /// The circle behind a small icon button, such as close or new tab, under the mouse.
    static let iconButtonHovered = Color(hex: 0x55585A)

    static let roundButtonFill = Color(hex: 0x2C2E2F)
    static let roundButtonBorder = Color(hex: 0x444647)

    /// Returns the background of a terminal, as a tab and as a sidebar row: the
    /// selection wins over the hover.
    static func itemBackground(isSelected: Bool = false, isHovered: Bool = false) -> Color {
        if isSelected { return itemSelected }
        return isHovered ? itemHovered : .clear
    }

    /// Returns the color of a terminal's name, as a tab and as a sidebar row.
    static func itemText(isSelected: Bool = false) -> Color {
        isSelected ? primaryText : secondaryText
    }
}
