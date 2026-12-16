---
id: 125
title: Mockup of a 1×1 explosive brick that grows to 2×2 and 4×4, and its cluster blast
status: running
kind: explore
---

## Original ask
> Create another mockup for making the explosive brick 1x1 with upgrades to make it 2x2 and another to 4x4. Also an upgrade which breaks it into sub bricks that spread out through other bricks then explode (smaller explosion).

## Intent
The explosive brick (Explosion, 099) becomes a 1×1 brick, and upgrades grow it to 2×2 and then 4×4. Another upgrade makes it break into sub bricks that spread out through the other bricks and then explode, each a smaller explosion. The mockup shows how each size and the sub bricks look and play, so the user can judge them.

## Done when
- A round in the gallery (`plan/mockups-ball/r/125-1-*.html`, linked from `plan/mockups-ball/index.html`) animates the explosive brick at 1×1, 2×2 and 4×4 among plain bricks, each breaking and blasting.
- It animates the sub-brick upgrade: the brick breaks into sub bricks, they spread out through the other bricks, then each explodes, smaller.
- A few variants where the rules are open (below).
- Notes describe each variant and ask the questions it raises.

## Decided
- The explosive brick is 1×1; one upgrade makes it 2×2, another 4×4.
- An upgrade breaks it into sub bricks that spread out through other bricks, then explode in a smaller explosion.
- Only the brick grows: the blast's reach stays Explosion Size's (asked in planning: "Brick only").
- The sub bricks pass through the other bricks without hitting them, stop in nearby cells, then each explodes (asked in planning: "Pass through, then land").

## Your call
- Whether 1×1, 2×2 and 4×4 are grid squares (16 units each, so a plain brick is 1×4) *(assumed)*, and how a small explosive brick sits among the plain bricks (in a brick's place, beside one, in empty cells).
- How far the sub bricks go, how many there are, and when they explode.
- Its red stays the explosive brick's (`docs/palette.md`).

## Pointers
- `docs/design/bricks.md` ("Procs", Explosion; "Chains"), `docs/art.md` (Explosion's look), `docs/palette.md` (explosive brick).
- `plan/099-explosive-bricks.md`: how the explosive brick was built. `plan/mockups-ball/r/073-1-procs.html`: the picked Explosion look (C).
- `plan/mockups-ball/index.html`; `plan/096-measure-ball-build.md` Notes link the published gallery.

## Feedback

## Notes
