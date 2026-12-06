import SwiftUI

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

extension ButtonStyle where Self == RoundButtonStyle {
    /// The round 34 pt look of the design: `.buttonStyle(.round)`.
    static var round: RoundButtonStyle {
        RoundButtonStyle()
    }
}
