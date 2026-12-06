import SwiftUI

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
