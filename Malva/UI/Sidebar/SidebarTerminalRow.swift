import SwiftUI

/// A terminal in the sidebar, under its project. A click selects it.
struct SidebarTerminalRow: View {
    @Environment(WorkspaceStore.self) private var store
    let terminal: Terminal
    let isSelected: Bool

    @State private var isHovered = false
    @State private var isRenaming = false

    var body: some View {
        Button {
            store.selectTerminal(terminal.id)
        } label: {
            HStack(spacing: 10) {
                TreeConnector()
                    .stroke(Palette.treeConnector, lineWidth: 1.5)
                    .frame(width: 9, height: 11)
                    .offset(y: -4)
                RenamableText(terminal.name, isRenaming: $isRenaming) { name in
                    store.renameTerminal(terminal.id, to: name)
                }
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Palette.itemText(isSelected: isSelected))
                Spacer(minLength: 0)
                if isHovered, !isRenaming {
                    HoverIconButton("Close Tab", systemImage: "xmark", action: closeTerminal)
                        .font(.system(size: 10, weight: .medium))
                        .foregroundStyle(Palette.rowIcon)
                }
            }
            .padding(.leading, Metrics.childIndent)
            .padding(.trailing, 4)
            .frame(height: Metrics.rowHeight)
            .background(
                RoundedRectangle(cornerRadius: Metrics.rowCornerRadius)
                    .fill(Palette.itemBackground(isSelected: isSelected, isHovered: isHovered))
            )
            .contentShape(Rectangle())
        }
        .onHover { isHovered = $0 }
        .buttonStyle(.plain)
        .contextMenu {
            Button("Rename", systemImage: "pencil") {
                isRenaming = true
            }
            .labelStyle(.titleAndIcon)

            Button("Close", systemImage: "xmark", action: closeTerminal)
            .labelStyle(.titleAndIcon)
        }
    }

    private func closeTerminal() {
        store.closeTerminal(terminal.id)
    }
}
