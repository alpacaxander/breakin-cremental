---
id: 284
title: "Black hole round 5: consumed balls as Swallow and tally"
status: done
kind: explore
parent: 255
---

## Original ask
> For the black hole, Can you give me a few other ways to visuallize the balls being 'consumed' by the black hole?

## Intent
One other way to show a ball being consumed by 278's entry hole, on 278's round with everything else unchanged. This ticket's way *(assumed: one of four concepts the planner picked, one an agent, 281 to 284)*: **Swallow and tally.** The ball vanishes in one sharp gulp (a flash and the frame snapping in, then a ripple out), and the hole shows the balls it holds as lit squares on its frame or core, one a ball.

## Done when
- A new gallery round plays 278's design with this way of showing a ball taken in and held (and, if it fits, the same idea reversed as the exit hole fires it out).
- Several balls held at once still read, and so does how many are held.
- In the gallery: a new round file `plan/mockups-ball/r/284-1-black-hole-tally.html` and its line in `plan/mockups-ball/index.html`'s `M` list with `g:"Black hole", gr:"5 Swallow and tally",` after `r:1,` (re-read the index and the live version just before publishing, so no other round's line is lost).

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
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m284-1 (gallery round 284-1, `plan/mockups-ball/r/284-1-black-hole-tally.html`, gallery version `1798421993-93ec`; the page and its gallery line are in the working tree, not committed). A copy of 278's page with only the taking in, the held balls and the exit's giving out redrawn; rules and numbers unchanged. Headless Chrome stills through a full cycle (`?go=1&seed=7&balls=6&make=1&feed=3&view=1&t=4..11`, both tallies) show no error.

What I chose:
- **Swallow:** the ball (12 units) snaps from where it touched into the centre in 0.06 s, shrinking to 3. The core fills with sky and fades over 0.12 s; the frame snaps to 70% in 0.05 s and wobbles back over 0.25 s (a damped bounce); 0.05 s in, a sky ripple runs out from the frame to 48 units past it. 278's converging capture ring is gone. A brick ball from Rebirth gets no gulp (its brick already falls in): only its square pops in.
- **Tally, Frame (default):** each ball held is a 4-unit white square sitting on the sky frame with a 1-unit black edge, four to a side clockwise from the top (top, right, bottom, left), at the fifths of each side so the corners stay clear and each side reads as a group of four. 16 balls fill the frame. White, because each square is a held ball.
- **Tally, Core (switch):** the squares fill a 4 × 4 grid in the black core row by row instead; the centre dot is hidden, and in the last second the squares blink in its place.
- A new square pops in at twice its size over 0.15 s with a thin sky ring opening round it.
- **Exit, backwards:** its squares fill in one every 0.04 s as it opens. For each ball, a ring closes on the frame over the last 0.12 s and the last square blinks; on firing, the frame bulges to 130% and wobbles back, the core flashes, the last square goes, and the ball comes out. The count drops from the end of the tally, not from the ball that leaves first.
- **Balls 2 / 6:** a mockup-only switch to start with six balls, so several are held at once without waiting for Rebirth.

Questions:
1. Does the gulp read as the ball being eaten at full speed, or is it too quick to see (try ¼×)?
2. Frame or Core for the tally?
3. Should a brick ball (Rebirth) look different in the tally, say a magenta edge, so you can tell how many real balls are inside?
