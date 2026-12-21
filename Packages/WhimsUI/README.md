# WhimsUI

Shared SwiftUI pieces for the app and, later, the widgets: the Allo typeface and design tokens now; characters, `HoldToConfirm` and the card renderer next (see [`docs/architecture.md`](../../docs/architecture.md)). Depends on `WhimsCore`. Swift 6 language mode with strict concurrency.

## Public API

| Type | What it does |
| --- | --- |
| `Allo` | Registers the bundled Allo fonts (Regular and Medium) from the package bundle at runtime and makes Dynamic Type–aware fonts: `Allo.font(.medium, size: 26, relativeTo: .title)`. |

## Fonts

`Sources/WhimsUI/Resources/Fonts` holds `Allo-Regular.otf` and `Allo-Medium.otf` with `OFL.txt` (SIL Open Font License 1.1, copyright line from the font's name table). Fonts are registered with `CTFontManagerRegisterFontsForURL` on first use, so nothing goes in `Info.plist` and previews and tests see them too.

## Run the tests

```sh
cd Packages/WhimsUI
swift test   # on the Mac
```

The app's `make test` also runs these tests on an iOS simulator.
