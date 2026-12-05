import SwiftUI

/// A project in the sidebar. A click opens or closes it.
struct SidebarProjectRow: View {
    @Environment(WorkspaceStore.self) private var store
    let project: Project

    @State private var isHovered = false
    @State private var isPlusBtnHovered = false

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
                Text(project.name)
                    .foregroundStyle(Palette.primaryText)
                    .lineLimit(1)

                Spacer(minLength: 0)

                if isHovered {
                    Button(action: addTerminal) {
                        Image(systemName: "plus")
                            .font(.system(size: 13, weight: .medium))
                            .foregroundStyle(Palette.rowIcon)
                            .frame(width: 24, height: 24)
                            .background(Circle().fill(isPlusBtnHovered ? Palette.iconButtonHovered : .clear))
                            .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .onHover { isPlusBtnHovered = $0 }
                    .help("New Tab")
                    .accessibilityLabel("New Tab")
                }
            }
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(Palette.rowIcon)
            .padding(.leading, 8)
            .frame(height: Metrics.rowHeight)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button("New Tab") {
                store.addTerminal(to: project.id)
            }
            Divider()
            Button("Remove Project", role: .destructive) {
                store.removeProject(project.id)
            }
        }
        .onHover { isHovered = $0 }
    }

    private func addTerminal() {
        store.addTerminal(to: project.id)
    }
}
