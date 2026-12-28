---
id: 264
title: "Black hole round 3: the old design revived, every look in one mockup"
status: done
kind: explore
parent: 255
---

## Original ask
> For the black hole mockup, go back to the last time this game had a black hole and revive that design. Put the black hole mockups into one mockup for deciding the visual look.
>
> Do the same for cannon. Also include some new variations of 'cannon drone'.

## Intent
One Black hole mockup for choosing its look. It plays the Black Hole as the game last had it (ticket 037, before 081 cut it): a rare brick that, when hit, spawns holes around the field, each pulling balls in, holding one and sending it out faster. *(assumed: "revive that design" means its behaviour; the look is what the mockup decides.)* A switch picks the look: the old one, as `docs/art.md` had it then, and round 2's four (256 Accretion disc, 257 Lens, 258 Pit, 259 Jets).

## Done when
- One gallery round plays the revived Black Hole, with a control that switches between the five looks on the same play.
- The old look is drawn as art.md had it at ec2db74, and round 2's four as their rounds draw them, fitted to the revived behaviour.
- Notes say what was revived (numbers included) and anything a look had to change to fit.
- In the gallery: a new round file and its line in `plan/mockups-ball/index.html`'s `M` list (re-read the index and the live version just before publishing, so no other round's line is lost).

## Decided
- Revive the last Black Hole design; all the Black hole mockups in one, for deciding the visual look (Original ask).
- Squares never circles, flat shapes, glow from bloom only (black is the base fill that eats the glow), white for the ball and its trail alone, sky (`00cdf9`) for the player's things (CLAUDE.md "Rendering", `docs/palette.md`).

## Your call
- How much of the old behaviour to show (Black Hole Speed, Wormhole, the hole count and lifetime) and its numbers; start from 037's (6 s holes, a 0.5 s hold, reach 160 units).
- Whether round 1's (227) proc behaviour stays as a toggle beside the revived one.

## Pointers
- `git show ec2db74:plan/037-black-hole-brick.md` and `git show ec2db74:docs/design/redesign.md` (its "Black Hole" row): the last design. `git show 58b4a05 --stat` and its message: the placed hole's rules (pull, hold, exit, Wormhole).
- `git show ec2db74:docs/art.md`: its Black Hole, Black Hole effects and Wormhole rows (lines 59, 156, 157), the old look. The [Arena items](https://claude.ai/artifact/Tc24YrZLWS5PihCK51WXMb) artifact drew it then.
- `plan/mockups-ball/r/256-1-black-hole-disc.html`, `257-1-black-hole-lens.html`, `258-1-black-hole-pit.html`, `259-1-black-hole-jets.html` and their tickets' Notes: round 2's looks.

## Feedback
- Approved: asked for directly.
- "Ok here is how I think the blackhole should work. It uses the old look with damage." (the full design went to 278)

## Notes
Round 1: https://claude.ai/artifact/QtmxLtPsyJxFC4qkYWDcui#m264-1 (gallery round 264-1, `plan/mockups-ball/r/264-1-black-hole-looks.html`, gallery version `1798416006-ad3c`; the round and its gallery line are in the working tree, not committed). Headless Chrome stills of every look (`?t=2.6&hit=1&bh=3&worm=2&seed=7&look=<look>`) and a Close-view hold (`look=old&view=1&t=4.1`) show it with no error.

What was revived (037 and 58b4a05, numbers kept):
- **The brick:** 2 × 2, one on the field (one to a level in the game), near the front so the balls find it; a hit breaks it and spawns 2 holes per Black Hole copy (2, 4, 6). Holes spawn at random with the whole square right of the loss line and inside the field, each centre at least 128 units from every hole standing, 20 tries a hole, else left out.
- **A hole:** a 24-unit square, stays put, ignores bricks, lasts 6 s and longer while a ball it holds or will send out is held. Pull: every ball in play within 160 units turned toward its centre by up to 0.01 rad a unit × (1 − r/160), applied every 4 units, never past its bearing, no minimum angles on the pull. Capture when the ball's centre enters the square; held 0.5 s; sent out the way it came in, turned to the minimum angles, boost +20% of base speed (+10% a Black Hole Speed copy), capped at 2×, lasting the round. The hole that sent it does not pull it until it leaves the reach. A ball sent out inside a brick is let out of it.
- **Wormhole:** out of a random other hole (its own when alone); each copy past the first sends one more ball, a copy, from a random hole, own included; a copy is never copied again.
- Mockup only: copies vanish when lost, base balls respawn; a new brick comes 1.5 s after the holes are gone; boosts reset when the field refills.

Calls made:
- **Round 1's (227) proc behaviour is left out**, no toggle: the ask is to revive the old design, and the looks are judged on one behaviour.
- **The old look** is drawn to `art.md` at ec2db74 (frame, centre square, three falling pull rings under the bricks, capture ring, glowing hold, dashed exit line, launch outline and 8 squares, Wormhole's lit exits, entry swallow and copy ring), in sky where it had the placeables' blue `0098dc`; the rings keep the dim `00396d`. It gave no opening or ending: here a hole opens with the launch outline and fades in 0.2 s. Its brick ("placeable colour with a small Black Hole at its centre") is sky with a base square and lit centre.
- **What the four looks had to change:** the holes hit no bricks, so there is no debris, no swallowing and no blast. A ball caught stands in for a swallowed brick (Disc: rim flare and a beat out through the rings; Lens: the pull throbs and the ring flashes; Pit: the light runs down the slope and the ball itself sinks down the steps and climbs out; Jets: they flare and fire a big knot). Each look's collapse plays at the hole's end, hitting nothing, sized for the old 64-unit reach. Disc: six rings out to 160. Lens: the bend reaches 160 (not 2.2 × reach, near the old absolute size) at a softer pull (0.35), since six holes at once bent the whole field; grid on Near only. Pit: mouth 32, terraces to 160. Jets: up and down only, 1.25 × reach, not growing. The dashed exit line shows in every look. Bricks: Pit uses its closed pit; Disc, Lens and Jets 227's dark 2 × 2.
- Controls: Look, Black Hole 1 to 3, Speed 0 to 2, Wormhole 0 to 3, Reach (off by default, so the old pull rings read), View (Field or Close 2.4×, following a held ball's hole), 1× or ¼×, Hit the brick.

Questions:
1. Which look?
2. The old brick was in the placeables' colour, which today is sky, the splitter's: keep it sky, or use the dark 2 × 2?
3. Do the old numbers still feel right (6 s holes, 0.5 s hold, 160 reach, 2 holes a copy), or should this design come back as the brick at all rather than round 1's proc?
