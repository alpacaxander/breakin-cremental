---
id: 045
title: "The docs describe the redesigned game"
status: done
kind: build
parent: 027
blocked_by: [044, 050, 052, 054, 061, 062, 063, 064, 065]
---

## Original ask
> Write the design decisions from this talk into a doc.

> Start the runner and do all this work in main.

## Intent
Once the redesign is built, the docs describe the game as it now is. `docs/design/redesign.md`, including the implementers' decisions, is folded into the other docs, and CLAUDE.md's summary and rules match, including the hand-painted levels rule, which no longer holds *(assumed: redesign.md is then removed or reduced to a pointer)*.

## Done when
- `docs/design.md`, `docs/design/*.md`, `docs/architecture.md`, `docs/art.md` where affected, and CLAUDE.md describe the redesigned game, with no Setup, placeables, timer or Power Brick left as current.
- Every "Decided by implementers" entry is in the doc it belongs to.
- `tests/run.sh test` passes.

## Decided

## Your call
- Whether `placeables.md` is deleted or rewritten as a special-bricks doc, and what becomes of redesign.md.

## Pointers
- `docs/design/redesign.md`, `docs/design.md`, `docs/design/`, `docs/architecture.md`, `CLAUDE.md`

## Feedback

## Notes
- Every doc under `docs/` and CLAUDE.md now describes the redesigned game: no Setup, placed items, saved layouts, timer, coin targets or old Power Brick as current. The Decided entries are folded into the docs they concern (levels, overview, physics, bricks, upgrades, architecture, art, palette, audio, combo-effects). Pre-redesign bot figures are cut or marked as measured before the redesign. Store copy pitching placement is marked "needs rewriting" rather than rewritten. All relative links and anchors resolve, and `tests/run.sh test` passes.
- Call: `placeables.md` became `docs/design/bricks.md` (placing special bricks, chains, each special brick, the powers), and upgrades.md keeps only upgrade effects, linking there. Call: `redesign.md` is now a pointer to where each part lives, plus `git show 2bff75b:docs/design/redesign.md` for the full spec with its `(0NN)` decisions.
- Found while checking, not fixed (code, out of scope): Round Time, the Hourglass upgrades and Splitter Respawn were renamed to new ids that are not in `Progress.GONE`, so an old save's copies are dropped with no refund. The bricks tile's alternative 1 still paints a `power` kind that no longer exists. Some code comments still cite `placeables.md` and `redesign.md`, and `phases.gd`'s ponytail says 043 moves the key nodes, which it didn't. Multiply's web link is diagonal.
