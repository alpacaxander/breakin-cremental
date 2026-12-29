---
id: 305
title: Bricks slide steadily when they move, with no jumps
status: running
kind: build
parent: 288
blocked_by: [301]
cleanup: simplify
---

## Original ask
> Fix all of the jumping. Bricks should slide steadily when moving.
>
> Scatter should move constantly slowly without jumps or slides.

(After 304's movement page, `plan/mockups-ball/r/304-2-movement.html`: Locks, Teeth and Invaders jump where their mockups slid, Jostle steps where its mockup moved steadily, and the field's advance jumps a column or more a step.)

## Intent
Wherever bricks move in a level (the field's advance, Locks' slabs, Teeth's combs, Invaders' squadrons, Jostle's crates, Checkerboard's and Big blocks' pushes, and any other), they slide steadily from where they were to where they go; nothing jumps. Scatter is the exception: its field creeps on constantly and slowly, with no steps at all, so neither a jump nor a slide.

## Done when
- No level has a move that jumps: every move is drawn as a steady slide, which the `tests/run.sh clip` recordings (or a 304-2-style recording) show.
- Scatter's field moves at a constant, slow rate the whole round.
- The ball hits the bricks where they are drawn *(assumed)*.
- `tests/run.sh test`, `boot` and `bot check` pass, the physics fuzz included.
- `docs/design/levels.md` (the advance and each pattern's movement) and `docs/art.md` say how moves slide.
- **For the owner's later review:** a `### For review` list under `## Notes`, one line per decision made in the owner's place: what was chosen, the other options, and why.

## Decided
- Bricks slide steadily when moving; no jumps (the owner).
- Scatter moves constantly and slowly, without jumps or slides (the owner).
- Big blocks' shove and weight are 306's; this ticket only makes its moves slide.
- No balance-bot runs (as 220, 298 and 300); `bot check` still runs.

## Your call
- Whether the slide lives in the rules (bricks really between cells while moving) or only in the drawing, given that the ball should hit what is drawn.
- Each move's slide time (all of the beat, or a set share of it), and Scatter's rate (its levels' pace held, so a round lasts as long).
- How the step that waits for a ball in its way (at most 2 s) works with a slide.

## Pointers
- `src/sim/level_move.gd`, `src/sim/board.gd`, `src/sim/round.gd` (the advance and `_step`), `src/sim/crate.gd` (Jostle); the level view under `src/`.
- `levels/*.tscn`; `docs/design/levels.md`, `docs/design/physics.md`, `docs/art.md`.
- `plan/mockups-ball/r/304-2-movement.html` and its notes (what each level does now); each pattern's last mockup, listed in `plan/304-levels-vs-mockups.md`'s Pointers.

## Feedback

## Notes
