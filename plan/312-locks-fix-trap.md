---
id: 312
title: Locks fix D: Trap doors that shut behind the ball
status: done
kind: explore
parent: 308
blocked_by: []
---

## Original ask
> Level 4 Locks also did not keep its intent durring implementation. The point is that doors slide closed to lock balls behind. Give me some mockups of some fixes for the design.

## Intent
*(assumed)* Concept D, Trap: a door slides shut behind the ball once it has passed through, locking it in the room ahead until the next unlock, on top of the close, move, open, move cycle. This bends 205's cycle (the ball triggers a door), so the page says how it fits the four beats.

## Done when
- The page in 308's shared brief, for this concept.

## Decided
- 308's Decided and shared brief.

## Your call
- What triggers a door (the ball passing a B column, or entering a room), how long it stays shut, and how it fits the cycle.

## Pointers
- 308's Pointers.

## Feedback

> Lock fixes, Use C, Airlock pattern.

(Not picked; C, Airlock, is built as 315.)

> Mark all outstanding needs input tickets / mockups as done.

## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m312-1 (`plan/mockups-ball/r/312-1-locks-trap.html`, gallery version `1798510079-442d`; the page and its `M` line in `plan/mockups-ball/index.html` are in the working tree, not committed). One live screen of Locks at level 4's place (24 rows, a cycle of 1.85 s, 2 columns a step: 1.08 columns a second), with a ball playing itself and a boss of 40 hits. Switches: rows 24, 28, 32, 36 (Arena Size 0 to 3), 48 and 64; density 25, 33, 42, 50 and 67%; Today (the built Locks below it, as 305 makes it: halves meeting in the middle, sliding over a beat); ¼× to 3×. The HUD counts time locked in (and its share of play) and traps; a locked ball is ringed in sky and its room lit.

My calls:
- **Layout at rest: today's.** A and B slabs 6 wide by turns; each wall's block is half the density of the height (6 squares a wall at 24 rows and 25%), so the open field looks as built.
- **The door seals by fanning.** Shut, column j (0 to 5, paddle side first) of a B slab moves j/5 of the way from its wall to the middle, so the six columns' halves overlap in steps and form a chevron (pointing at the boss) that runs wall to wall. That holds from about 17% density up, so it seals at every rank and every row count, with no bricks added (today's plug seals only at 50% and up). It bends 205's "halves meet in the middle, each half the lane": without it, nothing can trap at 25%.
- **The trigger:** an open door the ball has wholly passed through, moving toward the boss, slides shut behind it in 0.4 s (205's snap, steady). Each door it passes shuts in turn, so the ball is shut away from the paddle, not in one room only.
- **How long:** until the next OPEN beat. The cycle still runs close, move, open, move in four equal beats: CLOSE shuts every door (a trapped one stays shut) and OPEN opens them all, the trapped ones too. A trap set just after OPEN holds for about three beats; one set just before CLOSE, about two.
- Cycle doors slide in 0.4 s too; the field's steps slide steadily over their beat. A door half with the ball in its way holds, 2 s at most, then puts the ball out toward the paddle, as built.
- "Locked in" means no way through the field's empty squares from the ball to the paddle's side, rechecked every 0.1 s, so the cycle's own shut beats count too, and breaking out frees the ball.
- Bricks of 3 or 4 squares take 2 hits and smaller ones 1, as in 205-4, so a trapped ball can break out.

Checks (Node against the page's own engine, 3 runs of 300 s a setting): no two bricks overlap and none leaves the grid at any setting; every Trap door seals shut at all 30 settings, today's at 50% and up only. Share of play locked in, Trap against Today:
- 24 rows: 16, 30, 20, 25, 27% against 1, 2, 7, 15, 15% (25 to 67%).
- 36 rows: 36, 41, 41, 29, 37% against 1, 3, 7, 19, 20%.
- 64 rows: 51, 55, 56, 44, 41% against 1, 3, 3, 20, 18%.
- Traps fire about 0.3 a second. The trapped ball spends its time near the boss, so Trap won 111 of 112 rounds that ended and Today 58 of 85. Most escapes come from the ball bouncing back through a door in the 0.4 s before it closes, or breaking a 1-hit brick in the seal. I looked at three headless Chrome stills (open, mid-close, a locked ball with its room lit). Nobody has seen it in motion.

Questions:
1. Is a door that shuts behind the ball the right reading of "lock balls behind"? Or should a trap shut the door ahead as well, sealing the ball in one room?
2. A trapped ball is good for the player here (it farms the far bricks and the boss, away from the paddle). Is that the point, or should a locked ball be a cost?
3. Is the fanned (chevron) door acceptable as the shut shape, or must B's halves stay plain blocks meeting in the middle (then sealing needs A to C's thicker blocks)?
4. Should a trap hold until the next OPEN, as here, or for a fixed time (for example one beat)?
5. Should the trap door be faster than 0.4 s so fewer balls slip back out?
