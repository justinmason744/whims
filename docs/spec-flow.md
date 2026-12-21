# Whims flow spec

Status: round 7, 2026-12-20. Rewritten after the round 7 grill. Decisions live in `PRODUCT.md` (see "Round 7 decisions", which replace older lines). Words follow `GLOSSARY.md`.

## Problem

People in their 20s are lonely, and they misjudge how awkward reaching out will be and how much the other person will care. Whims gives everyone the same small, slightly brave thing each day, so "the app told me to" becomes the excuse. Round 6 still made sharing the center: the main action was "Post it", the card pushed strangers to "get your own whim", and private people had nowhere to go. Round 7 makes doing the whim the center, and sharing a choice.

## Solution in one line

One shared whim a day, with one other whim to swipe to. Hold "I did it" when you're done. Add a photo or a line if you want. Your friends' notes unlock. Show your code to anyone who asks what you're doing.

## Loop at a glance

```
Widget / morning notification / Live Activity
        │                         │ (Live Activity, Lock Screen circular)
        ▼                         ▼
   TODAY ◀── swipe ──▶ other whim    YOUR CODE (whim + QR)
        │  (do it, off the phone)
        ▼
   HOLD "I did it"  → release: character springs, haptic
        │
        ▼
   NOTE SHEET (optional: photo, one line, feeling)  ── Skip ──┐
        │                                                      │
        ▼                                                      ▼
   CARD (share or send, optional)                     TODAY (done)
        │                                                      │
        ▼                                                      ▼
   TODAY (done) ── Friends today (finite, ends) ──▶ close the app
```

First done only: sign-in offer (skippable), then the notification ask after the note sheet closes.

## Words in the UI

See `GLOSSARY.md`. The UI never says: post, posted, streak, points, journal, reflection, join, complete, swap, switch back, "get your own whim". "Challenge" appears only as one of the cycling words on Welcome.

Copy rule: say exactly what the action is. No "thing", "it" or "theirs" without the noun nearby. No grey subtitle under headlines by default.

## Visual rules for this round

- Small, simple, clean. The whim is the biggest element but set at a calm size (Mona Sans Medium, around 26 pt on Today), not display type filling the screen.
- Characters are a small accent: 64–96 pt on Today, 40 pt in lists, never the hero.
- Characters boil (Squigglevision): the line redraws about 4 times a second, with varied width and imperfect closure. Each character has its own face.
- Soft, low shadows only. Buttons have no drop shadow; Liquid Glass carries their edge.
- Liquid Glass on floating controls: refraction edge, specular rim, light tint. The primary action uses tinted glass, not a flat ink slab.

---

## 1. First run (onboarding)

Goal: understand why a whim is worth doing, in under 40 seconds, then see today's whim. No account, no permission at launch.

Five screens, paged with a progress line at the top (5 short segments). "Skip" (plain text, top right) from screen 2. Each screen: one animated moment or chart in the upper half, one sentence headline, one short line under it only where the headline needs support, tiny citation under the chart.

| # | Headline | Moment | Citation |
| --- | --- | --- | --- |
| 1.1 | "A whim is a small **dare** that makes someone's day, including yours." | The bold word cycles in place: dare → hello → favor → challenge → adventure (2.2 s each, text-swap motion, section 14). Five small characters drift in around the sentence. Button "Next". | none |
| 1.2 | "People like hearing from you more than you think." | Two bars: "How much you think they'll like it" (short) and "How much they actually do" (grows past it). The gap fills with the Reach out color. | Liu et al. 2022 · 5,900 people |
| 1.3 | "Talking to strangers feels better than we think." | A commute line: predicted mood dips, actual mood rises; a small spark rides the actual line. | Epley & Schroeder 2014 |
| 1.4 | "Small kind acts lift your mood. Mixing them up works best." | Five tiles, one per kind with its character, light up one by one; a mood line rises with variety. | Curry et al. 2018 · 27 studies |
| 1.5 | "Everyone gets the same whim each day." | Today's whim card with three friend previews fanning in. Button "See today's whim". | none |

