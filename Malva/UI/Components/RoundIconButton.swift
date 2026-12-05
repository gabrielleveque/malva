import SwiftUI

/// The round 34 pt button of the design, with an SF Symbol in it.
struct RoundIconButton: View {
    let systemImage: String
    let label: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 14, weight: .medium))
                .foregroundStyle(Palette.primaryText)
                .frame(width: Metrics.roundButtonSize, height: Metrics.roundButtonSize)
                .background(Circle().fill(Palette.roundButtonFill))
                .overlay(Circle().strokeBorder(Palette.roundButtonBorder))
                .contentShape(Circle())
        }
        .buttonStyle(.plain)
        .help(label)
        .accessibilityLabel(label)
    }
}
