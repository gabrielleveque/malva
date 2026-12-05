import SwiftUI

/// The button that shows or hides the sidebar.
struct SidebarToggleButton: View {
    @AppStorage(StorageKey.isSidebarVisible) private var isSidebarVisible = true

    var body: some View {
        RoundIconButton(
            systemImage: "sidebar.left",
            label: isSidebarVisible ? "Hide Sidebar" : "Show Sidebar"
        ) {
            isSidebarVisible.toggle()
        }
    }
}
