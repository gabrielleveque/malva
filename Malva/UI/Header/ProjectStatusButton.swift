import SwiftUI

/// The round button before the project's name: it starts or stops the
/// project's startup scripts, and shows where they are.
struct ProjectStatusButton: View {
    @Environment(WorkspaceStore.self) private var store
    let project: Project

    var body: some View {
        Button(action: toggle) {
            switch project.status {
            case .starting, .stopping:
                Spinner()
            case .stopped:
                Image(systemName: "play.fill")
                    .foregroundStyle(.green)
            case .started:
                Image(systemName: "stop.fill")
                    .foregroundStyle(.red)
            case .failed:
                Image(systemName: "exclamationmark.triangle.fill")
            }
        }
        .buttonStyle(.round)
        .help(label)
        .accessibilityLabel(label)
    }

    private var label: String {
        switch project.status {
        case .stopped, .failed: "Start Project"
        case .starting, .started: "Stop Project"
        case .stopping: "Stopping…"
        }
    }

    private func toggle() {
        switch project.status {
        case .stopped, .failed:
            store.startProject(project.id)
        case .started, .starting:
            store.stopProject(project.id)
        case .stopping:
            break
        }
    }
}
