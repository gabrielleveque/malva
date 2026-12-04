import SwiftUI

/// A terminal in the sidebar, under its project. A click selects it.
struct SidebarTerminalRow: View {
    @Environment(WorkspaceStore.self) private var store
    let terminal: Terminal
    let isSelected: Bool

    var body: some View {
        Button {
            store.selectTerminal(terminal.id)
        } label: {
            HStack(spacing: 10) {
                TreeConnector()
                    .stroke(Palette.treeConnector, lineWidth: 1.5)
                    .frame(width: 9, height: 11)
                    .offset(y: -4)
                Text(terminal.name)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Palette.primaryText)
                    .lineLimit(1)
                Spacer(minLength: 0)
            }
            .padding(.leading, Metrics.childIndent)
            .padding(.trailing, 8)
            .frame(height: Metrics.rowHeight)
            .background(
                RoundedRectangle(cornerRadius: Metrics.rowCornerRadius)
                    .fill(isSelected ? Palette.rowSelected : .clear)
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button("Close Tab") {
                store.closeTerminal(terminal.id)
            }
        }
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
