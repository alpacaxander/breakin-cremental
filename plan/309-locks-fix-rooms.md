---
id: 309
title: Locks fix A: Rooms, 205's proportions kept at every density
status: done
kind: explore
parent: 308
blocked_by: []
---

## Original ask
> Level 4 Locks also did not keep its intent durring implementation. The point is that doors slide closed to lock balls behind. Give me some mockups of some fixes for the design.

## Intent
*(assumed)* Concept A, Rooms: the pick's 25/50/25 kept at every density rank, so a shut B slab always meets A's blocks and seals the lane into rooms. Density packs by other means (more B slabs, so shorter rooms; or thicker slabs) instead of thinning the wall blocks.

## Done when
- The page in 308's shared brief, for this concept.

## Decided
- 308's Decided and shared brief.

## Your call
- How each rank packs without thinning the wall blocks, and how rooms scale with Arena Size.

## Pointers
- 308's Pointers.

## Feedback

> Lock fixes, Use C, Airlock pattern.

(Not picked; C, Airlock, is built as 315.)

> Mark all outstanding needs input tickets / mockups as done.

## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m309-1 (`plan/mockups-ball/r/309-1-locks-rooms.html`, gallery version `1798510454-5829`; the page and the gallery's `M` line are in the working tree, not committed). One live screen at level 4's place (24 rows, 90 × 24, a lock and a 2-column step every 1.85 s, so four beats of 0.92 s; boss at column 120, 30 hits), with switches for density (25 to 67%), rows (24, 28, 32, 36, 48, 64), Today (the built Locks beside it, as committed: blocks of half the density, 6 wide, the lock jumping, the step sliding in 0.12 s), B slabs marked and time (¼× to 10×). A ball locked in (no way back to the paddle's side over the squares the bricks stand on) is outlined in sky and the room it is in tinted; the HUD counts the round's time locked in, and the line under each screen the share over every round since the last change.

My calls:
- **Every wall block is a quarter of the height** at 25 to 50%, in A and B alike, so a shut B (its halves each crossing half the lane, 12 squares at 24 rows) covers exactly A's lane: each A between two B slabs is a sealed room.
- **Below 50%, density opens gaps instead of thinning the blocks.** B every other slot, A slabs and gaps by turns between them: B A B, a gap, B A B, a gap... The gap is 3 slab widths × (50 / density − 1): 18, 9 and 4 columns at 24 rows for 25, 33 and 42%. Shut, a gap and the B pockets beside it (the strips the B halves leave at the walls) are a sealed room too, bounded by the A blocks beyond. Open, the lane is 50% straight to the boss. Laid (only whole slabs to the pattern's end, 115): 29.3, 32.6, 39.1, 48.9 and 65.2% at 24 rows, 29.8, 33.1, 39.7, 49.6 and 66.6% at 64 (25% lays 29: the gaps are long, and the run ends on a unit).
- **50% is the pick:** B A B A... with no gaps (B first, so the front A is a room too).
- **67% thickens every block to a third** (16 squares at 24 rows), the lane a third, the B halves each crossing a sixth: a shut B still overlaps A's blocks, so it seals. This is the one rank that leaves 25 / 50 / 25, as nothing else gets past 50% (a slab column is half bricks however the slabs are spaced). I tried thickening only the B blocks (5/12 each, an 8-square lane at B): the ball rarely got in, and the 24-row screen lost every round.
- **Arena Size scales the slabs with the rows:** a quarter of the rows wide (6 at 24, 9 at 36, 16 at 64), and the gaps with them, so a room keeps its shape and the count of rooms (5 to 7) stays the same at every size. This bends 205's "slabs 6 columns wide", read as 6 at level 4's 24 rows; the build keeps 6 at every size.
- **Motion:** the doors slide steadily, at one speed, in 0.4 s (205's snap time); the field's steps slide over half a cycle (0.92 s), as 305 makes them. A lock with the ball in its way waits up to 2 s, then puts the ball out toward the paddle. A ball squeezed between two moving bodies goes out toward the paddle too. The bot gets a minimum angle both ways (|vy| at least a fifth of its speed); without it it settled into a flat line off the paddle's middle.

Checks: Node against a stubbed canvas, 900 s a screen at 24, 36 and 64 rows, every density, both layouts. Time locked in, Rooms against Today: at 25, 33 and 42% Rooms 15 to 34%, Today 0 to 2% (its shut plugs leave strips onto the A lanes); at 50 and 67% both 23 to 36% (both seal). Rooms won every round but at 36 rows and 50% (1 won, 4 lost in that sample; the ball spends rounds locked behind the front). Headless Chrome stills: a shut field with the ball locked in its gap room, the room tinted. Nobody has seen it in motion.

Questions:
1. Do Rooms trap the ball the way Locks should, judged by the locked count against Today?
2. Is opening gaps (B A B, a gap) the right way for low density to pack, or should 25 to 42% be one of the other concepts' answers?
3. 67%: thicker blocks everywhere (the lane a third, as here), or something else past 50%?
4. Should the slabs grow with Arena Size (a quarter of the rows, so rooms keep their shape), or stay 6 wide as built, making taller, narrower rooms?
