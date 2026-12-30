---
id: 415
title: "The boss builds Columns (level 1), and what every level shares"
status: running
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
