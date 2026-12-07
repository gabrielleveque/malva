import SwiftUI

@main
struct MalvaApp: App {
    @State private var services = AppServices()

    var body: some Scene {
        Window("Malva", id: "main") {
            MainView()
                .environment(services.store)
                .environment(services.sessions)
                .environment(services.runner)
                .frame(minWidth: 640, minHeight: 360)
        }
        .windowStyle(.hiddenTitleBar)
        .defaultSize(width: 1200, height: 760)
        .commands {
            MalvaCommands(store: services.store)
        }
    }
}
