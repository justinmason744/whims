# Whims — how Claude works on this project

Product truth lives in `PRODUCT.md`. Research and the whim list: https://claude.ai/artifact/DXg48oUEQdWMNTptVYWbeW

## Bar

Design-Twitter-level craft. Native iOS 26 (Liquid Glass, SF-native spacing). If a screen would not survive a senior designer's critique, it is not done. No work is shown to Justin without passing the critique gate below.

## Which skill when

| Work | Skill / tool | Then gate with |
| --- | --- | --- |
| Core loop, product decisions, "are we locked in?" | `grill-me` / `grilling` (mattpocock), `ux-strategy:frame-problem` | Critique agent (see below) |
| Turning a decision into a spec | `to-spec`, then `to-tickets` (mattpocock) | `wait-what` |
| References | Mobbin MCP (screens and flows), recent.design, 60fps.design (motion, layout, color; MCP at mcp.60fps.design once Justin connects it) | — |
| Any UI: screens, widgets, notifications, motion | `impeccable` (and `construct-design` MCP once its key is added) | `impeccable-finish-reviewer` agent + `visual-critique:critique-screen` |
| Platform fit | `ui-design:platform-audit`, `figma:figma-swiftui` | — |
| Copy | `designer-toolkit:ux-writing`; no Gen Z slang, no cute filler, plain and warm | Read aloud test |
| Figma build | `figma:figma-generate-library`, `figma:figma-use`, `figma:figma-generate-design` | `figma-console:design-code-parity` |
| SwiftUI architecture | `codebase-design`, `domain-modeling`, `improve-codebase-architecture` (mattpocock) | `code-review` |
| Building features | `tdd`, `implement-spec` (mattpocock) | `code-review` |
| Bugs | `diagnosing-bugs` (mattpocock) | — |

## Critique gate (mandatory)

Before presenting any design or product direction:
1. Spawn a fresh critique agent with the brief, the references and the screenshots. It must score against: alignment/spacing, hierarchy, Liquid Glass fidelity, copy, fidelity to the references cited, and whether the UX actually serves the loop.
2. Fix what it finds, then send the new screenshots back to both reviewers. Repeat verify → fix for at least 3 rounds, and keep going until a round finds no material issues (cap at 5 rounds). Each round checks Justin's own written feedback first, then the generic rubric.
3. Present the result with the critic's remaining concerns stated honestly. Scores are the critic's judgment, not a measure of done; say what keeps each score below 10.

## Standing rules from Justin

- Characters use Squigglevision line boil: the line redraws every few frames.
- Character lines are wobbly with varied width and closure, as in round 5 (`docs/feedback/round6/round5-characters.html`, screenshot 281). Not the even, tidy marker of round 6 (screenshot 280).
- Each character has its own expressive, slightly derpy, cute face that fits its personality. They must never all share one face.
- Characters are a small accent, not the hero. Keep the app minimal: Nintendo Brain Age simplicity, leaning on the gradient style. Not Duolingo.
- The prompt (the whim) is always the biggest thing on screen, but that does not mean giant display type filling the space. Lean into small, simple, clean minimalism that is still delightful. Hierarchy comes from space and weight, not size.
- Paint under characters is real watercolor: a splotchy, off-register wash with soft, slightly irregular edges, a darker pooled rim and paper grain. Never a sharp vector gradient, never a perfect oval.
- Never put a character on a white tile or card of its own.
- Ground is a minimal cool-grey mesh gradient, close to white, never flat grey.
- Type is Allo (installed in ~/Library/Fonts): very little roundness, varied stroke thickness, tight tracking. Not SF Pro, not Mona Sans, not Figtree.
- Shadows are soft and subtle. No heavy drop shadows, especially on buttons.
- No grey subtitle line under every headline by default.
- Copy says what the thing is in plain English. Never lean on vague words like "thing", "it" or "theirs".
- When copying a reference, copy its layout logic too (alignment, scale, density), not just the idea.
- No mono uppercase labels, no names/rarity on characters, no photos inside character shapes.
- Whims are plain, professional, universal, doable in under 15 minutes.
- Motion never makes text jump or reflow: animated words sit in a fixed slot. No color changes on rotating words.
- No standard charts (bar pairs, axis line charts). Research visuals are drawn and playful. No inline study citations: a quiet info icon opens a sheet, sources live in Settings → References.
- Done state: no orange, no saturated gradients, no fingerprint or system-looking glyphs. The celebration can take the full screen and the character reacts during and after the hold.
- Photos are 1:1 with smooth continuous corners. Friends have profile photos.
- Cut redundant UI (section headers, duplicate checks). When a layout feels flat, explore 3+ very different layouts.
- Corners are modest: photos and cards use tight radii (not bubbly squircles). Allo stays at Regular/Medium for headlines, not SemiBold/Bold.
- Every onboarding visual plays a one-time micro animation when its screen first opens. Nothing loops except ambient motion (orbiting faces, line boil).
- Friends' faces get a boiling ink ring, never a white outline.
- Keep each sheet to one job: the note sheet is photo, line and feeling; who sees it is the next sheet.
