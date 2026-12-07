import SwiftUI

/// The content of the window: the sidebar, then the header above the terminal.
struct MainView: View {
    @Environment(WorkspaceStore.self) private var store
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
            .background(SwipeTerminal { direction in onSwipe(to: direction) })
        }
        .ignoresSafeArea()
        .background(Palette.contentBackground)
        .background(WindowChrome())
    }

    private func onSwipe(to direction: SwipeDirection) {
        let workspace = store.workspace
        guard let project = workspace.selectedProject else { return }

        store.swipeTerminal(in: project, to: direction)
    }
}
