# Product

<!-- impeccable:product-schema 1 -->

## Platform

ios

## Stack

Native SwiftUI targeting iOS 26 (Liquid Glass), WidgetKit, ActivityKit, App Intents, Core Haptics, on-device Foundation Models. Backend: Supabase (Sign in with Apple, Postgres, Storage, scheduled functions, APNs via edge functions). StoreKit 2 for a one-time Whims+ unlock. Built and maintained by one person on a minimal budget.

## Users

People in their 20s, mainly students and young workers, who want better mental health without another app to stare at. They open the app briefly once or twice a day: in the morning to see the day's whim, and later to log it.

## Product Purpose

Every day everyone gets the same small, slightly brave thing to do (a "whim"). You do it off the phone, reflect privately, then see your friends' reflections on the same whim. The problem is loneliness; the barrier is that people misjudge how awkward reaching out will be and how much others will appreciate it. Success means people actually do the act, and come back tomorrow.

## Positioning

A permission slip: small brave things, done together, that you'd never do on your own. Because everyone gets the same whim the same day, "the app told me to" becomes the excuse. Not meditation, not mood tracking, not an AI chatbot, not a mental health claim. Research basis and whim list: https://claude.ai/artifact/DXg48oUEQdWMNTptVYWbeW

## Operating Context

- Daily whim, identified by its date (not a sequence number).
- Each day has one shared whim plus one same-kind backup a user can swap to.
- Lock Screen and Home Screen widgets are the main daily touchpoint (Locket-like: today's whim, then friends' posts). The Live Activity is opt-in only.
- Post: a photo or an auto-made card, plus one line. No reflection questions.
- Friends' posts unlock after you post. One card goes to the person (Messages or Show them) and to stories or X.
- Two tabs: Today, You.

## Capabilities and Constraints

- UX must stay simple; the existing flow is kept, not expanded.
- Report and block required (App Store guideline 1.2); account deletion required.
- No public profiles, comments or follower counts in v1.
- Five kinds of whims, rotating so none repeats two days in a row: Reach out, Say it, Stranger, Share, Wander. Stranger whims always have an easier alternate.
- Each kind has one character drawn as a recognizable object (speech bubble, heart, spark, slice, sun). Characters have no names, no rarity, no collection screen.

## Brand Commitments

- Name: Whims.
- A family of original hand-drawn characters, each tied to kinds of whims (e.g. a chaotic one for bold whims, a gentle one for hanging out with friends). Replaces the previous Pinterest-sourced mascot.
- User has explicitly rejected: Instrument Serif, the sky/grass/paper-texture look, small tracked monospace uppercase labels, overlapping blurred radial blobs.

## Evidence on Hand

- Existing SwiftUI build at ~/Desktop/Whims (about 5,900 lines).
- No real usage data, testimonials or participant counts yet; any counts shown in design work are illustrative.

## Product Principles

1. Simple beats clever: one whim, one action at a time.
2. Success is time away from the app.
3. Private by default, shareable by choice.
4. Feels like it shipped with the iPhone.
5. Nothing ships that one person can't run.

## Core Loop (decided 2026-12-20)

- One shared whim a day, plus one swap to a backup whim with its own character. No points, no leaderboards, no punishing streaks.
- No join step. You do it, then post it: a photo or an auto-made card, plus one line. The post replaces the journal.
- No ratings, sliders or calibration stats after posting (rejected: no immediate value). The payoff is the character reacting, the card, and friends' posts.
- The post becomes one card with two destinations: sent to the person it was for (Messages, or shown or QR'd in person for strangers), and shared to stories or X. Card carries a small "get your own whim" footer.
- Friends see a finite list of today's posts that ends. Cold start shows the anonymous count plus a small curated set.
- Notification permission is asked after the first post, never at launch.

## Loop details (decided 2026-12-20, grill session)

- Posts go to friends by default. An "Only me" toggle on the post screen keeps one private. Nothing is ever public; the cold-start curated set is opt-in only.
- Friends' posts for today unlock after you post (or skip). Before that you see who posted, not what.
- Joining through someone's link, card or "Show them" QR makes you friends with them automatically. Contacts and an invite link are the other ways in.
- Friends can respond two ways: one private tap ("nice", only the poster sees who, never a count) and "Reply in Messages" (opens a thread with the post attached). No comments.
- The home and lock screen widget is Locket-like: before you post it shows today's whim; after, it rotates through friends' posts for today.
- The Live Activity is opt-in only: "Keep it on my Lock Screen" on Today or on the morning notification. Ends when you post or after 8 hours. Never starts automatically.
- Swap: one swap per day to the same-kind backup. You can switch back until you post. Stranger days swap to the easier alternate.
- The whim day is the local date. You can still post until 4 am the next morning.
- Tabs: Today and You (your posts plus settings). Friends live inside Today after you post.

## Round 7 decisions (grill, 2026-12-20). These replace any line above that conflicts.

- **What a whim is.** "A whim is a small dare that makes someone's day, including yours." On Welcome, the word "dare" cycles in place through dare, hello, favor, challenge, adventure. The product noun is always "whim".
- **Onboarding is a short, science-led story** (5 screens, one animated chart or moment each): Do something on a whim · People like hearing from you more than you think (Liu 2022, Kumar & Epley 2018) · Talking to strangers feels better than we think (Epley & Schroeder 2014) · Small kind acts lift your mood, and mixing them up works best (Curry 2018, Lyubomirsky) · Everyone gets the same whim. Tiny inline citations; tapping one shows a toast pointing to Settings → References. Honest framing: proven nudges, never treatment.
- **Done is the core action, sharing is optional.** The main button is "I did it", press and hold. After it you may add a note (photo and/or one line) or skip. A done day with no note still counts and still unlocks friends. The word "post" leaves the UI. Friends see "Maya and 2 friends did it".
- **Other whim, not Swap.** The whim swipes sideways between today's two, with two page dots. No Swap or Switch back labels. Locks when you're done.
- **Sign-in only when needed.** Shown the first time you add friends or open friends' activity, plus once (skippable) after your first done. Sign in with Apple first, Continue with Google second. Widgets never need an account.
- **Friends' activity before you're done shows as blurred previews** of their notes, not avatars. Tapping one gives a small shake and haptic. No locked sheet.
- **Hold to finish.** A distinct hold-shaped button, eased charge, then a congratulatory release (overshoot, flash, haptic thump, character springs). Then "Nice work. Want to add a photo or a line?"
- **Audience is asked once** at the first note (Friends / Only me), then lives in Settings, with a tiny per-note override glyph.
- **Card**: the whim plus your photo. Your line is off by default ("Include my line"). Only a small "whims" wordmark, no link or "get your own whim".
- **Your code**: the whim plus your QR, for sharing in person. Tapping the Live Activity or the Lock Screen circular widget opens it. Home Screen widgets open Today; medium and large widgets carry a small QR button. Scanning someone's code creates a friend request they accept. Invite links sent in Messages still make you friends right away.
- **Feeling** (optional, one tap on the note): nervous, fine, glad, proud. Sets the card's paint and the character's face. Never stored as a score or shown as a stat.
- **Lock Screen pin** has no Stop control; people remove Live Activities themselves.
- **Friends list** lives in You.
