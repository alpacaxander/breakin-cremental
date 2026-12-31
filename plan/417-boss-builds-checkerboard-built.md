---
id: 417
title: "The boss builds Checkerboard (level 3)"
status: needs-input
kind: build
parent: 414
blocked_by: [415]
---

## Original ask
> The level changes for boss builds levels looks good with the latest mockups for each level. Give me a plan to implement all of them.

## Intent
Checkerboard, level 3, built as its round 3 mockup (370). The boss holds while the field moves one repeat away. Then it lays the next pair: the front column of squares slides out of its face at a wait's last beat, and the rear column at the next rear beat, each a ghost for its slide. Then it moves one repeat with the field.

## Done when
- The boss lays Checkerboard's pairs as on 370's round 3 page, keeping the 4-column gap. It lays nothing more once it reaches the middle.
- 415's middle-time test passes for Checkerboard at every density.
- `tests/run.sh test` and `tests/run.sh boot` pass.
- `docs/design/levels.md` (the pattern's own "Level n" section and the tables) says how it moves and lays now.

## Decided
- 414's.

## Your call
- 414's, for Checkerboard.

## Pointers
- 414's, and what 415 built for every level.
- `plan/370-boss-builds-checkerboard.md` (Feedback; Notes, round 3).
- `plan/mockups-ball/r/370-3-checkerboard-boss-builds.html`.
- `levels/checkerboard.tscn`, `levels/level_3.tscn`.

## Feedback

## Notes
- **Built, not yet committed** (in 417's worktree, waiting on the question below): `src/sim/laying/checkerboard.gd`, on Columns' cycle and start (`columns.gd` split into `_walk` and `_lay` for it). It lays each pair in its last hold: the front column of squares slides out of the boss's face at that hold's front beat, and the rear column is held at the face until the next rear beat's step slides it into the front column's holes. `Round.haunt` takes a start time and a stagger for this. The painted pairs moved 4 columns in, to 20–35 and 52–67. Also new `tests/cases/lays_checkerboard.gd`, `tests/cases/levels.gd`'s Checkerboard cells and counts, and levels.md's Level 3 section and table. `lays_checkerboard`, `levels` and `boot` pass, and so does every other case but `middle`.
- **Question (blocks "Done when" 2): level 3's middle times.** `tests/middle.json` holds level 3 to **70.35, 70.35, 70.5, 70.5, 70.5 s** at ranks 0 to 4. Those are today's times with the throws: on an untouched field the timed throws held the boss up by 0.05 to 0.1 s. With the throws gone (415) and the 4-column moat in front of it, nothing blocks the boss, so its time is its own beat's: **70.25, 70.5, 70.45, 70.45, 70.45 s**. It steps on today's beats and crosses the middle in today's step (the 9th, from column 40, 69 s in). The gaps come from two things. The 0.1 s ripple between pairs falls differently across its 40 columns now that the pattern starts at 20. At 33% the lone last column holds its step up 0.15 s. No laying rule can give the recorded times: at 25% the boss's step can only start 0.2 s apart (69.0 or 69.2), never 69.1. Options:
  1. *(recommended)* Make level 3's line in `tests/middle.json` these laid times (0.05 to 0.15 s off the recorded ones), and drop level 3 from `unlaid`.
  2. Hold the recorded times by delaying the boss's step on purpose, 0.05 to 0.15 s at each density. Nothing in the pattern's rules gives that delay.
- **Your call, the start:** column 72, the boss's front 3 columns in view at the back wall at every density. Today's middle time leaves the boss 8 cycles to get there, and at half speed it holds 4 of them, which puts it at 72. To start out of view (80) it would have to come on faster than half speed. It runs Columns' walk back from the middle (gap 4 from the start, moves first at 25% and from 42%), but brings itself to `length` as late as lets it hold no more than half the field's columns. That holds at 33%, whose last copy needs only 2 holds: there it starts a cycle into a hold.
- **Your call, round 3's changes:** I kept the pattern's front at 20. It is not only for the start in view: the middle time fixes the boss at columns ≡ 0 mod 8 after each step, so a 4-column moat needs pair fronts ≡ 4 mod 8. Of those, only 20 keeps the last pair whole at 25% and from 42%. 33%'s 36 is dropped, as one painted front serves every density, so at 33% the last copy is a front column alone (92–99).
- **Your call, every density, Arena Size and Long Field:** Columns' walk is exact in columns, so the boss reaches `length` on time everywhere. Where `length` is off the pairs' 8-column beat it holds part of a cycle, and where the pattern ends short of `length` the last hold opens that room. I checked this once, over 150 combinations (5 densities, Arena Size 0 to 4, Long Field 0 to 5): the laid boss reaches the middle on the same tick as the same board unlaid, with the same squares made and never less than the moat after its steps. Tolerance: the test's own, half a tick.
