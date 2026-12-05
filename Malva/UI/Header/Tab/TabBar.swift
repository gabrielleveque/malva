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
