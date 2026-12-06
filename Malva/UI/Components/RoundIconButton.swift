import SwiftUI

/// The round 34 pt button of the design, with an SF Symbol in it.
struct RoundIconButton: View {
    let systemImage: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
        }
        .buttonStyle(RoundButtonStyle())
        .help(label)
        .accessibilityLabel(label)
    }
}

/// The round 34 pt look of the design, for any label: an icon, a spinner…
struct RoundButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(Palette.primaryText)
            .frame(width: Metrics.roundButtonSize, height: Metrics.roundButtonSize)
            .background(Circle().fill(Palette.roundButtonFill))
            .overlay(Circle().strokeBorder(Palette.roundButtonBorder))
            .contentShape(Circle())
            .opacity(configuration.isPressed ? 0.7 : 1)
    }
}
