import Foundation

/// The `userdata` pointer of a surface, as libghostty passes it back to a callback.
///
/// libghostty calls some callbacks from its own threads. The address is
/// `Sendable`, so a callback can carry it to the main thread, where
/// `TerminalSurfaceView.live(at:)` turns it back into the view if the view
/// still exists.
struct SurfaceAddress: Equatable {
    private let bits: UInt

    init(_ pointer: UnsafeMutableRawPointer?) {
        bits = UInt(bitPattern: pointer)
    }

    var pointer: UnsafeMutableRawPointer? {
        UnsafeMutableRawPointer(bitPattern: bits)
    }
}
