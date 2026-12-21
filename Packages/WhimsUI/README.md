# WhimsUI

Shared SwiftUI pieces for the app and, later, the widgets: the Allo typeface and design tokens now; characters, `HoldToConfirm` and the card renderer next (see [`docs/architecture.md`](../../docs/architecture.md)). Depends on `WhimsCore`. Swift 6 language mode with strict concurrency.

## Public API

| Type | What it does |
| --- | --- |
| `Palette` | `ink`, `inkSecondary`, `inkTertiary`, `separator`; `ground` and `hold` ramps; `ramp(for: Kind)` and `ramp(for: FeelingPreset / Feeling)`. Values from `docs/round10/board/src/pal.js`. Light values only until the Figma foundations add dark. |
| `Ramp` | Five stops of one paint, `deep` → `wash`, plus `stops` for gradients and `hexes` for tests. |
| `Typography` | The Allo scale: `whim` (26), `title1` (28), `title2` (22), `bodyLarge` (17), `bodyMedium` (15), `caption` (13), `tab` (10). Regular and Medium only, tracking about -2%, Dynamic Type via `relativeTo:`. Apply with `.whimsType(.whim)`, which scales the tracking too. |
| `Motion` | Named animations from the board's motion table: `swapWordOut/In`, `comeAlivePaint/Outline/Face/Limbs`, `holdFill`, `holdBloom`, `holdSpring`, `holdSettle`. Each has `standard` and `reduced` (no travel, no bounce, a 0.2 s ease; `holdFill` keeps its pace). Use `.whimsAnimation(.holdBloom, value:)` to follow Reduce Motion automatically. |
| `Radius`, `Spacing` | Corner radii (`small` 12, `medium` 18, `large` 20, `sheet` 44) and a 4 pt spacing scale (`xxSmall` 4 … `xxLarge` 32). |
| `TokenSheet` | Every token on one screen (ink, ground, kind and feeling paints, type scale). Used to check against the board and as the first snapshot. |
| `Allo` | Registers the bundled Allo fonts (Regular and Medium) from the package bundle at runtime and makes Dynamic Type–aware fonts: `Allo.font(.medium, size: 26, relativeTo: .title)`. |

## Fonts

`Sources/WhimsUI/Resources/Fonts` holds `Allo-Regular.otf` and `Allo-Medium.otf` with `OFL.txt` (SIL Open Font License 1.1, copyright line from the font's name table). Fonts are registered with `CTFontManagerRegisterFontsForURL` on first use, so nothing goes in `Info.plist` and previews and tests see them too.

## Run the tests

```sh
cd Packages/WhimsUI
swift test   # on the Mac
```

The app's `make test` also runs these tests on an iOS simulator.

## Snapshot tests

`Tests/WhimsUISnapshotTests` uses [swift-snapshot-testing](https://github.com/pointfreeco/swift-snapshot-testing). `assertVariants(of:)` renders a view at 3 phone sizes (SE 375×667, 17 393×852, 17 Pro Max 440×956) × light and dark × default and AX3 text, so one call gives 12 images named like `testTokenSheet.17-dark-AX3.png`, rendered at 2x.

```sh
make test-ui            # compare against the references, on an iOS simulator
make record-snapshots   # re-record every reference, then review the PNG diff before committing
```

They run on a simulator through `xcodebuild` (the `UI snapshots` CI job), never with `swift test` on the Mac. Text antialiasing differs a little between Xcode and simulator versions, so images match at `precision` 0.98 and `perceptualPrecision` 0.98 (`SnapshotTolerance`). If CI fails, its job uploads the failing and diff images as the `snapshot-failures` artifact. When the difference is only the runtime (for example after a CI image bump), re-record on the same iOS runtime CI uses (`xcrun simctl list runtimes`) and say so in the PR.
