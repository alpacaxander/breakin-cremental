---
id: 109
title: Find out why a splitter sometimes seems to make no new ball, and fix it
status: done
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
- Observed with a throwaway rules probe (600 seeded random fields at 20, 50 and 90% density, 40% splitters, 1 to 3 hits, Splitter Split on and off; about 4,200 splits): every ball hit on a splitter under the 8-ball cap made a copy (0 missing). So the copy is always made; the user was right that it often lands on the ball: 5.7% of copies were still overlapping their ball 0.2 s later. Two ways: a broken splitter's copy went "through the gap" into its emptied 16-unit cell, met the brick behind within 4 units and came straight back on the ball's track a few units behind (dense fields); and a near-side copy (far side blocked) started on the ball, mirrored, and a bounce off a wall or a neighbour's face parallel to the mirror line sent it the ball's way, 0 to 7 units off (by a wall, or in a dense field). Full or small splitter made no difference beyond that.
- By design, unchanged: the 8-ball cap; a proc's hit that only dents; a proc that breaks a full splitter into small ones lets no ball out (only one that leaves nothing does).
- Fix (`Round._split`): the copy always leaves the far side of the cell, standing or not (no more "through the gap"); with no room there, the near side 2 ball sizes along the face the way the copy goes (SPLIT_APART), else 2 sizes the other way going the ball's way, and only with no room for any of these on the ball (15 in 4,200, a `ponytail:`). Overlapping after 0.2 s fell to 0.5%, the chance meetings any two balls in a dense field have. Rules test in `_splitters` (open field and bottom wall, brick behind) fails before, passes after; physics.md "Split" rewritten to match.
- `tests/run.sh test`, `boot` and `bot check` pass. Not seen in motion (no shot or clip).
