---
id: 306
title: Big blocks fixed, back to its mockup
status: running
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
