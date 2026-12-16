---
id: 129
title: Bricks of any shape, and levels that move in waves
status: ready
kind: group
---

## Original ask
> Look at incomming and recent tickets. There are a lot of new work related to new types of bricks, new types of upgrades. The map movement has also gotten a bit weird. Level 1 should have each column move one at a time right after each other instead of the entire arena at once. Level 2 should have alternating rows moving forward at a time. Level 3 should have rear bricks move up first and interlock with the column (of squares made up of bricks to make the chess pattern) in front of it before the column in front of it moves up. We currently don't handle this with the different brick shapes & the boss.
>
> How can we accomidate all of these features conceptually?

Answers to the planning chat's questions:
> 1. This is not gaurenteed. For example, a standard checkerboard pattern a brick will move ~4 spaces in a beat depending on how big the squares of bricks are at the current interation of the level.
> 2. 2 wide wall.
> 3. Yes, even if these don't get implemented that way, this system should handle it.

(1 answered "does each brick still advance one column a beat on average?"; 2 "is level 1's column the 2-wide wall or each grid column?"; 3 "may Vaults and Moss sit in the checkerboard's empty squares that level 3's interlock needs?")

## Intent
Each level moves in its own pattern instead of the whole field stepping at once: level 1 its walls one after another, level 2 alternating rows, level 3 the rear column of squares interlocking with the one in front before that one moves. The move has to work with every brick shape the recent tickets bring (1×1, 2×2 and 4×4 explosives, Vault squares, Moss squares, the diagonal brick, Fracture pieces) and with the boss and thrown bricks, including bricks sitting in the gaps a level's movement uses.

The shape the planning chat proposed and the user asked to ticket (*(assumed)* as the direction; details are each child's call):
- **Bodies on a square grid.** Every brick is a body: a set of 16 × 16 squares with one HP pool and one kind. The board maps a square to its body. The boss, Vault squares, Fracture pieces and 128's sizes stop being workarounds on the 16 × 64 brick cell.
- **Waves picked by position.** Each beat a level sorts the bodies into waves by where they are now, not by a group fixed when the level was painted, so bodies made during the round (thrown, Vault, Moss, cut pieces) and the boss need no group.
- **A blocked body waits alone** and owes its move, retrying until clear, so no shape or stray brick jams the field.

## Done when
- Every child is done.

## Decided
- Level 1: each column moves one at a time right after each other; a column is the 2-wide wall.
- Level 2: alternating rows move forward at a time.
- Level 3: rear bricks move up first and interlock with the column of squares in front of it before that column moves up.
- A brick does not move a fixed distance a beat: on a checkerboard it moves about a square's width (~4 columns), which depends on how big the squares are at that iteration of the level.
- The movement handles bodies of any shape in the gaps a level's movement uses (Vaults or Moss in the checkerboard's empty squares), whether or not those bricks end up placed there.

## Standing rules for every child
- **Docs are the spec.** Write the change into `docs/` (design/levels.md, design/bricks.md, art.md, architecture.md as it touches them) in the same commit as the code.
- **Leave it working.** Each commit keeps `tests/run.sh test`, `tests/run.sh boot` and `tests/run.sh bot check` passing and the Admin panel working.
- Follow `docs/architecture.md` (rules in `src/sim/`, no nodes) and CLAUDE.md's conventions.
- In Notes, list any look the user has not seen in the game.

## Pointers
- `src/sim/board.gd`, `src/sim/brick.gd`, `src/sim/level_move.gd`, `src/sim/round.gd` (MOVING LEVELS, KNOCKBACK, THE BOSS, VAULTS, FRACTURE; `_shift`, `_repeat`, `_vault`, `_throw_bricks`).
- `plan/126-moss-mockup.md`, `plan/127-diagonal-brick-mockup.md`, `plan/128-explosive-brick-sizes.md`: the shapes the model has to hold.
