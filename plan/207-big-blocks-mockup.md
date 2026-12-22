---
id: 207
title: Mockups of big blocks with gaps to the wall the ball gets behind
status: running
kind: explore
parent: 202
---

## Original ask
> - Another one for big blocks that have gaps between the wall for the ball to get behind.

## Intent
A new concept: big blocks of bricks, with gaps between them and the wall that a ball can get through to get behind them. Several designs.

## Done when
- A round in the gallery (`plan/mockups-ball/r/207-1-*.html`, linked from `plan/mockups-ball/index.html`) shows several designs of big blocks with gaps the ball gets behind, each moving through its whole movement cycle.

## Decided
- Big blocks, with gaps by the wall for the ball to get behind.

## Your call
- Which wall the gaps are against: the top and bottom walls *(assumed)* unless a design reads the ask another way.
- The blocks' sizes and spacing, and how the field moves.

## Pointers
- See 202's Pointers.

## Feedback
- Round 1: "Give some iterations on D with significantly wider blocks." Round 2 (`r/207-2-*.html`): iterations on D Tall and short, with blocks significantly wider than round 1's. Round 1's two questions left unanswered.

## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m207-1 (gallery round 207-1, `plan/mockups-ball/r/207-1-big-blocks.html`; the round's file and its gallery line are in the working tree, not committed). Its logic was run headless for 130 s (every design advances, Locks slides, rounds end and rebuild); nobody has watched it in a browser yet.

Five designs on a 24-row field (90 columns, a mid level's size), each a ball playing itself through a whole round:
- **A Pillars:** blocks spanning the field but for a gap at each wall; the whole field steps 1 column a beat.
- **B Serpent:** each block on one wall with its gap at the other, top and bottom by turns, so the way behind winds; the whole field steps.
- **C Locks:** Serpent whose blocks slide: two beats stepping, then every block slides across by its gap, so each gap shuts and opens at the other wall. A ball in the gap holds the slide up to 2 s, then is pushed out in front. A new move (vertical), not one of level_move.gd's four.
- **D Tall and short:** tall blocks (a gap at each wall) between short ones (wide gaps); each block steps alone, front to back 0.15 s apart.
- **E Crates:** two blocks stacked in each place, gaps at both walls and between them; top and bottom crates step half a beat apart.

My calls: the gaps are against the top and bottom walls, as assumed. Gap 1, 2 (default) or 3 rows; blocks 4, 6 (default) or 8 columns wide, 8 empty columns apart, 5 blocks then the boss; 1 column a beat, 1 s a beat (×1.5, ×2). Bricks are plain 1 × 2-row bricks of 3 HP, uncut and with no procs, so only the shapes and the movement show. A brick glows on its leading edge (left, or top or bottom for a slide) 0.4 s before it moves.

Questions:
1. Which designs go on, if any, and with what gap and block width?
2. Locks needs a new move kind (blocks sliding along the column). Worth it, or keep to steps toward the paddle?
