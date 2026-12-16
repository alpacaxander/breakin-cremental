---
id: 124
title: Delete the code left over from cut mechanics
status: running
kind: build
blocked_by: []
---

## Original ask
> Lean toward deleting for all of these. Split to separate tickets as needed.

(The answer to 105's question 5, on the leftovers it found outside `docs/`.)

## Intent
Code that only serves mechanics the game no longer has is deleted: the brick-rotation input actions and the clip scripts that record cut mechanics.

## Done when
- `project.godot` has no `rotate_ccw` or `rotate_cw` action, and nothing uses them.
- No script in `tests/clips/` records a cut mechanic (105 named setup_*, black_hole_*, booster, cannon, catch, pierce, valve, wormhole, timer_summary, ability_pick and others, at least 17 of 44); Notes list what went.
- Anything else found on the way that serves only a cut mechanic is gone, or listed in Notes if it is not clearly dead.
- `tests/run.sh test` and `tests/run.sh boot` pass; the clips left still run (`tests/run.sh clip <name>` for a sample).

## Decided
- Delete (105's answer: "Lean toward deleting for all of these").

## Your call
- How far to look past the two items 105 named.

## Pointers
- `plan/105-docs-audit.md`, Notes, "Found outside `docs/`".
- `project.godot` (lines 54 and 60), `tests/clips/`, `tests/clips.gd`.

## Feedback

## Notes
