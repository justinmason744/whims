# Whims

Whims is an iOS app that gives everyone the same small, slightly brave thing to do each day: text an old friend, thank someone, say hi to a stranger. You do the whim off your phone, hold to mark it done, optionally add a photo and one line, and then see how your friends did the same whim. Because everyone gets the same whim on the same day, "the app told me to" becomes the excuse. It is built with SwiftUI for iOS 26 and backed by Supabase.

## Repo map

| Path | What lives there |
| --- | --- |
| `docs/` | Build plan, architecture, flow spec, decision records (`docs/adr/`), review boards |
| `Packages/WhimsCore` | Pure Swift domain: days, schedule, the Today state machine, prompt policy. No frameworks. |
| `Packages/WhimsData` | Local store, outbox, Supabase and auth, behind narrow protocols |
| `Packages/WhimsUI` | Characters, `HoldToConfirm`, motion tokens, card renderer, shared views |
| `Whims/` | The app target: features (Onboarding, Today, Note, Card, Code, Friends, You) and routing |
| `WhimsWidgets/` | Widgets, Live Activity and App Intents (added in milestone M5) |
| `supabase/` | SQL migrations and backend notes |
| `PRODUCT.md`, `GLOSSARY.md` | Product truth and the words the code uses |

## Prerequisites

- macOS 15 or later with Xcode 26 (iOS 26 SDK)
- [Homebrew](https://brew.sh), used by `make bootstrap` to install SwiftLint and SwiftFormat

## Getting started

```sh
git clone <repo-url> && cd Whims
make bootstrap        # installs lint tools, creates Config.xcconfig from the example
open Whims.xcodeproj  # pick the Whims scheme and an iPhone simulator, then Run
```

Other commands: `make lint`, `make format`, `make test-core` (fast, no simulator), `make test` (app and WhimsUI tests on a simulator; uses the named iPhone on the newest iOS runtime, or the first iPhone if that one isn't installed; override with `make test SIMULATOR="iPhone 17 Pro"`), `make test-ui` (WhimsUI snapshot tests on a simulator), `make record-snapshots` (re-record them), `make project` (regenerate `Whims.xcodeproj` from `project.yml`), `make clean`.

## Running without keys

You don't need a Supabase account to work on the app. When `SUPABASE_URL` in `Config.xcconfig` is empty, the app uses in-memory fakes (`InMemoryDayRepository`, `FakeFriendsRepository`) seeded with sample friends, so every screen, preview and UI test works offline. Fill in the keys only when working on the backend; see `supabase/README.md`.

## Docs

- [Build plan](docs/build-plan.md): phases, quality bar, how the work is shown
- [Architecture](docs/architecture.md): modules, domain model, build order
- [Backlog](docs/backlog.md): tickets by milestone
- [Glossary](GLOSSARY.md): the vocabulary code and copy must use
- [Decision records](docs/adr/): choices that are hard to reverse
- [Contributing](CONTRIBUTING.md): branches, commits, PRs, definition of done
