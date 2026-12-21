# Contributing

## Branches

- Branch from `main`. `main` is protected and always releasable.
- Name branches by type: `feat/hold-to-confirm`, `fix/widget-dark-mode`, `chore/ci-cache`.
- Keep branches short-lived (a few days at most). Split big work behind a flag rather than growing a long branch.
- PRs are squash merged, so the PR title becomes the commit on `main`.

## Commit and PR titles

Conventional-ish, imperative, under 72 characters:

```
feat(today): swipe between main and other whim
fix(widgets): draw character as line only in tinted mode
chore(ci): cache SwiftPM builds
docs(adr): record audience default
test(core): cover the 4 am grace in WhimDay
```

Scopes follow modules or features: `core`, `data`, `ui`, `today`, `note`, `card`, `code`, `friends`, `you`, `widgets`, `backend`, `ci`.

## Pull requests

Every PR uses the template in `.github/pull_request_template.md`. Before asking for review:

- [ ] CI is green (lint, core tests, app build and tests). Nothing merges red.
- [ ] The PR links its issue (`Closes WH-0xx`) and the Figma frame for UI work.
- [ ] Screenshots or a screen recording for any visual change, light and dark.
- [ ] Vocabulary matches `GLOSSARY.md` (whim, done, note, feeling; never post, streak or journal).

Design reviews screenshots; iOS reviews `WhimsUI`, features and widgets; backend reviews migrations and row-level security. One approval is enough when the team is one or two people.

## Definition of done

A change is done when:

1. **Tests**: new rules in `WhimsCore` have unit tests (Swift Testing); bugs get a test that failed before the fix.
2. **Snapshots**: changed components have updated snapshot references across phone sizes, light and dark, and AX3 text. Re-record deliberately and review the diff images.
3. **Accessibility**: checked with Dynamic Type at AX5, VoiceOver labels on every control, Reduce Motion on (boil and orbit stop, the hold still works), 44 pt touch targets.
4. **Previews**: every new view has a `#Preview`, and new components are added to the debug Gallery.
5. **Screenshots** are in the PR, and the Figma frame matches.
6. **No secrets** or personal data are committed.

## Adding an ADR

Record decisions that are hard to reverse (data model, security, third-party services, platform limits).

1. Copy the newest file in `docs/adr/` and take the next number: `docs/adr/0006-short-title.md`.
2. Fill in Context, Decision and Consequences. Keep it to one page.
3. Open a PR titled `docs(adr): …`. Once merged, an ADR is not edited; a later ADR supersedes it and links back.

## Adding a whim

Whims are bundled JSON read by `Schedule` in `WhimsCore`.

1. Add an entry with `id`, `text`, `why`, `kind` (`reachOut`, `sayIt`, `stranger`, `share`, `wander`) and `linePrompt`.
2. The whim must be plain, universal and doable in under 15 minutes. A `stranger` whim needs a gentler alternate of the same kind.
3. Run `make test-core`: schedule tests check that ids are unique, no kind repeats two days in a row and every stranger day has an alternate.
4. Open a PR titled `feat(core): add whim "…"`.
