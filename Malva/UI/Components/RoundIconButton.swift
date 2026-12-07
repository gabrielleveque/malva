import SwiftUI

/// The round 34 pt button of the design, with an SF Symbol in it.
///
/// Like SwiftUI's `Button(_:systemImage:action:)`, the title is not shown: it
/// is the tooltip and the accessibility label.
struct RoundIconButton: View {
    private let title: String
    private let systemImage: String
    private let action: () -> Void

    /// Creates a round button that shows an SF Symbol.
    ///
    /// - Parameters:
    ///   - title: The tooltip and the accessibility label.
    ///   - systemImage: The SF Symbol to show.
    ///   - action: Called when the button is clicked.
    init(_ title: String, systemImage: String, action: @escaping () -> Void) {
        self.title = title
        self.systemImage = systemImage
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
        }
        .buttonStyle(.round)
        .help(title)
        .accessibilityLabel(title)
    }
}
