---
id: 265
title: "Cannon round 3: the old design revived, every look in one mockup"
status: running
kind: explore
parent: 250
---

## Original ask
> For the black hole mockup, go back to the last time this game had a black hole and revive that design. Put the black hole mockups into one mockup for deciding the visual look.
>
> Do the same for cannon. Also include some new variations of 'cannon drone'.

## Intent
One Cannon mockup for choosing its look. It plays the Cannon as the game last had it (tickets 038 and 055, before 081 cut it): a Cannon brick that, broken, drops a small cannon that falls to just right of the loss line, sets up there and fires a piercing shot right along its row each time a ball hits it, until its hits run out. *(assumed: "revive that design" means its behaviour; the look is what the mockup decides.)* A switch picks the look: the old one, as `docs/art.md` had it then, round 2's four (251 Turret, 252 Drone, 253 Lens, 254 Coil), and the new Drone variations 266 to 268 add.

## Done when
- One gallery round plays the revived Cannon, with a control that switches between the looks on the same play.
- The old look is drawn as art.md had it at ec2db74, and round 2's four as their rounds draw them, fitted to the revived behaviour.
- 266, 267 and 268 can each add one Drone variation to the switch at the same time without touching the page or each other's file (for example a file each the page loads, a missing one adding nothing). Notes say the file each writes and the format.
- Notes say what was revived (numbers included) and anything a look had to change to fit.
- In the gallery: a new round file and its line in `plan/mockups-ball/index.html`'s `M` list (re-read the index and the live version just before publishing, so no other round's line is lost).

## Decided
- Revive the last Cannon design; all the Cannon mockups in one, for deciding the visual look; new variations of the Drone (Original ask).
- Squares never circles, flat shapes, glow from bloom only (black is the base fill that eats the glow), white for the ball and its trail alone, sky (`00cdf9`) for the player's things (CLAUDE.md "Rendering", `docs/palette.md`).

## Your call
- The shot: the old 6 × 6 blue shots, round 1's Rail beam (250's Decided), or a toggle between them.
- Whether round 2's other trigger (the paddle being hit) stays as a toggle beside the revived one.
- How each look fits a cannon that falls and sets up by the loss line (round 2's looks sat in different places).

## Pointers
- `git show bdb6141:plan/038-cannon-brick.md`, `git show 03243b8:plan/055-cannon-on-a-ball.md`, `git show ec2db74:docs/design/redesign.md` (its "Cannon" row): the last design.
- `git show ec2db74:docs/art.md`: its Cannon, Cannon shot, Cannon firing and Cannon shot ending rows (lines 60, 61, 158, 159), the old look.
- `plan/mockups-ball/r/251-1-cannon-turret.html`, `252-1-cannon-drone.html`, `253-1-cannon-lens.html`, `254-1-cannon-coil.html` and their tickets' Notes: round 2's looks. `plan/250-cannon-on-the-board.md`: round 2's brief.

## Feedback
- Approved: asked for directly.

## Notes
