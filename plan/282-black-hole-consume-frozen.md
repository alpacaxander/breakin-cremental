---
id: 282
title: "Black hole round 5: consumed balls as Frozen at the edge"
status: done
kind: explore
parent: 255
---

## Original ask
> For the black hole, Can you give me a few other ways to visuallize the balls being 'consumed' by the black hole?

## Intent
One other way to show a ball being consumed by 278's entry hole, on 278's round with everything else unchanged. This ticket's way *(assumed: one of four concepts the planner picked, one an agent, 281 to 284)*: **Frozen at the edge.** Time slowing at the horizon: the ball slows, shrinks and dims (white to sky to the dim blues to the base) as it reaches the hole and stops on its rim, a frozen image of it stuck there, so the held balls sit as marks around the frame.

## Done when
- A new gallery round plays 278's design with this way of showing a ball taken in and held (and, if it fits, the same idea reversed as the exit hole fires it out).
- Several balls held at once still read, and so does how many are held.
- In the gallery: a new round file `plan/mockups-ball/r/282-1-black-hole-frozen.html` and its line in `plan/mockups-ball/index.html`'s `M` list with `g:"Black hole", gr:"5 Frozen at the edge",` after `r:1,` (re-read the index and the live version just before publishing, so no other round's line is lost).

## Decided
- 278's design and the old look, with damage (278's Decided); only the consuming is drawn differently.
- Squares never circles, flat shapes, glow from bloom only (black is the base fill that eats the glow), white for the ball and its trail alone, sky (`00cdf9`) for the player's things (CLAUDE.md "Rendering", `docs/palette.md`).

## Your call
- Everything about how the concept is drawn, its timing, and whether the exit reverses it.

## Pointers
- `plan/mockups-ball/r/278-1-black-hole-crit.html`: copy it as the start; today it draws held balls as 5-unit white squares going round a square path inside the hole.
- `plan/278-black-hole-crit-design.md` Notes: the design's numbers.

## Feedback

- "For black hole I like spagheti. Add 2 more variations in this vein. One for the ball slowing down and stretching as it gets closser to the black hole but never actually visually enters it. Another for the balls just orbiting (visually) outside the black hole. Add an adjustable slider for both of these that makes the black hole smaller visually." (Spaghetti picked)

## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m282-1 (gallery round 282-1, `plan/mockups-ball/r/282-1-black-hole-frozen.html`, gallery version `1798422056-d604`; the page and its gallery line are in the working tree, not committed). 278's page with only the taking-in and the held balls redrawn. Headless Chrome stills (`?go=1&seed=7&view=1&make=1&feed=3&t=4..15`) and runs to 25 to 40 s (boss case included) show no console error.

What I chose:
- **Taken in:** the ball freezes on the rim where it touched (the contact point plus a little of its way, projected onto the frame). It slows from about a seventh of its speed to a stop on its spot (ease-out over 0.8 s) while its trail closes up into it, shrinking 12 to 6 units and stepping white, sky, dim, dark (0.2 s each), then a black 6-unit notch outlined dim. The notch also blanks the bloom, so it reads as a gap in the lit frame.
- **Counting:** one notch a ball, placed on the perimeter (0 to 4, clockwise from the top) and nudged along it until 2 units clear of the others, so they never overlap. 16 fit even at size 1. Notches ride out with the frame as it grows, and shrink in with it when it ends.
- **The opener** freezes on the rim ahead of it (it is at the centre when the hole opens). **A Rebirth ball** appears white just outside the rim on its brick's side and freezes there.
- **The exit reverses it:** its notches appear with it, each on the side that ball will leave by. The next one warms (black, dark, dim, growing to 8) while its dashed way grows from its notch. Then it thaws: from a standstill on the rim to full speed over 0.25 s (going dim, sky, then white, 8 to 12 units, touching nothing, ending early if a wall is close), and plays on.
- 278's capture ring, the glowing frame while it holds a ball, and the blinking centre are kept.

Questions:
1. Do the notches read as balls held, and is it easy to count them round the frame?
2. Is 0.8 s the right freeze? Should the slowing start sooner, outside the rim? That would be a visual-only lag, because the rules make no ball slow down.
3. Should the notch stay black? A dim-blue mark would show more on the dark field, but it would no longer eat the glow.
4. Does the thaw out of the exit read as the same idea run backwards?
