# Whims SwiftUI architecture plan

Status: round 7, 2026-12-20. Pairs with `docs/spec-flow.md`, `PRODUCT.md` (Round 7 decisions) and `GLOSSARY.md`. Decisions that are hard to reverse are in `docs/adr/`.

## What changed in round 7

- **Done is the core fact, the note is optional.** A day can be done with no note. Friends unlock on done, not on a note (ADR 0001, 0002).
- **Private path.** Notes carry an audience. The default is asked once and stored on the account; a note can override it.
- **Two ways to become friends.** Invite links make a friendship right away; code scans make a friend request (ADR 0003).
- **Google sign-in** next to Apple (ADR 0004).
- **Hold to finish** is a UI module (`HoldToConfirm`) with its own haptic pattern. The domain only sees `markDone()`.
- **Your code** is a first-class destination: the Live Activity and the Lock Screen circular widget open it.
- Vocabulary follows `GLOSSARY.md`: whim, other whim, done, note, feeling, audience, friends today, your code. Code never says post, swap, streak, journal, reflection, join or complete.

## Where the code is today

- One app target, iOS 26, Swift 5 language mode, about 5,900 lines. No widget, Live Activity or App Intents targets. No backend.
- `WhimStore` saves `[CompletedWhim]` to a JSON file and owns streak and milestone logic.
- `HomeView` holds 13 `@State` properties and runs the flow itself. The rules live inside the views, so none of them can be tested.
- `WhimProvider` has 7 hard-coded whims picked by day of year.

What's worth keeping: the app shell, haptics, the calendar idea, the profile and settings screens as a starting point, and the tolerant JSON decoding (as the migration source).

## Approach

Rules live in a small, pure core that views read from, testable without a simulator. Views stay thin. Everything touching the network, disk or system frameworks sits behind a few narrow interfaces, so previews and tests use fakes. Every module should be deep: a small interface hiding a lot of behavior.

```
┌──────────────────────── App target (SwiftUI) ─────────────────────────┐
│ Features: Onboarding · Today · Note · Card · Code · Friends · You     │
│ each = one @Observable model + views                                   │
└───────────────┬───────────────────────────────┬───────────────────────┘
                │ reads / acts                   │ renders
        ┌───────▼────────┐               ┌───────▼─────────┐
        │   WhimsCore    │               │    WhimsUI      │
        │ pure domain    │               │ characters,     │
        │ no frameworks  │               │ HoldToConfirm,  │
        └───────▲────────┘               │ card renderer,  │
                │ interfaces             │ motion tokens   │
        ┌───────┴────────┐               └───────▲─────────┘
        │   WhimsData    │  App Group snapshot   │
        │ local store,   ├──────────┐            │
        │ Supabase, auth │          ▼            │
        └────────────────┘   ┌──────────────┐    │
                             │ WhimsWidgets │────┘
                             │ widgets, Live│
                             │ Activity,    │
                             │ App Intents  │
                             └──────────────┘
```

`WhimsCore`, `WhimsData` and `WhimsUI` are local Swift packages in `Packages/`, used by both the app and the widget extension. Swift 6 language mode with strict concurrency in the packages from day one.

## Domain model (WhimsCore)

