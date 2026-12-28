---
id: 283
title: "Black hole round 5: consumed balls as Pixel dissolve"
status: done
kind: explore
parent: 255
---

## Original ask
> For the black hole, Can you give me a few other ways to visuallize the balls being 'consumed' by the black hole?

## Intent
One other way to show a ball being consumed by 278's entry hole, on 278's round with everything else unchanged. This ticket's way *(assumed: one of four concepts the planner picked, one an agent, 281 to 284)*: **Pixel dissolve.** The ball breaks into its pixels at the edge and they stream in as a line of small squares, sucked into the core; the core holds them as a pile or tally that grows.

## Done when
- A new gallery round plays 278's design with this way of showing a ball taken in and held (and, if it fits, the same idea reversed as the exit hole fires it out).
- Several balls held at once still read, and so does how many are held.
- In the gallery: a new round file `plan/mockups-ball/r/283-1-black-hole-dissolve.html` and its line in `plan/mockups-ball/index.html`'s `M` list with `g:"Black hole", gr:"5 Pixel dissolve",` after `r:1,` (re-read the index and the live version just before publishing, so no other round's line is lost).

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
Round 5, Pixel dissolve: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m283-1 (gallery round 283-1, `plan/mockups-ball/r/283-1-black-hole-dissolve.html`, gallery version `1798422016-2388`; the page and its gallery line are in the working tree, not committed). 278's page with only the taking in, the holding and the giving back redrawn; its rules, numbers and toggles are unchanged. Headless Chrome stills through a full cycle (`?go=1&seed=7&view=1&t=4.85..5.4` for a take, `t=9.3..10.3` for the exit; `?go=1&seed=3&boss=1&make=1&feed=3&view=1&t=5..8` for a big pile) and two 20 s live runs show no console error.

What I chose:
- **Taken in:** the 12-unit ball is 3 × 3 pixels of 4 units. On touching the hole it stops being a ball and its pixels peel off front first (nearest the core), one every 0.05 s, each falling in over 0.35 s (accelerating) round the core a quarter turn further than straight, shrinking to 2 units, so they stream in as a curling line of small white squares. What is left of the ball slides on in toward the core as it is eaten (0.75 s in all).
- **Held:** each ball held is a 3 × 3 block of its 2-unit pixels in the core; the blocks sit in a centred grid (columns = ceil(√n)), one a ball, 10 units apart, so the count reads as blocks. When the grid would not fit inside the frame (Rebirth fills it without growing the hole) the whole pile packs tighter. Blocks ease to their new places as the pile reflows. All white: the pixels are the ball.
- **The centre dot** is hidden while anything is held (it would sit inside the pile); in the hole's last second the pile blinks instead (pixels to 35%).
- **Rebirth balls** dissolve in from the hole's edge on the side the brick fell in from.
- **Exit, reversed:** during the 0.3 s before each ball goes (with 278's dashed line), the first block's pixels stream back out of the pile, back pixels first, to the mouth along its way, and the ball forms there from them; it then leaves from the mouth (22 units out along its way) instead of the centre.
- The entry's collapse, the blast and the 0.35 s wait are 278's: the pile vanishes with the entry and reappears in the exit's core.

Questions:
1. Does the dissolve read as the ball being consumed, and is the streaming line too quick or too slow (0.75 s a ball)?
2. Does the grid of 3 × 3 blocks make the count clear enough, or should the pile be a looser heap of pixels (less countable, more "pile")?
3. Keep the exit reversed (ball reassembling at the mouth), or just fire the ball whole as 278 does?