- Tapping a citation shows a toast for 2.5 s at the bottom: "Sources are in Settings → References."
- Reduce Motion: word cycling becomes a crossfade every 3 s; charts appear at their end state.
- 1.1b, opened from an invite link: screen 1.5 replaces "Everyone gets the same whim" with "Maya sent you today's whim." and her card, small. Friendship is made on sign-in.

## 2. Today

The whole app on most days. Centered single moment.

### 2.1 Today, not done

- Nav: inline title "Sunday, December 20". You is a tab.
- Character: today's kind, waiting pose, 80 pt, on its splotch, above the whim.
- Whim: Mona Sans Medium 26/31, centered, max 300 pt wide.
- No line under the whim. The reason a whim works lives in onboarding and References, not on Today.
- Page dots under the whim: two dots. Swipe the whim area sideways to see the other whim; tap a dot to jump. VoiceOver: "Today's whim, 1 of 2".
- Friends row (when friends are done): up to 4 blurred previews, 44×56 pt rounded, with first names below in 12 pt, and "Maya and 2 friends did it" as the row's label. Tap a preview: small horizontal shake and a light haptic.
- Primary: the hold button "I did it" (section 3), centered above the tab bar.
- "Keep on Lock Screen" sits as a small glass icon button in the nav bar's trailing spot (pin glyph). Tapping starts the Live Activity; the glyph fills. Tapping again offers "Remove from Lock Screen" in a menu. There is no Stop pill on Today.

### 2.2 The other whim

- Swiping fades the whim text left or right (section 14) and brings the other whim's own character, which comes to life again (round 11).
- Free to switch back and forth until done; then the page dots hide.
- Stranger days: the other whim is the gentler one; no "easier" label.

### 2.3 Today, done

- The whim stays on top, left-aligned, 22 pt, with the character (done pose, 34 pt) leading and a small check in the kind's color trailing. It is still the biggest text on screen.
- Your day as a compact row: card thumbnail (or the character on paint if no note), your line or "Done, no note", trailing "Share" button.
- If no note: a quiet "Add a note" text button in the row.
- "Friends today" section: the list (7.1) inline. Friend photos are 4:3 here so none outranks the whim.
- The list ends with one ink line: "That's everyone. Tomorrow's whim comes at 8."

### 2.4 Missed days, long gaps

Identical to 2.1. No mention of yesterday, no guilt copy.

### 2.5 Late-night grace

Between midnight and 4 am, if yesterday isn't done, Today shows yesterday's whim with the title "Yesterday". After 4 am it rolls over silently.

### 2.6 Offline

The whim list ships in the bundle, so Today always works. Done and notes save locally and upload later. Friends today shows "You're offline. Friends' notes will show when you're back."

## 3. Hold to finish

The one interaction with real weight. It replaces the old slide to join.

### 3.1 Shape

