---
id: 415
title: "The boss builds Columns (level 1), and what every level shares"
status: done
kind: build
parent: 414
blocked_by: []
cleanup: simplify
---

## Original ask
> The level changes for boss builds levels looks good with the latest mockups for each level. Give me a plan to implement all of them.

> The implementers must make the boss reach the midpoint on schedule.

## Intent
Columns, level 1, built as its round 3 mockup (368): only part of the level is laid up front, and the boss lays each wall out of its face, one wall a repeat, sliding it out as a ghost. This ticket also builds what every level will use:
- ghosts;
- no throws on any level;
- laying that stops at the middle;
- a test that holds each level's boss to today's middle time.

## Done when
- On Columns the boss lays each wall as on 368's round 3 page, at half the field's speed on average, keeping the 4-column gap. It lays nothing more once it reaches the arena's middle.
- A ghost brick lets balls through and takes no damage from anything, procs included. It is drawn as a ghost and turns solid in its place.
- The boss throws nothing on any level. The throw code, its effect and its sound are gone, along with their tests and docs.
- A test holds the boss's middle time (untouched field) to today's on every level, at every density. Today's times are recorded before anything changes. Columns passes, and the other nine pass on today's motion until their own tickets.
- `tests/run.sh test` and `tests/run.sh boot` pass.
- `docs/design/levels.md` ("The boss", "Building a level", the tables, "Level 1: columns"), `docs/art.md` and CLAUDE.md say how it works now.

## Decided
- 414's.

## Your call
- 414's, for Columns.
- How the shared parts are shaped (where the ghost state lives, how a pattern names its laying rule), keeping CLAUDE.md's rule that adding a level means adding a file.
- The ghost's look, from `docs/palette.md`. A new colour goes there first.

## Pointers
- 414's.
- `plan/368-boss-builds-columns.md` (Feedback; Notes, round 3).
- `plan/mockups-ball/r/368-3-columns-boss-builds.html`.
- `levels/columns.tscn`, `levels/level_1.tscn`.

## Feedback

## Notes
- **Built:** Columns' boss lays its walls (`src/sim/laying/columns.gd`, named by `levels/columns.tscn` as `LevelMove.lays`; Round's `lay`, `copy_end` and `haunt`; `Brick.ghost`, `Board.ghost` and `land`): a ghost is on no square, so no ball, slide or proc finds it, and it lands solid as its slide ends. The throws are gone everywhere (Round, `Brick.thrown`, `Board.squad`, the arena's flight, their tests, the shots' `play_throw_*` for a `play_lay_1` strip, the trailer clips' `gap` knob and `tb2_ch8_rage`); there was no throw sound to remove. New cases `tests/cases/middle.gd` (about 2.7 min) and `tests/cases/lays_columns.gd`; `tests/run.sh test` and `boot` pass.
- **Your call, Columns:** round 3's long first wait and its start in view are dropped (the owner's "can be thrown out"). The boss starts out of view at column 60 (59 at 42 and 60%), placed by walking its cycle back from column 96 on the step before its front reaches the middle. So it reaches the middle on the same tick as before at every density, and it does so at every Arena Size and Long Field rank too (checked once, all 120 combinations against the same board with no laying). At 33 and 42% its last hold is cut short, where the pattern ends 10 and 8 columns short of it. The ghost is its kind's colour, unlit and hollow (a 2-unit outline), cut at the boss's face: no new colour.
- **Shared shape:** a pattern names its rule in its own scene (`LevelMove.lays`, a script `src/sim/laying/<pattern>.gd` extending `Laying`, with `start` and `step`). A level's ticket adds that script, its scene's lines and a `tests/cases/lays_<pattern>.gd` of its own. Round's `lay`, `copy_end` and `haunt` are the shared helpers. `tests/middle.json` has one line a level, recorded on 0c7f770 before anything changed, so no level's ticket edits it.
- **For the user:** taking out the throws moved three levels' untouched-field middle times: level 3 by up to 0.1 s, level 5 by 0.033 s, and level 8 by up to 8.5 s (94.05 against 97.767 at rank 1, 104.3 against 112.85 at rank 4), as thrown squadrons used to hold Invaders' boss up. The fixture keeps the recorded times as the schedule a level's laying must hit. Its `unlaid` block holds levels 3, 5 and 8 to their no-throw times until their own tickets. If level 8's schedule should be its no-throw times instead, change that one line.
