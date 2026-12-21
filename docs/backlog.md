# Whims backlog

Tickets for the path in `build-plan.md`, following the build order in `architecture.md`. Each ticket is one issue: ID, title, acceptance criteria (AC), and what it depends on. Paste into GitHub Issues with the Feature template; milestones map to GitHub milestones.

## M0 Setup

| ID | Title | AC | Depends on |
| --- | --- | --- | --- |
| WH-001 | Create GitHub repo and protect `main` | Repo exists, `main` needs a PR and green CI, squash merge only | — |
| WH-002 | Project board | Board with Backlog → Next → Doing → Review → Done; these tickets imported with milestones | WH-001 |
| WH-003 | CI green on first PR | Lint, core tests and app build/test pass on a PR from `chore/ci` | WH-001 |
| WH-004 | Supabase projects and secrets | `whims-dev`, `whims-staging`, `whims-prod` exist; staging/prod keys stored as Actions secrets; none committed | WH-001 |
| WH-005 | Split app into packages | `Packages/WhimsCore`, `WhimsData`, `WhimsUI` added to the project; app builds with Swift 6 strict concurrency in packages | — |

## M1 Design system (Figma)

| ID | Title | AC | Depends on |
| --- | --- | --- | --- |
| WH-010 | Foundations | Color, type (Allo), spacing, radii, shadow, glass and motion tokens as variables with light and dark modes | — |
| WH-011 | Character component | 5 kinds × mood × feeling × size variants, names match `CharacterView` | WH-010 |
| WH-012 | HoldToConfirm component | Idle, holding, full, tease variants, plus page-edge glow states | WH-010 |
| WH-013 | Note, Feeling picker, Sheet, Glass button | Each with all variants and states; names match SwiftUI types | WH-010 |
| WH-014 | Calendar day, Friend row, Tab bar | All states (empty, photo, character, today; requested, friend) | WH-010 |
| WH-015 | Widget components | Small, medium, large, accessory × before/after done × light/dark/tinted | WH-011 |
| WH-016 | Final screens at three sizes | Every board screen at SE, 16 and 16 Pro Max, built only from library components | WH-011..WH-015 |

## M2 Core and UI kit

| ID | Title | AC | Depends on |
| --- | --- | --- | --- |
| WH-020 | `WhimDay` with 4 am grace | `Codable` as `yyyy-MM-dd`; tests cover midnight, 4 am, time zones, DST | WH-005 |
| WH-021 | Whim list and `Schedule` | 65 whims as bundled JSON; deterministic per day; no kind twice in a row; stranger days have an alternate; tested | WH-020 |
| WH-022 | `Today` state machine | switch, markDone, setNote, undoDone (10 min) behave as specified; tests for every transition and no-op | WH-021 |
| WH-023 | `Prompts` ask policy | Audience, sign-in and notification asks fire exactly as specified; table-driven tests | WH-022 |
| WH-024 | Snapshot test harness | Swift snapshot tests render a view at 3 sizes × light/dark × default/AX3; runs in CI | WH-005 |
| WH-025 | `Motion` and `Typography` tokens | Named animations and Allo scale match Figma; Reduce Motion variants | WH-010 |
| WH-026 | `CharacterView` | Line boil, per-kind faces, watercolor paint; under 2 ms a frame; snapshots for every variant | WH-011, WH-024, WH-025 |
| WH-027 | `HoldToConfirm` | 0.9 s charge with haptics, early release drains, page-edge lead-in; VoiceOver "I did it"; snapshots | WH-012, WH-025 |
| WH-028 | `CardView` and renderer | Message, story and square formats render identically on screen and in export; snapshots | WH-013, WH-024 |
| WH-029 | Debug Gallery screen | `#if DEBUG` screen lists every component and variant live | WH-026, WH-027, WH-028 |

## M3 Private loop (first TestFlight)

| ID | Title | AC | Depends on |
| --- | --- | --- | --- |
| WH-030 | `AppEnvironment`, `AppRouter` and fakes | Tabs, single sheet, deep links resolve; in-memory repositories with sample friends | WH-022 |
| WH-031 | Onboarding | Five screens with one-time micro animations, invite variant, References sheet | WH-030, WH-026 |
| WH-032 | Today screen | Open, other whim and done states; swipe; hold marks done; undo within 10 min | WH-027, WH-030 |
| WH-033 | Note sheet and audience ask | Photo, one line and feeling; audience asked once, then stored | WH-032, WH-023 |
| WH-034 | Card and share | Card to Messages and the share sheet in all formats | WH-028, WH-033 |
| WH-035 | Your code screen | QR, brightness up and auto-dim; `whims://code` opens it | WH-030 |
| WH-036 | Local store and migration | SwiftData records and outbox; old `completed_whims.json` imported as private notes; old views and `WhimStore` deleted | WH-033 |
| WH-037 | UI tests for the main loop | Onboard → hold → note → share passes on fakes in CI | WH-032..WH-034 |
| WH-038 | Fastlane/Xcode Cloud TestFlight lane | Merge to `main` uploads a TestFlight build with a semantic version and changelog | WH-003 |

## M4 Backend

| ID | Title | AC | Depends on |
| --- | --- | --- | --- |
| WH-040 | Schema migrations | `profiles`, `done_days`, `notes`, `friendships`, `friend_requests`, `nices`, `reports`, `blocks` as SQL migrations | WH-004 |
| WH-041 | Row-level security | Friends' notes readable only after your `done_days` row exists (ADR 0002); policy tests pass | WH-040 |
| WH-042 | Sign in with Apple and Google | Accounts created only when needed; local days adopted on sign-in (ADR 0004) | WH-040 |
| WH-043 | Supabase repositories | `DayRepository`, `FriendsRepository`, `AccountService` live implementations; outbox syncs offline saves | WH-036, WH-041, WH-042 |
| WH-044 | Photo upload | Downscaled to 1600 px, stored in Storage, private bucket with signed URLs | WH-043 |
| WH-045 | Invite links and code scans | Invite makes a friendship, scan makes a request (ADR 0003); deferred deep link on first install | WH-043 |
| WH-046 | Scheduled pushes | Morning whim at local time; one "friends did today's whim" after 4 pm with the 2+ rule | WH-043 |

## M5 Social, widgets and launch

| ID | Title | AC | Depends on |
| --- | --- | --- | --- |
| WH-050 | Friends today and previews | Finite list after done; blurred previews before; no counts | WH-043 |
| WH-051 | Nice, reply, report and block | Report and block reachable from every friend note (guideline 1.2) | WH-050 |
| WH-052 | Friend requests and friends list | Accept or ignore; list in You | WH-045 |
| WH-053 | App Group snapshot and widgets | Small, medium, large, Lock Screen; before and after done; tinted draws line only | WH-026, WH-050 |
| WH-054 | Live Activity and App Intents | Pin to Lock Screen, open code, ends on done or after 8 h | WH-053 |
| WH-055 | Notification ask and settings | Ask policy from `Prompts`; settings rows | WH-023, WH-046 |
| WH-056 | You, calendar and Settings | Month calendar, References, account deletion end to end | WH-043 |
| WH-057 | Whims+ with StoreKit 2 | One-time unlock gates large widget; restore works | WH-053 |
| WH-058 | Crash reporting and events | Crash reports plus done, note saved, invite sent; no third-party trackers | WH-043 |
| WH-059 | Snapshot showcase page | CI publishes `showcase/` catalog of every component and screen variant | WH-024 |
| WH-060 | App Store submission | Privacy labels, screenshots, review notes, accessibility pass at AX5, submitted | WH-051..WH-058 |
