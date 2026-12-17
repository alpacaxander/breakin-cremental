---
id: 132
title: Each level moves in waves picked by position
status: running
kind: build
parent: 129
blocked_by: [130, 131]
cleanup: simplify
---

## Original ask
> Level 1 should have each column move one at a time right after each other instead of the entire arena at once. Level 2 should have alternating rows moving forward at a time. Level 3 should have rear bricks move up first and interlock with the column (of squares made up of bricks to make the chess pattern) in front of it before the column in front of it moves up. We currently don't handle this with the different brick shapes & the boss.

See 129, and 131's Feedback for the timing the user picked.

## Intent
Replace the whole-field step with each level's own movement, working for every body on the field (any shape, made during the round or painted, the boss included) without the field jamming.

## Done when
- Level 1's walls step one after another, front to back; level 2's alternating rows step in turn; level 3's rear column of squares steps into the gaps of the one in front, which then steps, with a band moving its squares' width.
- Which wave a body moves in comes from where it is, so thrown bricks, Vaults, cut pieces and the boss move without a group of their own; `Brick.group` and the group-0 ponytail in `_vault` are gone.
- A body that cannot move (another body or a ball in its way) waits on its own and moves as soon as it is clear; the rest of its wave goes on. A ball still holds it at most `ADVANCE_WAIT` before it is carried. No arrangement of bodies stops the field for good: a rules test puts a Vault and a 1×1 body in level 3's empty squares, and a non-rectangular body across two waves, and the field still reaches the loss line.
- A beat that carries level bricks across the loss line in several waves takes the paddle's length once *(assumed: the planning chat's proposal)*; a Shove still pushes the whole field back; the pattern's copies and the boss's throws still come in their places.
- The step that waits for a ball no longer retries only on step boundaries: `FUZZ_ONLY=rates FUZZ_ROUNDS=300 tests/run.sh test` passes, or its failures are traced in Notes.
- The picture slides each wave as it moves, with its warning glow; `tests/run.sh shots level fx` show it.
- `docs/design/levels.md` ("The advance", the boss table's timings) and `docs/art.md` ("Moving level") say it; `test`, `boot`, `bot check` pass; `tests/run.sh bot phases level=N` for each level is in Notes against before.

## Decided
- From 129: level 1's column is the 2-wide wall; a brick does not move a fixed distance a beat (on a checkerboard about a square's width, depending on the squares' size at that iteration); bodies of any shape in the gaps a level's movement uses must not break it.
- From 131's Feedback (round 2's mockup, `plan/mockups-ball/r/131-2-wave-movement.html`, and its Notes' model):
  - Level 1: each wall and the gap behind it step as a lane, front to back, 0.05 s apart, 2 columns a step.
  - Level 2: the second band of rows steps right after the first, 2 columns a step (the zipper).
  - Level 3: in each pair of columns of squares the rear steps into the front's holes, and the front follows half a cycle later; the pairs ripple back to front, 0.1 s apart ("Pairs back to front, 0.1s"); the squares are 8 columns ("8 column squares").
  - A body in a level 3 hole it can't interlock with lags half a cycle and catches up ("This is fine").
  - Today's speed: the field comes on at today's columns a second.
  - A body that spans two waves moves with the later one ("Right.").
  - The warning glow shows on each wave as it is about to step, as now.

## Your call
- How a level's scene names its movement (`LevelMove`'s fields, an enum, a script); how the copies count how far the field has come.

## Pointers
- `src/sim/level_move.gd`, `src/sim/round.gd` (MOVING LEVELS, THE LOSS LINE, KNOCKBACK, THE BOSS; `_shift`, `_repeat`, `_seeds`, `moved`, `next_shift`), `src/content/levels.gd`, `levels/level_1.tscn` to `level_3.tscn`.
- `src/level/arena.gd`, `src/level/fx/fx.gd` (`shifted`, the slide and glow), `src/debug/phases.gd`.
- `tests/cases/rules.gd`, `tests/cases/fuzz_logic.gd`, `tests/cases/fuzz_physics.gd`; CLAUDE.md's "Open issues" (the rates hunt).

## Feedback

## Notes