| Type | What it is | Notes |
| --- | --- | --- |
| `WhimDay` | A local date that identifies a whim | `WhimDay(now:calendar:)` applies the 4 am grace. `Codable` as `yyyy-MM-dd`. |
| `Kind` | `reachOut, sayIt, stranger, share, wander` | Maps to a character in WhimsUI. |
| `Whim` | `id, text, why, kind, linePrompt` | `linePrompt` is the note placeholder ("Whose pet was it?"). |
| `DailyWhims` | `day, main, other` | `other` is the same kind; on Stranger days it's the gentler one. |
| `Schedule` | Gives `DailyWhims` for any `WhimDay` | Deterministic from the day and the bundled list. No kind twice in a row. |
| `Choice` | `.main` or `.other` | Which of the two whims is showing. |
| `Done` | `day, whimID, at` | The fact that today's whim was done. Exists with or without a note. |
| `Note` | `id, day, media, line, feeling, audience, delivery` | `media: .photo(ImageRef)` or `.card`. `feeling: Feeling?`. `audience: .friends` or `.onlyMe`. `delivery: .local, .sending, .sent, .failed`. |
| `Feeling` | `nervous, fine, glad, proud` | Changes the card's paint and the character's face. Never aggregated or shown as a stat. |
| `Audience` | `.friends`, `.onlyMe` | The account holds `defaultAudience: Audience?`; `nil` until asked. |
| `Today` | The state of the current day | State machine below. |
| `Friend`, `FriendDay` | A friend, and their done fact plus optional note for a day | `FriendDay` carries `isNicedByMe`. Never a count. |
| `FriendRequest` | `from, createdAt` | Created by a code scan. Accept or ignore. |
| `Prompts` | When to ask things | Pure policy: audience ask (first note), sign-in offer (first friends access, plus once after first done), notification ask (after done 1, again after done 3 if declined, then never). |

### Today state machine

```
             swipe (main <-> other)
           ┌──────────────┐
           ▼              │
    ┌──────────────┐──────┘     markDone()      ┌──────────────────┐
    │ open(choice) │ ──────────────────────────▶ │ done(note: nil)  │
    └──────────────┘                             └────────┬─────────┘
           ▲                                              │ addNote / editNote / deleteNote
           │ undoDone() within 10 min                     ▼
           └──────────────────────────────────── ┌──────────────────┐
                                                 │ done(note: Note) │
                                                 └──────────────────┘
```

```swift
public enum Today: Equatable, Sendable {
    case open(DailyWhims, choice: Choice)
    case done(DailyWhims, Done, note: Note?)

    public var whim: Whim { … }               // the showing or done whim
    public var friendsUnlocked: Bool { … }    // true once done, note or not
    public var canSwitch: Bool { … }          // open only

    public mutating func switchWhim()          // main <-> other, no-op once done
    public mutating func markDone(at: Date)    // locks the choice
    public mutating func setNote(_ note: Note?)// only when done
    public mutating func undoDone(at: Date)    // within 10 minutes; clears the note
}
```

Every rule in the spec's testing list lives here or in `Prompts`, as pure functions or mutations on value types. Tests use Swift Testing in `WhimsCoreTests`, no simulator.

## Data (WhimsData)

Three interfaces. Features see only these.

```swift
public protocol DayRepository: Sendable {
    func today(for day: WhimDay) async -> (Done, Note?)?
    func markDone(_ done: Done) async throws                    // local first, then synced
    func save(_ draft: NoteDraft) async throws -> Note          // local first, outbox upload
    func deleteNote(_ id: Note.ID) async throws
    func undoDone(on day: WhimDay) async throws
    func days(in month: DateInterval) async -> [(Done, Note?)]
}

public protocol FriendsRepository: Sendable {
    func today(for day: WhimDay) async throws -> [FriendDay]    // finite, newest first; empty unless you're done
    func previews(for day: WhimDay) async throws -> [Preview]   // blurred thumbnails, allowed before you're done
    func nice(_ id: FriendDay.ID, on: Bool) async throws
    func requests() async throws -> [FriendRequest]
    func answer(_ id: FriendRequest.ID, accept: Bool) async throws
    func friends() async throws -> [Friend]
    func block(_ id: Friend.ID) async throws
    func report(_ id: Note.ID, reason: ReportReason, note: String?) async throws
}

public protocol AccountService: Sendable {
    var current: Account? { get async }
    func signIn(with provider: SignInProvider) async throws -> Account   // .apple, .google
    func setDefaultAudience(_ audience: Audience) async throws
    func signOut() async throws
    func deleteAccount() async throws
    func inviteLink() async throws -> URL       // joining makes a friendship
    func codeLink() async throws -> URL         // scanning makes a friend request
    func redeem(_ link: URL) async throws
}
```

