import SwiftUI

/// The bar above the terminal: the project's name and path, and its tabs.
struct HeaderView: View {
    @Environment(WorkspaceStore.self) private var store
    @AppStorage(StorageKey.isSidebarVisible) private var isSidebarVisible = true

    var body: some View {
        GeometryReader { geometry in
            HStack(spacing: 14) {
                if !isSidebarVisible {
                    SidebarToggleButton()
                        .padding(.leading, Metrics.trafficLightsWidth)
                }
                if let project = store.workspace.selectedProject {
                    ProjectStatusButton(project: project)
                    title(of: project)
                    Spacer(minLength: 0)
                    TabBar(project: project, selectedTerminalID: store.workspace.selection?.terminalID)
                        .frame(maxWidth: geometry.size.width / 2)
                    RoundIconButton(systemImage: "plus", label: "New Tab") {
                        store.addTerminal(to: project.id)
                    }
                    .padding(.leading, -6)
                } else {
                    Spacer()
                }
            }
            .padding(.leading, 18)
            .padding(.trailing, 10)
            .frame(height: Metrics.headerHeight)
        }
        .frame(height: Metrics.headerHeight)
        .background(Palette.contentBackground)
    }

    private func title(of project: Project) -> some View {
        VStack(alignment: .leading, spacing: 1) {
            Text(project.name)
                .font(.system(size: 13, weight: .bold))
                .foregroundStyle(Palette.primaryText)
            Text(project.path)
                .font(.system(size: 11))
                .foregroundStyle(Palette.secondaryText)
                .truncationMode(.head)
        }
        .lineLimit(1)
    }
}
