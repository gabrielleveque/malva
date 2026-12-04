import AppKit
import GhosttyKit

/// Connects the clipboard requests of libghostty to the macOS pasteboard.
///
/// Only plain text is supported. Requests from programs that need the user's
/// consent (OSC 52 reads and writes) are refused.
enum GhosttyClipboard {
    private static let plainText = "text/plain"

    /// Answers a paste. The pasteboard text is given to the surface on the main thread.
    nonisolated static func read(
        surfaceUserdata: UnsafeMutableRawPointer?,
        state: UnsafeMutableRawPointer?
    ) -> ghostty_clipboard_read_result_e {
        let address = SurfaceAddress(surfaceUserdata)
        let request = SurfaceAddress(state)
        DispatchQueue.main.async {
            MainActor.assumeIsolated {
                guard let surface = TerminalSurfaceView.live(at: address)?.surface,
                      let state = request.pointer
                else { return }
                complete(surface, state: state, text: NSPasteboard.general.string(forType: .string) ?? "")
            }
        }
        return GHOSTTY_CLIPBOARD_READ_STARTED
    }

    /// Refuses a read that a program asked for and that the user would have to confirm.
    nonisolated static func denyRead(surfaceUserdata: UnsafeMutableRawPointer?, state: UnsafeMutableRawPointer?) {
        let address = SurfaceAddress(surfaceUserdata)
        let request = SurfaceAddress(state)
        DispatchQueue.main.async {
            MainActor.assumeIsolated {
                guard let surface = TerminalSurfaceView.live(at: address)?.surface,
                      let state = request.pointer
                else { return }
                ghostty_surface_deny_clipboard_request(surface, state)
            }
        }
    }

    /// Copies text to the pasteboard, unless the write needs the user's confirmation.
    nonisolated static func write(
        contents: UnsafePointer<ghostty_clipboard_content_s>?,
        count: Int,
        needsConfirmation: Bool
    ) {
        guard !needsConfirmation, let contents else { return }
        let items = UnsafeBufferPointer(start: contents, count: count)
        guard let item = items.first(where: { String(cString: $0.mime).hasPrefix(plainText) }),
              let text = String(data: Data(bytes: item.data, count: item.len), encoding: .utf8)
        else { return }
        DispatchQueue.main.async {
            NSPasteboard.general.clearContents()
            NSPasteboard.general.setString(text, forType: .string)
        }
    }

    private static func complete(_ surface: ghostty_surface_t, state: UnsafeMutableRawPointer, text: String) {
        plainText.withCString { mime in
            text.withCString { data in
                var content = ghostty_clipboard_content_s(mime: mime, data: data, len: text.utf8.count)
                withUnsafePointer(to: &content) { contentPointer in
                    var completion = ghostty_clipboard_complete_s(
                        contents: contentPointer,
                        contents_len: 1,
                        available: nil,
                        available_len: 0,
                        confirmed: false,
                        remember: false
                    )
                    ghostty_surface_complete_clipboard_request(surface, &completion, state)
                }
            }
        }
    }
}
