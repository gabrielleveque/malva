import SwiftUI

/// A terminal in the startup configuration sheet. A click shows its scripts,
/// and its close button removes it from the sheet.
///
/// Unlike ``TabPill``, it only changes the sheet: the window keeps its
/// terminals until the sheet is saved.
struct StartupTerminalTab: View {
    let name: String
    let isSelected: Bool
    let onSelect: () -> Void
    let onRemove: () -> Void

    @State private var isHovered = false

    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: 6) {
                Text(name.isEmpty ? Terminal.defaultName : name)
                    .font(.system(size: 13, weight: isSelected ? .semibold : .regular, design: .monospaced))
                    .foregroundStyle(Palette.itemText(isSelected: isSelected))
                    .lineLimit(1)
                HoverIconButton("Remove Terminal", systemImage: "xmark", diameter: 18, action: onRemove)
                    .font(.system(size: 9, weight: .bold))
                    .foregroundStyle(Palette.rowIcon)
            }
            .padding(.leading, 12)
            .padding(.trailing, 6)
            .frame(height: Metrics.tabHeight)
            .background(
                RoundedRectangle(cornerRadius: Metrics.rowCornerRadius)
                    .fill(Palette.itemBackground(isSelected: isSelected, isHovered: isHovered))
            )
            .contentShape(RoundedRectangle(cornerRadius: Metrics.rowCornerRadius))
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
    }
}
