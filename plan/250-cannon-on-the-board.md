---
id: 250
title: Cannon on the board (round 2)
status: ready
kind: group
---

## Original ask
> For cannon. I like the lazer beam ish look for the cannon firing but I don't like the design for the sentry. I want it to be something that is an indipendant object on the board and fires based on either being hit or the paddle being hit. Give me some new mockups including variations of what the cannon itself could look like.

(Of 226's round 1: `plan/226-cannon-proc-mockup.md`, its Notes and Feedback.)

## Intent
Round 2 of the Cannon. It fires the Rail beam from round 1. It is no longer the Sentry on the rail behind the paddle: the Cannon is an object of its own on the board. It fires when the ball hits it, or when the ball hits the paddle. 251 to 254 each mock up one look for the Cannon itself, at the same time.

## Decided
- The shot is round 1's Rail: an instant beam that thins and fades over 0.4 s (226 Notes).
- The Cannon is an independent object on the board, not on the paddle and not on the rail behind it.
- It fires when it is hit, or when the paddle is hit.
- Squares never circles, flat shapes, glow from bloom only, white for the ball and its trail alone, sky (`00cdf9`) for the player's things (CLAUDE.md "Rendering", `docs/palette.md`).

## Your call (in each child)
- Whether the two triggers are a toggle or both at once. *(assumed)* Default: a Trigger toggle, Hit and Paddle.
- What the beam does when it lands: *(assumed)* keep round 1's numbers (a proc hit of 200% of the ball's damage on each brick, Pierce 6, the boss taking the rest of its pierce). Change them if the look needs it, and say so.
- Its upgrades, as round 1 wrote them for its triggers.

## Pointers
- `plan/226-cannon-proc-mockup.md` and `plan/mockups-ball/r/226-1-cannon.html`: round 1. Its Rail look, beam and panel are a starting point.
- `docs/design/bricks.md` "Procs", `docs/design/upgrades.md`: the four procs and how they are triggered and upgraded.
- `plan/mockups-ball/r/073-1-procs.html`, `plan/mockups-ball/r/125-2-explosive-cascade.html`: the procs' look in the gallery. `docs/art.md`.
- `plan/mockups-ball/index.html`: the gallery's `M` list. Its rounds go up at the same time, so add your line and publish just after re-reading both it and the live version, so no other round's line is lost.
