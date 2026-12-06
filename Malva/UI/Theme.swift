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

    /// The background of a terminal, as a tab and as a sidebar row: the
    /// selection wins over the hover.
    static func itemBackground(isSelected: Bool = false, isHovered: Bool = false) -> Color {
        if isSelected { return itemSelected }
        return isHovered ? itemHovered : .clear
    }

    /// The color of a terminal's name, as a tab and as a sidebar row.
    static func itemText(isSelected: Bool = false) -> Color {
        isSelected ? primaryText : secondaryText
    }
}

/// The sizes of the window, from the design spec.
enum Metrics {
    static let sidebarWidth: CGFloat = 214
    static let sidebarPadding = EdgeInsets(top: 11, leading: 8, bottom: 8, trailing: 8)
    static let rowHeight: CGFloat = 31
    static let rowCornerRadius: CGFloat = 8
    static let childIndent: CGFloat = 36

    static let headerHeight: CGFloat = 56
    static let roundButtonSize: CGFloat = 34
    static let tabHeight: CGFloat = 32
    static let tabCloseButtonSize: CGFloat = 22

    /// The width that the window's traffic lights take, so controls start after them.
    static let trafficLightsWidth: CGFloat = 70
}

extension Color {
    /// A color from a `0xRRGGBB` value.
    init(hex: UInt32) {
        self.init(
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255
        )
    }
}
