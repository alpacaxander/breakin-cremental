---
id: 109
title: Find out why a splitter sometimes seems to make no new ball, and fix it
status: running
kind: build
blocked_by: []
---

## Original ask
> It looks like the splitter is not always creating a ball or if it is it is creating it exactly on the previous ball so it looks like there is no new ball. Create an investigation ticket to investigate and fix if it is correct.

## Intent
The user sees a splitter hit that seems to make no new ball: either no copy is made, or the copy is made on top of the ball that hit it and they look like one. Find out which, and fix it if the user's observation is right.

## Done when
- Notes say what happens on a splitter hit that seems to make no ball: no copy made, or a copy that overlaps or follows the ball that hit it, and in which cases (full or small splitter, far or near side, a proc break, the 8-ball cap, a broken splitter, a dense field).
- If the observation is right, every split the rules allow makes a copy that is visibly a second ball, going apart from the first, with a rules test that fails before the fix.
- If a case is by design (the 8-ball cap, a proc hit that only dents), Notes say so and nothing changes for it.
- The docs (`docs/design/physics.md`, "Split") match what the code does.
- `tests/run.sh test`, `tests/run.sh boot` and `tests/run.sh bot check` pass.

## Your call
- How to observe it (a rules trace, the fuzz, shots or a clip), and the fix.

## Pointers
- `src/sim/round.gd`: the SPLITTERS comment (line 113 onward), `_hit` (line 700 onward) and `_split` (line 780).
- `docs/design/physics.md`, "Split"; `docs/design/bricks.md`, "Splitters".
- `plan/104-splitter-brick.md`, Notes: how the split and small splitters were built.

## Feedback

## Notes
