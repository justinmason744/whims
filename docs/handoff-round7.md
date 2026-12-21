# Handoff: Whims round 7

After restarting Claude Code (so the mattpocock skills load), say: "Read ~/Desktop/Whims/docs/handoff-round7.md and do it." Claude runs every step itself. `/grill-me` and `/to-spec` are user-only shortcuts, but `grill-me` just calls the `grilling` skill, which Claude can run directly. For the spec, Claude follows to-spec's method inline (its SKILL.md is at `~/.claude/plugins/cache/claude-plugins-official/mattpocock-skills/1.3.1/skills/engineering/to-spec/SKILL.md`), or Justin can type `/to-spec` when asked.

## Context to read first, in order

1. `~/Desktop/Whims/CLAUDE.md`: skill orchestration, critique gate, standing rules. The face rule in it gets updated in step 0 below.
2. `~/Desktop/Whims/PRODUCT.md`: Core Loop and Loop details (decided 2026-12-20).
3. `~/Desktop/Whims/docs/spec-flow.md`: flow spec, every screen and state.
4. `~/Desktop/Whims/docs/architecture.md`: SwiftUI architecture plan.
5. Round 6 board, which Justin reviewed and gave the feedback below: https://claude.ai/artifact/Fs4NPfiwAKb667v21YJ11b. Source is in `docs/feedback/round6/board-source/`.
6. Justin's annotated screenshots are in `docs/feedback/round6/` (280–292, matched to the notes below).
7. Round 5 character code, the line style to bring back: `docs/feedback/round6/round5-characters.html` (live: https://claude.ai/artifact/GgwzhhcdmGrksjgjCbZGci).
8. Research and the 65 whims: https://claude.ai/artifact/DXg48oUEQdWMNTptVYWbeW

## Step 0: update the standing rules (Justin asked for this)

In CLAUDE.md, replace the face rule ("round-3 faces (dot eyes, small arc smiles)") with what he actually wants:
- Characters use Squigglevision line boil: the line redraws every few frames.
- Lines are wobbly with varied width and closure, as in round 5.
- Each character has its own expressive, slightly derpy, cute face. They must not all share one face.

The round 6 critic enforced the old rule. That made every face identical, which is worse.

Also add these standing rules:
- Characters are a small accent, not the hero. Keep the app minimal: Nintendo Brain Age simplicity, leaning on the gradient style. Not Duolingo.
- The prompt (the whim) is always the biggest thing on screen.
- Shadows are soft and subtle. No heavy drop shadows, especially on buttons.
- No grey subtitle line under every headline by default.
- Copy says what the thing is in plain English. Never lean on vague words like "thing", "it" or "theirs".

## Step 1: run the `grilling` skill (Claude invokes it; same as /grill-me)

Pressure-test these open questions. Ask only what can't be decided from the docs.

1. **Framing.** What is a whim, in one plain sentence on the Welcome screen? Options: an act of kindness, a social challenge, a side quest, a small daily dare, a fun activity. Pick the frame. Then rewrite Welcome so it says exactly what you do. The current line, "One small brave thing a day. Everyone gets the same one. Do it, then see how your friends did theirs.", is too vague.
2. **Private use.** Some people never want to share. Drop "Post it" as the frame and design a fully in-app, non-sharing path. What do you call the action? (Log it? Done? Mark it?) What do friends see? Does "Maya and 2 friends posted" become something like "Maya and 2 friends did it"?
3. **Swap.** Justin dislikes "Swap" and "Switch back". Find better words or a better interaction.
4. **Sign-in timing.** Saving sign-in until after real use is good. But when exactly is it shown, and what if someone wants to add the widget sooner? Should Sign in with Google sit beside Sign in with Apple?
5. **Friend previews.** Should friends' activity show as blurred previews of their posts instead of avatars?
6. **Haptic moment.** The slide to join is gone, and with it the main haptic interaction. Add a satisfying gesture right before writing about it. The tone is "great job, now let's talk about it."
7. **Audience.** Make Friends / Only me a one-time default, not a control on every post. If it stays per post, shrink it to a tiny control.
8. **Show them and the card.** "Get your own whim" undercuts the idea that everyone already gets the same whim. A text link like whims.app/@alex is unusable. Decide what a stranger actually needs: a QR, a handle, nothing? Is there a friends list?
9. **What the share card shows.** Should it show only the whim and not your personal line? The line may be too personal to share.
10. **Feelings on the post.** Can the character or a color/gradient on the post sheet carry emotion, to personalize it more than a static avatar?

## Step 2: spec (to-spec method)

Update `docs/spec-flow.md` from the grill answers. Use `domain-modeling` to settle vocabulary (whim, the done action, friends' activity) into a `GLOSSARY.md`.

## Step 3: redesign with `impeccable`, using Mobbin refs per moment

### Characters
- Bring back the round 5 Squigglevision line (screenshot 281 is the good one; 280 is the bad, identical-face version): thicker, wobblier, boiling.
- Give each character a different face that fits its personality.
- Replace the purple slice (Share). Justin doesn't love it, and it reads as pizza. Propose 2–3 alternatives that clearly mean sharing.
- Make the heart wobblier and less perfect.
- Shrink characters across the app. They are a small visual treat, not the centerpiece.

### Type and surfaces
- The main Mona Sans weight is too thin (282). Go heavier.
- Remove the grey subtitle lines under headlines.
- Soften all shadows, especially under buttons (284).
- Get closer to real Liquid Glass, even in HTML. The ink buttons don't read as glass (288).

### Screen by screen
- **Today (285):** the whim is the biggest element and the character is small.
  - Remove the obvious "Stop" control on the Lock Screen pin. People remove it from the Lock Screen themselves.
  - New wording for swap and for the main action (see grill).
  - Friends shown as blurred previews of their posts.
- **Locked sheet (286):** Justin didn't understand when it appears. Make it obvious, or cut it.
- **Sign-in sheet (283):** clarify when it shows. Add Google if the grill says so. Handle adding the widget before sign-in.
- **Post sheet (287):** Justin likes it.
  - Personalize the auto card beyond the plain character, for example with color or gradient tied to emotion.
  - Make the audience a one-time setting.
  - Fix the Post button so it reads as Liquid Glass (288).
- **Reaction:** "Nice." is underwhelming. Make it fun, and add the new haptic gesture before writing.
- **Card and Show them (289):** too busy.
  - Drop "Get your own whim" and the text link.
  - Rethink what a stranger sees, per the grill.
- **Notification ask (290):** use the space better. Show only the whim, large, not the personal reflection.
- **Lock Screen (291):** too busy. Show the realistic stack of other notifications under the Whims one.
- **Home Screen and widgets (292):** far too cheap.
  - Use a simpler, real-looking iOS wallpaper and accurate widget layouts.
  - Show every widget size: small, medium, large, Lock Screen circular, rectangular and inline, plus StandBy if relevant.
  - Show each one before and after you've done the whim, and tinted/clear modes.
  - Draw this at much higher fidelity.

### General
- Plain English everywhere: say exactly what the action is.
- Simple, simple, simple.

## Step 4: critique gate, as in CLAUDE.md

Run a fresh critique agent and the `impeccable-finish-reviewer` in parallel. Give both:
- this handoff
- the updated rules
- Justin's annotated screenshots

They must check against Justin's notes first and the generic rubric second. Loop verify → fix for at least 3 rounds. After each fix, send fresh screenshots back to both reviewers. Keep going until a round finds no material issues, with a cap of 5 rounds. Then present references next to our screens, with the remaining concerns and a round-by-round score table.

When reporting scores, say plainly that they're the critic's judgment, not a measure of done. Say what keeps any score below 10.

## Step 5: architecture

Use `codebase-design` and `domain-modeling` on `docs/architecture.md`. Update it for:
- the private, non-sharing path
- the one-time audience default
- Google sign-in, if chosen
- the new done gesture

Record the key decisions as ADRs (short decision records).

## Don't
- Don't make the character the hero of any screen.
- Don't reuse the round 6 faces.
- Don't add grey helper text.
- Don't use heavy shadows.
- Don't ship copy built on vague pronouns.
