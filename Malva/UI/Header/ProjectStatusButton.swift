import SwiftUI

/// The round button before the project's name: it starts or stops the
/// project's startup scripts, and shows where they are.
struct ProjectStatusButton: View {
    @Environment(ProjectRunner.self) private var runner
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
            Task { await runner.start(project.id) }
        case .started, .starting:
            Task { await runner.stop(project.id) }
        case .stopping:
            break
        }
    }
}
