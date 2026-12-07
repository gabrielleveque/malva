import SwiftUI

/// The menu bar items of Malva and their keyboard shortcuts.
struct MalvaCommands: Commands {
    let store: WorkspaceStore
    @AppStorage(StorageKey.isSidebarVisible) private var isSidebarVisible = true

    var body: some Commands {
        CommandGroup(replacing: .newItem) {
            Button("New Tab") {
                store.addTerminalToSelectedProject()
            }
            .keyboardShortcut("t")
            .disabled(store.workspace.selection == nil)

            Button("Add Project…") {
                if let folder = FolderPicker.chooseFolder() {
                    store.openFolder(folder)
                }
            }
            .keyboardShortcut("o")

            Divider()

            Button("Close Tab") {
                store.closeSelectedTerminal()
            }
            .keyboardShortcut("w")
            .disabled(store.workspace.selectedTerminal == nil)
        }

        CommandGroup(after: .sidebar) {
            Button(isSidebarVisible ? "Hide Sidebar" : "Show Sidebar") {
                isSidebarVisible.toggle()
            }
            .keyboardShortcut("s", modifiers: [.control, .command])
        }
    }
}
