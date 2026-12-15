---
id: 079
title: The ball build in the design docs
status: ready
kind: build
parent: 078
---

## Original ask
> /planner how would you plan the implementation of this?

## Intent
Write the ball build (078's Decided and the specs it names) into the docs, so every later child builds from them as the last redesign was built from `docs/`. Docs only, no code.

## Done when
- `docs/design.md`, `docs/design/*.md`, `docs/art.md`, `docs/palette.md` and `docs/audio.md` describe the ball build: damage and brick HP, coins from HP, the procs and how they chain, ball speed and the Return Lane, the Shield, the new upgrade list with its numbers, and what is cut.
- Nothing in them still describes a cut mechanic as current. A doc that only records history (`docs/design/redesign.md`) may point to the change instead.
- Where a look is still open (Chain Lightning, 073 round 2; the web's category colours, 077), the docs say so.
- CLAUDE.md's "What this is", "Current state" and "Design constraints" match.

## Decided
- See 078.

## Your call
- Whether the procs get their own doc or live in `bricks.md`, and whether `redesign.md` gets a sibling for this change.
- Where the 072 numbers need a gap filled, a sensible starting value, marked provisional.
- Which mechanics keys gate and at what price (072's option B: Chain Lightning and Frag), within "Progression" in `docs/design.md`: each level brings in its own mechanics, a key the hard gate where one is needed.

## Pointers
- `docs/design.md`, `docs/design/upgrades.md`, `docs/design/bricks.md`, `docs/design/physics.md`, `docs/design/levels.md`, `docs/design/overview.md`: what changes.
- `docs/art.md`, `docs/palette.md`, `docs/audio.md`, `docs/combo-effects.md`: looks, hues and cues.
- `CLAUDE.md`.
- `plan/060-palette-collapse-mockup.md`: round 1's B and round 2, for what blue taking the player's place changes in `docs/palette.md`.

## Feedback

## Notes
