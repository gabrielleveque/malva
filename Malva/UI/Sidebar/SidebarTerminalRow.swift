import SwiftUI

/// A terminal in the sidebar, under its project. A click selects it.
struct SidebarTerminalRow: View {
    @Environment(WorkspaceStore.self) private var store
    let terminal: Terminal
    let isSelected: Bool

    @State private var isRenaming = false
    @State private var draftName = ""
    @FocusState private var isRenameFieldFocused: Bool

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
                if isRenaming {
                    renameField
                } else {
                    Text(terminal.name)
                        .font(.system(size: 13, weight: .medium))
                        .foregroundStyle(Palette.itemText(isSelected: isSelected))
                        .lineLimit(1)
                }
                Spacer(minLength: 0)
                if isHovered {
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
            Button("Rename Tab") {
                startRenaming()
            }
            Divider()
            Button("Close Tab") {
                closeTerminal()
            }
        }
    }

    /// The field to rename the tab
    private var renameField: some View {
        TextField(
            "Name",
            text: $draftName
        )
        .focused($isRenameFieldFocused)
        .disableAutocorrection(true)
        .border(.secondary)
        .onExitCommand {
            isRenaming = false
        }
        .onSubmit {
            endRenaming()
        }
        .onChange(of: isRenameFieldFocused) { _, isFocused in
            if !isFocused {
                endRenaming()
            }
        }
    }

    private func closeTerminal() {
        store.closeTerminal(terminal.id)
    }

    private func startRenaming() {
        draftName = terminal.name
        isRenaming = true
        isRenameFieldFocused = true
    }

    private func endRenaming() {
        guard isRenaming else { return }
        isRenaming = false
        store.renameTerminal(terminal.id, name: draftName)
    }
}

/// The "L" shaped line that links a terminal to its project.
private struct TreeConnector: Shape {
    func path(in rect: CGRect) -> Path {
        let radius: CGFloat = 3
        var path = Path()
        path.move(to: CGPoint(x: rect.minX, y: rect.minY))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY - radius))
        path.addQuadCurve(
            to: CGPoint(x: rect.minX + radius, y: rect.maxY),
            control: CGPoint(x: rect.minX, y: rect.maxY)
        )
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.maxY))
        return path
    }
}
