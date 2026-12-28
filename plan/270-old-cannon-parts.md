---
id: 270
title: "Old Cannon variations: Moving parts"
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
- Its variations (one or more looks) are in `plan/mockups-ball/r/265-1-old-parts.js`, in the format 265's Notes give, and show in 265's look switch.
- Each keeps the old look's identity (the lit bar, the bore, the blue shots) and plays the revived Cannon.
- Notes say each variation's idea.
- Only that file is published to the gallery (re-read the live version just before).

## Decided
- Variations on the old Cannon design (Original ask, and the user's answer "Cannon").
- This ticket's part: slightly more complex moving parts (Original ask).
- Squares never circles, flat shapes, glow from bloom only, white for the ball and its trail alone, sky (`00cdf9`) for the player's things (CLAUDE.md "Rendering", `docs/palette.md`).

## Your call
- How many variations and what they are. A starting idea *(assumed, the planner's)*: the old bar with a mechanism or two that moves as it fires: a breech block that slides back, rails that open at the muzzle, a charge running down the bore, a magazine that shows the hits left.

## Pointers
- `plan/265-cannon-one-mockup.md` Notes: the look format and what was revived. `plan/mockups-ball/r/265-1-cannon-one.html`: the page and the Old look's code.
- `git show ec2db74:docs/art.md`: the Cannon, Cannon shot, Cannon firing and Cannon shot ending rows (lines 60, 61, 158, 159).
- `plan/mockups-ball/r/265-1-drone-swarm.js`: a look file to follow.

## Feedback
- Approved: asked for directly.

- "The breach design with the shot as a rail and the movement of bobbing as described." (the full design went to 279)

## Notes
Mockup: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m265-1, the looks **Breech**, **Rails** and **Magazine** in 265's look switch (`plan/mockups-ball/r/265-1-old-parts.js`, gallery version `1798418083-349b`; only that file went up; the file is in the working tree, not committed). Checked in headless Chrome at rest and mid-shot in play and in the close-up.

**My calls:** three looks, each the old 64 × 12 lit bar with its 24-unit bore and the old 3-unit kick, and one moving part each, so they can be judged apart. Same box as the old one (64 × 12), Shots and Rail both work.
- **Breech:** the bar cut at a 1-unit seam into an 18-unit breech block and a 44-unit barrel. As it fires the block slams 8 units back along a slate rod, the next round (a 4-unit sky square) drops into the open chamber, and the block runs home over 0.2 s, closing on it. Shows no hits left, as the old one.
- **Rails:** the two lit rails beside the bore are parts of their own, a seam from the body. As it fires they spread 3 units apart in 0.04 s and close over 0.16 s, the bore lit pale between them, and that light runs out of the muzzle as they close. Shows no hits left.
- **Magazine:** a dark track down the solid end holds up to five rounds (sky squares), one a hit left. As it fires the front round slides into the bore and out as the shot, and the rest step one place forward over 0.12 s, so the track empties from the back. A cannon with more than 5 hits (two on a row) shows 5.

**Questions:**
1. Which moving part (or parts) to keep? They combine: a Breech whose block holds the Magazine, with Rails at the muzzle, fits the same bar.
2. Should the Cannon show its hits left, as the Magazine does?
