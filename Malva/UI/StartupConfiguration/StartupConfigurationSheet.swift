import SwiftUI

/// Edits what a project types in each of its terminals when it starts and stops.
///
/// The sheet edits a copy of the project's terminals: nothing changes in the
/// window until Save.
struct StartupConfigurationSheet: View {
    /// Which of the selected terminal's scripts the editor shows.
    private enum Script {
        case start, stop
    }

    @Environment(WorkspaceStore.self) private var store
    @Environment(\.dismiss) private var dismiss
    let project: Project

    @State private var draft: [Terminal] = []
    @State private var selectedTerminalID: Terminal.ID?
    @State private var shownScript = Script.start

    private var selectedIndex: Int? {
        draft.firstIndex { $0.id == selectedTerminalID }
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            header
            panel
        }
        .padding(20)
        .frame(width: 640, height: 480)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancel", role: .cancel) { dismiss() }
            }
            ToolbarItem(placement: .confirmationAction) {
                Button("Save", role: .confirm, action: save)
            }
        }
        .onAppear {
            draft = project.terminals
            selectedTerminalID = draft.first?.id
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("\(project.name) Startup")
                .font(.system(size: 15, weight: .semibold))
                .foregroundStyle(Palette.primaryText)
            Text("""
            On \(Image(systemName: "play.fill")), the start scripts run in tab order. \
            On \(Image(systemName: "stop.fill")), the stop scripts run in reverse order.
            """)
            .font(.system(size: 12))
            .foregroundStyle(Palette.secondaryText)
            .fixedSize(horizontal: false, vertical: true)
        }
    }

    private var panel: some View {
        VStack(spacing: 0) {
            terminalTabs
                .padding(8)
            Divider()
            if let index = selectedIndex {
                terminalSettings(at: index)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 8)
                Divider()
                CodeEditor(text: script(at: index))
            } else {
                ContentUnavailableView(
                    "No Terminal",
                    systemImage: "terminal",
                    description: Text("Add a terminal with \(Image(systemName: "plus")) to give it a script.")
                )
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Palette.contentBackground)
        .clipShape(RoundedRectangle(cornerRadius: 10))
        .overlay(RoundedRectangle(cornerRadius: 10).strokeBorder(Palette.sidebarBorder))
    }

    private var terminalTabs: some View {
        HStack(spacing: 4) {
            ForEach(draft) { terminal in
                StartupTerminalTab(
                    name: terminal.name,
                    isSelected: terminal.id == selectedTerminalID,
                    onSelect: { selectedTerminalID = terminal.id },
                    onRemove: { removeTerminal(terminal.id) }
                )
            }
            addTerminalButton
            Spacer(minLength: 0)
        }
    }

    private var addTerminalButton: some View {
        HoverIconButton("Add Terminal", systemImage: "plus", diameter: 26, action: addTerminal)
            .font(.system(size: 13, weight: .medium))
            .foregroundStyle(Palette.rowIcon)
    }

    private func terminalSettings(at index: Int) -> some View {
        HStack(spacing: 12) {
            Text("Terminal Name")
                .font(.system(size: 12))
                .foregroundStyle(Palette.secondaryText)
                .fixedSize()
            TextField("Name", text: $draft[index].name, prompt: Text(Terminal.defaultName))
                .textFieldStyle(.roundedBorder)
                .frame(minWidth: 100, maxWidth: 180)

            Spacer(minLength: 0)

            if shownScript == Script.start {
                Toggle("Wait for Completion", isOn: $draft[index].waitsForCompletion)
                    .toggleStyle(.switch)
                    .controlSize(.small)
                    .fixedSize()
                    .help("The next terminal starts once this start script has finished.")
            }
            Picker("Script", selection: $shownScript) {
                Text("Start").tag(Script.start)
                Text("Stop").tag(Script.stop)
            }
            .pickerStyle(.segmented)
            .labelsHidden()
            .fixedSize()
            .padding(3)
            .background(RoundedRectangle(cornerRadius: 9).fill(Palette.tabBarFill))
            .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(Palette.tabBarBorder))
        }
    }

    /// Returns the script of the terminal at `index` that the editor shows.
    private func script(at index: Int) -> Binding<String> {
        switch shownScript {
        case .start: $draft[index].startScript
        case .stop: $draft[index].stopScript
        }
    }

    private func addTerminal() {
        let terminal = Terminal()
        draft.append(terminal)
        selectedTerminalID = terminal.id
    }

    /// Removes a terminal from the sheet. When it was selected, the selection
    /// moves to the terminal on its left, as when a tab is closed.
    private func removeTerminal(_ terminalID: Terminal.ID) {
        guard let index = draft.firstIndex(where: { $0.id == terminalID }) else { return }
        draft.remove(at: index)
        guard selectedTerminalID == terminalID else { return }
        selectedTerminalID = draft.isEmpty ? nil : draft[max(index - 1, 0)].id
    }

    private func save() {
        store.setTerminals(draft, of: project.id)
        dismiss()
    }
}
