import SwiftUI

/// The sidebar: the projects, each with its terminals.
struct SidebarView: View {
    @Environment(WorkspaceStore.self) private var store

    var body: some View {
        VStack(alignment: .leading, spacing: 20) {
            HStack {
                Spacer()
                SidebarToggleButton()
            }
            .padding(.leading, Metrics.trafficLightsWidth)
            .padding(.trailing, 2)

            ScrollView {
                VStack(spacing: 2) {
                    ForEach(store.workspace.projects) { project in
                        projectSection(project)
                    }
                }
            }
            .scrollIndicators(.never)
        }
        .padding(Metrics.sidebarPadding)
        .frame(width: Metrics.sidebarWidth)
        .frame(maxHeight: .infinity, alignment: .top)
        .background(Palette.sidebarBackground)
        .overlay(alignment: .trailing) {
            Rectangle().fill(Palette.sidebarBorder).frame(width: 1)
        }
    }

    @ViewBuilder
    private func projectSection(_ project: Project) -> some View {
        SidebarProjectRow(project: project)
        if project.isExpanded {
            ForEach(project.terminals) { terminal in
                SidebarTerminalRow(
                    terminal: terminal,
                    isSelected: store.workspace.selection?.terminalID == terminal.id
                )
            }
        }
    }
}
