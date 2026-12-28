---
id: 268
title: "Cannon drone variation: Gunship"
status: done
kind: explore
parent: 250
---

## Original ask
> For the black hole mockup, go back to the last time this game had a black hole and revive that design. Put the black hole mockups into one mockup for deciding the visual look.
>
> Do the same for cannon. Also include some new variations of 'cannon drone'.

## Intent
One new variation of the Cannon's Drone look (252) for 265's look switch. 266, 267 and 268 each make one, at the same time.

## Done when
- The variation is in the file 265's Notes give this ticket, named "Gunship", and shows in 265's look switch, playing the revived Cannon.
- Notes say its idea and how it differs from 252's Drone.
- The file is in the gallery: publish only that file (re-read the live version just before), and add nothing to the page or `index.html`.

## Decided
- A variation of the Drone (Original ask).
- The behaviour is 265's revived Cannon.
- Squares never circles, flat shapes, glow from bloom only (black is the base fill that eats the glow), white for the ball and its trail alone, sky (`00cdf9`) for the player's things (CLAUDE.md "Rendering", `docs/palette.md`).

## Your call
- Starting concept *(assumed, the planner's; change it if a better Drone idea comes up)*: a bigger, slower drone with a separate turret on its belly that tracks the bricks, its thrusters and recoil heavier.

## Pointers
- `plan/252-cannon-drone.md` and `plan/mockups-ball/r/252-1-cannon-drone.html`: the Drone.
- `plan/265-cannon-one-mockup.md` Notes: the file this ticket writes and its format.

## Feedback
- Approved: asked for directly.

- "The breach design with the shot as a rail and the movement of bobbing as described." (the full design went to 279)

## Notes
Mockup: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m265-1, look **Gunship** (or `r/265-1-cannon-one.html?look=gunship`). File `plan/mockups-ball/r/265-1-drone-gunship.js` (in the working tree, not committed; gallery version `1798416382-5a06`, that file alone). I checked it in headless Chrome: stills in play with Shots and Rail, and the close-up strip at the moment it fires.

**Idea:** the planner's concept, kept. A heavy gunship in place of a light drone. A 34-unit slate hull floats on two lift fans and a rear thruster, and a chin turret hangs under its nose on a pylon. The hull bobs slowly, but the turret is gimballed and holds its row, so the pylon stretches and shrinks between them. The turret's barrel follows the ball's height on a slow servo (up to about 30°) and snaps level as it fires. A shot slams the barrel 6 units into the turret and shoves the whole ship back and nose up, settling with a heavy wobble while the rear thruster flares and the fans surge. Its five ammo cells along the hull are the hits left: each shot darkens one and throws its spent casing up off the hull.

**How it differs from 252's Drone:** twice the size (box 44 × 44 against 22 × 22). The Drone turns its whole body toward the ball, but the Gunship's hull stays level and only the turret turns. The Drone's gun is its body; the Gunship splits hull and gun, joined by the pylon. Its bob is slower (2 units at 1.7 rad/s, not 3 at 2.6), and its recoil is a damped spring with a pitch, not a straight 7-unit kick. Its hits read as an ammo belt with spent casings, not five pips.

**My calls:**
- It tracks the ball's height, not the bricks. The revived Cannon only fires straight right, so aiming at bricks would never move the turret. The ball is what fires it, so following the ball is the read.
- The shot leaves from the turret's muzzle at its row's centre (the page's default), so the behaviour is 265's as is.

**Questions:**
1. Gunship worth keeping against the Drone, or too big beside a 12-unit ball?
2. Should the turret track the ball (as built), or sit still and only kick?
