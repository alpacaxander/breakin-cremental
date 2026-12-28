---
id: 286
title: "Black hole round 6: consumed balls as Orbit"
status: done
kind: explore
parent: 255
---

## Original ask
> For black hole I like spagheti. Add 2 more variations in this vein. One for the ball slowing down and stretching as it gets closser to the black hole but never actually visually enters it. Another for the balls just orbiting (visually) outside the black hole. Add an adjustable slider for both of these that makes the black hole smaller visually.

## Intent
A variation on 281's Spaghetti way of showing a ball consumed by 278's entry hole, on the same round with everything else unchanged. This ticket's (one agent each, 285 and 286): **Orbit.** Held balls are drawn orbiting just outside the hole, not inside it. A slider makes the black hole smaller, visually only.

## Done when
- A new gallery round plays 278's design with this way of showing a ball taken in and held, in Spaghetti's vein.
- A slider shrinks the hole's drawing (frame, core, rings) without changing its rules or reach.
- Several balls held at once still read, and so does how many are held.
- In the gallery: a new round file `plan/mockups-ball/r/286-1-black-hole-orbit.html` and its line in `plan/mockups-ball/index.html`'s `M` list with `g:"Black hole", gr:"6 Orbit",` after `r:1,` (re-read the index and the live version just before publishing, so no other round's line is lost).

## Decided
- In Spaghetti's vein (281), on 278's design and the old look, with damage; only the consuming is drawn differently (Original ask; 278's Decided).
- The balls are shown orbiting outside the hole, visually only (Original ask).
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
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m286-1 (gallery round 286-1, `plan/mockups-ball/r/286-1-black-hole-orbit.html`, gallery version `1798423473-e4b8`; the page and its gallery line are in the working tree, not committed). A copy of 281's page with only the held balls, the exit's give-back and a Hole size slider changed. Headless Chrome stills (`?go=1&seed=7&view=1&t=4.5..8.6`; many balls `?go=1&seed=3&boss=1&feed=3&make=1&mass=1&need=2&crit=.75&view=1&t=5..7`, also at `vis=.25` and `vis=1`) and stills run to 60 s show no error.

What I chose:
- **Nearing:** 281's stretch, unchanged (to 3× long and a third as wide at the touch that takes it).
- **Taken:** 281's whip, a turn and a quarter in 0.55 s, but it ends on an orbit outside the drawn hole instead of a track inside it; the bright streak and the 0.9 s fading trail stay.
- **Held:** a 4-unit white square with a short tapering tail along a square track, evenly spaced, 6 to a track: the first 7 units out from the drawn hole, each next track 7 further and slower (angular speed × (r0 / r)^1.5), tracks staggered half a slot. 16 balls are 6 + 6 + 4 on three rings. Never drawn inside the hole.
- **Hole size:** a slider 25 to 100%, 60% to start (`?vis=` sets it). It scales the drawing only: both holes' squares, frames (thinned when small), cores, the open, grow, take and fire rings, the exit's rising rings, and the end of the entry's falling rings. Pull reach, damage reach, the touch that takes a ball (still the full 24 × s square) and the exit's placement are unchanged, so with a small hole a ball is taken a little before it reaches the drawing.
- **Exit:** the same rule as 278. The balls rise out of its centre into the same orbits; over the 0.3 s before each goes it swings 8 units wider, round to the bearing of its way, and is flung off from there, stretched, settling square in 0.35 s. The dashed way starts at that point.
- **Closing:** as in 281, the held balls vanish with the entry's collapse and reappear at the exit 0.35 s later.

Questions:
1. Does the orbit read as held, and does the count read with several tracks (try Boss In, Rebirth, Mass, Hair Trigger, 75%)?
2. Which Hole size do you want as the default? Should the touch that takes a ball shrink with it (a rule change), so balls are not taken visibly short of the drawn hole?
3. On collapse, should the orbiting balls be drawn falling in (or flung off) rather than vanishing?
