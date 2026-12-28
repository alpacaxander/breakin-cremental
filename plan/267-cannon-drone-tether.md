---
id: 267
title: "Cannon drone variation: Tether"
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
- The variation is in the file 265's Notes give this ticket, named "Tether", and shows in 265's look switch, playing the revived Cannon.
- Notes say its idea and how it differs from 252's Drone.
- The file is in the gallery: publish only that file (re-read the live version just before), and add nothing to the page or `index.html`.

## Decided
- A variation of the Drone (Original ask).
- The behaviour is 265's revived Cannon.
- Squares never circles, flat shapes, glow from bloom only (black is the base fill that eats the glow), white for the ball and its trail alone, sky (`00cdf9`) for the player's things (CLAUDE.md "Rendering", `docs/palette.md`).

## Your call
- Starting concept *(assumed, the planner's; change it if a better Drone idea comes up)*: a drone on a lit tether to its anchor by the loss line, swinging out on each shot and reeled back in.

## Pointers
- `plan/252-cannon-drone.md` and `plan/mockups-ball/r/252-1-cannon-drone.html`: the Drone.
- `plan/265-cannon-one-mockup.md` Notes: the file this ticket writes and its format.

## Feedback
- Approved: asked for directly.

- "The breach design with the shot as a rail and the movement of bobbing as described." (the full design went to 279)

## Notes
Mockup: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m265-1, Look "Tether" (`plan/mockups-ball/r/265-1-drone-tether.js`, gallery version `1798416354-be9e`; the file is in the working tree, not committed). Checked in headless Chrome: stills of play and the close-up through a shot (`?look=tether&t=20.5`).

**Idea:** 252's drone on a lit tether to a winch anchored on its row, 34 units behind its spot (just left of the loss line, in the open space before the paddle). Each shot throws it out on an arc around the winch, away from the ball's way (off the face the ball struck, else along the ball's vertical motion), paying out 10 units of line that flashes pale; after 0.12 s the winch reels it in at 40 units/s, a pale square running down the line, and it swings to rest on a damped pendulum. A hit that fires nothing (Paddle trigger) only nudges it. The last shot snaps the line.

**How it differs from 252's Drone:** it is held, not free: no lean toward the ball and no rear thruster (the tether leaves from its back); its motion is the swing and reel, with the lift pods burning harder while it swings. The hits left are five bars on the winch's spool, lit bottom up, not pips on the drone. Falling, the winch rides folded on its back and drops back to its spot as it sets up.

**My calls:** the starting concept kept. The winch and the tether are not solid (the ball passes over them). The solid box stays at the spot while the drone is drawn swinging out (up to about 20 units off), so a ball arriving mid-swing bounces off where the drone was; in the game the box would follow the drone.

**Questions:**
1. Is the line long enough to read at play scale (about 18 units at rest)? A longer one puts the winch nearer the paddle.
2. Should the box swing with the drone, so the swing changes where the ball can hit it?
