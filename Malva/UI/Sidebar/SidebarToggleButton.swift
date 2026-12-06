import SwiftUI

/// The button that shows or hides the sidebar.
struct SidebarToggleButton: View {
    @AppStorage(StorageKey.isSidebarVisible) private var isSidebarVisible = true

    var body: some View {
        RoundIconButton(isSidebarVisible ? "Hide Sidebar" : "Show Sidebar", systemImage: "sidebar.left") {
            isSidebarVisible.toggle()
        }
    }
}
