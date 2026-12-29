---
id: 306
title: Big blocks fixed, back to its mockup
status: done
kind: build
parent: 288
blocked_by: [305]
---

## Original ask
> Fix big blocks

(After 304's two rounds: round 1 found the built level "mostly air", the blocks 23 columns apart and the short blocks slivers at its 25% start, where the mockup, 207-4's C Shove, had them 10 apart and half the height; round 2 found it lacks the mockup's heavy shove.)

## Intent
*(assumed)* Big blocks plays as 207-4's pick did: the heavy shove (the boss lands first, then each block back to front, 0.2 s apart, with the longer, brighter warning strip, the bigger landing shake and the rest of its weight), and blocks that read as big blocks at the level's start, not slivers in air.

## Done when
- Big blocks' shove matches 207-4's C Shove, drawn with its weight, and slides as 305 makes every move slide.
- At its start density the blocks read as blocks (the short blocks no slivers, the gaps near the mockup's), at every place 300's order could put it, up to 64 rows.
- `tests/run.sh test`, `boot` and `bot check` pass.
- `docs/design/levels.md` says what changed.
- **For the owner's later review:** a `### For review` list under `## Notes`, one line per decision made in the owner's place: what was chosen, the other options, and why.

## Decided
- 207-4's C Shove is the target (the owner's pick in 207).
- No balance-bot runs; `bot check` still runs.

## Your call
- How its five density ranks lay out so rank 0 keeps big blocks (220 set 25% at rank 0 for every pattern; Big blocks may start higher if it needs to, recorded for review).
- Which parts of the mockup's weight to draw.

## Pointers
- `levels/blocks.tscn`, `src/sim/board.gd`, `src/sim/level_move.gd`; `plan/207-big-blocks-mockup.md` (its Decided and Feedback), `plan/mockups-ball/r/207-4-shove-sizes.html`.
- `plan/304-levels-vs-mockups.md` Notes, `plan/mockups-ball/r/304-1-levels-vs-mockups.html`, `plan/mockups-ball/r/304-2-movement.html`; `plan/220-density-goals.md` Notes.

## Feedback

## Notes
- **What changed:** `Board._blocks` lays 207-4's ranks (a space and a step: 10 and 8 squares at rank 0, then 9/7, 8/6, 7/5, 6/4, 5/4, 4/4, 3/4), picking the point whose fill on the mockup's 24 rows is nearest the density asked, so rows and Arena Size keep the spacing and only stretch the blocks; a short block is half a tall one at least (4 squares in at 12 rows, 6 at 16). Blocks' `fills` are 47.1, 53.1, 60, 64.3, 66.7. New `LevelMove.heavy` (on in `levels/blocks.tscn`, so level 10 has it) with Fx's HEAVY_ constants: the strip 0.6 s (capped at the time a body stands still), 5 units, 85% pale; a landing shake of at least 0.7 (about 4 px); 5 squares off each open front face only and 16 off the boss's; a brick come into view swells 10 px. Docs: levels.md (Blocks, the density table and line), art.md "Moving level".
- **Checked:** `tests/run.sh test` (levels' Blocks shape check now also at 12 and 48 rows; a new fx `_heavy` check on level 10's landing), `boot`, `bot check`. Not watched in motion: 304 round 3 records it.

### For review
- **Rank 0 at 47%, not 220's 25%**, along 207-4's ranks to 66.7% at rank 4 (its ranks 0, 1, 2 are this game's 0, 2, 4, with 8/6 and 4/4 between). Other options: start at 25% with wider gaps (304's "mostly air"); extend past the mockup to every block tall (3 and 0, 74%), dropping the tall-and-short idea. Chosen as the mockup's look, which 304 asked back. For 301: Blocks now lays about twice the bricks at rank 0 (58% at level 10's 48 rows, against 25), so level 10 pays more a round and 299's factor for Blocks is stale.
- **Spacing picked at 24 rows, then stretched** (Stretch, the owner's 207 pick): the step stays 8 squares however tall, so at 48 to 64 rows short blocks are 80 to 87% of a tall one and the fill reaches 63 to 82%. Other options: a step growing with the rows (short blocks about 60% of tall everywhere), or picking the point at the board's own rows (dead copies at big rows, since rank 0 there is already above 50%). Chosen so every copy adds something at every place.
- **Weight drawn:** the strip, shake, squares (front faces only, as the mockup) and swell. Left out: the mockup's eased-in slide (305's steady slides win, Decided) and the thunk (no sound in the mockup; it plays as on every level). The 0.6 s strip is capped at the time a body stands still, so at level 10's pace (a 0.77 s cycle) it is 0.38 s, wider and paler but not longer.