- A round clear-glass disc, 88 pt, with a hand-drawn fingerprint glyph in the middle (Flo's hold-to-commit logic). A 4 pt track ring sits 10 pt outside the disc. The fingerprint and the ring together say "press and hold" without any helper text.
- Label "I did it" sits under the disc, 16 pt semibold. VoiceOver: "I did it, button. Double-tap and hold."
- At rest the ring breathes once every 3.2 s (opacity .45 → 1), the only idle motion on the screen.

### 3.2 Charge (finger down, 1.0 s)

- Fill: the kind's gradient sweeps clockwise around the ring from 12 o'clock while the same color floods out radially from the disc's centre, driven by an ease-in-out curve (cubic-bezier(.65,0,.35,1)): a slow start, a rush through the middle, a soft arrival. The fingerprint turns white past 50%.
- The disc scales to 0.94 on press, then grows back to 1.0 as the fill passes 70%.
- Haptics: Core Haptics continuous event, intensity ramping .15 → .8 and sharpness .2 → .6 over the charge.
- The character above squishes slightly (scaleY .94), anticipating.
- Releasing early: the fill drains back with ease-out over 0.25 s, one soft tick. No error.

### 3.3 Release (fill reaches 100%)

- Hit-stop: a 60 ms freeze at full.
- Spring: the disc overshoots to 1.12 and springs back (response .45, damping .55).
- Flash: white over the disc, fading over 200 ms. The fingerprint swaps to a check that pops in with a slight rotation; the label becomes "Done".
- Burst: 11 short hand-drawn strokes (the same boiling line) spring out radially from the disc and fade over 480 ms, eased out.
- The character springs from waiting to done pose (spring: response .35, damping .55) and does one small hop.
- Haptic: a sharp transient (intensity 1, sharpness .7) followed 90 ms later by a softer one (.5, .3): "da-dum".
- Everything settles on ease-out (cubic-bezier(.16,1,.3,1)) over 500 ms. Total moment about 1.1 s.
- Reduce Motion: no burst or hop; the fill completes, the label crossfades, haptics stay.

### 3.4 Then

The note sheet (section 4) rises 400 ms after the release.

## 4. Note sheet (optional)

Medium detent, expandable to large while typing or with a photo.

- Title: a kind-specific line, no subtitle. Stranger: "Brave move." Reach out: "They'll be glad you did." Say it: "That will stay with them." Share: "Generous." Wander: "Good detour."
- The card preview at 4:5, 270 pt wide, centered: the character (74 pt) on the kind's paint, the whim and date in a small line at the bottom, and the line field under it.
- Line field directly on the card: placeholder from the whim, e.g. "Whose pet was it?" One line, 80 characters.
- Below the card, one row: "Add photo" (glass), and four feeling swatches (38 pt circles, each a gradient with a tiny face). Tapping a swatch repaints the card and changes the character's face. Tap again to clear.
- Toolbar: "Skip" leading (plain), audience glyph and "Save" trailing. Save is tinted glass.
- Audience glyph: people (Friends) or lock (Only me). Tapping toggles for this note only, with a toast "Only you will see this note."

### 4.1 First note only: audience question

Before the first Save, a short sheet: "Who sees your notes?" with two large options, Friends and Only me, and a Continue button tinted in the day's color. No helper line; the choice lives in Settings afterward.

### 4.2 Photo

Camera opens with the library inside it. The photo fills the card's top; the whim moves into a small strip at the bottom. Retake sits on the photo as a glass button.

### 4.3 Errors

- Camera denied: library opens instead; small inline line with a Settings link.
- Upload fails: saved locally, "Sending…" on Today, retries in the background.

## 5. Card (optional)

From "Share" on Today 2.3, or after Save on the note sheet the first few times.

- Card preview centered, message format (4:5).
- Card content: the whim, your photo if any, the date, a small "whims" wordmark bottom right. Your line only when "Include my line" is on.
- Controls under the card: a toggle row "Include my line" (off by default), then two buttons: "Send in Messages" (tinted glass, primary) and "Share" (glass, opens the native share sheet with story and square formats).
- Toolbar: close leading, ••• trailing with "Edit line" (10 minutes) and "Delete note".
- Sending in Messages includes the line by default, since the person it was for is in the story; the toggle reflects that when Messages is chosen.

## 6. Your code

Whim plus QR, for sharing in person.

- Opened by: tapping the Live Activity, the Lock Screen circular widget, the QR button on medium and large widgets, or the code glyph in You.
- Full screen, white, brightness raised while shown. Close (glass) top left.
- Top: the date and today's whim at the Today size.
- Center: your QR, 240 pt, with your character's glyph in the middle, on white.
- Under it: your first name, 17 pt semibold. Nothing else.
- Scanning opens the App Store or the app with "Alex sent you today's whim." After sign-in, Alex gets "Sam wants to be friends" with Accept and Ignore.
- Auto-dims after 60 s.

## 7. Friends today

Unlocked when you're done. A list that ends.

### 7.1 List

- Each row: friend's first name and time, their note (photo or card, 4:5, full width), their line if shared.
- Friends done with no note: a slim row, their character small on paint, "Maya did it."
- Under each note: "Nice" (toggles, haptic) and "Reply" (opens Messages to that friend with the card attached). No counts.
- Newest first. Ends with the character in a calm pose and "That's everyone for today."

### 7.2 Before you're done

Today 2.1 shows blurred previews. No sheet, no "post yours to see theirs".

### 7.3 Cold start

"No friends here yet." Primary "Invite friends" (share sheet with your invite link), secondary "Find from contacts". Then up to 5 notes "From around Whims" from people who opted in. Ends with "That's everyone for today."

### 7.4 Not signed in

Friends today shows the sign-in sheet (section 8) when opened.

### 7.5 Moderation

Long-press a friend's note: Report, Block [name]. Block removes the friendship both ways silently. Report: one sheet, three reasons plus free text; hides the note at once.

## 8. Sign in

Sheet, medium detent, fits its content.

- When: the first time you open friends (Invite, Contacts, Friends today), and once after your first done, after the note sheet closes. Never at launch, never for widgets.
- Title by context: "Sign in to add friends." or, after the first done, "Keep your whims." with one line "Sign in so your days and friends are saved."
- Buttons: "Sign in with Apple" (black, system style), "Continue with Google" (white with border, Google mark), then "Not now" (plain).
- Widgets added before sign-in work fully from the bundled list; signing in later only adds friends' notes.

## 9. You

Second tab.

- Header: name, small "Your code" glyph button, "Invite friends".
- Calendar of the month: done days show the kind's character small on paint (or the note's photo thumbnail); not-done days are blank.
- Friends list: names, remove; incoming friend requests at the top with Accept and Ignore.
- Settings.

