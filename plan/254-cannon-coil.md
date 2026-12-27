---
id: 254
title: "Cannon look: Coil"
status: done
kind: explore
parent: 250
---

## Original ask
> Give me some new mockups including variations of what the cannon itself could look like.

(The rest of the ask, and what holds for every look, is in 250.)

## Intent
Mock up the Coil look for the Cannon, an object on the board that fires a Rail beam when it is hit or when the paddle is hit. 251 to 254 each make one look, at the same time.

## Done when
- A gallery round, `plan/mockups-ball/r/254-1-cannon-coil.html`, shows the Cannon in play in this look: idle, charging if it charges, firing and the beam landing. What it does, its trigger and its upgrades are written beside it.
- Its `M` line is in `plan/mockups-ball/index.html` and the gallery is published, as 250's Pointers say.
- Notes give the link, the calls made and the questions for the user.

## Decided
- Everything in 250's Decided.
- The concept, as proposed by the planner and approved: A tall 1 × 4 column of stacked segments, like a capacitor, standing on the field. A trigger lights a segment, and when all four are lit it fires from its middle. Its look is in the segments filling, arcs between them and the column draining as it fires.

## Your call
- Everything within the concept and 250's rules.

## Pointers
- `plan/250-cannon-on-the-board.md`: the shared brief and pointers.

## Feedback
- 2026-12-27: "For the black hole mockup, go back to the last time this game had a black hole and revive that design. Put the black hole mockups into one mockup for deciding the visual look. Do the same for cannon. Also include some new variations of 'cannon drone'." Closed; the looks go into one mockup (264 Black hole, 265 Cannon; Drone variations 266 to 268).

## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m254-1 (gallery round 254-1, `plan/mockups-ball/r/254-1-cannon-coil.html`, gallery version `1798411197-d2af`; the round and its gallery line are in the working tree, not committed). Checked in headless Chrome: stills of play, a firing frame and the close-up strip, and fire counts over 60 s for each trigger.

My calls:
- **The object:** 1 column by 4 rows (two bricks stacked, 16 × 128): slate caps at each end, four segments 12 × 26 outlined in dim sky, and a slate port on its right side at the middle. Unbreakable and solid: the ball bounces off it, paying nothing.
- **Where it stands:** in the field, riding the advance. At the loss line it sinks (0.35 s), lands again near the back (0.3 s) with its charge kept, and crushes the bricks under it.
- **Triggers:** a toggle in the mockup, Hit, Paddle or Both. Each trigger lights one segment, bottom up. With Paddle a sky square flies from the catch to the Coil (0.15 s) to show the link. It fires 0.12 s after the fourth lights. Triggers that come while it drains are lost.
- **Look:** a lit segment fills from below in 0.12 s with a flash and a ring. Stepped arcs on the column's sides jump between lit neighbours, redrawn every 0.05 s, and a short feeler reaches for the next segment. Full, arcs run the whole column on both sides. Firing, it kicks back 4 units, the ends drain first and the middle last, each toward the port, a bright core line runs into the port, and round 1's Rail leaves it.
- **Shot:** round 1's numbers unchanged (200% of the ball's damage a brick, Pierce 6, the boss takes the rest).
- **Upgrades:** Cannon (1 key), Cannon Damage (+25%, 30), Pierce (+2, 5), Winding (+20% a trigger lights two segments, 5 copies; written, not shown), and Spread in gold: a beam from each segment, ends first, four in all (a toggle).
- Mockup numbers, not balance: plain bricks 1 HP, a column every 2.2 s, and the autoplay sends the ball at the Coil 60% of the time. Even so, Hit fires about every 10 s and Paddle every 5 s.

Questions:
1. Does the Coil read well at play size? It is small among the bricks (16 wide), and the strip shows it close up. Should it be 2 columns wide?
2. Should it ride the field and land again at the back, or stand still somewhere?
3. Hit, Paddle, or both at once? Hit alone is slow, because the ball must dig down to the Coil.
4. Is Spread (a beam a segment) the right gold upgrade for this look?
