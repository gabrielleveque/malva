import SwiftUI

/// A terminal in the sidebar, under its project. A click selects it.
struct SidebarTerminalRow: View {
    @Environment(WorkspaceStore.self) private var store
    let terminal: Terminal
    let isSelected: Bool

    @State private var isRenaming = false
    @State private var isHovered = false
    @State private var isCloseBtnHovered = false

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
                    store.renameTerminal(terminal.id, name: name)
                }
                .font(.system(size: 13, weight: .medium))
                .foregroundStyle(Palette.itemText(isSelected: isSelected))
                Spacer(minLength: 0)
                if isHovered && !isRenaming {
                    Button(action: closeTerminal) {
                            Image(systemName: "xmark")
                                .font(.system(size: 10, weight: .medium))
                                .foregroundStyle(Palette.rowIcon)
                                .frame(width: 24, height: 24)
                                .background(Circle().fill(isCloseBtnHovered ? Palette.iconButtonHovered : .clear))
                                .contentShape(Circle())
                    }
                    .buttonStyle(.plain)
                    .onHover { isCloseBtnHovered = $0 }
                    .help("Close Tab")
                    .accessibilityLabel("Close Tab")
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
            Divider()
            Button("Rename Tab") {
                isRenaming = true
            }
            Button("Close Tab") {
                closeTerminal()
            }
        }
    }

    private func closeTerminal() {
        store.closeTerminal(terminal.id)
    }
}
