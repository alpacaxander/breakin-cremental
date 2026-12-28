---
id: 269
title: "Old Cannon variations: Sizes and shapes"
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
- Its variations (one or more looks) are in `plan/mockups-ball/r/265-1-old-shapes.js`, in the format 265's Notes give, and show in 265's look switch.
- Each keeps the old look's identity (the lit bar, the bore, the blue shots) and plays the revived Cannon.
- Notes say each variation's idea.
- Only that file is published to the gallery (re-read the live version just before).
- 269 alone also adds `<script>` tags for `265-1-old-shapes.js`, `265-1-old-parts.js` and `265-1-old-moves.js` to 265's page (a missing one adds nothing, as the drone files do), and publishes the page with its own file; 270 and 271 touch only their own file.

## Decided
- Variations on the old Cannon design (Original ask, and the user's answer "Cannon").
- This ticket's part: different sizes and shapes (Original ask).
- Squares never circles, flat shapes, glow from bloom only, white for the ball and its trail alone, sky (`00cdf9`) for the player's things (CLAUDE.md "Rendering", `docs/palette.md`).

## Your call
- How many variations and what they are. A starting idea *(assumed, the planner's)*: a few sizes and silhouettes of the bar, for example a long thin rail, a short stubby mortar, a twin-bore, and a wedge that widens to the muzzle.

## Pointers
- `plan/265-cannon-one-mockup.md` Notes: the look format and what was revived. `plan/mockups-ball/r/265-1-cannon-one.html`: the page and the Old look's code.
- `git show ec2db74:docs/art.md`: the Cannon, Cannon shot, Cannon firing and Cannon shot ending rows (lines 60, 61, 158, 159).
- `plan/mockups-ball/r/265-1-drone-swarm.js`: a look file to follow.

## Feedback
- Approved: asked for directly.

- "The breach design with the shot as a rail and the movement of bobbing as described." (the full design went to 279)

## Notes
Mockup: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m265-1, in 265's page (`r/265-1-cannon-one.html`), whose look switch now has five more buttons, "Old: ...". File: `plan/mockups-ball/r/265-1-old-shapes.js`. Gallery version `1798418020-1622`. The page and the file are in the working tree, not committed. Checked each look with `?look=<id>&t=20` in headless Chrome, in play and in the close-up.

Each look keeps the lit sky bar, the base-colour bore open at the firing end, the old 6 × 6 shots and the old flash; only the bar's size and outline change. Each kicks back as the old one did. None shows hits left (the Old look doesn't either).
- **Long** (`long`, 76 × 8): long and thin, a 2-unit bore down the last 40. A sniper's barrel along the row. Kicks 4.
- **Mortar** (`mortar`, 32 × 20): short and fat, an 8-unit bore down the last 14, wider than its shot. Half the old length, so it leaves more room in front.
- **Twin** (`twin`, 64 × 20): two 8-tall barrels on a 24-unit breech, each with a 4-unit bore, and a 4-unit gap between them. They take turns, so shots leave 6 units above or below the row's centre, and only the barrel that fired kicks. Bloom fills the gap with a dim band.
- **Wedge** (`wedge`, 56 × 18): widens in seven 8-unit steps from 6 tall at the breech to 18 at the muzzle. Its bore flares 4, 6, 8 down the last 24, like a blunderbuss.
- **Step** (`step`, 60 × 16): three 20-unit sections, 16, 12 and 8 tall, like a telescope, with the old 4-unit bore down the last 24. As it fires the sections slide together (tip 5, middle 2) and draw back out over 0.15 s. That last part borrows a little from 270's moving parts.

My calls: five shapes, named "Old: ..." so they sit together after the drone looks. The first idea was a thin rail, but it is called Long so it isn't confused with the Rail shot toggle. Widths stay at 76 or less so each fits a close-up cell. The page now loads `265-1-old-shapes.js`, `265-1-old-parts.js` and `265-1-old-moves.js` after the drone files; a missing one adds nothing.

**Questions:**
1. Which shapes, if any, should go forward?
2. Twin fires from off the row's centre. Is that fine, or should both bores fire at once (one shot)?