### 9.1 Settings

| Group | Items |
| --- | --- |
| Notifications | Morning time (8:00), Friends did today's whim, Nice taps |
| Lock Screen | Offer "Keep on Lock Screen" |
| Privacy | Who sees your notes (Friends / Only me), Can be featured (off), Blocked people |
| Account | Name, Sign out, Delete account (two-step) |
| Whims+ | One-time unlock: widget styles, card styles, full history |
| References | The studies behind Whims, one row each with a one-line plain summary, opening the source |
| About | Privacy, Support |

## 10. Notifications

At most two a day by default. Never guilt.

### 10.1 Ask (after the first done)

- Sheet, medium detent, after the note sheet (or Skip) and sign-in offer close.
- Uses the space for a real notification preview, large: the Whims icon, "Whims", "8:00 AM", and only the whim: "Compliment someone's pet." No personal line.
- Title: "Get the whim each morning?"
- Time row, default 8:00.
- "Turn on" (tinted glass) and "Not now". Ask once more after the third done, then never.

### 10.2 Set

| Notification | When | Copy | Opens |
| --- | --- | --- | --- |
| Morning | Chosen time | "Compliment someone's pet." | Today |
| Friends did it | Once, after 4 pm, 2+ friends done and you're not | "Maya and 2 friends did today's whim." | Today |
| Nice | Batched hourly | "Maya sent a nice on your note." | Your card |
| Friend request | On scan sign-in | "Sam wants to be friends." | You |
| Invite joined | Via invite link | "Sam joined from your invite. You're friends now." | You |

Morning notification long-press actions: "Keep on Lock Screen", "Show my code".

## 11. Widgets

Before and after you're done, in every family. Tinted and clear modes draw the character as line only and drop the paint.

| Family | Before you're done | After you're done | Tap |
| --- | --- | --- | --- |
| Small | Character 28 pt top left, whim in 3 lines, date | A friend's note photo full-bleed, first name on a glass strip; or your own card if no friends | Today |
| Medium | Character, whim; QR glyph button top right | Two friends' notes side by side, QR glyph button | Today; QR button → Your code |
| Large | Character, whim, 3 blurred friend previews (98×120), QR button | Grid of up to 4 friends' notes, QR button | Today; QR → Your code |
| Lock Screen circular | Character glyph, line only | Done pose with a check | Your code |
| Lock Screen rectangular | "Today's whim" + whim, 2 lines | "Done · Maya and 2 friends did it" | Today |
| Lock Screen inline | "Compliment someone's pet" | "Done today" | Today |
| StandBy (uses small/large) | Whim large, character small | Friends' notes rotating | Today |

