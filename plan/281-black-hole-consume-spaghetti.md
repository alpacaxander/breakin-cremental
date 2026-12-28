---
id: 281
title: "Black hole round 5: consumed balls as Spaghetti"
status: done
kind: explore
parent: 255
---

## Original ask
> For the black hole, Can you give me a few other ways to visuallize the balls being 'consumed' by the black hole?

## Intent
One other way to show a ball being consumed by 278's entry hole, on 278's round with everything else unchanged. This ticket's way *(assumed: one of four concepts the planner picked, one an agent, 281 to 284)*: **Spaghetti.** Tidal stretch: the ball stretches into a long thin streak as it nears the hole and is drawn in round the edge in a tightening spiral, the stretched trail lingering and fading after.

## Done when
- A new gallery round plays 278's design with this way of showing a ball taken in and held (and, if it fits, the same idea reversed as the exit hole fires it out).
- Several balls held at once still read, and so does how many are held.
- In the gallery: a new round file `plan/mockups-ball/r/281-1-black-hole-spaghetti.html` and its line in `plan/mockups-ball/index.html`'s `M` list with `g:"Black hole", gr:"5 Spaghetti",` after `r:1,` (re-read the index and the live version just before publishing, so no other round's line is lost).

## Decided
- 278's design and the old look, with damage (278's Decided); only the consuming is drawn differently.
- Squares never circles, flat shapes, glow from bloom only (black is the base fill that eats the glow), white for the ball and its trail alone, sky (`00cdf9`) for the player's things (CLAUDE.md "Rendering", `docs/palette.md`).

## Your call
- Everything about how the concept is drawn, its timing, and whether the exit reverses it.

## Pointers
- `plan/mockups-ball/r/278-1-black-hole-crit.html`: copy it as the start; today it draws held balls as 5-unit white squares going round a square path inside the hole.
- `plan/278-black-hole-crit-design.md` Notes: the design's numbers.

## Feedback

- "For black hole I like spagheti. Add 2 more variations in this vein. One for the ball slowing down and stretching as it gets closser to the black hole but never actually visually enters it. Another for the balls just orbiting (visually) outside the black hole. Add an adjustable slider for both of these that makes the black hole smaller visually." (picked; 285 and 286 vary it)

## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m281-1 (gallery round 281-1, `plan/mockups-ball/r/281-1-black-hole-spaghetti.html`, gallery version `1798422090-bc9e`; the page and its gallery line are in the working tree, not committed). A copy of 278's page with only the drawing of balls taken in, held and fired changed (and the fired ball now leaves from the exit's edge, not its centre). Headless Chrome stills (`?go=1&seed=7&view=1&t=4..10.5`; many balls `?go=1&seed=3&boss=1&feed=3&make=1&mass=1&need=2&crit=.75&view=1&t=5..9`) and stills run to 60 s show no error.

What I chose:
- **Nearing:** inside the pull a free ball stretches along its way, by its square distance from 0 at the pull's reach to 1 at the hole's edge (to the power 1.6): up to 3 times as long (36 units) and a third as wide (4), its front kept where the square's front was; its trail grows from 6 to 18 steps and thins to 30%. Unstretched it turns back square to the grid.
- **Taken:** the ball starts just outside the frame where it touched (the opener just ahead of the centre along its way, a Rebirth ball at the bearing of its brick) and winds in along a square spiral to its track: 0.55 s, 1.25 turns on top of the orbit, fast at the edge and slowing as it tightens (the angle eases out, so it joins the orbit smoothly). The last 0.12 s of its path is a bright tapering streak (to 3.5 units wide), so the whip in reads long and thin; the path behind it and its stretched approach stay as a 1-unit white trail fading over 0.9 s.
- **Held:** each ball is a white strand on a square track 5 units inside the frame, a 3-unit head and up to 14 units of tail tapering back, going round at 4 rad/s in the hole's spin, evenly spaced (each eases to its slot when the count changes). Past 6 balls, every other one takes an inner track at half the radius, and the strands shorten to fit, so 16 still read as 16.
- **Exit (reversed):** the exit turns the other way; the strands bloom out of its centre to its track; over the 0.3 s before each ball goes, it spirals out to the edge, faster as it goes (1 to 1.5 turns), arriving at the bearing of its way, and leaves from that point stretched, settling square over 0.35 s. Its wind-out leaves the same streak and fading trail.
- White only for balls and their trails; nothing else changed from 278.

Questions:
1. Does the stretch and wind-in read as the ball being eaten, or is it too quick to see at 1× (¼× shows it well)?
2. Do the held strands count clearly enough, including two tracks with many balls, and in the small exit hole?
3. Keep the reversed wind-out at the exit, or fire balls straight out as 278 does?
