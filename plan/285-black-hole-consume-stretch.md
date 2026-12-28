---
id: 285
title: "Black hole round 6: consumed balls as Stretched at the edge"
status: done
kind: explore
parent: 255
---

## Original ask
> For black hole I like spagheti. Add 2 more variations in this vein. One for the ball slowing down and stretching as it gets closser to the black hole but never actually visually enters it. Another for the balls just orbiting (visually) outside the black hole. Add an adjustable slider for both of these that makes the black hole smaller visually.

## Intent
A variation on 281's Spaghetti way of showing a ball consumed by 278's entry hole, on the same round with everything else unchanged. This ticket's (one agent each, 285 and 286): **Stretched at the edge.** The ball slows and stretches as it nears the hole but never visibly goes in: it stays drawn outside, stretched and slowed. A slider makes the black hole smaller, visually only.

## Done when
- A new gallery round plays 278's design with this way of showing a ball taken in and held, in Spaghetti's vein.
- A slider shrinks the hole's drawing (frame, core, rings) without changing its rules or reach.
- Several balls held at once still read, and so does how many are held.
- In the gallery: a new round file `plan/mockups-ball/r/285-1-black-hole-stretch.html` and its line in `plan/mockups-ball/index.html`'s `M` list with `g:"Black hole", gr:"6 Stretched at the edge",` after `r:1,` (re-read the index and the live version just before publishing, so no other round's line is lost).

## Decided
- In Spaghetti's vein (281), on 278's design and the old look, with damage; only the consuming is drawn differently (Original ask; 278's Decided).
- The ball slows down and stretches as it gets closer, and never visually enters the hole (Original ask).
- A slider makes the black hole smaller visually (Original ask).
- Squares never circles, flat shapes, glow from bloom only (black is the base fill that eats the glow), white for the ball and its trail alone, sky (`00cdf9`) for the player's things (CLAUDE.md "Rendering", `docs/palette.md`).

## Your call
- Everything about how it is drawn and its timing, the slider's range, and what the exit hole does.

## Pointers
- `plan/mockups-ball/r/281-1-black-hole-spaghetti.html`: copy it as the start; `plan/281-black-hole-consume-spaghetti.md` Notes for how it draws.
- `plan/278-black-hole-crit-design.md` Notes: the design's numbers.

## Feedback

- "Ok I like the cannon with my favourite settings and round 5 spaghetti. Mark them as complete. Make a ticket to add the relevant upgrades to 232 and keep the existing layout as a preset just for posterity. Also mark 232 as needs input, not complete." (281's Spaghetti picked)

## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m285-1 (gallery round 285-1, `plan/mockups-ball/r/285-1-black-hole-stretch.html`, gallery version `1798423577-ba89`; the page and its gallery line are in the working tree, not committed). A copy of 281's page with the wind-in, the held strands and the wind-out replaced. Headless Chrome stills (`?go=1&seed=7&view=1&t=4.5..10.5`, `&vis=.35`; many balls `?go=1&seed=3&boss=1&feed=3&make=1&mass=1&need=2&crit=.75&view=1&vis=.5&t=6..9.5`) and a still run to 60 s show no error.

What I chose:
- **Nearing:** as 281 (stretch by square distance, 0 at the pull's reach to 1 at the rule's edge, power 1.6, to 3× long and ⅓ wide), and the ball really slows with it, to 25% at the edge (`SLOW` .75). The pull turns a ball by the unit travelled, so its path is unchanged; only its timing is (a ball near the hole spends longer there, and may reach it after it closes).
- **Taken:** it never goes in. Its front stops 1 unit outside the drawn frame; the distance left between where it touched and there shrinks exponentially (time constant: that distance at its slowed speed, 0.25 s at least), so with the hole drawn full size it freezes where it touched, and drawn smaller it visibly creeps in, ever slower. Over 0.5 s (time constant) it turns to point at the hole and draws out to a 3 × 40 spike, brightest at the front, its tail dimmer.
- **Held:** one spike a ball round the outside of the frame, where each touched; spikes closer than min(0.5 rad, 80% of an even share) edge apart, so 16 still count as 16. They ride out as the hole grows. The opener is caught at the rule's edge ahead of it, a Rebirth ball on its brick's side. When the hole collapses the spikes shrink in with it (the only time they go in).
- **Exit:** the spikes stand on its outside, on the sides they will leave by (spread the same way); the next one slides off the edge over the 0.3 s gap, turning to its way, and leaves from that point stretched and at 25% speed, back to square and full speed over 0.35 s. The dashed way starts past the spikes.
- **Hole drawn:** a slider, 25% to 100% (100% to start; `?vis=.5` sets it), scales both holes' drawing: frame (its line too, 1 + 2 × size), core, the pull rings' inner end and every ring effect; the reach, pull, touch and the exit's placing stay.
- White only for balls; nothing else changed from 278.

Questions:
1. At full size the ball freezes right where it touches, so the slowing shows mostly in the approach; is the slider's default right at 100%, or should it start smaller so the creep shows?
2. Should the ball really slow in the pull (as now), or keep 278's constant speed and only look slower?
3. Do the spikes count clearly with many balls, especially on a small drawn hole where they fan from one point?
4. Keep the spikes going in when the hole collapses, or have them vanish another way?
