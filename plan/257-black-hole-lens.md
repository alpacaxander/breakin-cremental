---
id: 257
title: "Black hole look: Lens"
status: done
kind: explore
parent: 255
---

## Original ask
> For black hole, Give a few different mockups on what the black could actually look like.

## Intent
Mock up the Lens look for the Black hole. 256 to 259 each make one look, at the same time.

## Done when
- A gallery round, `plan/mockups-ball/r/257-1-black-hole-lens.html`, shows the hole in play in this look: opening, pulling and feeding, and collapsing. Its behaviour is written beside it.
- Its `M` line is in `plan/mockups-ball/index.html` and the gallery is published, as 255's Pointers say.
- Notes give the link, the calls made and the questions for the user.

## Decided
- Everything in 255's Decided.
- The concept, as proposed by the planner and approved: A small black core with a thin lit sky ring, around which the field bends: the grid, bricks and balls near it are drawn pulled and warped toward it, more the nearer they are.

## Your call
- Everything within the concept and 255's rules.

## Pointers
- `plan/255-black-hole-looks.md`: the shared brief and pointers.

## Feedback
- 2026-12-27: "For the black hole mockup, go back to the last time this game had a black hole and revive that design. Put the black hole mockups into one mockup for deciding the visual look. Do the same for cannon. Also include some new variations of 'cannon drone'." Closed; the looks go into one mockup (264 Black hole, 265 Cannon; Drone variations 266 to 268).

## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m257-1 (gallery round 257-1, `plan/mockups-ball/r/257-1-black-hole-lens.html`, gallery version `1798411270-fd2c`). The round file and its gallery line are in the working tree, not committed. I checked headless Chrome stills of opening, feeding, Swallow, Maxed with several holes, and a frame 0.06 to 0.5 s after a collapse. There were no errors.

Calls made:
- **Behaviour:** round 1's, unchanged. Round 1's Trigger, Pull, Balls and Build toggles are kept, plus two new ones: Warp (Strong, or Soft at half the pull) and Grid.
- **The hole:** a black square core of 12 units (base fill on the glow too, so it eats the bloom) in a thin 1.5-unit sky ring 4 units out. Each brick it swallows adds 1.5 units to the core, up to 24. The ring turns slowly. Round 1's dim squares falling in are dropped, because the bend does that job.
- **The bend:** everything within 2.2× its reach is drawn pulled toward the core (half the distance at the core, falling off with the square of the distance) and twisted a little the way it turns. Distance is square (the larger of across and down), so the bend and the ripple are squares, like a reach. It bends the grid, the dust, the walls, the loss line, the bricks and their holes, the pieces, the balls and the paddle. The HUD's mass meter does not bend. Only the drawing bends: collision is where things really are.
- **Opening:** the pull overshoots and settles over 0.3 s as the ring closes in from the reach. **Pulse:** the pull throbs 25% deeper and the ring flashes. **Feeding:** the core grows and the reach widens, so the bend widens with it. **Collapse:** over the last 0.6 s the pull deepens to nearly twice and twists, and the ring tightens and spins up. Then the core shuts in 0.12 s and a square ripple (14 units, 0.6 s) runs out through the field with round 1's blast.
- **Grid:** the game draws no grid lines today, so the default is Near: the square lines light up only where they bend, and the rest of the field looks as it does now. All draws them faint everywhere.
- **In the game** this would be one screen-space distortion shader over the field, run before the bloom, not per-shape warping.

Questions:
1. Grid: Near (lines appear only where the field bends), All (a faint grid always), or Hide (only the bricks, dust and balls show the bend)?
2. Is the Strong warp right, or Soft?
3. Should the walls, the loss line and the paddle bend too, or should the bend stay on the bricks, pieces and balls?
4. Round 1's questions still stand: Trigger (Mass or Dark brick), Pull (Grind or Swallow), whether holes bend the balls' paths, and whether it is a fifth key node.
