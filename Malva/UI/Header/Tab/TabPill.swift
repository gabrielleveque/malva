import SwiftUI

/// One tab. All tabs share the width of the bar equally. Hovering a tab shows
/// its close button.
struct TabPill: View {
    @Environment(WorkspaceStore.self) private var store
    let terminal: Terminal
    let isSelected: Bool

    @State private var isHovered = false

    var body: some View {
        Button {
            store.selectTerminal(terminal.id)
        } label: {
            Text(terminal.name)
                .font(.system(size: 13, weight: isSelected ? .semibold : .regular))
                .foregroundStyle(Palette.itemText(isSelected: isSelected))
                .lineLimit(1)
                .padding(.horizontal, 30)
                .frame(maxWidth: .infinity)
                .frame(height: Metrics.tabHeight)
                .contentShape(Capsule())
        }
        .background(Capsule().fill(Palette.itemBackground(isSelected: isSelected, isHovered: isHovered)))
        .buttonStyle(.plain)
        .overlay(alignment: .leading) {
            HoverIconButton("Close Tab", systemImage: "xmark", diameter: Metrics.tabCloseButtonSize) {
                store.closeTerminal(terminal.id)
            }
            .font(.system(size: 9, weight: .bold))
            .foregroundStyle(Palette.primaryText)
            .padding(.leading, 5)
            .opacity(isHovered ? 1 : 0)
        }
        .onHover { isHovered = $0 }
    }
}
