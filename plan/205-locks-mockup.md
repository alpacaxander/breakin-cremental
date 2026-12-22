---
id: 205
title: Mockups of Locks: bricks close the middle, the field moves, they open, it moves
status: done
kind: explore
parent: 202
---

## Original ask
> 5. Maybe 'Locks' would be a better name but lets shift this design to something that closes by moving bricks into the middle then move then unlock then move etc. Some designs.

The idea it answers, as the planner pitched it ("Corridor"):

> **Corridor.** Thick bricks against the top and bottom walls, with an open lane down the middle straight to the boss. The top and bottom halves step in turns.

## Intent
Corridor becomes Locks. Its movement cycle is: bricks move into the middle and close it, the field moves, the bricks unlock (open the middle), the field moves, and round again. Several designs of it.

## Done when
- A round in the gallery (`plan/mockups-ball/r/205-1-*.html`, linked from `plan/mockups-ball/index.html`) shows several designs of Locks, each moving through its whole movement cycle.

## Decided
- Named Locks.
- The cycle: close (bricks move into the middle), move, unlock, move, repeat.
- Slabs, 6 columns wide.
- A snap takes 0.4 s.
- Four equal beats.
- Brick Density narrows the corridor (the lane that locks and unlocks), so the blocks take more of each column.
- Arena Size scales everything with the arena, so the density stays the same.

## Your call
- What closes the middle (the top and bottom bricks, or others), how far, and how long each beat lasts.
- Whether the open middle is still a lane straight to the boss, as Corridor had.

## Pointers
- See 202's Pointers.

## Feedback
- Round 1: "The layout I was thinking was more like column alternating between: A (25% blocks -> 50% empty -> 25% blocks) and B (Same but these column snapps closed on lock and back open on unlock)" Round 2 (`r/205-2-*.html`): some designs of that layout: columns alternate between A, a column with blocks on its top 25% and bottom 25% and the middle 50% empty, which never closes, and B, the same column, which snaps closed on lock and back open on unlock. The cycle (close, move, open, move) stands. Round 1's four questions left unanswered.
- Round 2: "Slabs look good but the columns should be thicker." Round 3 (`r/205-3-*.html`): E Slabs with thicker columns than round 2's 3. Round 2's four questions left unanswered.
- Round 3, the user's answers: "1. 6 columns. 3. Snap should be 0.4s 4. Equal is good." Question 2 (B looking different from A at rest) left unanswered. And, for all six concepts: "I need versions of all of these which handle the increased arena size and density changes from upgrades." Round 4 (`r/205-4-*.html`): the pick, at each Arena Size copy (0 to 3, +4 rows each) and each Brick Density rank (0 to 2), as levels.md "Arena size" describes them for the three levels today. How this level grows and packs is the implementer's call.

- Round 4, the user: "These questions are kind of hard to answer. I would say that reducing the size of the corridor (which gets locked / unlocked) makes the arena more dense and increasing the size of the arean should scale everything to keep the density. Does this make sense?" The planner confirmed the reading below. Whether B looks different from A at rest is left to the build.


## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m205-1 (`plan/mockups-ball/r/205-1-locks.html`, gallery version `1797967918-bd62`; `index.html` lists it). Both left in the tree, not committed. It has five designs on a 16-row field (60 × 32 squares, level 2's zoom). Each runs live with a boss and a ball playing itself. A beat strip in the HUD (CLOSE MOVE OPEN MOVE) lights the beat the cycle is on.
- A Jaws: 2-wide blocks from both walls. Each half moves half the lane to meet the other, all at once.
- B Canal: fixed banks one brick deep run along both walls, with 1-wide gates every 6 columns. The gates close front to back and open back to front, at most 0.15 s apart. Shut, the lane is a row of chambers, and the ball stays trapped in one until it breaks out or the gates open.
- C Zipper: teeth from the top and bottom by turns, each crossing the whole lane past the other. Shut, the middle is a solid band with pockets at the walls.
- D Bolts: a fixed stop on one wall and a bolt on the other that crosses the whole lane into it. The sides swap from lock to lock, and every other bolt moves 0.1 s later. At rest it looks like A; only the motion (or Movers: Marked) tells them apart.
- E Tumblers: pins of 1 to 3 bricks every other column, at both walls. Open, the lane's edges are ragged; shut, every pin meets one middle line, rippling front to back 0.03 s apart.

