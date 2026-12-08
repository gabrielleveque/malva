# Architecture

Malva is a SwiftUI app with one window. The window has a sidebar of projects
(folders) and their terminals, a header with the tabs of the selected project,
and the selected terminal. The terminal itself is libghostty, the engine of
the Ghostty terminal.

## What comes from where

| Part | Source |
| --- | --- |
| Terminal emulation, the shell process (pty), text rendering (Metal), fonts, colors, scrollback, selection, keybindings, shell integration | **libghostty** (`GhosttyKit.xcframework`) |
| Themes, shell integration scripts, terminfo (`Malva/Resources/ghostty`, `Malva/Resources/terminfo`) | **Ghostty**'s resources, downloaded by `scripts/setup.sh` |
| The C API that Malva calls (`ghostty.h`) | **libghostty** |
| Projects, tabs, selection, saving, the sidebar, the header, the window | **Malva** (all the Swift code in `Malva/`) |
| Passing keyboard, mouse, clipboard and window size to libghostty | **Malva** (`Malva/Ghostty`, `Malva/Terminal`) |

The libghostty build comes from the releases of `macterm/ghostty`, a fork of
Ghostty that publishes a prebuilt xcframework. `GHOSTTY_TAG` in
`scripts/setup.sh` pins the version. libghostty's API is internal to Ghostty
and can change between versions: check `ghostty.h` when you change the pin.

## Layers

Each layer only uses the layers below it. `App` is the one place that
connects them.

```
App           MalvaApp, AppServices, ProjectRunner      creates and connects everything
UI            MainView, Sidebar, Header, TerminalArea    SwiftUI views
Terminal      TerminalSessions, TerminalSurfaceView      one NSView per terminal
Ghostty       GhosttyRuntime, GhosttyInput, Clipboard    the libghostty C API
State         WorkspaceStore                             observable, saves each change
Persistence   WorkspaceRepository                        workspace.json
Domain        Workspace, Project, Terminal               plain values and rules
```

### Domain (`Malva/Domain`)

Plain `struct`s with no side effects. All the rules live here, so they are
easy to read and to test (`MalvaTests/Domain/WorkspaceTests.swift`):

- `Workspace`: the list of projects and the selection. Its `mutating`
  functions are every change the app can make: open a folder, add or close a
  terminal, select, open or close a project in the sidebar.
- `Project`: a folder path, its terminals, and the status of its startup
  scripts (`Project.Status`, not saved).
- `Terminal`: an ID, a name (`zsh` by default), and the scripts it types when
  its project starts and stops.
- `ScriptLine`: one line of those scripts, a shell command or a Malva command
  such as `send_control("c")`.

### Persistence (`Malva/Persistence`)

The `WorkspaceRepository` protocol loads and saves a `Workspace`.
`FileWorkspaceRepository` writes `~/Library/Application Support/Malva/workspace.json`. Only the layout
is saved: shells end when Malva quits, and each terminal starts a new shell at
the next launch.

### State (`Malva/State`)

`WorkspaceStore` is the `@Observable` object that the views read. Each action
changes the `Workspace`, saves it, and calls `onTerminalsRemoved` with the
terminals that the change removed.

### Ghostty (`Malva/Ghostty`)

The only code that knows libghostty's app-level API:

- `GhosttyRuntime` starts libghostty (`ghostty_init`, `ghostty_app_new`),
  loads the configuration and runs its event loop (`ghostty_app_tick`, when
  libghostty asks for it through the wakeup callback). It throws a
  `GhosttyError` when libghostty cannot start.
- `GhosttyInput` translates AppKit events (`NSEvent`) to libghostty input.
- `GhosttyClipboard` connects copy and paste to the macOS pasteboard.
- `SurfaceAddress` carries a surface's pointer from a libghostty thread to
  the main thread.

The configuration is `Malva/Resources/defaults.ghostty` (Malva's colors, font
and padding), then the user's own Ghostty configuration, which wins.

