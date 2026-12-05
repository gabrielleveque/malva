import SwiftUI

/// The pill-shaped bar of tabs: one tab for each terminal of the project.
struct TabBar: View {
    let project: Project
    let selectedTerminalID: Terminal.ID?

    var body: some View {
        HStack(spacing: 2) {
            ForEach(project.terminals) { terminal in
                TabPill(terminal: terminal, isSelected: terminal.id == selectedTerminalID)
            }
        }
        .padding(3)
        .background(Capsule().fill(Palette.tabBarFill))
        .overlay(Capsule().strokeBorder(Palette.tabBarBorder))
    }
}

/// One tab. All tabs share the width of the bar equally. Hovering a tab shows
/// its close button.
private struct TabPill: View {
    @Environment(WorkspaceStore.self) private var store
    @State private var isHovered = false
    @State private var isCloseHovered = false
    let terminal: Terminal
    let isSelected: Bool

    var body: some View {
        Button {
            store.selectTerminal(terminal.id)
        } label: {
            Text(terminal.name)
                .font(.system(size: 13, weight: isSelected ? .semibold : .regular))
                .foregroundColor(isSelected ? .white : .gray)
                .foregroundStyle(Palette.primaryText)
                .lineLimit(1)
                .padding(.horizontal, 30)
                .frame(maxWidth: .infinity)
                .frame(height: Metrics.tabHeight)
                .contentShape(Capsule())
        }
        .background(Capsule().fill(isSelected ? Palette.tabSelected : isHovered ? Palette.tabBarHovered : .clear))
        .buttonStyle(.plain)
        .overlay(alignment: .leading) {
            closeButton
                .padding(.leading, 5)
                .opacity(isHovered ? 1 : 0)
        }
        .onHover { isHovered = $0 }
    }

    private var closeButton: some View {
        Button {
            store.closeTerminal(terminal.id)
        } label: {
            Image(systemName: "xmark")
                .font(.system(size: 9, weight: .bold))
                .foregroundStyle(Palette.primaryText)
                .frame(width: Metrics.tabCloseButtonSize, height: Metrics.tabCloseButtonSize)
        }
        .background(Circle().fill(isCloseHovered ? Palette.tabCloseButton : .clear))
        .buttonStyle(.plain)
        .accessibilityLabel("Close Tab")
        .onHover{ isCloseHovered = $0 }
    }
}
