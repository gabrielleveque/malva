import SwiftUI

/// A thin spinning ring, for work in progress inside a round button.
struct Spinner: View {
    var size: CGFloat = 14
    var lineWidth: CGFloat = 2

    @State private var isSpinning = false

    var body: some View {
        Circle()
            .trim(from: 0, to: 0.75)
            .stroke(Palette.primaryText, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round))
            .frame(width: size, height: size)
            .rotationEffect(.degrees(isSpinning ? 360 : 0))
            .animation(.linear(duration: 0.9).repeatForever(autoreverses: false), value: isSpinning)
            .onAppear { isSpinning = true }
            .accessibilityLabel("Loading")
    }
}
