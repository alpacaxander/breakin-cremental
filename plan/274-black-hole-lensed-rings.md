---
id: 274
title: "Black hole look: Lensed pull rings"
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
- The look is in the file 272's Notes give this ticket, named "Lensed pull rings", and shows in 264's Look switch, playing the revived Black Hole.
- No grid is drawn or bent; what bends looks like the Disc look's.
- Notes say its idea and how it differs from the Old, Lens and Disc looks.
- Only that file is published to the gallery (re-read the live version just before); nothing added to the page or `index.html`.

## Decided
- Builds on the Old look; includes the Lens look's distortion; bends something like the Disc option instead of the grid (Original ask).
- Squares never circles, flat shapes, glow from bloom only (black is the base fill that eats the glow), white for the ball and its trail alone, sky (`00cdf9`) for the player's things (CLAUDE.md "Rendering", `docs/palette.md`).

## Your call
- Starting idea *(assumed, the planner's; change it if a better one of the same kind comes up)*: the Old look's falling pull rings become a turning disc as they near the frame, bent ever more by the lens the closer they get.

## Pointers
- `plan/272-black-hole-look-files.md` Notes: the file this ticket writes and what a look can call.
- `plan/mockups-ball/r/264-1-black-hole-looks.html`: the Old, Lens and Disc looks' code. `plan/256-black-hole-disc.md`, `plan/257-black-hole-lens.md`, `plan/264-black-hole-one-mockup.md` Notes.

## Feedback
- Approved: asked for directly.

> Mark all outstanding needs input tickets / mockups as done.

## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m264-1, Look "Lensed pull rings" (`plan/mockups-ball/r/264-1-look-274.js`, gallery version `1798418457-4e60`; only that file was sent, and it stays in the working tree, not committed). I checked headless Chrome stills of the field with 6 holes and Wormhole 2 (`?look=rings&t=2.6&hit=1&bh=3&worm=2&seed=7`), Close views of a ring falling, a held ball, and the ripple after the end. None showed an error.

**Idea:** the Old look's pull rings still fall in from the reach (Old's u² fall over 1.5 s), but each one turns as it falls, slowly at the reach and faster near the frame. Each grows thicker (1 to 3 units) and changes colour as the Disc's rings do outward, read inward here: dim `00396d`, then `0069aa`, then lit sky inside about 60 units. Two lit rings never fall. They are the Disc's first two (18.6 and 28.8 units) and turn at its speeds round the Old frame, so the inside reads as a turning disc. The Lens bend (`bend: true`, its numbers) draws the rings and the field pulled in and twisted. No grid is drawn.

**Calls made:**
- There are 4 falling rings, one every 0.375 s, where Old had 3 every 0.5 s, so the disc fills in. Each new ring starts at a new angle.
- A catch flashes every ring lit (on `h.flash`), and the Lens bend throbs as in the Lens look.
- At the end, over the last 0.6 s, the rings tighten halfway onto the frame and spin up, as the Disc's do. Then the rings and the frame snap to a point in 0.12 s while the Lens bend shuts, and the Lens look's square ripple runs out.
- The hole, the opening, the capture, the hold, the exits and the brick are the Old look's.
- No debris, since 275 covers that.

**How it differs:** from Old, the rings turn, light up as they near the frame, settle into a disc, and are drawn bent. From Lens, the rings take the grid's place, and the core is the Old frame, not a black square in a ring. From Disc, the rings fall in instead of standing at fixed sizes out to the reach (only the inner two stand), the core is the Old frame, and the field bends.

**Questions:**
1. In Field view the outer falling rings are as faint as Old's. Keep them faint, or brighten them so the turning reads at the game's size?
2. Keep the two standing inner rings, or let only falling rings make the disc?
