---
id: 431
title: "Invaders (level 8) on its no-throw schedule"
status: done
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
- **Built:** `src/sim/laying/invaders.gd` launches each squadron at its place in today's formation, a pitch behind the rearmost, so the field by the middle is today's squadron for squadron. `KNOBS` and its `ponytail:` are gone, and so is the per-rank first cycle. The boss is never behind the least of where the boss with no laying stands. That is the field's steps from `length`, and, while squadrons are left, today's rearmost's back plus the moat. After its last launch it holds till that boss comes, then steps with the field. `tests/middle.json` has level 8 on its no-throw times, out of `unlaid`. `lays_invaders.gd` now checks the formation launch, the moat up to the last launch, and today's squadron count by the middle. `tests/run.sh test` passes but for the known fx check, and `boot` passes.
- **Your call, start and first beat:** the first beat is the level's own (1.0 s). The boss starts with its moat just behind the first squadron it launches, or just out of view if that is in view. It picks the first so that, at about two pitches of the field's way a launch, its last launch leaves today's rearmost 20 columns (`LEAD`) before the middle. At level 8 it starts at columns 167, 176, 176, 182 and 175 (ranks 0 to 4). It launches 4, 5, 5, 4 and 4 squadrons (422: 5 to 7) and comes into view at 12 to 32 s (422: about 8 s).
- **Why `LEAD` stays (a new `ponytail:`):** from 36% the squadrons step in close order. When they jam at the loss line, the boss with no laying falls behind the field's steps by an amount the rule cannot see, and the laying boss falls in with it on a later jam. With `LEAD` at 0, three of the ten base and Long Field 1 combinations missed; at 20, none miss.
- **Check (one-off, against the same board with no laying):** all 150 combinations (Brick Density 0 to 4, Arena Size 0 to 4, Long Field 0 to 5) reach the middle on the same tick with the same squadron count. The loss line comes as with no laying: about 126, 142, 142, 171 and 163 s.
