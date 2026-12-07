import SwiftUI

/// A small borderless button with an SF Symbol, which shows a circle behind
/// the symbol under the mouse. The close and new tab buttons of rows and tabs.
///
/// Like SwiftUI's `Button(_:systemImage:action:)`, the title is not shown: it
/// is the tooltip and the accessibility label. Style the symbol from outside
/// with `.font` and `.foregroundStyle`.
struct HoverIconButton: View {
    private let title: String
    private let systemImage: String
    private let diameter: CGFloat
    private let action: () -> Void

    @State private var isHovered = false

    /// Creates a button that shows an SF Symbol.
    ///
    /// - Parameters:
    ///   - title: The tooltip and the accessibility label.
    ///   - systemImage: The SF Symbol to show.
    ///   - diameter: The size of the button and of its hover circle.
    ///   - action: Called when the button is clicked.
    init(_ title: String, systemImage: String, diameter: CGFloat = 24, action: @escaping () -> Void) {
        self.title = title
        self.systemImage = systemImage
        self.diameter = diameter
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .frame(width: diameter, height: diameter)
                .background(Circle().fill(isHovered ? Palette.iconButtonHovered : .clear))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
        .help(title)
        .accessibilityLabel(title)
    }
}