My calls:
- In every design the top and bottom bricks close the middle. B adds fixed banks and D adds fixed stops.
- The open lane is 4 rows (8 squares) tall and runs straight to the boss by default. Winding steps its middle a brick up and down from lock to lock.
- Shut closes the lane fully. "A ball's gap short" stops every lock a square short of shutting: that leaves a gap of 2 squares in A, B and E and 1 square in D. C's teeth still overlap, so the option changes little there.
- A cycle is four equal beats: the locks close at the start, the field moves on the second beat, the locks open on the third and the field moves on the fourth.
- The default beat is 1 s with 2 columns a move, which keeps the guideline's column a second. 0.5 s with 1 column and 2 s with 4 columns are offered too.
- A lock with the ball in its way waits up to 2 s, then carries the ball toward the paddle, as the advance does. The field's moves carry the ball at once.
- The slide takes 0.12 s, as today, or 0.4 s. The warning glow sits on the face a lock leads with (its bottom face when it closes downward).
- Fill is about 25%, and about 33% in B with its banks. Bricks take 2 hits and the boss 36, so some rounds clear and some are lost.

Checks: I ran it in Node against a stubbed canvas, 240 s a design over three settings. No two bricks overlap, none leaves the grid, every design's locks move, and both wins and losses happen. I also looked at one headless Chrome still at 0:00. Nobody has seen it in motion yet.

Questions:
1. Which designs, if any, should go on? Should any be mixed (for example B's banks with E's pins)?
2. Should the open lane run straight to the boss, or wind?
3. Should the locks shut fully, or stop a ball's gap short so the ball can still slip through?
4. Is four equal beats the right rhythm, or should the closed (or open) stretch last longer?

Round 2: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m205-2 (`plan/mockups-ball/r/205-2-locks.html`, gallery version `1797969543-bc15`; `index.html` lists it). Both left in the tree, not committed. It runs round 1's engine on the same 16-row field (60 × 32 squares). The columns alternate A and B. A has 2 bricks on its top 25% and 2 on its bottom 25%, with the middle 50% empty, and never moves. B is the same, but its two halves snap together on lock: each moves 8 squares, so together they fill the middle 50% and leave the walls open. On unlock they snap back. The cycle is close, move, open, move, four equal beats. Five designs:
- A Weave: A and B 1 column wide, side by side. Open, the middle is a straight corridor between two solid bands. Shut, every other column plugs it.
- B Rooms: A and B 1 wide, 2 empty columns apart. Shut, A blocks the walls and B blocks the middle, so the field becomes sealed rooms and the ball stays in its room until it breaks out or the locks open.
- C Ripple: A and B 1 wide, 1 apart. The B columns shut front to back, 0.05 s apart, and open back to front.
- D Gates: B 3 wide between 1-wide A posts, 2 empty columns apart.
- E Slabs: A and B 3 wide, side by side.

My calls:
- B's halves meet in the middle, not at a wall: it is the only way 25% + 25% of bricks can fill the middle 50%.
- The snap is 0.05, 0.12 (the default) or 0.4 s. The field's slide stays 0.12 s.
- The beat is 0.5, 1 or 2 s, as in round 1. Bricks take 2 hits and the boss 36.
- Round 1's winding lane and "a ball's gap short" options are dropped, because the layout now fixes the lane. "B columns: Marked" puts a dot on the B bricks.
- A lock with the ball in its way waits up to 2 s, then pushes the ball toward the paddle, as in round 1.

