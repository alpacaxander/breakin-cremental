---
id: 305
title: Bricks slide steadily when they move, with no jumps
status: done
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
- **What changed:** the slide is in the rules (`Brick.slid`, `slide()`, `place()`; `Board.move(group, step, now, time)`; Round's new SLIDES section). A body still takes its new squares at once, so blocking and waves are as before, and slides onto them linearly over the level's slide time; the ball meets it there (`Collide.sweep`), it crosses the loss line there (`_cross`), the back wall rides it there, and the arena draws `place()` (its own 0.12 s eased slide and wall slide are gone). A ball a slide moves onto is pushed out ahead of it, or behind it at a wall (`Round._nudge`, replacing `_carry` and `_sway`'s shove). Fx lands each slide and Sfx thunks as it ends. New `LevelMove.glide` (share of `every`): 0.5 by default, Teeth 0.25, Scatter and Jostle 1 (they creep, with no glow, landing or thunk); Jostle's loose crates creep at the field's pace in `_jostle`. Checked: `tests/run.sh test` (physics fuzz included, plus a new rules `_slides`), `boot`, `bot check`; a throwaway probe (not committed) stepped every level 30 s at 120 Hz: no drawn brick moves more than 7.4 units in a frame (Teeth's wall switch, the fastest), Scatter's boss creeps 3.0 units every 0.1 s, at most 0.36 less once every 1.6 s. Not recorded as a clip: that is 304 round 3's movement page.
- **My calls:** the slide lives in the rules, as the ball must hit what is drawn. It moves on at whole 60ths of a second (`Brick.TICK`) and a step is split at each while one runs, so a round still plays the same at 60, 120 and 240 steps a second (the rates fuzz holds). Slide time: half the cycle by default (Locks' snap and step and Checkerboard's two halves each fit), a quarter on Teeth (its switch comes a quarter cycle after the step), an Invaders squadron's tick (a steady sweep), the whole cycle on Scatter and Jostle. The wait: a step no longer waits for a ball at all; its slide pushes the ball ahead (a waiting body stalled the bodies behind it once slides held its squares). Locks' and Teeth's moves to their places still wait 2 s at most, so a ball is not squeezed between closing halves. A body may now step past the grid's paddle-side edge, so one sliding across the loss line never holds up those behind it.

### For review
- Slide in the rules, not only the picture (other: draw-only slides, which with Checkerboard's 8-column step would put the face the ball meets up to 8 columns from the face drawn).
- Linear slides over half the cycle, a quarter on Teeth, the tick on Invaders, the whole cycle on Scatter and Jostle (other: the mockups' 0.12 to 0.4 s eased slides, which read as the jumps the owner asked to remove; or the whole cycle everywhere, which would make every level creep like Scatter).
- Steps never wait for a ball; the slide pushes it (other: keep the 2 s wait, which stalled whole rows behind a body waiting on a ball and broke Scatter's constant rate). CLAUDE.md's "a step waits for a ball in its way, at most 2 s" is now only Locks' and Teeth's moves: 302's to update.
- A creeping level (Scatter, Jostle) shows no warning glow, landing shake or thunk, since it never stops (other: keep them each second, which marks a creep as steps).
- Procs (a blast, an arc, a shard, the Black hole, a cannon's shot) still find bodies by their squares, up to a slide off where they are drawn (ponytail in Round's SLIDES); a Shove's push moves a loose Jostle crate at once (ponytail in `_push`).
