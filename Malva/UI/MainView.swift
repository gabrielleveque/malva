import SwiftUI

/// The content of the window: the sidebar, then the header above the terminal.
struct MainView: View {
    @AppStorage(StorageKey.isSidebarVisible) private var isSidebarVisible = true

    var body: some View {
        HStack(spacing: 0) {
            if isSidebarVisible {
                SidebarView()
            }
            VStack(spacing: 0) {
                HeaderView()
                TerminalArea()
            }
        }
        .ignoresSafeArea()
        .background(Palette.contentBackground)
        .background(WindowChrome())
    }
}
