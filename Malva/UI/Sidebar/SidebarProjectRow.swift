import SwiftUI

/// A project in the sidebar. A click opens or closes it.
struct SidebarProjectRow: View {
    @Environment(WorkspaceStore.self) private var store
    let project: Project

    @State private var isHovered = false
    @State private var isRenaming = false
    @State private var isEditingStartupConfiguration = false

    var body: some View {
        Button {
            store.toggleExpansion(of: project.id)
        } label: {
            HStack(spacing: 10) {
                Image(systemName: project.isExpanded ? "chevron.down" : "chevron.right")
                    .font(.system(size: 10, weight: .semibold))
                    .frame(width: 12)
                Image(systemName: "folder")
                    .font(.system(size: 13))
                RenamableText(project.name, isRenaming: $isRenaming) { name in
                    store.renameProject(project.id, name: name)
                }
                .foregroundStyle(Palette.primaryText)

                Spacer(minLength: 0)

                if isHovered, !isRenaming {
                    HoverIconButton("New Tab", systemImage: "plus", action: addTerminal)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Palette.rowIcon)
                }
            }
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(Palette.rowIcon)
            .padding(.leading, 8)
            .padding(.trailing, 4)
            .frame(height: Metrics.rowHeight)
            .contentShape(Rectangle())
        }
        .background(
            RoundedRectangle(cornerRadius: Metrics.rowCornerRadius)
                .fill(Palette.itemBackground(isHovered: isHovered))
        )
        .buttonStyle(.plain)
        .contextMenu {
            Button("New Tab", action: addTerminal)
            Button("Startup Configuration") {
                isEditingStartupConfiguration = true
            }
            Divider()
            Button("Rename") {
                isRenaming = true
            }
            Button("Remove") {
                store.removeProject(project.id)
            }
        }
        .sheet(isPresented: $isEditingStartupConfiguration) {
            StartupConfigurationSheet(project: project)
        }
        .onHover { isHovered = $0 }
    }

    private func addTerminal() {
        store.addTerminal(to: project.id)
    }
}
