---
id: 132
title: Each level moves in waves picked by position
status: done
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
- Built: one `LevelMove` per level as `advance` (`waves` LANES/BANDS/PAIRS, `by`, `size`, `apart`, `first`, `every`); every cycle `Round._sort` gives each body, boss/Vaults/throws/cuts included, its step by its pattern-frame span (`_wave_at`), and bodies owe steps and move front first as far as they can (`_advance`), so a blocked body waits alone; the paddle shrinks once a cycle; `Brick.group`, `next_shift` and the group-0 ponytails are gone (`step_in(brick)` instead). Level 3 repainted to 8-column squares at 48–79, repeat 16, 160 bricks, length kept 120 (the last column of squares is half wide). Docs: levels.md, art.md, architecture.md.
- Your call: copies count field progress by one `Round.moved` (columns given so far less Shove pushes); seeds sit in the painted frame and copies are made as each cycle is sorted, so they step in with their wave. Thrown bricks take the boss's pending step until the next sort.
- Untouched field, boss at the line: L1 69.0 s, L2 102.2 s, L3 93.8 s (was ~68/~101/~93). `bot phases` (average, 20 seeds) coins a round, phases 1/2/3, before → after: L1 35→36, 714→668, 896→943 (45% clears both); L2 8445→7937, 19856→19427, 20112→18197; L3 154528→396782, 1270841→1689622, 940084→1026904 (L2, L3 0% clears both). L3 phase 1 pays more: its squares now fill the screen sooner.
- Rates hunt (300 seeds): 3 seeds fail (5 lines; 7 before). 197 and 203: a body a ball holds goes on at the end of the first step the ball has left its way, so up to a step later at 60/s than at 120/s (noted in round.gd's TICK RATE). 81: parts at 8.25 s, nowhere near a step, on the combo's window running out on a step boundary (combo 0 at 120/s, not at 60/s): not the advance.
- Checked: `test`, `boot`, `bot check` pass; `shots level fx` render the waves sliding (level 3's rear column mid-step into the holes).
