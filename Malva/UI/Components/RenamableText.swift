import SwiftUI

/// A name that turns into a text field while it is renamed.
///
/// The parent owns `isRenaming` and sets it to `true` to start, for example
/// from a context menu. In the field, Return and clicking elsewhere save, and
/// Esc cancels. Both end the renaming by setting `isRenaming` back to `false`.
///
/// Style it from outside, like a `Text`: `.font` and `.foregroundStyle` apply
/// to the name and to the field.
struct RenamableText: View {
    let text: String
    @Binding var isRenaming: Bool
    let onRename: (String) -> Void

    @State private var draft = ""
    @FocusState private var isFieldFocused: Bool

    /// Creates a name that can be renamed in place.
    ///
    /// - Parameters:
    ///   - text: The current name.
    ///   - isRenaming: Whether the field is shown instead of the name.
    ///   - onRename: Called with the typed name when the renaming is saved.
    init(_ text: String, isRenaming: Binding<Bool>, onRename: @escaping (String) -> Void) {
        self.text = text
        _isRenaming = isRenaming
        self.onRename = onRename
    }

    var body: some View {
        if isRenaming {
            field
        } else {
            Text(text)
                .lineLimit(1)
        }
    }

    private var field: some View {
        TextField("Name", text: $draft)
            .focused($isFieldFocused)
            .autocorrectionDisabled()
            .border(.secondary)
            .onAppear {
                draft = text
                isFieldFocused = true
            }
            .onSubmit(save)
            .onExitCommand {
                isRenaming = false
            }
            .onChange(of: isFieldFocused) { _, isFocused in
                if !isFocused {
                    save()
                }
            }
    }

    private func save() {
        guard isRenaming else { return }
        isRenaming = false
        onRename(draft)
    }
}
