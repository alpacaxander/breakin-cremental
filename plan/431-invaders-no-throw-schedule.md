---
id: 431
title: "Invaders (level 8) on its no-throw schedule"
status: running
kind: build
parent: 414
blocked_by: [422]
---

## Original ask
> Yes, switch both to their no-throw times

That answers the planner's question: "Should Invaders and Checkerboard move to their schedule without throws, so every level holds its time at every arena size and field length?" Checkerboard's half is done in 417.

## Intent
Invaders' boss must reach the middle at its time with no throws: the time today's field gives with the throws taken out, 3.7 to 8.5 s earlier than the recorded with-throw time. It must hold that at every density, Arena Size and Long Field rank, as the other levels do. 422 hit the with-throw times only at the base place, with two settings tuned per density (`ponytail:` in `src/sim/laying/invaders.gd`). Those tuned settings go.

## Done when
- Level 8's line in `tests/middle.json` is its no-throw times, and level 8 is out of `unlaid`.
- The middle-time test passes for Invaders at every density.
- A one-off check of Invaders across Brick Density, Arena Size and Long Field matches the board with no laying on every combination, as 415 and 418 to 424 did. Notes give the result.
- The per-density tuning and its `ponytail:` comment are gone, or Notes say why a part must stay.
- `tests/run.sh test` and `tests/run.sh boot` pass. The fx check "on level 4 ... one unfolds into view" is a known failure left to 430.
- `docs/design/levels.md`'s Invaders section and tables give the new times.

## Decided
- 414's, and the owner's answer above: Invaders' schedule is its no-throw time.

## Your call
- How the boss's start and first beat follow from the place, now that the target is the board with no laying.

## Pointers
- `plan/422-boss-builds-invaders-built.md` (Notes: what it tuned and why).
- `plan/415-boss-builds-columns-built.md` (Notes: the fixture and its `unlaid` block).
- `src/sim/laying/invaders.gd`, `tests/cases/lays_invaders.gd`, `tests/middle.json`, `tests/cases/middle.gd`.

## Feedback

## Notes
