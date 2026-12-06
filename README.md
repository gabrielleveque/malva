<h1 align="center">
  <img src="./assets/icon.png" width="128" />
  <br />
  Malva
</h1>

Malva is a native macOS terminal built in Swift on libghostty, with a sidebar to group terminals by project. Mainly inspired by [Macterm](https://github.com/macterm/macterm).

## Build

Malva needs macOS 26 or later, Xcode and [mise](https://mise.jdx.dev).

```bash
mise install      # xcodegen, swiftformat, swiftlint, xcbeautify
mise run setup    # download the pinned libghostty build and its resources
mise run run      # build and launch the Debug app
mise run test     # run the unit tests
```

`Malva.xcodeproj` is generated from `project.yml` (`mise run generate`). Do not edit it by hand.

See [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) for how the code is organized.
