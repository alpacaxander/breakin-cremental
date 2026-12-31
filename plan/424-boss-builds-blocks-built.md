---
id: 424
title: "The boss builds Blocks (level 10)"
status: done
kind: build
parent: 414
blocked_by: [415]
---

## Original ask
> The level changes for boss builds levels looks good with the latest mockups for each level. Give me a plan to implement all of them.

> Blocks has sections of the pattern so it should build one big, move, wait, one small, move, wait

## Intent
Blocks, level 10, built as its round 3 mockup (373). Each section is a space, then a block. While the boss stands, the 2 columns each shove opens come out of its face as ghosts, with that shove's own slide. Once a block is out, the boss moves one section with the field.

## Done when
- The boss lays Blocks as on 373's round 3 page, keeping the 4-column gap after every shove. It lays nothing more once it reaches the middle.
- 415's middle-time test passes for Blocks at every density.
- `tests/run.sh test` and `tests/run.sh boot` pass.
- `docs/design/levels.md` (the pattern's own "Level n" section and the tables) says how it moves and lays now.

## Decided
- 414's.
- The boss lays Blocks by its sections, big and small in turn (the owner). Round 3, which the owner approved, has it stand while it lays, then move.

## Your call
- 414's, for Blocks.

## Pointers
- 414's, and what 415 built for every level.
- `plan/373-boss-builds-blocks.md` (Feedback; Notes, round 3).
- `plan/mockups-ball/r/373-3-blocks-boss-builds.html`.
- `levels/blocks.tscn`, `levels/level_10.tscn`.

## Feedback

## Notes
- **Built:** Blocks' boss lays its sections (`src/sim/laying/blocks.gd`, named by `levels/blocks.tscn`; `Board.BLOCK`, the block width `_blocks` kept as a local). The field is built and filled as before, brick for brick; the rule takes the bodies behind its moat off the board at the start and, while the boss stands, puts each back once its back column opens, where it stands before the cycle's step, as a ghost that goes with its lane's own step: `Round.haunt` now starts a body with a step to come (its `next_at`) from that step, so its slide out of the boss's face and the shove are one. New case `tests/cases/lays_blocks.gd` (about 30 s); `levels.gd`'s Blocks layout and shove checks now read the pattern with no laying. `tests/run.sh test` and `boot` pass.
- **Your call, Blocks:** round 3's long first stand and its start in view are dropped. The boss starts out of view at column 222 (220 to 232 over the ranks), partway through a move, placed by walking its cycle back from column 354 on the step before its front reaches the middle, as 415 does for Columns: its last stand lays to column 349 on that step, so it reaches the middle at 101.6 s, on the same tick as before, at every density, and at every Arena Size and Long Field rank and at the pattern's own numbers (checked once, 89 of the 150 combinations at every density: Arena Size 0 against Long Field 0 to 5 and 1 to 4 against 0, 2 and 5, against the same board with no laying). About 60% of the bodies stand up front. A body 2 or more columns wide is laid once its back column opens. The test's tolerance is middle.gd's half a tick.
- **Docs:** `docs/design/levels.md`'s Blocks section (its heading now says level 10; Jostle's still does too, left to 420) and level 10's "Boss in view" entry (~30 s, where it was ~67 s).
