---
id: 264
title: "Black hole round 3: the old design revived, every look in one mockup"
status: running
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

## Notes
