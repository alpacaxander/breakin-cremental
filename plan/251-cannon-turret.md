---
id: 251
title: "Cannon look: Turret"
status: done
kind: explore
parent: 250
---

## Original ask
> Give me some new mockups including variations of what the cannon itself could look like.

(The rest of the ask, and what holds for every look, is in 250.)

## Intent
Mock up the Turret look for the Cannon, an object on the board that fires a Rail beam when it is hit or when the paddle is hit. 251 to 254 each make one look, at the same time.

## Done when
- A gallery round, `plan/mockups-ball/r/251-1-cannon-turret.html`, shows the Cannon in play in this look: idle, charging if it charges, firing and the beam landing. What it does, its trigger and its upgrades are written beside it.
- Its `M` line is in `plan/mockups-ball/index.html` and the gallery is published, as 250's Pointers say.
- Notes give the link, the calls made and the questions for the user.

## Decided
- Everything in 250's Decided.
- The concept, as proposed by the planner and approved: A 2 × 2 block painted into the pattern like an explosive brick, with a slate body and a sky barrel facing the boss. It rides the advance with the field and fires along its row through the bricks behind it. Its look is in the body's armour plates, the barrel's recoil and a charge light.

## Your call
- Everything within the concept and 250's rules.

## Pointers
- `plan/250-cannon-on-the-board.md`: the shared brief and pointers.

## Feedback
- 2026-12-27: "For the black hole mockup, go back to the last time this game had a black hole and revive that design. Put the black hole mockups into one mockup for deciding the visual look. Do the same for cannon. Also include some new variations of 'cannon drone'." Closed; the looks go into one mockup (264 Black hole, 265 Cannon; Drone variations 266 to 268).

## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m251-1 (gallery round 251-1, `plan/mockups-ball/r/251-1-cannon-turret.html`, gallery version `1798411285-b752`; the round and its gallery line are in the working tree, not committed). Checked in headless Chrome with stills at several times, each plate style and trigger.

My calls:
- Size and place: a 2 × 2 of grid squares (32 × 32 units), half a brick row across 2 columns, rolled into the pattern like an explosive brick (3% a painted brick with Cannon owned, after the explosive roll). It cannot be broken; the ball bounces off it. At the loss line it powers down (slate squares) and costs the paddle nothing.
- Firing: a 0.15 s wind-up (the charge light flares pale, the barrel draws back 3, a ring closes on the muzzle), then round 1's Rail along its row from the muzzle, an 8-unit recoil, and a 1.2 s reload shown by the charge light filling from the bottom. A trigger while it reloads does nothing. With Paddle, every ready Turret on screen fires, nearest first, 0.04 s apart.
- The beam keeps round 1's numbers (200% of the ball's damage a brick, Pierce 6, the boss taking every pierce left). It passes over other Turrets without setting them off, as a proc's hit sets off only explosive bricks and burns.
- Trigger: a toggle in the mockup (Hit, Paddle, Both). On the web I wrote Hit as the base (Cannon, 1 key) and Paddle as an upgrade (Linked, 2,500 coins). Other upgrades: Cannon Damage, Pierce, Reload (to 0.6 s), Emplacement (+1% a painted brick) and Broadside in gold (beams along the rows above and below).
- The look: three plate styles to pick from (A Quarters, B Hatch, C Wedge), a sky barrel that stays inside the square at rest, and the charge light at the breech. A stills grid draws each style idle, charging, firing and reloading at 4×.
- Mockup numbers, not balance: bricks of 2 HP (one beam hit breaks one), a Turret in about 4 of 10 brick groups, the field a column every 2.2 s.

Questions:
1. Which plate style: A Quarters, B Hatch or C Wedge?
2. Trigger: Hit as the base with Paddle bought later (Linked), both from the start, or one only?
3. Should the Turret be unbreakable and pass the loss line free, or break and pay as a brick (and cost the paddle as one)?
4. Should a beam set off the Turrets it crosses (a chain), or pass over them as now?
