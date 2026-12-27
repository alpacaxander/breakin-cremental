---
id: 252
title: "Cannon look: Drone"
status: done
kind: explore
parent: 250
---

## Original ask
> Give me some new mockups including variations of what the cannon itself could look like.

(The rest of the ask, and what holds for every look, is in 250.)

## Intent
Mock up the Drone look for the Cannon, an object on the board that fires a Rail beam when it is hit or when the paddle is hit. 251 to 254 each make one look, at the same time.

## Done when
- A gallery round, `plan/mockups-ball/r/252-1-cannon-drone.html`, shows the Cannon in play in this look: idle, charging if it charges, firing and the beam landing. What it does, its trigger and its upgrades are written beside it.
- Its `M` line is in `plan/mockups-ball/index.html` and the gallery is published, as 250's Pointers say.
- Notes give the link, the calls made and the questions for the user.

## Decided
- Everything in 250's Decided.
- The concept, as proposed by the planner and approved: A small square that hovers in the open space between the paddle and the field, apart from the grid. It drifts up and down on its own, follows the ball, and fires right along its row. Its look is in its thrusters, its hover bob and its turning to aim.

## Your call
- Everything within the concept and 250's rules.

## Pointers
- `plan/250-cannon-on-the-board.md`: the shared brief and pointers.

## Feedback
- 2026-12-27: "For the black hole mockup, go back to the last time this game had a black hole and revive that design. Put the black hole mockups into one mockup for deciding the visual look. Do the same for cannon. Also include some new variations of 'cannon drone'." Closed; the looks go into one mockup (264 Black hole, 265 Cannon; Drone variations 266 to 268).

## Notes
Mockup: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m252-1 (gallery round 252-1, `plan/mockups-ball/r/252-1-cannon-drone.html`, gallery version `1798411172-ad42`; the round and its gallery line are in the working tree, not committed). Checked in headless Chrome with stills of the charge, the beam and the close-up, both triggers.

My calls:
- The drone hovers at x 62, between the paddle's face (30) and the loss line (96), so the advancing field never reaches it. An 18-unit slate square (the paddle's slate) with a dark inset, a sky core (lit when ready, dim while it cools, swelling as it charges), a slate nose with a sky tip, two lift pods under it and one behind, and three cooldown pips on its top edge.
- Motion: a slow drift of its own over the field's height, pulled 80% toward the ball's height on a spring, up to 260 units/s, with a 3-unit hover bob. It leans its nose toward the ball (up to about 25°), and as it charges it snaps level onto the centre of its brick row, so the beam always runs down one row.
- Trigger: a toggle, Hit or Paddle. **Hit**: the ball passes through it (no bounce, so it never acts as a second paddle), jolting it, and it charges and fires; then it cools 1 s (pips relight) and lets the ball through with no shot. In the mockup that's a shot about every 3 s. **Paddle**: each catch sends a sky pulse from the paddle to it and it fires on its own row; no cooldown, about one shot every 2 s.
- Firing: a 0.16 s charge (core swells, four sparks close on the nose), then round 1's Rail from its nose, a 7-unit kick back with the rear thruster flaring, and round 1's muzzle and landing. Beam numbers unchanged: 200% of the ball's damage a brick, Pierce 6, the boss takes the rest.
- Upgrades: Cannon (1 key), Cannon Damage (+25%, 30), Pierce (+2, 5), Thrusters (+20% follow, 4), Recharge for Hit (-0.15 s cooldown, 4, to 0.4 s), Lock-on for Paddle (slides to the ball's row as it charges, 1), Wingman in gold (a second drone two rows off, firing with it; written, not shown).
- Mockup numbers, not balance: bricks 2 HP so the ball leaves holes and the beam breaks them outright.

Questions:
1. Is the drone too small to read at play scale (18 units, the ball is 12)? Bigger, or a brighter body?
2. Hit or Paddle as its trigger (or both at once)?
3. Should the ball pass through it (as built) or bounce off it?
