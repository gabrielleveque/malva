import SwiftUI

/// The round 34 pt button of the design, with an SF Symbol in it.
///
/// Like SwiftUI's `Button(_:systemImage:action:)`, the title is not shown: it
/// is the tooltip and the accessibility label.
struct RoundIconButton: View {
    private let title: String
    private let systemImage: String
    private let action: () -> Void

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