Under the interfaces:
- **Local store:** SwiftData with `DoneRecord`, `NoteRecord` and `OutboxItem`. Done and notes work offline and sync when back online. Photos are downscaled to 1600 px and uploaded to Supabase Storage.
- **Supabase:** Postgres tables `profiles (default_audience), done_days, notes, friendships, friend_requests, nices, reports, blocks`. Row-level security: you can read a friend's note only if you're friends, the day matches, the note's audience is friends, and **you have a `done_days` row for that day** (ADR 0002). Previews come from a separate view that returns only a tiny blurred thumbnail and first name, so the unblurred image is never sent before you're done.
- **Auth:** Supabase Auth with Apple and Google providers (ADR 0004). Accounts are created only when needed; before that, done days and notes live on the device and are adopted on sign-in.
- **Push:** a scheduled edge function sends the morning whim at each user's local time. Another sends "friends did today's whim" once after 4 pm, only if 2+ friends are done and you're not.
- **Fakes:** `InMemoryDayRepository` and `FakeFriendsRepository` with the board's sample data (Maya, Jordan, Sam) for previews and UI tests.

**Migration:** on first launch of the new version, read `completed_whims.json` with the existing tolerant decoder. Each entry becomes a local `Done` plus, when it has a photo or note, a `Note` with `audience: .onlyMe`. Sketches and old feelings are dropped. The file is deleted after a successful import.

## UI kit (WhimsUI)

- `CharacterView(kind:, mood: .waiting | .holding | .done, feeling: Feeling?, size:)`: `Canvas` drawing with the round 7 line (wobble, width varying along the stroke, overshoot or gap at closure) and a per-kind face. A `TimelineView(.periodic(by: 0.25))` picks one of three seeds, which gives the boil. The splotch paint uses `MeshGradient`. Reduce Motion: one seed, no bob.
- `HoldToConfirm(kind:, action:)`: the hold button. A `LongPressGesture(minimumDuration: 0.9)` drives a progress value through the `hold.charge` curve; Core Haptics plays a continuous event whose intensity follows the same curve, then a two-transient "da-dum" on completion. Release early: drains on ease-out with one soft tick. Exposes only `action`; the shape, ring, burst and haptics are internal. Accessible as a button with the label "I did it" and a VoiceOver hint "Double-tap and hold".
- `Motion`: named tokens from the spec (`swap.word`, `swap.whim`, `hold.charge`, `hold.release`, `pop`, `boil`, `rise`) as `Animation` and `UnitCurve` values, so views never hand-tune curves.
- `Typography`: Mona Sans (bundled, variable) at weight 540–560 for the whim and headlines only, sized with `@ScaledMetric`. Everything else uses system text styles.
- Controls: native iOS 26 only. `.buttonStyle(.glassProminent)` with the kind's tint for Save and the hold capsule's base, `.buttonStyle(.glass)` for secondary, `.glassEffect()` for floating pieces, the system `TabView`, `.sheet` with detents, `Toggle`, inset grouped `List`. No custom tab bar, no hand-made blur, no drop shadows on buttons.
- `CardRenderer`: one `CardView(note:, format: .message | .story | .square, includeLine: Bool)` rendered with `ImageRenderer`. The same view on screen and in the export. Snapshot-tested.

## Features (app target)

Each feature is one `@Observable` model holding core state, calling the repositories and exposing intents.

| Feature | Model owns | Screens |
| --- | --- | --- |
| Onboarding | page, invite context | Five science screens, invite variant, References toast |
| Today | `Today`, previews, Live Activity pin state | Today (open, other whim, done), Friends today inline |
| Note | `NoteDraft` (media, line, feeling, audience override) | Note sheet, first-time audience question |
| Card | the note, `includeLine`, rendered formats | Share sheet, Messages composer |
| Code | code link, today's whim | Your code (brightness up, auto-dim) |
| Friends | `[FriendDay]`, requests | Friends today list, requests, report and block |
| You | month of done days, friends, settings | You, calendar, friends list, Settings, References |

