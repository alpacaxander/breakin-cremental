---
id: 310
title: Locks fix B: Doors wall to wall
status: done
kind: explore
parent: 308
blocked_by: []
---

## Original ask
> Level 4 Locks also did not keep its intent durring implementation. The point is that doors slide closed to lock balls behind. Give me some mockups of some fixes for the design.

## Intent
*(assumed)* Concept B, Doors: a B door slides from both walls and meets in the middle, so a shut B column runs wall to wall whatever the density; A columns are fixed posts. Density thickens the posts or narrows the rooms, and a shut lock always seals.

## Done when
- The page in 308's shared brief, for this concept.

## Decided
- 308's Decided and shared brief.

## Your call
- How the doors and posts look and how each rank packs; whether A keeps its 25% blocks or becomes posts.

## Pointers
- 308's Pointers.

## Feedback

> Lock fixes, Use C, Airlock pattern.

(Not picked; C, Airlock, is built as 315.)

> Mark all outstanding needs input tickets / mockups as done.

## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m310-1 (`plan/mockups-ball/r/310-1-locks-doors.html`, gallery version `1798510380-ef5c`; the page and its `M` line in `index.html` are in the working tree, not committed). One live screen of Locks at level 4's place: 24 rows (90 × 24, zoom 0.79), 1.083 columns a second (2 columns a step, a beat 0.92 s, four equal beats CLOSE MOVE OPEN MOVE), the pattern from column 24 to 115 in 6-wide slabs, A and B by turns (15 slabs, 7 B), the boss past the moat (36 hits), a ball playing itself. Switches: Brick Density 25, 33, 42, 50 and 67%; rows 24, 28, 32, 36 (Arena Size 0 to 3), 48 and 64; door slide 0.4 s or a beat; Today, which draws the built Locks beside it at the same settings. A ball locked in is ringed in gold and its room tinted, and the HUD counts the time locked in, its share of the round and how many times.

The concept: pocket doors.
- A slabs are fixed posts: a block at each wall, as today (density's share, half each), 4-square bricks from the wall in.
- Each half of a B slab is a door half the height long. Open, only its post's share shows; the rest stands in the wall (a lighter slot in the wall strip marks the B slabs). Closing, both halves slide out of their walls and meet in the middle, so a shut B slab runs wall to wall at every density and size, and each A lane between two shut B slabs is a sealed room. A ball gets out only by breaking a way through a door, or when they open.
- Doors slide steadily (one speed, no easing): 0.4 s by default (205's snap time, from the owner's round 3 answer), or a whole beat as the built level slides. Field steps slide over a beat, as 305 has them. A door with a ball in its way holds, 2 s at most, then puts the ball out toward the paddle, as today; a field step pushes the ball ahead.

Numbers at 24 rows (squares; a column is 48): posts 6, 8, 10, 12 and 16 at each wall (25, 33, 42, 50 and 67%), the lane 36, 32, 28, 24 and 16; a door half 24 long, sliding 18, 16, 14, 12 and 8. Fill as laid (open) is the density asked; shut adds the lane on the B slabs, so over the cycle it averages about 44, 50, 56, 63 and 75%. More rows keep the shares (a door half is always half the height).

Checks: Node against a stubbed canvas, 900 s a setting with random launches (rounds won/lost in brackets). Share of play locked in, doors (0.4 s) against Today:
- 24 rows: 21% (8/0) vs 1% (6/2) at 25%; 21% vs 0% at 33%; 18% vs 1% at 42%; 17% vs 10% at 50%; 6% (1/6) vs 8% at 67%.
- 36 rows: 24, 19, 22, 18 and 11% vs 0, 1, 0, 12 and 11%. 64 rows: 27, 20, 18, 20 and 19% vs 1, 1, 1, 8 and 14%.
- A lock-in lasts about 1.4 s (the shut stretch, a beat and a half less the slide); with the door sliding over a whole beat it is 0.95 s and the share halves (10 to 11% at 24 rows).
- Today seals nothing below 50%, as 304 found; from 50% its plugs cover the A lane and it locks 8 to 14%, in shorter spells (0.9 s).
- I looked at headless Chrome stills mid-round (open and shut, Today on). Nobody has seen it in motion.

My calls:
- **Doors stand in the walls when open** (pocket doors). Bricks can't shrink, so a door that runs wall to wall shut must keep its length somewhere open; off the field is the only place that leaves the lane open. A brick wholly in the wall can't be hit or drawn. For the build, that means bodies that stand partly outside the grid's rows (or doors made and unmade as they slide), which Board does not do today.
- **A keeps its blocks as posts**, the same as B's open stubs, so open the lane runs straight to the boss as in 205-4 and A and B look alike but for the wall slots.
- **Density thickens the posts** (the built rule, Decided "density narrows the lane that locks"); the slabs stay 6 wide. The rooms don't narrow.
- **0.4 s door slide by default**, against the built half cycle: a door taking the whole beat seals for only a beat and traps half as long.

Questions:
1. Do pocket doors (hidden in the walls when open) read right, or should the door's stored length show somehow (for example dimmed in the wall strip)?
2. Door slide 0.4 s or a whole beat?
3. At 67% the lane is only 16 squares and the ball rarely gets in (6% locked, mostly lost). Is that the density's cost, or should the top rank widen the rooms instead?
4. Should a door bring its broken bricks' holes with it (as here, so a broken door leaks for good), or should a door that loses bricks still seal?
