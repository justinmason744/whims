# Whims build plan

How Whims goes from the review boards to the App Store, in a way a small team (1–3 people) can run, and that a new person can join without a walkthrough. The code structure itself is in `architecture.md`; product rules are in `PRODUCT.md`; terms are in `GLOSSARY.md`; decisions are in `docs/adr/`.

## The short answer: Figma, then Xcode, no separate prototype tool

| Step | Tool | Why |
| --- | --- | --- |
| 1. Lock the system | Figma | Tokens, type, characters, every component with its variants and states. This is the source of truth for engineering and the thing interviewers look at. |
| 2. Final screens | Figma | Every screen from the boards, built only from library components, at three phone sizes. No new design happens in code. |
| 3. Motion | SwiftUI previews | The HTML boards already prove the motion ideas. Real timing, haptics and gyro can only be judged on a phone, so motion gets tuned in SwiftUI, not in a prototyping tool. |
| 4. Build | Xcode + Supabase | Following `architecture.md`. |

A Figma prototype would repeat what the boards already show and can't do haptics, gyro or the hold, so it isn't worth the time.

## Phase 0: Repo and team setup (1–2 days)

- GitHub repo, `main` protected. Short-lived branches named `feat/…`, `fix/…`, `chore/…`. Squash merge. Every PR has a template: what, why, screenshots, how it was tested.
- Issues in GitHub Projects (or Linear): one board, columns Backlog → Next → Doing → Review → Done. Every issue links to its Figma frame.
- CI on GitHub Actions (or Xcode Cloud): build, unit tests, snapshot tests, SwiftLint and SwiftFormat on every PR. Nothing merges red.
- Environments: `dev`, `staging`, `prod` Supabase projects. Schema changes are SQL migrations committed to the repo, never edited in the dashboard.
- Secrets live in `.xcconfig` files that aren't committed, plus GitHub Actions secrets. A `Config.example.xcconfig` shows what is needed.
- `README.md`: clone, run `make bootstrap`, open the project, press Run. Running against fake data needs no keys.

## Phase 1: Design system in Figma (about 1 week)

- **Foundations**: color tokens (ground mesh, ink, the five kind palettes, feeling palettes), type scale in Allo, spacing, corner radii, shadows, glass materials, motion tokens (`swap.word`, `come.alive`, hold, bloom, sheet).
- **Components, each with variants**: Character (5 kinds × moods × feelings × sizes), Hold button (idle, holding, full, tease), Post (photo or no photo × note or no note × yours or a friend's), Feeling picker, Sheet, Glass button, Tab bar, Calendar day (empty, photo, character, today), Friend row, Widget (small, medium, large, accessory × before and after done × light, dark and tinted).
- Variables for light and dark, and Dynamic Type sizes.
- Library published, then screens built only from it.

The structure of `figma:figma-generate-library` fits this; component names match the SwiftUI type names one to one (for example `HoldButton` in both).

## Phase 2: Core and UI kit in Swift (about 2 weeks)

Steps 1–2 of the build order in `architecture.md`:

- `WhimsCore` (pure Swift, no frameworks): days, schedule, today state machine, ask policy (one ask per day). Unit tested, no simulator needed.
- `WhimsUI`: `CharacterView` (watercolor plus line boil in Canvas or Metal), `HoldButton`, motion tokens, glass, `PostView`, `FeelingPicker`, widgets' shared views.
- **Showcase**: a `Gallery` debug screen in the app, inside `#if DEBUG`, that lists every component with all of its variants, and a SwiftUI `#Preview` for each one.

## Phase 3: The private loop on one phone (about 2 weeks)

Onboarding, splash, Today, hold, note sheet, card and code, all on fake data. This becomes the first TestFlight build: the app works alone with no account, which is also the private path in `PRODUCT.md`.

## Phase 4: Backend (about 2 weeks)

Supabase: Sign in with Apple and Google, done days, notes, photos in Storage, friendships and requests, invite and QR links. Row-level security on every table, so friends' notes unlock only after you're done (`adr/0002`). Edge Functions for the daily whim schedule and pushes. A local outbox makes done and note saves work offline first.

## Phase 5: Social, widgets and launch (about 2–3 weeks)

Friends on Today, Like and Reply, Report and Block (Apple requires these for user content), widgets, Lock Screen, Live Activity, notifications, You and Settings, account deletion (also an Apple requirement), privacy nutrition labels, App Store screenshots.

## Quality bar: what "fundamentals" means here

| Area | Practice |
| --- | --- |
| Architecture | Deep modules behind narrow protocols; views stay thin; rules live in `WhimsCore` |
| Concurrency | Swift 6 strict concurrency in the packages from day one |
| Tests | Unit tests for the core; snapshot tests for every component variant; a few UI tests for the main loop |
| Accessibility | Dynamic Type up to AX5, VoiceOver labels, Reduce Motion (the line boil and orbit stop, the hold still works), 44 pt targets |
| Performance | Character drawing under 2 ms a frame; launch under 400 ms to Today; images downsampled |
| Privacy | Nothing public; data minimised; account deletion; no third-party trackers |
| Observability | Crash reporting, and a handful of privacy-safe events (done, note saved, invite sent) |
| Release | TestFlight every merge to `main`, semantic versions, a changelog |

## Showing the work (variants and sizes, for interviews)

1. **Figma library**: the components page with every variant laid out, plus screens at iPhone SE, 16 and 16 Pro Max widths.
2. **Snapshot matrix**: snapshot tests render each component and screen across 3 phone sizes × light and dark × default and AX3 text. CI publishes the images as a static page (`showcase/`), a living catalog that is always current with the code.
3. **In-app Gallery**: the same variants, live, with tilt, hold and haptics, for showing on a real phone.
4. **DocC**: short docs for `WhimsCore` and `WhimsUI`, published from CI.
5. **Case-study material**: the review boards from rounds 6–10 show how the design changed and why.

## Roles if more people join

- **Design**: owns the Figma library and screens; reviews every PR's screenshots.
- **iOS**: owns `WhimsUI`, the features and the widgets.
- **Backend**: owns the Supabase schema, migrations, row-level security and Edge Functions.

Any of these can be one person; the split only says who approves what.

## Next three moves

1. Set up the repo per Phase 0, and turn the current build order into issues.
2. Start the Figma library with the foundations and the Character and HoldButton components.
3. In parallel, build `WhimsCore` with tests, since it doesn't depend on final visuals.
