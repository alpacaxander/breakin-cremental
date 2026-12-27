---
id: 253
title: "Cannon look: Lens"
status: done
kind: explore
parent: 250
---

## Original ask
> Give me some new mockups including variations of what the cannon itself could look like.

(The rest of the ask, and what holds for every look, is in 250.)

## Intent
Mock up the Lens look for the Cannon, an object on the board that fires a Rail beam when it is hit or when the paddle is hit. 251 to 254 each make one look, at the same time.

## Done when
- A gallery round, `plan/mockups-ball/r/253-1-cannon-lens.html`, shows the Cannon in play in this look: idle, charging if it charges, firing and the beam landing. What it does, its trigger and its upgrades are written beside it.
- Its `M` line is in `plan/mockups-ball/index.html` and the gallery is published, as 250's Pointers say.
- Notes give the link, the calls made and the questions for the user.

## Decided
- Everything in 250's Decided.
- The concept, as proposed by the planner and approved: A square block on the field whose aim the ball sets: the beam leaves from the face opposite the one the ball hit, so the player aims it with the shot (with the Paddle trigger, it fires the way it last faced). Its look is in a square lens that turns to face its aim and a sight line that shows it.

## Your call
- Everything within the concept and 250's rules.

## Pointers
- `plan/250-cannon-on-the-board.md`: the shared brief and pointers.

## Feedback
- 2026-12-27: "For the black hole mockup, go back to the last time this game had a black hole and revive that design. Put the black hole mockups into one mockup for deciding the visual look. Do the same for cannon. Also include some new variations of 'cannon drone'." Closed; the looks go into one mockup (264 Black hole, 265 Cannon; Drone variations 266 to 268).

## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m253-1 (gallery round 253-1, `plan/mockups-ball/r/253-1-cannon-lens.html`, gallery version `1798411250-1248`; the round and its gallery line are in the working tree, not committed). Checked in headless Chrome with stills at several times in both triggers. Over one 42 s loop Hit fired 17 times (11 right, 3 down, 3 left) and Paddle 15 times.

My calls:
- **Body:** a 64-unit square, 4 columns by 2 rows (one brick row tall), painted into the pattern. It rides the advance, can't be broken, and the ball bounces off it with no damage. At the loss line it goes dark and drops out, costing the paddle nothing. That last part is written, not drawn: the loop restarts before the block gets there.
- **Aim:** one of four faces. A ball on the left face fires right, toward the boss. A ball on the top face fires down its columns, and the beam crosses both middle columns. A ball on the right face fires left, toward the paddle, and the beam stops at the loss line, never crossing the paddle.
- **Lens:** a slate frame around a dark well. Inside it a square lens frame, a core, a sight tick and a muzzle slot on the aim face, with two dim fins at its back. The whole lens rotates to its new face in 0.1 s, going diagonal mid-turn, and the struck face flashes sky.
- **Sight line:** the Guide's square dashes in dim sky (unlit) from the slot to a small bracket where the beam would stop, given its pierce. It lights while charging and hides while the beam shows.
- **Charge:** 0.12 s. The lens frame lights and grows, the core goes pale, and a ring closes on the muzzle. A second hit during the charge only re-aims it.
- **Firing and landing:** round 1's Rail, unchanged. The body kicks back 6 units away from the aim. Each brick it crosses flashes sky, and the end gets a ring, a pool of light and sparks. The numbers are also round 1's: 200% of the ball's damage per brick, Pierce 6, the boss takes the rest.
- **Triggers:** a toggle. With Hit, each ball hit turns it and fires. With Paddle, a ball hit only turns it, and every 3rd catch fires it the way it faces, counted on 3 pips on the block. Firing on every catch seemed too strong for a free beam.
- **Upgrades:** Cannon (1 key), Cannon Damage (+25%, 30 copies) and Pierce (+2, 5 copies), as in round 1. Hair Trigger (Hit, 1 copy): a proc's hit on the block fires it too. Relay (Paddle): 1 fewer catch to fire, 2 copies, down to every catch. Prism (gold): the two side faces fire too, at half damage. These are written beside the mockup, not shown.
- **Mockup numbers, not balance:** bricks 2 HP, so the ball chips them and the beam breaks them. The field moves a column every 2.2 s. The self-playing paddle aims at the block on 55% of catches.

Questions:
1. Should a ball coming back be able to fire the beam toward the paddle, or should the block only fire right and up/down (a hit on the right face turns it without firing)?
2. Should the block ride the advance and drop out at the loss line (as drawn), or sit still and let the field flow past it?
3. Paddle trigger: every 3rd catch, or every catch with a cooldown?
