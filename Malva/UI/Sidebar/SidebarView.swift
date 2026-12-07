import SwiftUI

/// The sidebar: the projects, each with its terminals.
struct SidebarView: View {
    @Environment(WorkspaceStore.self) private var store

    @State private var isAddProjectButtonHovered = false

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
            Spacer()
            addProjectButton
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

    private var addProjectButton: some View {
        Button(action: openFolder) {
            Label("Add Project", systemImage: "plus")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(Palette.primaryText)
                .frame(maxWidth: .infinity)
                .frame(height: Metrics.rowHeight)
                .background(
                    RoundedRectangle(cornerRadius: Metrics.rowCornerRadius)
                        .fill(isAddProjectButtonHovered ? Palette.itemHovered : Palette.roundButtonFill)
                )
                .overlay(
                    RoundedRectangle(cornerRadius: Metrics.rowCornerRadius)
                        .strokeBorder(Palette.roundButtonBorder)
                )
                .contentShape(RoundedRectangle(cornerRadius: Metrics.rowCornerRadius))
        }
        .buttonStyle(.plain)
        .onHover { isAddProjectButtonHovered = $0 }
        .help("Add Project")
        .accessibilityLabel("Add Project")
    }

    private func openFolder() {
        if let folder = FolderPicker.chooseFolder() {
            store.openFolder(folder)
        }
    }
}
