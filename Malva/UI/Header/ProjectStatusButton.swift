import SwiftUI

/// The button beside the project group and path representing the project status
struct ProjectStatusButton: View {
    @Environment(WorkspaceStore.self) private var store

    var project: Project

    var body: some View {
        Button(action: toggle) {
            switch project.status {
                case .starting, .stopping:
                    Spinner()
                case .stopped:
                    Image(systemName: "play.fill")
                    .foregroundColor(.green)
                case .started:
                    Image(systemName: "stop.fill")
                    .foregroundColor(.red)
                case .failed:
                    Image(systemName: "exclamationmark.triangle.fill")
            }
        }
        .buttonStyle(RoundButtonStyle())
    }

    private func toggle() {
        switch project.status {
            case .stopped, .failed:
                store.startProject(project.id)
            case .started, .starting:
                store.stopProject(project.id)
            default:
                break
        }
    }
}