Checks: Node against a stubbed canvas, 240 s a design. No two bricks overlap, none leaves the grid, and every lock moves. All five designs won 3 rounds and lost none: the open corridor leads straight to the boss. Nobody has seen it in motion.

Questions:
1. Which designs, if any, should go on, and at what widths and spacing?
2. Should B look different from A when at rest, or should only the motion tell them apart?
3. Is 0.05 s a snap, or should it be faster still (instant)?
4. Round 1's question 4 again: four equal beats, or should the shut (or open) stretch last longer?

Round 3: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m205-3 (`plan/mockups-ball/r/205-3-slabs.html`, gallery version `1797971014-9b8e`; `index.html` lists it). Both left in the tree, not committed. It is round 2's E Slabs (A and B side by side, the same engine, field, cycle and controls) at four widths:
- A Slabs 4: A and B 4 columns wide; shut, five 4-wide plugs.
- B Slabs 5: 5 wide; four plugs.
- C Slabs 6: 6 wide; three plugs.
- D Slabs 8: 8 wide; two plugs.

My calls:
- A and B are the same width in each design, as in round 2's E. Only whole slabs are laid between the pattern's front and back columns, so wider slabs mean fewer plugs.
- A slab is still made of 1 × 2 bricks, so a thick slab is more bricks, not bigger ones.

Checks: Node against a stubbed canvas, 240 s a design. No two bricks overlap, none leaves the grid, and every lock moves. All four won 3 rounds and lost none. Nobody has seen it in motion.

Questions:
1. Which width, if any, should go on?
2. Round 2's questions 2 to 4 still stand: should B look different from A at rest; is 0.05 s a snap or should it be instant; four equal beats, or a longer shut (or open) stretch?

Round 4: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m205-4 (`plan/mockups-ball/r/205-4-slabs-sizes.html`, gallery version `1797973968-4c30`; `index.html` lists it). Both left in the tree, not committed. It is round 3's C Slabs 6 (A and B 6 columns wide, side by side), with the 0.4 s snap and four equal beats fixed, as twelve live screens: a row for each Arena Size copy (16, 20, 24 and 28 rows) and a column for each Brick Density rank (0 to 2). The snap control is gone; the beat, B columns marked and time controls stay.

My calls:
- Arena Size keeps the A and B layout in shares of the column: each wall's block stays 25% and the lane 50%, so a bigger arena has thicker blocks and a taller lane, not more of them. A block is 4-square bricks from the wall in, with the 1 to 3 squares left over as one smaller brick at its inner face (20 and 28 rows leave 2 squares). The pattern's front keeps its column and its back moves out by the 15 columns a copy adds, so it lays 3, 5, 6 and 7 plugs; the boss comes in as far past it, with the same 36 HP and as wide as the field has rows.
- Brick Density can't follow the guideline's 25% to 35% to 50%, because Slabs already fill 50% with no gaps to pack. Instead each rank thickens the blocks, from 25% of the column at each wall to 30% and 35%, so the lane narrows from 50% to 40% and 30% and the fill goes from 50% to about 60% and 70%. B's halves still meet in the middle, each crossing half the lane, so they move less at higher density. Rounded to whole squares, at 16 rows the blocks are 8, 10 and 11 squares and the lane 16, 12 and 10.
- A brick of 3 or 4 squares takes 2 hits and one of 1 or 2 squares takes 1.

Checks: Node against a stubbed canvas, 240 s a screen. No two bricks overlap, none leaves the grid, and every lock moves. 19 rounds won and 7 lost in all; Arena Size 1 lost every round in this sample, the others mostly won. I also looked at one headless Chrome still at 0:00. Nobody has seen it in motion.

Questions:
1. Should a bigger arena keep the 25/50/25 shares (thicker blocks, taller lane, as here), or keep the blocks 2 bricks deep and give all the new rows to the lane?
2. Is thickening the blocks the right meaning for Brick Density here, or should density add something else (for example a fixed brick in the lane's middle in A columns, or narrower slabs with more plugs)?
3. Round 2's question 2 still stands: should B look different from A at rest?