Navigation: an `AppRouter` (`@Observable`) owns the selected tab and the one sheet showing (`enum Sheet { note, card(Note.ID), code, signIn(reason), notificationAsk, audienceAsk }`). Deep links, widget taps and Live Activity taps resolve to router calls. `whims://code` opens `.code` over Today.

`AppEnvironment` holds the repositories and services, injected with `.environment`. Previews get the fakes.

## Extensions (WhimsWidgets target)

- **Snapshot:** the app writes a small `TodaySnapshot` (whim, kind, done or not, up to 4 friend notes with downscaled images, up to 3 blurred previews, code URL) to the App Group whenever Today changes, then reloads timelines. Widgets never touch the network.
- **Widgets:** small, medium, large (Whims+), Lock Screen circular, rectangular and inline, StandBy via small and large. Before done: the whim. After: friends' notes on a timeline every 30 minutes. Tinted and clear modes draw the character as line only (`widgetRenderingMode`). Medium and large carry a QR `Button(intent: OpenCodeIntent())`. Lock Screen circular uses `widgetURL(whims://code)`.
- **Live Activity:** `WhimActivityAttributes(whim, kind)`. Starts only from the "Keep on Lock Screen" intent. `widgetURL(whims://code)` on the whole activity. No stop control. Ends when done (done pose for 15 minutes) or after 8 hours.
- **App Intents:** `OpenCodeIntent`, `PinToLockScreenIntent` (also the morning notification action), `OpenTodayIntent`. There is no "mark done" intent: done needs the hold, in the app.

## Build order

1. `WhimsCore` with tests: `WhimDay`, `Schedule` with the 65 whims as bundled JSON, `Today`, `Prompts`.
2. `WhimsUI`: `CharacterView`, `HoldToConfirm`, `Motion`, `CardView`, checked against the round 7 board in previews.
3. Onboarding, Today, Note and Card on fakes: the whole private loop works on one phone with no backend.
4. Code screen and the share paths (Messages, share sheet).
5. `WhimsData` local store, outbox and migration. Delete the old views and `WhimStore`.
6. Supabase: Apple and Google auth, done days, notes, friendships, friend requests, row-level security, invite and code links, deferred deep link.
7. Friends today, previews, Nice, Reply, report and block.
8. Widgets, App Group snapshot, Live Activity, App Intents.
9. Notifications: ask policy, scheduled pushes.
10. You, Settings, References, account deletion, Whims+.

Steps 1–4 are a TestFlight build you can use alone, which is also the private path. Steps 5–7 make it social.

## What gets deleted

`HomeState.swift` (`HomeView`), `IdleHomeView`, `ActiveHomeView`, `ActiveWhimView`, `CompletedHomeView`, `HomeModeLayoutView`, `SweetTransition`, `CharacterScene` and `HillShape`, `ConfettiView`, `ActivityTicker`, `PassWhimView`, `ReflectionSheet`, `EmojiPicker`, `StreakMilestoneView`, `ConsistencyView`, `FavoritesView`, `GalleryView`, `FilterSheet`, `TimelineCell`, `WhimPaperCard`, `WhimButton`, `PillStyle`, the custom `Tab` bar, Instrument fonts, `WhimProvider`, `WhimStore` and `+Seed` (after migration), and the old `Feeling`.

Kept and reworked: `WhimsApp`, `Haptics` (folded into `HoldToConfirm` and a small `Feedback` helper), `WhimCalendarView` (the You calendar), `ProfileView`, `AboutView`, `PrivacyPolicyView`, `SupportView`, `WhyThisWorksView` (becomes References), `NotificationsView` (the ask sheet plus settings rows), `OnboardingFlowView` (the five science screens).

## Open questions for later (not blocking)

- Remote whim schedule: bundle-only for v1, or a Supabase table so whims can change without an update?
- Featured notes for cold start: picked by hand, or the most recent opt-in notes?
- Should a friend request expire if ignored for 30 days?
