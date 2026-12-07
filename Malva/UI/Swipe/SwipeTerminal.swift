import AppKit
import SwiftUI

/// Sets up the swipe termina view to change terminals.
struct SwipeTerminal: NSViewRepresentable {
    var onSwipe: (SwipeDirection) -> Void

    func makeNSView(context _: Context) -> SwipeTerminalView {
        let view = SwipeTerminalView()
        view.onSwipe = onSwipe
        return view
    }

    func updateNSView(_ nsView: SwipeTerminalView, context _: Context) {
        nsView.onSwipe = onSwipe
    }
}