Friends' notes rotate on the timeline every 30 minutes.

## 12. Live Activity (opt-in)

- Started only by "Keep on Lock Screen" (Today nav button or morning notification action).
- Lock Screen: character (line only, 28 pt) and whim in one line, a small QR glyph trailing. No buttons beyond that. Tap anywhere → Your code.
- Dynamic Island compact: character glyph leading, QR glyph trailing. Expanded: whim and "Show my code".
- Ends when you're done (shows done pose for 15 minutes) or after 8 hours. No Stop control; people remove it themselves.

## 13. Lock Screen as it really looks

The board shows the Whims notification and Live Activity among a realistic stack: Messages, Calendar, a delivery app, grouped and ungrouped, in iOS 26 style. Whims is one quiet item among them.

## 14. Motion

One small library, used everywhere. Defined in the board and ported to SwiftUI as named springs and curves.

| Token | Curve | Use |
| --- | --- | --- |
| `swap.word` | Per letter: blur 6 → 0 px, y 40% → 0, opacity 0 → 1; outgoing reverse; 22 ms stagger; spring response .42, damping .82 | Welcome cycling word, any in-place text change |
| `swap.whim` | Slide 24 pt + crossfade, spring .38 / .86 | Other whim |
| `hold.charge` | cubic-bezier(.65,0,.35,1), 1000 ms | Hold ring and flood |
| `hold.release` | Hit-stop 60 ms, flash 80 ms, then cubic-bezier(.16,1,.3,1) 500 ms | Done moment |
| `pop` | Spring .35 / .55 | Character pose change |
| `sheet` | System sheet spring | Sheets |
| `boil` | Line redraw every 250 ms, 3 variants | Characters (off with Reduce Motion) |

Rules: nothing moves linearly. Only one thing animates at rest per screen (the hold ring breath). Reduce Motion swaps every spatial move for a crossfade.

## 15. Deep links

| Link | Opens |
| --- | --- |
| `whims.app/i/{token}` (invite) | App Store if not installed (deferred), else Today; friends on sign-in |
| `whims.app/c/{token}` (code scan) | App Store or app; friend request on sign-in |
| `whims://today` | Today |
| `whims://code` | Your code |
| `whims://note` | Note sheet (only if done) |
| `whims://friend/{noteId}` | Friends today at that note |

## 16. Edge cases

- Time zones: whim by local date. Friends in other zones appear only if their whim day matches yours.
- Two devices: done is unique per user per whim day.
- Undoing done: from the ••• on your day's row, "I didn't do it", within 10 minutes. Removes the note; friends stay unlocked for the day.
- Deleting a note keeps the day done.
- Account deletion: posts, friendships and photos removed server-side within 30 days.
- List exhausted: cycles after 65 days; no kind twice in a row.

## 17. Out of scope for v1

Comments, public profiles, follower counts, streaks, points, ratings, scored moods, milestones, sketch notes, Android.

## 18. Old build: what goes

Join step, `ActiveHomeView`, `ReflectionSheet` questions, `Feeling` as stored rating (the new Feeling is a card color only), `StreakMilestoneView`, `ConsistencyView`, `PassWhimView`, `ActivityTicker`, `FavoritesView`, `GalleryView` filters.

## 19. Testing decisions

Test behavior at the domain layer, not views:
- Day resolution: local date, 4 am grace, time zone edges.
- Schedule: deterministic by date, no kind twice in a row, other whim has its own kind.
- Choice: switch freely until done, locked after.
- Done and notes: done needs no note; a note needs done; undo within 10 minutes only.
- Friends today gate: locked before done, unlocked after; finite, ordered.
- Audience: first note asks once; per-note override doesn't change the default.
- Sign-in prompt policy: first friends access, plus once after first done.
- Notification ask policy: after first done, again after third if declined, then never.
- Friend request vs invite: code scan creates a request; invite link creates a friendship.
- Card: snapshot tests for formats, with and without photo, with and without line.
