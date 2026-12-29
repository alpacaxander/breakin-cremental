---
id: 273
title: "Black hole look: Lensed disc"
status: done
kind: explore
parent: 255
blocked_by: [272]
---

## Original ask
> For the black hole, do some more iterations on the old look that include lens distortion but instead of the grid it currently uses, use something that looks more like the disk option.

## Intent
One iteration on the Black hole's Old look for 264's Look switch: the Old look (art.md at ec2db74: a lit square frame, the dim pull rings falling in, the hold's glow and exit line) with the Lens look's distortion (257), bending something like the Disc look's rings and debris (256) in place of the Lens look's grid. 273, 274 and 275 each make one, at the same time.

## Done when
- The look is in the file 272's Notes give this ticket, named "Lensed disc", and shows in 264's Look switch, playing the revived Black Hole.
- No grid is drawn or bent; what bends looks like the Disc look's.
- Notes say its idea and how it differs from the Old, Lens and Disc looks.
- Only that file is published to the gallery (re-read the live version just before); nothing added to the page or `index.html`.

## Decided
- Builds on the Old look; includes the Lens look's distortion; bends something like the Disc option instead of the grid (Original ask).
- Squares never circles, flat shapes, glow from bloom only (black is the base fill that eats the glow), white for the ball and its trail alone, sky (`00cdf9`) for the player's things (CLAUDE.md "Rendering", `docs/palette.md`).

## Your call
- Starting idea *(assumed, the planner's; change it if a better one of the same kind comes up)*: the Old frame inside a few square disc rings that turn, and the lens bends the rings near the frame so the far side of the disc shows over and under the hole.

## Pointers
- `plan/272-black-hole-look-files.md` Notes: the file this ticket writes and what a look can call.
- `plan/mockups-ball/r/264-1-black-hole-looks.html`: the Old, Lens and Disc looks' code. `plan/256-black-hole-disc.md`, `plan/257-black-hole-lens.md`, `plan/264-black-hole-one-mockup.md` Notes.

## Feedback
- Approved: asked for directly.

> Mark all outstanding needs input tickets / mockups as done.

## Notes
Look added: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m264-1, Look "Lensed disc" (`?look=lensed-disc`). File `plan/mockups-ball/r/264-1-look-273.js`, the only file sent to the gallery (version `1798418549-1b8f`; the file is in the working tree, not committed). Headless Chrome stills (`t=2.6&hit=1&bh=3&worm=2&seed=7`, Close at `t=3.3`, `4.1` held, `6.1` closing) drew with no error.

**Idea:** a square Gargantua. The Old frame, hold glow, capture ring, exit line and brick sit inside a tilted disc: five of the Disc look's square rings (its radii and turn speeds, `S.ringHalf`, `h.ang`), seen from just above, so each is a flat square that turns between a band and a diamond. The half in front crosses over the frame, the half behind passes under it (the base square eats its glow), and the side turning toward you is brighter. The lens bends the field as the Lens look does (`bend: true`), the disc's rings with it, and the far side of the disc shows bent round the hole: three square arches over the frame and two fainter, tighter ones under it, light running along them with the turn. Capture: Old's ring, the arches flare and a beat runs out through the rings; held, the arches pulse. End: the rings tighten and spin up, then Lens's shut core and ripple with a flash along the disc's plane.

**How it differs:** from Old, no falling pull rings (the disc and the bend show the reach) and the frame is lensed; from Lens, no grid and its core is the Old frame; from Disc, the rings are tilted, not face-on, so the hole reads as a hole in a plane, and they bend with the field.

Calls: tilt 0.3; the pull rings left out (the field already carries the disc, the arches and the bend); the arches are drawn, not warped, since the bend only pulls points in and cannot put the far side over the top.

Questions:
1. Does the tilted disc read as a black hole at field size, or only in Close?
2. Keep Old's falling pull rings under the disc, or is the disc enough?
