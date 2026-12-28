---
id: 271
title: "Old Cannon variations: Movement"
status: done
kind: explore
parent: 250
---

## Original ask
> Give me some variations on the old design including:
> Different sizes / shapes
> Slightly more complex moving parts
> Some movement.

(Asked which old design: "Cannon", the Old look in 265's Cannon mockup.)

## Intent
Variations on the old Cannon look (265's Old look, as `docs/art.md` had it at ec2db74: a lit bar with an open bore at its firing end, small blue shots) for 265's look switch, playing the revived Cannon. 269, 270 and 271 each take one of the three things asked for, at the same time. *(assumed: one ticket each; each may borrow a little from the other two.)*

## Done when
- Its variations (one or more looks) are in `plan/mockups-ball/r/265-1-old-moves.js`, in the format 265's Notes give, and show in 265's look switch.
- Each keeps the old look's identity (the lit bar, the bore, the blue shots) and plays the revived Cannon.
- Notes say each variation's idea.
- Only that file is published to the gallery (re-read the live version just before).

## Decided
- Variations on the old Cannon design (Original ask, and the user's answer "Cannon").
- This ticket's part: some movement (Original ask).
- Squares never circles, flat shapes, glow from bloom only, white for the ball and its trail alone, sky (`00cdf9`) for the player's things (CLAUDE.md "Rendering", `docs/palette.md`).

## Your call
- How many variations and what they are. A starting idea *(assumed, the planner's)*: the old cannon moving on its own: sliding along the loss line after the ball, bobbing while it waits, rolling back on its recoil and creeping forward again.

## Pointers
- `plan/265-cannon-one-mockup.md` Notes: the look format and what was revived. `plan/mockups-ball/r/265-1-cannon-one.html`: the page and the Old look's code.
- `git show ec2db74:docs/art.md`: the Cannon, Cannon shot, Cannon firing and Cannon shot ending rows (lines 60, 61, 158, 159).
- `plan/mockups-ball/r/265-1-drone-swarm.js`: a look file to follow.

## Feedback
- Approved: asked for directly.

- "The breach design with the shot as a rail and the movement of bobbing as described." (the full design went to 279)

## Notes
Mockup: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m265-1 (265's page; the Look switch's `Old: Slide`, `Old: Bob` and `Old: Roll`). File `plan/mockups-ball/r/265-1-old-moves.js`, in the gallery at version `1798418069-46a0` (only that file was sent); not committed. Checked in headless Chrome: stills of each at 9 s and 20 s, in play and in the close-up.

**The looks** (each the old bar unchanged, its 3-unit kick, the old shots; the cannon itself moves, so its box, the ball's bounce and its muzzle go with it):
- **Old: Slide**: on a rail along the loss line, drawn dim at its breech, a row up and a row down from its own (48 units each way). It slides after the ball at up to 160 units/s and holds still for 0.15 s as it fires, so its shots leave from where it is and cut across the rows it can reach. Skids shed dim squares.
- **Old: Bob**: afloat, bobbing and rocking a little (0.05 rad) while it waits; it snaps level as it fires and eases back into the swell over about half a second. The swell sinks with its hits (5 units at five, 2 at its last), so it shows the hits left without a counter.
- **Old: Roll**: a field gun on two square slate wheels. Each shot throws it back along its row (about 24 units), the wheels turning; after 0.25 s it creeps back to its spot. Quick hits push it further, up to 40 units, over the loss line.

**My calls:** three looks, the planner's three ideas, one each. Slide stops at one row each way so cannons on neighbouring rows don't stack on the ball. Names carry 269's `Old:` prefix.

**Questions:**
1. Which movement, if any, goes on to the chosen look?
2. Slide: is one row each way right, or should it follow the ball over the whole field (it then leaves its row's lane)?
