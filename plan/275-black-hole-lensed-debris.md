---
id: 275
title: "Black hole look: Lensed debris"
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
- The look is in the file 272's Notes give this ticket, named "Lensed debris", and shows in 264's Look switch, playing the revived Black Hole.
- No grid is drawn or bent; what bends looks like the Disc look's.
- Notes say its idea and how it differs from the Old, Lens and Disc looks.
- Only that file is published to the gallery (re-read the live version just before); nothing added to the page or `index.html`.

## Decided
- Builds on the Old look; includes the Lens look's distortion; bends something like the Disc option instead of the grid (Original ask).
- Squares never circles, flat shapes, glow from bloom only (black is the base fill that eats the glow), white for the ball and its trail alone, sky (`00cdf9`) for the player's things (CLAUDE.md "Rendering", `docs/palette.md`).

## Your call
- Starting idea *(assumed, the planner's; change it if a better one of the same kind comes up)*: debris squares on square orbits round the Old frame, streaked and bent hard by the lens, with a thin lit ring of light pinned just outside the frame.

## Pointers
- `plan/272-black-hole-look-files.md` Notes: the file this ticket writes and what a look can call.
- `plan/mockups-ball/r/264-1-black-hole-looks.html`: the Old, Lens and Disc looks' code. `plan/256-black-hole-disc.md`, `plan/257-black-hole-lens.md`, `plan/264-black-hole-one-mockup.md` Notes.

## Feedback
- Approved: asked for directly.

> Mark all outstanding needs input tickets / mockups as done.

## Notes
Look "Lensed debris" in `plan/mockups-ball/r/264-1-look-275.js` (id `debris`), added to the gallery beside 264's page (version `1798418449-a623`; only that file, nothing on the page or `index.html`): https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m264-1, Look: Lensed debris. Check: `264-1-black-hole-looks.html?look=debris&t=3.3&hit=1&view=1&seed=11`. Headless Chrome stills (field with 6 holes, Close) drew with no error. The file is in the working tree, not committed.

**Idea:** the planner's, kept. Old's whole look (frame, centre square, falling pull rings, capture ring, hold glow, dashed exit line, launch, brick) with no grid. In the grid's place, 40 debris squares (2 to 4 units) each fall from 0.6 to 0.9 of the reach to the frame on a square orbit, a log spiral, so they turn faster the nearer they get (about 2.5 s a fall). They are dim blue far out and lit sky inside 60 units, each with a 5-step streak. A thin 1-unit sky ring sits pinned 3 units outside the frame and does not move or bend. The bend is Lens's (reach 160) wound harder: twist 0.9 rad at the centre (Lens 0.3), pull 0.45 (Lens 0.35), both rising at the end. So the streaks curl into arcs and the bricks, walls, balls and paddle bend with them. A catch flares the debris and brightens the ring. At the end the debris is drawn in as the bend winds up, then Old's fade plays and 14 squares fly out, hitting nothing.

**Against the others:** Old has the frame and rings but nothing bends; Lens bends a grid round a small core; Disc draws nested turning rings round a black core. Here the frame is Old's and the bend is Lens's, and what bends is loose matter on the Disc's kind of square orbits, not rings or a grid. (273 bends Disc rings round the frame, 274 turns the pull rings into a disc.)

Questions:
1. Is the harder twist right, or too much where six holes bend the whole field?
2. Keep Old's falling pull rings under the debris, or let the debris carry the pull alone?
