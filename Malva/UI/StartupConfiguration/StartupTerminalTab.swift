import SwiftUI

/// A terminal in the startup configuration sheet. A click shows its scripts,
/// and its close button removes it from the sheet.
///
/// Unlike ``TabPill``, it only changes the sheet: the window keeps its
/// terminals until the sheet is saved.
struct StartupTerminalTab: View {
    let name: String
    let isSelected: Bool
    let select: () -> Void
    let remove: () -> Void

    @State private var isHovered = false
    @State private var isRemoveHovered = false

    var body: some View {
        Button(action: select) {
            HStack(spacing: 6) {
                Text(name.isEmpty ? Terminal.defaultName : name)
                    .font(.system(size: 13, weight: isSelected ? .semibold : .regular, design: .monospaced))
                    .foregroundStyle(Palette.itemText(isSelected: isSelected))
                    .lineLimit(1)
                Button(action: remove) {
                    Image(systemName: "xmark")
                        .font(.system(size: 9, weight: .bold))
                        .foregroundStyle(Palette.rowIcon)
                        .frame(width: 18, height: 18)
                        .background(Circle().fill(isRemoveHovered ? Palette.iconButtonHovered : .clear))
                        .contentShape(Circle())
                }
                .buttonStyle(.plain)
                .onHover { isRemoveHovered = $0 }
                .help("Remove Terminal")
                .accessibilityLabel("Remove Terminal")
            }
            .padding(.leading, 12)
            .padding(.trailing, 6)
            .frame(height: Metrics.tabHeight)
            .background(RoundedRectangle(cornerRadius: Metrics.rowCornerRadius)
                .fill(Palette.itemBackground(isSelected: isSelected, isHovered: isHovered)))
            .contentShape(RoundedRectangle(cornerRadius: Metrics.rowCornerRadius))
        }
        .buttonStyle(.plain)
        .onHover { isHovered = $0 }
    }
}