### Terminal (`Malva/Terminal`)

- `TerminalSurfaceView` is an `NSView` that hosts one libghostty *surface*.
  libghostty starts the shell in the project folder and draws into the view's
  layer. The view sends it the keyboard (`+Keyboard`), the text of input
  methods (`+TextInput`), the mouse (`+Mouse`), its size and its focus.
- `TerminalSessions` keeps one view for each terminal. A surface lives as long
  as its view, and SwiftUI can rebuild views at any time, so the views live
  here and not in SwiftUI. That is why a background tab keeps its shell.
- `TerminalContainer` is the bridge to SwiftUI: it shows the view of the
  selected terminal in a `SwipeTerminalView` (`UI/Swipe`), which slides to the
  terminal on its left or right when the user swipes two fingers sideways.

### UI (`Malva/UI`)

SwiftUI views that follow the design spec:

- `MainView` and `TerminalArea` lay out the window. `Sidebar/`, `Header/` and
  `StartupConfiguration/` hold the views of each part.
- `Components/` holds the views that more than one part uses, such as
  `RoundIconButton`, `HoverIconButton`, `RenamableText` and `CodeEditor`.
  They are styled from outside, like SwiftUI's own views.
- `Theme/` holds the colors (`Palette`) and sizes (`Metrics`) of the design.
- `Window/`: `WindowChrome` sets the window settings that SwiftUI cannot set,
  and `TrafficLights` moves the close, minimize and zoom buttons so they line
  up with the header. The window has no `NSToolbar`: with one, the title bar
  covers the top of the SwiftUI content and hides the header.
- `Support/`: `FolderPicker` (the open panel) and `StorageKey` (the user
  defaults keys of `@AppStorage`).

### App (`Malva/App`)

`AppServices` creates the objects and connects the two directions:

- a terminal removed from the workspace ends its shell
  (`store.onTerminalsRemoved` → `sessions.closeTerminals`);
- a shell that exits on its own removes its terminal
  (`sessions.onShellExited` → `store.closeTerminal`).

`ProjectRunner` runs the start and stop scripts of a project in its
terminals, through `TerminalSessions`.

`MalvaCommands` is the menu bar and its shortcuts. Menu shortcuts win over
libghostty's keybindings (`TerminalSurfaceView.performKeyEquivalent`).

## Conventions

- One type per file, named after the type (`SidebarView.swift`). An extension
  that adds a feature or a conformance to a type is named
  `Type+Feature.swift` (`TerminalSurfaceView+Mouse.swift`, `Color+Hex.swift`).
  SwiftLint checks it (`one_declaration_per_file`).
- The folders follow the layers above, then the parts of the window.
  `MalvaTests` follows the folders of `Malva`.
- A view's callbacks are named `onSomething` (`onRename`, `onSelect`), and a
  button that only shows an icon takes a title for its tooltip and
  accessibility label, like `Button(_:systemImage:action:)`.
- Existential types are written with `any` (`any WorkspaceRepository`). The
  compiler checks it (`ExistentialAny` in `project.yml`).
- `mise run format` and `mise run lint` apply `.swiftformat` and
  `.swiftlint.yml`.

## Life of a keystroke

1. AppKit sends `keyDown` to the `TerminalSurfaceView` that has the focus.
2. The view lets macOS input methods compose the text (`interpretKeyEvents`).
3. It sends the key and its text to libghostty (`ghostty_surface_key`).
4. libghostty writes the bytes to the shell's pty, reads the output, and
   draws the new screen.

## Life of a new tab

1. The `+` button calls `WorkspaceStore.addTerminal(to:)`.
2. `Workspace.addTerminal` adds a `Terminal` named `zsh` and selects it.
3. The store saves the workspace, and SwiftUI draws the new tab.
4. `TerminalArea` shows a `TerminalContainer` for the new terminal, which asks
   `TerminalSessions` for its view.
5. The new view is put in the window. It creates its surface, and libghostty
   starts the shell.
