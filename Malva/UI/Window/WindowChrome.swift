import AppKit
import SwiftUI

/// Sets up the window so the content fills it under a transparent title bar.
///
/// SwiftUI has no modifier for these window settings, so this view reaches
/// the `NSWindow` once it is in a window (`WindowChromeView`).
///
/// The window has no `NSToolbar` on purpose: with one, the title bar covers
/// the top of the SwiftUI content, which hides the header. `TrafficLights`
/// moves the window buttons instead.
struct WindowChrome: NSViewRepresentable {
    func makeNSView(context _: Context) -> WindowChromeView {
        WindowChromeView()
    }

    func updateNSView(_: WindowChromeView, context _: Context) {}
}
