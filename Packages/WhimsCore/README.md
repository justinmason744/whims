# WhimsCore

The pure domain of Whims: whim days, the daily schedule, the Today state machine, notes and feelings, and the rules for when to ask for things and when friends' notes show. No UI, no network, no disk. The app, the widgets and `WhimsData` all build on it.

Swift 6 language mode with strict concurrency, no dependencies, every public type `Sendable`. Vocabulary follows [`GLOSSARY.md`](../../GLOSSARY.md); the design is in [`docs/architecture.md`](../../docs/architecture.md).

## Public API

| Type | What it does |
| --- | --- |
| `WhimDay` | A local date with the 4 am grace (`WhimDay(now:calendar:)`, wall-clock, DST-safe). `Comparable`, `next`/`previous`/`advanced(by:)`, codes as `"yyyy-MM-dd"`. |
| `Kind` | `reachOut, sayIt, stranger, share, wander`. |
| `Whim`, `Whim.ID` | `id, text, kind, linePrompt` (the note placeholder, such as "Whose pet was it?"). |
| `DailyWhims`, `Choice` | A day's `main` and same-kind `other` whim; `whim(for: .main / .other)`. |
| `Schedule` | `Schedule.bundled.dailyWhims(for:)` gives everyone the same whims for a day from `Resources/whims.json`. `init(data:)` validates (no kind twice in a row, unique ids) and throws `Schedule.Invalid`. `whim(id:)`, `allWhims`. |
| `Today`, `TodayError` | The day's state machine: `open(choice)` → `markDone(at:)` → `done(note:)`; `switchWhim()`, `setNote(_:)`, `undoDone(at:)` within 10 minutes. `whim`, `isDone`, `friendsUnlocked`, `canSwitch`, `canUndo(at:)`. |
| `Done` | `day, whimID, at`. Exists with or without a note. |
| `Note`, `Note.Media`, `Note.Delivery`, `ImageRef` | A saved note: photo or card, one line, feeling, audience, delivery state. |
| `NoteDraft` | What the note sheet edits. `isEmpty`, `needsAudienceAsk(defaultAudience:)`, `makeNote(id:day:defaultAudience:)` (trims the line, 140 characters max). |
| `Feeling`, `FeelingPreset`, `CustomFeeling` | Six presets (brave, giddy, lucky, proud, awkward, relieved) or a named custom feeling with a borrowed face and paint. Never scored. |
| `Audience` | `friends`, `onlyMe`. |
| `AskPolicy`, `Ask`, `AskMoment`, `AskState` | `AskPolicy.ask(at:given:)`: never at launch, one ask per day, sign-in → notifications → widget on done days 1, 2, 3. |
| `FriendNoteVisibility` | `hidden`, `preview` (blurred) or `visible` for a friend's note, given your `Today`. Mirrors ADR 0002. |

## Run the tests

```sh
cd Packages/WhimsCore
swift test
```

Tests use Swift Testing and run on the Mac, no simulator. They check behavior through the public API only (`import WhimsCore`, not `@testable`).

## Editing the whim list

`Sources/WhimsCore/Resources/whims.json` holds `startsOn` and an ordered list of days, each with a `kind`, a `main` and an `other` whim. On Stranger days the other whim is the gentler one. The list cycles; the tests fail if a kind repeats on consecutive days (including the wrap) or an id repeats. Whim ids are stable slugs: never reuse or rename one, because saved done days point at them.
